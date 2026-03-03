---
name: docker-manager
description: Manage local Docker Compose environments in the workspace. Discover, update, start, restart, and status. Use when working with multiple docker-compose projects in the current workspace.
---

# Docker Manager

This skill helps manage multiple projects (both Docker Compose and custom) within a single workspace. It indexes projects and provides commands to check their status, start them, or restart them collectively.

## Commands

### `update`
Scans the current directory for all `docker-compose.yml` or `docker-compose.yaml` files and updates `.docker-manager/projects.json`. It preserves existing custom projects in the list.
- **Action**: Run `scripts/update.sh` from the workspace root.

### `add NAME PATH [UP_CMD] [STOP_CMD] [RESTART_CMD] [STATUS_CMD]`
Manually adds a custom (non-docker-compose) project to the index.
- **Action**: Run `scripts/add.sh NAME PATH [UP_CMD] [STOP_CMD] [RESTART_CMD] [STATUS_CMD]` from the workspace root.

### `interactive`
Starts an interactive selection process to choose a specific project and perform actions (up, stop, restart, status) on it.
- **Action**: Run `scripts/interactive.sh` from the workspace root.

### `status`
Displays the current status of all indexed projects (both Docker Compose and custom).
- **Action**: Run `scripts/status.sh` from the workspace root.

### `start`
Starts all services in all indexed projects. For Docker Compose, it runs `up -d`. For custom projects, it runs the specified `UP_CMD`.
- **Action**: Run `scripts/manage.sh up` from the workspace root.

### `stop`
Stops all services in all indexed projects. For Docker Compose, it runs `stop`. For custom projects, it runs the specified `STOP_CMD`.
- **Action**: Run `scripts/manage.sh stop` from the workspace root.

### `restart`
Restarts all services in all indexed projects. For Docker Compose, it runs `restart`. For custom projects, it runs the specified `RESTART_CMD`.
- **Action**: Run `scripts/manage.sh restart` from the workspace root.

## Usage Guide

1. **Index your projects**: After adding new Docker Compose projects, run `update` to track them.
2. **Add custom projects**: Use `add` to manually track non-docker-compose projects.
3. **Check status**: Use `status` to get an overview of your infrastructure.
4. **Bring everything up**: Use `start` to spin up all services at once.
5. **Data storage**: The skill stores project information in `.docker-manager/projects.json` within the workspace root.
