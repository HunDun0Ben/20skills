#!/bin/bash
# Check status of all projects indexed in .docker-manager/projects.json
DATA_DIR="$(pwd)/.docker-manager"
PROJECTS_JSON="$DATA_DIR/projects.json"

if [ ! -f "$PROJECTS_JSON" ]; then
  echo "No project index found. Run the 'update' command first."
  exit 1
fi

# Use jq to read each project and process based on its type
while read -r project; do
  TYPE=$(echo "$project" | jq -r '.type')
  NAME=$(echo "$project" | jq -r '.name')
  PATH_VAL=$(echo "$project" | jq -r '.path')
  
  echo "--- [$TYPE] $NAME ($PATH_VAL) ---"
  
  if [ "$TYPE" == "docker-compose" ]; then
    if [ -f "$PATH_VAL" ]; then
      docker compose -f "$PATH_VAL" ps
    else
      echo "Error: $PATH_VAL not found."
    fi
  elif [ "$TYPE" == "custom" ]; then
    STATUS_CMD=$(echo "$project" | jq -r '.status_cmd // ""')
    if [ -n "$STATUS_CMD" ]; then
       # Run the status command in the project directory if path is a directory
       if [ -d "$PATH_VAL" ]; then
          (cd "$PATH_VAL" && eval "$STATUS_CMD")
       else
          eval "$STATUS_CMD"
       fi
    else
       echo "No status command provided for custom project."
    fi
  fi
  echo ""
done < <(jq -c '.[]' "$PROJECTS_JSON")
