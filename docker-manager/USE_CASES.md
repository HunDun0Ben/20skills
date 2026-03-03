# Docker Manager: Usage Examples

This document provides practical scenarios for using the `docker-manager` skill to manage a diverse workspace with both Docker-based and traditional services.

## Scenario: A Full-Stack Workspace
Imagine a workspace with the following structure:
- `backend/`: A Docker Compose project.
- `frontend/`: A React app running locally (non-Docker).
- `cache/`: A Redis instance in Docker Compose.
- `scripts/monitor.py`: A custom monitoring script.

---

### 1. Initial Setup & Auto-Discovery
First, let the skill find all your Docker Compose projects automatically.

```bash
# Run from the workspace root
./scripts/update.sh
```
**Output:**
- `[docker-compose] backend -> /home/user/project/backend/docker-compose.yml`
- `[docker-compose] cache -> /home/user/project/cache/docker-compose.yml`

---

### 2. Adding a Custom (Non-Docker) Project
Manually track your frontend React app so it can be managed alongside the Docker services.

```bash
# Usage: add.sh NAME PATH [UP_CMD] [STOP_CMD] [RESTART_CMD] [STATUS_CMD]
./scripts/add.sh "Frontend-App" "./frontend" "npm start" "pkill -f 'react-scripts start'" "npm restart" "curl -s localhost:3000 > /dev/null && echo 'Running' || echo 'Stopped'"
```

---

### 3. Interactive Project Management
Instead of running commands for everything, use the interactive mode to pick a specific project.

```bash
./scripts/interactive.sh
```
**Interactive Flow:**
1. Select `Frontend-App` from the list.
2. Select `up` to start the React development server.
3. Later, select `status` to verify it's responding on port 3000.

---

### 4. Bulk Lifecycle Management
When starting your day, bring everything up at once. When leaving, shut everything down.

```bash
# Start all Docker services and the React frontend
./scripts/manage.sh up

# Check the health of the entire stack
./scripts/status.sh

# Stop everything
./scripts/manage.sh stop
```

---

### 5. Managing a Specific Project by Name
You can also use the management script to target a single project by its name.

```bash
# Restart only the backend
./scripts/manage.sh restart "backend"
```

## Tips for Custom Commands
- **Relative Paths**: Custom commands are executed within the `PATH` you provided during `add.sh`.
- **Complex Commands**: You can use pipes or multiple commands (e.g., `"npm install && npm start"`).
- **Cleanup**: If you move a project, simply run `update.sh` to refresh Docker paths or re-run `add.sh` with the same name to update a custom project's details.
