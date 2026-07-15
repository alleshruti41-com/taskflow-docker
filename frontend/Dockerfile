# ==========================================================
# STAGE 1: Build React Application
# ==========================================================
FROM node:20-alpine AS builder

# Set working directory
WORKDIR /usr/src/app

# Copy package files first for better Docker layer caching
COPY package*.json ./

# Install dependencies
RUN npm ci

# Copy application source code
COPY . .

# Build argument for API URL
ARG VITE_API_URL=/api
ENV VITE_API_URL=$VITE_API_URL

# Build the React application
RUN npm run build

# ==========================================================
# STAGE 2: Production Runner
# ==========================================================
FROM node:20-alpine AS runner

# Set production environment
ENV NODE_ENV=production

# Set working directory
WORKDIR /usr/src/app

# Install a lightweight static file server
RUN npm install -g serve@14 && npm cache clean --force

# Copy the compiled application
COPY --from=builder /usr/src/app/dist ./dist

# Run as non-root user
USER node

# Expose application port
EXPOSE 3000

# Start the application
CMD ["serve", "-s", "dist", "-l", "3000"]