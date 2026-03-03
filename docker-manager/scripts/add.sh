#!/bin/bash
# Manually add a custom project to the list.
NAME=$1
PATH_VAL=$2
UP_CMD=$3
STOP_CMD=$4
RESTART_CMD=$5
STATUS_CMD=$6

DATA_DIR="$(pwd)/.docker-manager"
PROJECTS_JSON="$DATA_DIR/projects.json"
mkdir -p "$DATA_DIR"

if [ ! -f "$PROJECTS_JSON" ]; then
  echo "[]" > "$PROJECTS_JSON"
fi

if [ -z "$NAME" ] || [ -z "$PATH_VAL" ]; then
  echo "Usage: $0 NAME PATH [UP_CMD] [STOP_CMD] [RESTART_CMD] [STATUS_CMD]"
  exit 1
fi

# Create a new project entry
NEW_PROJECT=$(jq -n \
  --arg name "$NAME" \
  --arg path "$PATH_VAL" \
  --arg up_cmd "${UP_CMD:-}" \
  --arg stop_cmd "${STOP_CMD:-}" \
  --arg restart_cmd "${RESTART_CMD:-}" \
  --arg status_cmd "${STATUS_CMD:-}" \
  '{type: "custom", name: $name, path: $path, up_cmd: $up_cmd, stop_cmd: $stop_cmd, restart_cmd: $restart_cmd, status_cmd: $status_cmd}')

# Add to projects.json, avoiding duplicates by name
jq --argjson new "$NEW_PROJECT" '
  # Remove if it exists with same name
  map(select(.name != $new.name)) 
  + [$new]
' "$PROJECTS_JSON" > "$PROJECTS_JSON.tmp" && mv "$PROJECTS_JSON.tmp" "$PROJECTS_JSON"

echo "Custom project '$NAME' added to $PROJECTS_JSON"
