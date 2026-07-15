# TaskFlow - Dockerized Full Stack Application

## Project Overview

TaskFlow is a full-stack task management application built using:

- React (Frontend)
- Node.js + Express (Backend)
- MongoDB (Database)
- Docker
- Docker Compose
- Nginx

The project is fully containerized using Docker and follows production-ready best practices.

---

# Docker Features Implemented

- Multi-stage Docker Build
- Docker Compose
- Docker Volumes
- Docker Networks
- Environment Variables
- Container Optimization
- MongoDB Integration
- Nginx Reverse Proxy

---

# Project Structure

```
project/
│
├── frontend/
├── backend/
├── nginx/
├── docker-compose.yml
├── .env
└── README.md
```

---

# Prerequisites

- Docker
- Docker Compose

---

# Build the Project

```bash
docker compose build
```

---

# Start the Application

```bash
docker compose up
```

or

```bash
docker compose up -d
```

---

# Stop the Application

```bash
docker compose down
```

---

# Remove Containers and Volumes

```bash
docker compose down -v
```

---

# Rebuild Containers

```bash
docker compose up --build
```

---

# View Running Containers

```bash
docker compose ps
```

---

# View Logs

Backend

```bash
docker compose logs backend
```

Frontend

```bash
docker compose logs frontend
```

MongoDB

```bash
docker compose logs mongodb
```

Nginx

```bash
docker compose logs nginx
```

---

# Docker Volumes

List volumes

```bash
docker volume ls
```

Inspect volume

```bash
docker volume inspect mongodb_data
```

---

# Docker Network

List networks

```bash
docker network ls
```

Inspect network

```bash
docker network inspect taskflow-network
```

---

# Environment Variables

Example:

```env
PORT=5000
NODE_ENV=production
MONGO_URI=mongodb://mongodb:27017/taskflow
JWT_SECRET=your_secret_key
JWT_EXPIRE=30d
CLIENT_URL=*
```

---

# Application URLs

Frontend

```
http://localhost
```

Backend API

```
http://localhost/api
```

Health Check

```
http://localhost/api/health
```

MongoDB

```
mongodb://mongodb:27017/taskflow
```

---

# Technologies Used

- React
- Node.js
- Express
- MongoDB
- Docker
- Docker Compose
- Nginx

---

# Production Features

- Multi-stage Docker builds
- Optimized Docker images
- Non-root containers
- Persistent MongoDB storage
- Environment variables
- Docker bridge network
- Nginx reverse proxy
- Production-ready configuration
