#!/bin/bash
# Find all docker-compose.yml/yaml files in the current workspace
# and save their paths to .docker-manager/projects.json
# It preserves custom (non-docker-compose) projects already in the list.

DATA_DIR="$(pwd)/.docker-manager"
PROJECTS_JSON="$DATA_DIR/projects.json"
mkdir -p "$DATA_DIR"

# Ensure projects.json exists and is a valid JSON array
if [ ! -f "$PROJECTS_JSON" ]; then
  echo "[]" > "$PROJECTS_JSON"
fi

# Find all docker-compose files and get their absolute paths
COMPOSE_FILES=$(find . -name "docker-compose.yml" -o -name "docker-compose.yaml" | xargs -r realpath)

# Create a temporary JSON for new docker-compose projects
TEMP_JSON=$(mktemp)
# Corrected the jq filter to get the last two parts of the path for the name
echo "$COMPOSE_FILES" | jq -R -s -c 'split("\n") | map(select(length > 0)) | map({type: "docker-compose", name: (split("/")[-2:] | join("/")), path: .})' > "$TEMP_JSON"

# Merge with existing projects, keeping custom ones and updating docker-compose ones
# We filter out old docker-compose projects and add the new ones found.
jq -s '
  (.[0] | map(select(.type != "docker-compose"))) as $custom 
| (.[1]) as $new_compose
| $custom + $new_compose
' "$PROJECTS_JSON" "$TEMP_JSON" > "$PROJECTS_JSON.tmp" && mv "$PROJECTS_JSON.tmp" "$PROJECTS_JSON"

rm "$TEMP_JSON"

echo "Updated docker-compose projects in $PROJECTS_JSON"
jq -r '.[] | "[\(.type)] \(.name) -> \(.path)"' "$PROJECTS_JSON"
