# Docker Manager Skill Design Document

## Overview
The `docker-manager` skill provides a unified interface for managing multiple local projects, focusing on Docker Compose but extensible to custom projects. It automates discovery, indexing, and bulk actions.

## Architecture

### Data Storage
- **Location**: `.docker-manager/projects.json` (within the workspace root).
- **Format**: JSON array of project objects.
- **Project Object Schema**:
  ```json
  {
    "type": "docker-compose" | "custom",
    "name": "Display Name",
    "path": "/absolute/path/to/project",
    "up_cmd": "bash command",
    "stop_cmd": "bash command",
    "restart_cmd": "bash command",
    "status_cmd": "bash command"
  }
  ```

### Components

#### 1. Discovery & Indexing (`update.sh`)
- Scans for `docker-compose.yml/yaml`.
- Extracts project names from the parent directory of the compose file.
- Merges with existing custom projects to ensure they aren't lost during updates.

#### 2. Manual Project Management (`add.sh`)
- Allows adding non-Docker projects.
- Parameters: `NAME`, `PATH`, `UP_CMD`, `STOP_CMD`, `RESTART_CMD`, `STATUS_CMD`.
- Prevents duplicates by replacing projects with the same name.

#### 3. Core Management (`manage.sh` & `status.sh`)
- **`manage.sh`**: Takes an action (`up`, `stop`, `restart`) and an optional project name. If no name is provided, it iterates over all indexed projects.
- **`status.sh`**: Iterates over all projects and runs their respective status checks.

#### 4. Interactive Mode (`interactive.sh`)
- Provides a CLI UI using the bash `select` loop.
- Allows the user to pick a specific project and then choose an action.

## Design Decisions
- **JSON over Text**: Moved from `projects.txt` to `projects.json` to store richer metadata (custom commands, types).
- **Absolute Paths**: All paths are resolved to absolute paths to allow management from the workspace root, regardless of where the compose file is located.
- **Decoupled Actions**: `manage.sh` handles the logic for both bulk and single-project actions, reducing code duplication.

## Future Improvement Ideas
1.  **Dependency Tracking**: Allow defining dependencies between projects (e.g., project A must start before project B).
2.  **Environment Variables**: Support passing specific environment files to `docker compose`.
3.  **Logs Command**: Add a `logs` action to tail logs for specific or all projects.
4.  **Parallel Execution**: Use `xargs -P` or similar to start/stop projects in parallel.
5.  **UI Enhancements**: Use `fzf` for better interactive selection if available.
