#!/bin/bash
# Test suite for docker-manager

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Setup test environment
TEST_DIR=$(mktemp -d)
echo "Setting up test environment in $TEST_DIR"
cd "$TEST_DIR" || exit 1

# Mock the project structure
mkdir -p scripts
# Copy actual scripts to the test environment (using absolute paths)
PROJECT_ROOT="/home/ben/workspace/ai/allskills/docker-manager"
cp "$PROJECT_ROOT"/scripts/*.sh scripts/
chmod +x scripts/*.sh

# Helper to assert equality
assert_equals() {
  if [ "$1" == "$2" ]; then
    echo -e "${GREEN}[PASS]${NC} $3"
  else
    echo -e "${RED}[FAIL]${NC} $3"
    echo "  Expected: $1"
    echo "  Actual: $2"
    exit 1
  fi
}

# --- Test Case 1: update.sh discovery ---
echo "Running Test Case 1: update.sh discovery"
mkdir -p project-a project-b
touch project-a/docker-compose.yml
touch project-b/docker-compose.yaml

./scripts/update.sh > /dev/null

PROJECT_COUNT=$(jq '. | length' .docker-manager/projects.json)
assert_equals "2" "$PROJECT_COUNT" "Should discover 2 docker-compose projects"

# Check if names are correct (last two parts of path)
# Note: update.sh uses realpath, so we need to be careful with names
NAME_A=$(jq -r '.[] | select(.path | endswith("project-a/docker-compose.yml")) | .name' .docker-manager/projects.json)
# If it's the root of the test dir, it might be different. Let's just check if it contains project-a
if [[ "$NAME_A" == *"project-a"* ]]; then
    echo -e "${GREEN}[PASS]${NC} Project A found in JSON"
else
    echo -e "${RED}[FAIL]${NC} Project A NOT found in JSON. Got: $NAME_A"
    exit 1
fi

# --- Test Case 2: add.sh manual addition ---
echo "Running Test Case 2: add.sh manual addition"
./scripts/add.sh "MyCustom" "/tmp/custom" "echo UP" "echo STOP" "echo RESTART" "echo STATUS" > /dev/null

PROJECT_COUNT=$(jq '. | length' .docker-manager/projects.json)
assert_equals "3" "$PROJECT_COUNT" "Should have 3 projects total after adding custom one"

TYPE=$(jq -r '.[] | select(.name == "MyCustom") | .type' .docker-manager/projects.json)
assert_equals "custom" "$TYPE" "Added project should be of type 'custom'"

# --- Test Case 3: status.sh execution ---
echo "Running Test Case 3: status.sh execution"
STATUS_OUTPUT=$(./scripts/status.sh)
if echo "$STATUS_OUTPUT" | grep -q "STATUS"; then
    echo -e "${GREEN}[PASS]${NC} status.sh executed custom status command"
else
    echo -e "${RED}[FAIL]${NC} status.sh did NOT execute custom status command"
    echo "$STATUS_OUTPUT"
    exit 1
fi

# --- Test Case 4: manage.sh action ---
echo "Running Test Case 4: manage.sh action"
UP_OUTPUT=$(./scripts/manage.sh up MyCustom)
if echo "$UP_OUTPUT" | grep -q "UP"; then
    echo -e "${GREEN}[PASS]${NC} manage.sh executed custom up command"
else
    echo -e "${RED}[FAIL]${NC} manage.sh did NOT execute custom up command"
    echo "$UP_OUTPUT"
    exit 1
fi

# --- Test Case 5: update preserves custom projects ---
echo "Running Test Case 5: update preserves custom projects"
./scripts/update.sh > /dev/null
PROJECT_COUNT=$(jq '. | length' .docker-manager/projects.json)
assert_equals "3" "$PROJECT_COUNT" "update.sh should preserve custom projects"

# Cleanup
rm -rf "$TEST_DIR"
echo -e "
${GREEN}All tests passed!${NC}"
