#!/usr/bin/env bash

# check number of arguments. if no args given, set WORKDIR to current directory
# if one argument is given, set workdir to that argument, also check that it exists
# and throw an error if it doesn't
if [ "$#" -eq 0 ]; then
  WORKDIR="$(pwd)"
elif [ "$#" -eq 1 ]; then
  WORKDIR="$1"
  if [ ! -d "$WORKDIR" ]; then
    echo "Error: Directory '$WORKDIR' does not exist."
    exit 1
  fi
else
  echo "Usage: $0 [WORKDIR]"
  exit 1
fi

# if WORKDIR is not an absolute path, convert it to an absolute path
if [[ "$WORKDIR" != /* ]]; then
  WORKDIR="$(pwd)/$WORKDIR"
fi

CONFIG_DIR="$HOME/.config/opencode-sandbox"
GIT_CONFIG_DIR_PATH="$CONFIG_DIR/git"
MODEL_CONFIG_PATH="$CONFIG_DIR/model.json"
AUTH_CONFIG_PATH="$CONFIG_DIR/auth.json"
SKILLS_DIR="$CONFIG_DIR/skills"

# create config directory if it doesn't exist
mkdir -p "$CONFIG_DIR"
# create empty config files if they don't exist, so that they can be mounted into the container
touch "$MODEL_CONFIG_PATH" "$AUTH_CONFIG_PATH"
# create directories if they doesn't exist
mkdir -p "$GIT_CONFIG_DIR_PATH" "$SKILLS_DIR"

AGENT_HOME="/home/agent"
GIT_MOUNT="$AGENT_HOME/.config/git"
MODEL_MOUNT="$AGENT_HOME/.local/state/opencode/model.json"
AUTH_MOUNT="$AGENT_HOME/.local/share/opencode/auth.json"
SKILLS_MOUNT="$AGENT_HOME/.local/share/opencode/skills"



docker run --rm -it \
  -v "$MODEL_CONFIG_PATH:$MODEL_MOUNT" \
  -v "$AUTH_CONFIG_PATH:$AUTH_MOUNT" \
  -v "$GIT_CONFIG_DIR_PATH:$GIT_MOUNT" \
  -v "$SKILLS_DIR:$SKILLS_MOUNT" \
  -e "GIT_CONFIG_GLOBAL=$GIT_MOUNT/config" \
  -v "$WORKDIR:/home/agent/workdir" \
  opencode-sandbox