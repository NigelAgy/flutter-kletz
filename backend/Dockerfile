FROM node:18-alpine

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
# We use npm ci for a clean install based on package-lock.json
RUN npm ci

# Copy Prisma schema and migrations
COPY prisma ./prisma/

# Generate Prisma Client
RUN npx prisma generate

# Copy source code
COPY . .

# Build the application
RUN npm run build

# Expose the port (Railway will override PORT env var, but this is good practice)
EXPOSE 4500

# Start the application
CMD ["npm", "start"]

