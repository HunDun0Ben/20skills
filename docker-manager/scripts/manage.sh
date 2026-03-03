#!/bin/bash
# Manage all projects (start, stop, restart, etc.)
ACTION=$1
DATA_DIR="$(pwd)/.docker-manager"
PROJECTS_JSON="$DATA_DIR/projects.json"

if [ ! -f "$PROJECTS_JSON" ]; then
  echo "No project index found. Run the 'update' command first."
  exit 1
fi

if [ -z "$ACTION" ]; then
  echo "Usage: $0 [up|stop|restart]"
  exit 1
fi

# Function to act on a single project (JSON object)
act_on_project() {
  local project="$1"
  local action="$2"
  
  TYPE=$(echo "$project" | jq -r '.type')
  NAME=$(echo "$project" | jq -r '.name')
  PATH_VAL=$(echo "$project" | jq -r '.path')
  
  echo "--- [$TYPE] $NAME -> Acting: $action ---"
  
  if [ "$TYPE" == "docker-compose" ]; then
    if [ -f "$PATH_VAL" ]; then
      if [ "$action" == "up" ]; then
        docker compose -f "$PATH_VAL" up -d
      else
        docker compose -f "$PATH_VAL" "$action"
      fi
    else
      echo "Error: $PATH_VAL not found."
    fi
  elif [ "$TYPE" == "custom" ]; then
    UP_CMD=$(echo "$project" | jq -r '.up_cmd // ""')
    STOP_CMD=$(echo "$project" | jq -r '.stop_cmd // ""')
    RESTART_CMD=$(echo "$project" | jq -r '.restart_cmd // ""')
    
    local cmd=""
    if [ "$action" == "up" ]; then cmd="$UP_CMD"; fi
    if [ "$action" == "stop" ]; then cmd="$STOP_CMD"; fi
    if [ "$action" == "restart" ]; then cmd="$RESTART_CMD"; fi

    if [ -n "$cmd" ]; then
       if [ -d "$PATH_VAL" ]; then
          (cd "$PATH_VAL" && eval "$cmd")
       else
          eval "$cmd"
       fi
    else
       echo "No $action command provided for custom project."
    fi
  fi
  echo ""
}

# If a second argument is provided, it's a project name to act on
TARGET_NAME=$2

if [ -n "$TARGET_NAME" ]; then
  # Find the project by name
  PROJECT=$(jq -c --arg name "$TARGET_NAME" '.[] | select(.name == $name)' "$PROJECTS_JSON")
  if [ -n "$PROJECT" ]; then
    act_on_project "$PROJECT" "$ACTION"
  else
    echo "Project '$TARGET_NAME' not found."
    exit 1
  fi
else
  # Act on all projects
  while read -r project; do
    act_on_project "$project" "$ACTION"
  done < <(jq -c '.[]' "$PROJECTS_JSON")
fi
