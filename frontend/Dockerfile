FROM node:18-alpine

WORKDIR /app

# Copy package files
COPY package*.json ./

# Copy the rest of the application
COPY . .

# Expose port
EXPOSE 5173

# node_modules is mounted as a named volume at runtime, which overlays the
# build-time layer. Install at container startup so the volume always contains
# the correct platform-native binaries for the running container's architecture.
CMD ["sh", "-c", "npm install && node_modules/.bin/vite --host"]