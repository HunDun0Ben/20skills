#!/bin/bash
# Interactive selection of a project to manage.
DATA_DIR="$(pwd)/.docker-manager"
PROJECTS_JSON="$DATA_DIR/projects.json"

if [ ! -f "$PROJECTS_JSON" ]; then
  echo "No project index found. Run the 'update' command first."
  exit 1
fi

# Load project names into an array
mapfile -t PROJECT_NAMES < <(jq -r '.[] | .name' "$PROJECTS_JSON")

if [ ${#PROJECT_NAMES[@]} -eq 0 ]; then
  echo "No projects found."
  exit 0
fi

echo "Select a project to manage:"
PS3="Enter the number (or 'q' to quit): "
select name in "${PROJECT_NAMES[@]}"; do
  if [ -n "$name" ]; then
    echo "Selected Project: $name"
    echo "Select Action:"
    PS3="Choose action for $name (or 'b' to go back): "
    select action in "up" "stop" "restart" "status"; do
      case $action in
        "up"|"stop"|"restart")
          ./scripts/manage.sh "$action" "$name"
          break
          ;;
        "status")
          # Filter projects.json for just this name and pass it to status-like logic
          # Or just use manage.sh if we update it to support status.
          # For simplicity, let's just run a focused status check.
          jq -c --arg name "$name" '.[] | select(.name == $name)' "$PROJECTS_JSON" | while read -r project; do
             TYPE=$(echo "$project" | jq -r '.type')
             PATH_VAL=$(echo "$project" | jq -r '.path')
             echo "--- [$TYPE] $name status ---"
             if [ "$TYPE" == "docker-compose" ]; then
                docker compose -f "$PATH_VAL" ps
             else
                STATUS_CMD=$(echo "$project" | jq -r '.status_cmd // ""')
                if [ -n "$STATUS_CMD" ]; then
                   (cd "$PATH_VAL" && eval "$STATUS_CMD")
                else
                   echo "No status command provided."
                fi
             fi
          done
          break
          ;;
        *)
          if [ "$REPLY" == "b" ]; then break; fi
          echo "Invalid action."
          ;;
      esac
    done
    PS3="Enter the number (or 'q' to quit): "
    echo "Select a project to manage:"
  else
    if [ "$REPLY" == "q" ]; then exit 0; fi
    echo "Invalid selection."
  fi
done
