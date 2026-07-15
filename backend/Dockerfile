# ==========================================================
# STAGE 1: Build Stage
# ==========================================================
FROM node:20-alpine AS builder

# Set working directory
WORKDIR /usr/src/app

# Copy package files first for better layer caching
COPY package*.json ./

# Install all dependencies (including dev dependencies)
RUN npm ci

# Copy application source code
COPY . .

# ==========================================================
# STAGE 2: Production Stage
# ==========================================================
FROM node:20-alpine AS runner

# Set production environment
ENV NODE_ENV=production

# Set working directory
WORKDIR /usr/src/app

# Copy package files
COPY package*.json ./

# Install only production dependencies
RUN npm ci --omit=dev && npm cache clean --force

# Copy application source code
COPY . .

# Use non-root user for security
USER node

# Expose application port
EXPOSE 5000

# Start the application
CMD ["node", "server.js"]
