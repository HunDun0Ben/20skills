# Testing Guide for Docker Manager

This project includes a test suite to ensure its functionality and reliability.

## Test Case Overview

### 1. `update.sh` Discovery
- **Action**: Runs `scripts/update.sh` in a directory containing `docker-compose.yml/yaml` files.
- **Verification**: Verifies that `.docker-manager/projects.json` is correctly updated with the discovered projects.

### 2. `add.sh` Manual Addition
- **Action**: Adds a custom project using `scripts/add.sh`.
- **Verification**: Verifies that the custom project is correctly added to `projects.json` with all specified commands.

### 3. `status.sh` Execution
- **Action**: Runs `scripts/status.sh`.
- **Verification**: Verifies that the status command for custom projects is executed correctly.

### 4. `manage.sh` Action
- **Action**: Performs a specific action (e.g., `up`) on a project using `scripts/manage.sh`.
- **Verification**: Verifies that the correct command is executed for the targeted project.

### 5. Update Preservation
- **Action**: Runs `scripts/update.sh` after a custom project has been added.
- **Verification**: Verifies that existing custom projects are preserved in `projects.json` during the update.

## Running Tests

To run the automated test suite, execute the following command from the project root:

```bash
./tests/test_docker_manager.sh
```

### Prerequisites
- `bash`
- `jq`: For JSON manipulation.
- `mktemp`: For creating temporary test environments.

### Test Environment
The test suite creates a temporary directory and copies the project scripts into it. This ensures that the tests do not interfere with your actual workspace or existing `.docker-manager/projects.json` file.
