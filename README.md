# TaskFlow - Full-Stack Project Management Dashboard

TaskFlow is a premium, responsive Project & Task Management application built using the MERN stack (MongoDB, Express, React, Node.js). It provides a secure user space to track, search, filter, and schedule tasks with an interactive, visually stunning analytics dashboard.

## Key Features

1. **JWT User Authentication**: Secure registration, login, session validation, and auto-login cookies/tokens.
2. **Dashboard Analytics**: Card stats (Total, Pending, Completed, Overdue), custom conic-gradient priority indicators, completion progress bars, and upcoming schedules.
3. **Task CRUD**: Searchable lists, filters (Status, Priority), sort options, and modal overlays to create, edit, or delete items.
4. **Resilient Architecture**: Centralized validation middleware (via `express-validator`), global error handling, and robust CORS control.

---

## Project Directory Layout

```text
/ (workspace root)
├── backend/
│   ├── config/             # Database & other server configs (db.js)
│   ├── controllers/        # Route logic (authController, taskController)
│   ├── middleware/         # Auth verify, validator trigger, and error handling
│   ├── models/             # Mongoose schemas (User, Task)
│   ├── routes/             # Express paths (authRoutes, taskRoutes)
│   ├── validators/         # Input validations (authValidator, taskValidator)
│   ├── scripts/            # Database seed script (seed.js)
│   ├── .env.example        # Environment variables template
│   └── server.js           # Server configuration entry point
│
└── frontend/
    ├── public/             # Static configurations
    ├── src/
    │   ├── components/     # UI elements (Sidebar, Navbar, Loader)
    │   ├── context/        # Session (AuthContext) and notification (ToastContext) wrappers
    │   ├── pages/          # Views (Login, Register, Dashboard, TaskList)
    │   ├── services/       # Network calls client (api.js)
    │   ├── App.jsx         # App router layout
    │   ├── index.css       # Slate-Emerald Theme custom variables & designs
    │   └── main.jsx        # Mount point
    ├── .env.example        # Frontend API hooks template
    └── index.html          # Document layout wrapper
```

---

## Local Setup & Run Instructions

### 1. Prerequisites
- Install **Node.js** (v18 or higher)
- Install **MongoDB Community Server** and ensure the database daemon (`mongod`) is running locally on port `27017`.

### 2. Backend Setup
1. Open a terminal and navigate to the backend directory:
   ```bash
   cd backend
   ```
2. Install packages:
   ```bash
   npm install
   ```
3. Set up environment variables. Copy the example configuration:
   ```bash
   cp .env.example .env
   ```
   Open the newly created `.env` and verify the values:
   - `PORT=5000`
   - `MONGO_URI=mongodb://127.0.0.1:27017/taskflow`
   - `JWT_SECRET=super_secret_taskflow_key_12345`
   - `CLIENT_URL=http://localhost:3000`

4. Populate sample tasks using the database seed script:
   ```bash
   npm run seed
   ```
   *This creates a Demo User: **demo@example.com** with password **password123**.*

5. Run the backend development server:
   ```bash
   npm run dev
   ```
   *The API will start listening on port 5000 (health check: http://localhost:5000/api/health).*

### 3. Frontend Setup
1. Open a new terminal and navigate to the frontend directory:
   ```bash
   cd ../frontend
   ```
2. Install packages:
   ```bash
   npm install
   ```
3. Set up environment variables:
   ```bash
   cp .env.example .env
   ```
   Verify `VITE_API_URL` points to your backend instance:
   ```text
   VITE_API_URL=http://localhost:5000/api
   ```
4. Run the frontend development server:
   ```bash
   npm run dev
   ```
   *The React app will launch on port 3000 (usually http://localhost:3000).*

5. Login using the seeded demo credentials:
   - **Email:** `demo@example.com`
   - **Password:** `password123`

---

## Running with Docker Compose (Production Ready)

To quickly start the entire stack (Frontend, Backend, and Nginx reverse proxy) in optimized, production-ready, multi-stage Docker containers with isolated networks and persisted logs, follow these steps.

### 1. Prerequisites
- Install **Docker** and **Docker Compose** (included with Docker Desktop).
- Verify that the Docker daemon is active.

### 2. Quick Start
1. Ensure the root `.env` file exists and is populated with configurations. You can copy the example file:
   ```bash
   cp .env.example .env
   ```
2. Build and run all services in the foreground:
   ```bash
   docker compose up --build
   ```
   To run in the background (detached mode):
   ```bash
   docker compose up -d --build
   ```
3. Access the application:
   - **Frontend UI & API Routes**: Open `http://localhost` (proxied by Nginx).
   - **API Health Check**: `http://localhost/api/health`

### 3. Database Seeding inside Docker
Since database models connect to MongoDB, you can seed the demo user and dummy tasks in the MongoDB container via:
```bash
docker compose exec backend npm run seed
```
*Demo account credentials: **demo@example.com** / **password123***

### 4. Docker Management Commands

- **Stop Containers**:
  ```bash
  docker compose down
  ```
- **Stop and Remove Volumes**:
  ```bash
  docker compose down -v
  ```
- **Rebuild Services**:
  ```bash
  docker compose build
  ```
- **View Container Logs**:
  ```bash
  docker compose logs -f
  ```
- **Prune Unused Docker Artifacts (Cleanup)**:
  ```bash
  docker system prune -a --volumes
  ```

---

## AWS EC2 Production Deployment Guide

This guide details running both the React frontend and Node.js backend on a single AWS EC2 Instance, proxying requests from separate domains through Nginx.

### 1. Launch AWS EC2 Instance
- Launch an EC2 instance running **Ubuntu Server 22.04 LTS**.
- Configure the **Security Group** to allow inbound traffic on:
  - **SSH (Port 22)**: For server administration.
  - **HTTP (Port 80)**: For Nginx web server routing.
  - **HTTPS (Port 443)**: For SSL/TLS security.
  - **Port 5000 / 3000**: *(Optional)* Only open if you want to access the servers directly without Nginx (Not recommended for production).

### 2. Domain DNS Configurations
Configure your DNS provider (e.g., Route53, GoDaddy, Cloudflare) with two **A Records** pointing to your EC2 static public IP address:
- `taskflow.yourdomain.com` &rarr; EC2 Public IP (Frontend)
- `api-taskflow.yourdomain.com` &rarr; EC2 Public IP (Backend API)

### 3. Install Server Dependencies
SSH into your instance and run:
```bash
# Update local packages
sudo apt update && sudo apt upgrade -y

# Install Nginx
sudo apt install nginx -y

# Install MongoDB
sudo apt-get install gnupg curl
curl -fsSL https://www.mongodb.org/static/pgp/server-7.0.asc | \
   sudo gpg --o /usr/share/keyrings/mongodb-server-7.0.gpg \
   --dearmor --yes
echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-7.0.gpg ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/7.0 multiverse" | sudo tee /etc/apt/sources.list.d/mongodb-org-7.0.list
sudo apt-get update
sudo apt-get install -y mongodb-org
sudo systemctl start mongod
sudo systemctl enable mongod

# Install Node.js via NVM
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
source ~/.bashrc
nvm install 18
node -v # Verify version

# Install PM2 Process Manager globally
npm install pm2 -g
```

### 4. Deploy Code & Setup Environment
1. Clone the project code repository on the EC2 server, for example in `/var/www/taskflow`.
2. Configure environmental settings for the production servers:

   **Backend Environment (`/var/www/taskflow/backend/.env`):**
   ```text
   PORT=5000
   NODE_ENV=production
   MONGO_URI=mongodb://127.0.0.1:27017/taskflow
   JWT_SECRET=generate_a_random_strong_key_here
   CLIENT_URL=https://taskflow.yourdomain.com
   ```
   **Frontend Environment (`/var/www/taskflow/frontend/.env`):**
   ```text
   VITE_API_URL=https://api-taskflow.yourdomain.com/api
   ```

### 5. Start Services under PM2

#### A. Backend Service
```bash
cd /var/www/taskflow/backend
npm install --omit=dev
npm run seed # Populate initial data
pm2 start server.js --name "taskflow-backend"
```

#### B. Frontend Service
1. Install dependencies and compile the production build:
   ```bash
   cd /var/www/taskflow/frontend
   npm install
   npm run build
   ```
2. To run the React application on port 3000 (as requested):
   We use the lightweight `serve` utility managed by PM2:
   ```bash
   # Start hosting static compilation folder on port 3000
   pm2 start npx --name "taskflow-frontend" -- serve -s dist -l 3000
   ```

3. Save the PM2 configuration so services reboot automatically on server crash/restart:
   ```bash
   pm2 save
   pm2 startup
   ```

### 6. Configure Nginx Reverse Proxy
We write Nginx configurations to route separate domain requests to port 3000 and 5000.

1. Create a configuration block `/etc/nginx/sites-available/taskflow`:
   ```bash
   sudo nano /etc/nginx/sites-available/taskflow
   ```
2. Paste the following configuration (replace `yourdomain.com` with actual values):
   ```nginx
   # React Frontend Block
   server {
       listen 80;
       server_name taskflow.yourdomain.com;

       location / {
           proxy_pass http://127.0.0.1:3000;
           proxy_http_version 1.1;
           proxy_set_header Upgrade $http_upgrade;
           proxy_set_header Connection 'upgrade';
           proxy_set_header Host $host;
           proxy_cache_bypass $http_upgrade;
       }
   }

   # Node.js Express Backend Block
   server {
       listen 80;
       server_name api-taskflow.yourdomain.com;

       location / {
           proxy_pass http://127.0.0.1:5000;
           proxy_http_version 1.1;
           proxy_set_header Upgrade $http_upgrade;
           proxy_set_header Connection 'upgrade';
           proxy_set_header Host $host;
           proxy_cache_bypass $http_upgrade;
       }
   }
   ```
3. Enable the config block and reload Nginx:
   ```bash
   sudo ln -s /etc/nginx/sites-available/taskflow /etc/nginx/sites-enabled/
   # Test config syntax
   sudo nginx -t
   # Restart Nginx
   sudo systemctl restart nginx
   ```

### 7. Secure with Let's Encrypt SSL (HTTPS)
Install SSL certs using Certbot for secure routing:
```bash
sudo apt install certbot python3-certbot-nginx -y
sudo certbot --nginx -d taskflow.yourdomain.com -d api-taskflow.yourdomain.com
```
Follow the interactive prompts to generate the certificates. Certbot will automatically adjust your Nginx config blocks to redirect all HTTP traffic securely to HTTPS.
