#!/bin/bash
# ============================================================
# TaskFlow - One-Click EC2 Deployment Script
# For: Amazon Linux 2023
# ============================================================
set -e

echo ""
echo "========================================"
echo "  TaskFlow EC2 Deployment Script"
echo "  Amazon Linux 2023"
echo "========================================"
echo ""

# ----------------------------------
# 1. System Update
# ----------------------------------
echo "[1/8] Updating system packages..."
sudo dnf update -y

# ----------------------------------
# 2. Install Node.js 18 via NVM
# ----------------------------------
echo "[2/8] Installing Node.js..."
if command -v node &> /dev/null; then
    echo "  → Node.js already installed: $(node -v)"
else
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    nvm install 18
    echo "  → Node.js installed: $(node -v)"
fi

# Ensure NVM is loaded
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

# ----------------------------------
# 3. Install MongoDB 7.0
# ----------------------------------
echo "[3/8] Installing MongoDB..."
if command -v mongod &> /dev/null; then
    echo "  → MongoDB already installed"
else
    # Create MongoDB repo file
    sudo tee /etc/yum.repos.d/mongodb-org-7.0.repo > /dev/null <<'MONGOREPO'
[mongodb-org-7.0]
name=MongoDB Repository
baseurl=https://repo.mongodb.org/yum/amazon/2023/mongodb-org/7.0/x86_64/
gpgcheck=1
enabled=1
gpgkey=https://pgp.mongodb.com/server-7.0.asc
MONGOREPO
    sudo dnf install -y mongodb-org
    echo "  → MongoDB installed"
fi

sudo systemctl start mongod
sudo systemctl enable mongod
echo "  → MongoDB service started and enabled"

# ----------------------------------
# 4. Install Nginx
# ----------------------------------
echo "[4/8] Installing Nginx..."
sudo dnf install -y nginx
sudo systemctl enable nginx
echo "  → Nginx installed and enabled"

# ----------------------------------
# 5. Install PM2 & serve globally
# ----------------------------------
echo "[5/8] Installing PM2 and serve..."
npm install -g pm2 serve
echo "  → PM2 and serve installed globally"

# ----------------------------------
# 6. Setup Project
# ----------------------------------
PROJECT_DIR=$(pwd)
echo "[6/8] Setting up project at: $PROJECT_DIR"

# Backend setup
echo "  → Installing backend dependencies..."
cd "$PROJECT_DIR/backend"
npm install --omit=dev

# Create production .env if it doesn't exist
if [ ! -f .env ]; then
    JWT_SECRET=$(openssl rand -hex 32)
    cat > .env <<ENVFILE
PORT=5000
NODE_ENV=production
MONGO_URI=mongodb://127.0.0.1:27017/taskflow
JWT_SECRET=${JWT_SECRET}
JWT_EXPIRE=30d
CLIENT_URL=*
ENVFILE
    echo "  → Backend .env created with auto-generated JWT secret"
else
    echo "  → Backend .env already exists, skipping"
fi

# Seed the database
echo "  → Seeding database with sample data..."
npm run seed || echo "  → Seed completed (or already seeded)"

# Frontend setup
echo "  → Installing frontend dependencies..."
cd "$PROJECT_DIR/frontend"
npm install

# Create production .env — API is served from same IP via Nginx /api path
if [ ! -f .env ]; then
    cat > .env <<ENVFILE
VITE_API_URL=/api
ENVFILE
    echo "  → Frontend .env created"
else
    echo "  → Frontend .env already exists, skipping"
fi

# Build React app for production
echo "  → Building React production bundle..."
npm run build
echo "  → Frontend build complete"

# ----------------------------------
# 7. Configure Nginx
# ----------------------------------
echo "[7/8] Configuring Nginx reverse proxy..."
cd "$PROJECT_DIR"

# Copy config
sudo cp nginx/taskflow.conf /etc/nginx/conf.d/taskflow.conf

# Remove default config if it conflicts
sudo rm -f /etc/nginx/conf.d/default.conf 2>/dev/null || true

# Test and restart Nginx
sudo nginx -t
sudo systemctl restart nginx
echo "  → Nginx configured and restarted"

# ----------------------------------
# 8. Start services with PM2
# ----------------------------------
echo "[8/8] Starting application with PM2..."
cd "$PROJECT_DIR"

# Stop existing instances if any
pm2 delete all 2>/dev/null || true

# Start both apps using ecosystem config
pm2 start ecosystem.config.js
pm2 save

# Setup PM2 to auto-start on reboot
pm2 startup systemd -u "$USER" --hp "$HOME" 2>/dev/null || true

echo ""
echo "========================================"
echo "  DEPLOYMENT COMPLETE!"
echo "========================================"
echo ""
echo "  Your TaskFlow app is now live!"
echo ""
echo "  Open in browser:"
echo "    http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4 2>/dev/null || echo 'YOUR_EC2_PUBLIC_IP')"
echo ""
echo "  Demo Login:"
echo "    Email:    demo@example.com"
echo "    Password: password123"
echo ""
echo "  PM2 Status: pm2 status"
echo "  PM2 Logs:   pm2 logs"
echo "  Nginx Logs: sudo tail -f /var/log/nginx/error.log"
echo ""
echo "========================================"
