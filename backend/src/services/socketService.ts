import { Server, Socket } from 'socket.io';
import prisma from '../prisma';
import { ENV } from '../config/env';

interface User {
  id: string;
  socketId: string;
  name: string;
  coords: { lat: number; lng: number };
  status: 'idle' | 'busy';
  photoUrl?: string;
}

export class SocketService {
  private io: Server;
  // Changed: Use userId as key to prevent duplicates when same user reconnects
  private users: Map<string, User> = new Map(); // userId -> User
  private socketToUser: Map<string, string> = new Map(); // socketId -> userId (for quick lookup on disconnect)
  private userToRoom: Map<string, string> = new Map(); // userId -> roomId (track which room each user is in)

  constructor(io: Server) {
    this.io = io;
    this.setupListeners();
  }

  private setupListeners() {
    this.io.on('connection', (socket: Socket) => {
      console.log(`User connected: ${socket.id}`);

      // 1. Join Map
      socket.on(
        'join_map',
        async (data: {
          id: string;
          name: string;
          lat: number;
          lng: number;
        }) => {
          // Fetch user profile image from database
          let photoUrl: string | undefined;
          try {
            const user = await prisma.user.findUnique({
              where: { id: data.id },
              select: { object_link_profile: true },
            });
            if (user?.object_link_profile) {
              // If it's already a full URL, use it; otherwise construct it
              if (user.object_link_profile.startsWith('http')) {
                photoUrl = user.object_link_profile;
              } else {
                // Construct full URL from relative path
                const baseUrl = ENV.BASE_URL || 'http://localhost:3000';
                photoUrl = `${baseUrl}${user.object_link_profile}`;
              }
            }
          } catch (error) {
            console.error(
              `Error fetching profile image for user ${data.id}:`,
              error
            );
          }

          // Check if user already exists (reconnection case) - prevents duplicates
          const existingUser = this.users.get(data.id);
          if (existingUser) {
            // If user was in a room (challenge), clean it up since they disconnected
            const roomId = this.userToRoom.get(data.id);
            if (roomId) {
              // Notify partner that user left (use io.to since old socket is disconnected)
              this.io.to(roomId).emit('partner_left');
              // Remove room tracking for all users in the room
              this.removeRoomTracking(roomId);
              // Reset partner's status and clean up room
              this.resetRoomUsersStatus(roomId);
              this.cleanupRoom(roomId);
            }

            // Update socket ID for existing user and remove old socket mapping
            this.socketToUser.delete(existingUser.socketId);
            existingUser.socketId = socket.id;
            existingUser.coords = { lat: data.lat, lng: data.lng };
            existingUser.name = data.name;
            existingUser.status = 'idle'; // Reset status on reconnection
            if (photoUrl !== undefined) {
              existingUser.photoUrl = photoUrl; // Update photo URL
            }
            this.socketToUser.set(socket.id, data.id);
            console.log(
              `User ${data.id} reconnected with new socket ${socket.id}`
            );
          } else {
            // New user
            const user: User = {
              id: data.id,
              socketId: socket.id,
              name: data.name,
              coords: { lat: data.lat, lng: data.lng },
              status: 'idle',
            };
            if (photoUrl !== undefined) {
              user.photoUrl = photoUrl;
            }
            this.users.set(data.id, user);
            this.socketToUser.set(socket.id, data.id);

            // Broadcast to everyone else that a new user joined
            socket.broadcast.emit('user_joined', user);
          }

          // Send existing users to the (re)connecting user (excluding themselves)
          const existingUsers = Array.from(this.users.values()).filter(
            (u) => u.id !== data.id
          );
          socket.emit('existing_users', existingUsers);
        }
      );

      // Update Location
      socket.on('update_location', (data: { lat: number; lng: number }) => {
        const userId = this.socketToUser.get(socket.id);
        if (userId) {
          const user = this.users.get(userId);
          if (user) {
            user.coords = data;
            socket.broadcast.emit('user_moved', { id: user.id, coords: data });
          }
        }
      });

      // 2. Request Connection
      socket.on('request_connection', (targetUserId: string) => {
        const senderId = this.socketToUser.get(socket.id);
        if (!senderId) return;

        const sender = this.users.get(senderId);
        const targetUser = this.users.get(targetUserId);

        if (sender && targetUser) {
          this.io.to(targetUser.socketId).emit('connection_request', {
            from: { id: sender.id, name: sender.name },
          });
        }
      });

      // 2b. Cancel Connection Request (NEW)
      socket.on('cancel_request', (targetUserId: string) => {
        const senderId = this.socketToUser.get(socket.id);
        if (!senderId) return;

        const sender = this.users.get(senderId);
        const targetUser = this.users.get(targetUserId);

        if (sender && targetUser) {
          this.io.to(targetUser.socketId).emit('request_cancelled', {
            from: sender.id,
          });
          console.log(`User ${sender.id} cancelled request to ${targetUserId}`);
        }
      });

      // 3. Respond Connection
      socket.on(
        'respond_connection',
        async (data: { toUserId: string; accepted: boolean }) => {
          const responderId = this.socketToUser.get(socket.id);
          if (!responderId) return;

          const responder = this.users.get(responderId);
          const requester = this.users.get(data.toUserId);

          if (responder && requester) {
            this.io.to(requester.socketId).emit('connection_response', {
              from: responder.id,
              accepted: data.accepted,
            });

            if (data.accepted) {
              // Create a private room for them (use sorted IDs for consistency)
              const sortedIds = [responder.id, data.toUserId].sort();
              const roomId = `room_${sortedIds[0]}_${sortedIds[1]}`;

              socket.join(roomId);
              this.io.sockets.sockets.get(requester.socketId)?.join(roomId);

              // Track users in this room
              this.userToRoom.set(responder.id, roomId);
              this.userToRoom.set(data.toUserId, roomId);

              // Get a random challenge for this connection
              try {
                const challenges = await prisma.challenge.findMany({});
                if (challenges.length > 0) {
                  const randomIndex = Math.floor(
                    Math.random() * challenges.length
                  );
                  const selectedChallenge = challenges[randomIndex];

                  if (selectedChallenge) {
                    // Notify both to start verification with the challenge
                    this.io.to(roomId).emit('start_verification', {
                      roomId,
                      challenge: {
                        challengeId: selectedChallenge.id,
                        title: selectedChallenge.title,
                        description: selectedChallenge.description,
                        points: selectedChallenge.points,
                      },
                    });
                  } else {
                    // Fallback if challenge is undefined
                    this.io.to(roomId).emit('start_verification', { roomId });
                  }
                } else {
                  // Fallback if no challenges found
                  this.io.to(roomId).emit('start_verification', { roomId });
                }
              } catch (error) {
                console.error('Error fetching challenge:', error);
                // Fallback if error occurs
                this.io.to(roomId).emit('start_verification', { roomId });
              }

              // Mark users as busy
              responder.status = 'busy';
              requester.status = 'busy';

              console.log(
                `Room ${roomId} created for users ${responder.id} and ${requester.id}`
              );
            }
          }
        }
      );

      // 4. Send Photo
      socket.on('send_photo', (data: { roomId: string; photoUrl: string }) => {
        const senderId = this.socketToUser.get(socket.id);
        console.log(`User ${senderId} sent photo to room ${data.roomId}`);
        // Send to others in the room (should be just one other person)
        socket
          .to(data.roomId)
          .emit('receive_photo', { photoUrl: data.photoUrl });
      });

      // 5. Finish Challenge
      socket.on('finish_challenge', (data: { roomId: string }) => {
        console.log(`Challenge finished in room ${data.roomId}`);
        this.io.to(data.roomId).emit('challenge_finished');

        // Remove room tracking for all users in the room
        this.removeRoomTracking(data.roomId);

        // Reset status for ALL users in the room
        this.resetRoomUsersStatus(data.roomId);

        // Clean up room
        this.cleanupRoom(data.roomId);
      });

      // 5b. Leave Challenge (NEW - for cancel button)
      socket.on('leave_challenge', (data: { roomId: string }) => {
        const userId = this.socketToUser.get(socket.id);
        console.log(`User ${userId} left challenge in room ${data.roomId}`);

        // Notify partner that user left
        socket.to(data.roomId).emit('partner_left');

        // Remove room tracking for all users in the room
        this.removeRoomTracking(data.roomId);

        // Reset status for ALL users in the room
        this.resetRoomUsersStatus(data.roomId);

        // Clean up room
        this.cleanupRoom(data.roomId);
      });

      socket.on('disconnect', () => {
        console.log(`User disconnected: ${socket.id}`);
        const userId = this.socketToUser.get(socket.id);
        if (userId) {
          const user = this.users.get(userId);
          if (user) {
            // If user was in a room (challenge), notify partner and clean up
            const roomId = this.userToRoom.get(userId);
            if (roomId) {
              // Notify partner that user left (use io.to since socket is disconnected)
              this.io.to(roomId).emit('partner_left');
              // Remove room tracking for all users in the room
              this.removeRoomTracking(roomId);
              // Reset partner's status
              this.resetRoomUsersStatus(roomId);
              // Clean up room
              this.cleanupRoom(roomId);
            }

            this.users.delete(userId);
            socket.broadcast.emit('user_left', userId);
          }
          this.socketToUser.delete(socket.id);
        }
      });
    });
  }

  // Helper: Reset status for all users in a room
  private resetRoomUsersStatus(roomId: string) {
    const socketsInRoom = this.io.sockets.adapter.rooms.get(roomId);
    if (socketsInRoom) {
      for (const socketId of socketsInRoom) {
        const userId = this.socketToUser.get(socketId);
        if (userId) {
          const user = this.users.get(userId);
          if (user) {
            user.status = 'idle';
          }
        }
      }
    }
  }

  // Helper: Remove room tracking for all users in a room
  private removeRoomTracking(roomId: string) {
    const socketsInRoom = this.io.sockets.adapter.rooms.get(roomId);
    if (socketsInRoom) {
      for (const socketId of socketsInRoom) {
        const userId = this.socketToUser.get(socketId);
        if (userId) {
          this.userToRoom.delete(userId);
        }
      }
    }
  }

  // Helper: Clean up room by having all sockets leave
  private cleanupRoom(roomId: string) {
    const socketsInRoom = this.io.sockets.adapter.rooms.get(roomId);
    if (socketsInRoom) {
      for (const socketId of socketsInRoom) {
        this.io.sockets.sockets.get(socketId)?.leave(roomId);
      }
    }
  }
}
