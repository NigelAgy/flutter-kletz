import { Server, Socket } from "socket.io";

interface User {
  id: string;
  socketId: string;
  name: string;
  coords: { lat: number; lng: number };
  status: "idle" | "busy";
}

export class SocketService {
  private io: Server;
  private users: Map<string, User> = new Map(); // socketId -> User

  constructor(io: Server) {
    this.io = io;
    this.setupListeners();
  }

  private setupListeners() {
    this.io.on("connection", (socket: Socket) => {
      console.log(`User connected: ${socket.id}`);

      // 1. Join Map
      socket.on("join_map", (data: { id: string; name: string; lat: number; lng: number }) => {
        const user: User = {
          id: data.id, // User's DB ID
          socketId: socket.id,
          name: data.name,
          coords: { lat: data.lat, lng: data.lng },
          status: "idle",
        };
        this.users.set(socket.id, user);
        
        // Broadcast to everyone else that a new user joined
        socket.broadcast.emit("user_joined", user);
        
        // Send existing users to the new user
        const existingUsers = Array.from(this.users.values()).filter(u => u.socketId !== socket.id);
        socket.emit("existing_users", existingUsers);
      });

      // Update Location
      socket.on("update_location", (data: { lat: number; lng: number }) => {
        const user = this.users.get(socket.id);
        if (user) {
          user.coords = data;
          this.users.set(socket.id, user);
          socket.broadcast.emit("user_moved", { id: user.id, coords: data });
        }
      });

      // 2. Request Connection
      socket.on("request_connection", (targetUserId: string) => {
        const sender = this.users.get(socket.id);
        const targetSocketId = this.findSocketIdByUserId(targetUserId);

        if (sender && targetSocketId) {
          this.io.to(targetSocketId).emit("connection_request", {
            from: { id: sender.id, name: sender.name },
          });
        }
      });

      // 3. Respond Connection
      socket.on("respond_connection", (data: { toUserId: string; accepted: boolean }) => {
        const responder = this.users.get(socket.id);
        const targetSocketId = this.findSocketIdByUserId(data.toUserId);

        if (responder && targetSocketId) {
          this.io.to(targetSocketId).emit("connection_response", {
            from: responder.id,
            accepted: data.accepted,
          });

          if (data.accepted) {
            // Create a private room for them
            const roomId = `room_${responder.id}_${data.toUserId}`;
            socket.join(roomId);
            this.io.sockets.sockets.get(targetSocketId)?.join(roomId);
            
            // Notify both to start verification
            this.io.to(roomId).emit("start_verification", { roomId });
            
            // Mark users as busy
            responder.status = "busy";
            const requester = this.users.get(targetSocketId);
            if (requester) requester.status = "busy";
          }
        }
      });

      // 4. Send Photo
      socket.on("send_photo", (data: { roomId: string; photoUrl: string }) => {
         // Send to others in the room (should be just one other person)
         socket.to(data.roomId).emit("receive_photo", { photoUrl: data.photoUrl });
      });

      // 5. Finish Challenge
      socket.on("finish_challenge", (data: { roomId: string }) => {
        this.io.to(data.roomId).emit("challenge_finished");
        // Clean up room/status if needed
        const user = this.users.get(socket.id);
        if (user) user.status = "idle";
        // Ideally find the other user and set them to idle too
      });

      socket.on("disconnect", () => {
        console.log(`User disconnected: ${socket.id}`);
        const user = this.users.get(socket.id);
        if (user) {
            this.users.delete(socket.id);
            socket.broadcast.emit("user_left", user.id);
        }
      });
    });
  }

  private findSocketIdByUserId(userId: string): string | undefined {
    for (const [socketId, user] of this.users.entries()) {
      if (user.id === userId) return socketId;
    }
    return undefined;
  }
}

