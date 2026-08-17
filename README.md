# MonitorX — Infrastructure Monitoring Dashboard

A lightweight, Docker-based Linux system monitoring solution with a real-time web dashboard. MonitorX collects CPU, memory, disk, network, and Docker metrics via a FastAPI backend and displays them on a sleek, auto-refreshing Nginx-served dashboard.

---

## Project Structure

```
linux-docker-project/
├── assets/
│   ├── dashboard.png
│   ├── images-list.png
│   ├── network-list.png
│   ├── ps.png
│   └── volume-list.png
├── collector/
│   ├── Dockerfile
│   ├── main.py
│   ├── metrics.sh
│   └── requirements.txt
├── dashboard/
│   ├── Dockerfile
│   ├── index.html
│   └── nginx.conf
├── docker-compose.yaml
├── short-question-answer.md
├── .gitignore
└── README.md
```

---

## Architecture

![Architecture](assets/achitecture.png)

---

## Tech Stack

| Layer      | Technology                     |
|------------|--------------------------------|
| Frontend   | HTML, CSS, Chart.js            |
| Web Server | Nginx                          |
| Backend    | Python, FastAPI, Uvicorn       |
| Metrics    | Bash (`metrics.sh`), Docker SDK |
| Orchestration | Docker Compose              |

---

## Services

### `collector`

FastAPI application that exposes a `/metrics` endpoint. Executes a bash script to gather Linux system metrics (CPU, memory, disk, uptime, load, network I/O, top processes) and queries the Docker daemon for container, image, network, and volume counts via the mounted Docker socket.

### `dashboard`

Single-page Nginx-served frontend. Displays real-time metric cards, CPU and memory line charts (last 60 seconds), network traffic, top processes by CPU usage, and Docker status. Polls the collector API every 5 seconds.

---

## Getting Started

### Prerequisites

- Docker and Docker Compose installed

### Run

```bash
docker compose up --build
```

### Access

Open **http://localhost:9090** in your browser.

### Stop

```bash
docker compose down
```

---

## API Endpoints

| Endpoint     | Description                         |
|--------------|-------------------------------------|
| `GET /status` | Service health check               |
| `GET /metrics` | Full system + Docker metrics (JSON) |

---

## Environment

| Variable | Value            | Description               |
|----------|------------------|---------------------------|
| `PORT`   | `9090` (host)    | Dashboard access port     |
| `PORT`   | `6000` (internal)| Collector API port        |

---

## Data Flow

1. Dashboard requests `GET /api/metrics` every 5 seconds
2. Nginx proxies the request to the `collector` service on port 6000
3. Collector runs `metrics.sh` to collect Linux system stats
4. Collector queries Docker API via the mounted socket for container metrics
5. Combined JSON response is returned to the dashboard
6. Dashboard renders charts, cards, and tables in real time

---

## Key Concepts

- **Docker Compose** — Defines and manages both services with a single configuration file
- **Docker Network** — Bridge network (`monitoring-net`) enables inter-container communication via service names
- **Docker Volume** — Named volume (`metrics-data`) persists collector data across container restarts
- **Bind Mount and Volume Mount** — Docker socket is mounted to allow the collector to query the Docker daemon
- **Nginx Reverse Proxy** — Forwards `/api/` requests to the backend, serves static files directly

---

## Screenshots

**Dashboard**

![Dashboard](assets/dashboard.png)

---

**Container List**

![Containers](assets/images-list.png)

---

**Network List**

![Network](assets/network-list.png)

---

**Processes**

![Processes](assets/ps.png)

---

## Short Questions & Answers

**1. What is the difference between a Docker image and a container?**

A Docker image is a template/blueprint/snapshot that contains application code, dependencies, libraries, and configuration needed to run an application. A container is a running instance of that image.

---

**2. What does 9090:80 mean?**

Host port 9090 is mapped to container port 80. When you open `http://localhost:9090`, Docker forwards the request to port 80 inside the container where Nginx is running.

---

**3. Why do containers need a Docker network?**

A Docker network allows containers to communicate with each other. The dashboard service needs to talk to the metrics-collector service. Service names are used instead of fixed IP addresses because container IPs can change on restart.

---

**4. Why do we use Docker volumes?**

Containers are ephemeral — data is lost on restart or deletion. A Docker volume keeps data safe even if the container is removed, recreated, or restarted. Docker volume = permanent data storage.

---

**5. What problem does Docker Compose solve?**

Docker Compose manages multiple containers together. Instead of starting and configuring each service one by one, everything is defined in a single `compose.yaml` file.
