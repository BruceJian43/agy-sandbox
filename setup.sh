#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

ENGINE_CHOICE=""
PROJECT_NAME=""

usage() {
  cat <<EOF
Usage: $0 [--project <name>] [--docker | --podman]

Options:
  -p, --project <name>  Project sandbox name (e.g. webapp, api)
  --docker              Use Docker Compose
  --podman              Use Podman Compose
  -h, --help            Show this help message
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    -p|--project)
      [ $# -ge 2 ] || { echo "Error: --project requires a value." >&2; exit 1; }
      PROJECT_NAME="$2"
      shift 2
      ;;
    --docker) ENGINE_CHOICE="docker"; shift ;;
    --podman) ENGINE_CHOICE="podman"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

get_docker_compose() {
  if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
    echo "docker compose"
  fi
}

get_podman_compose() {
  if command -v podman >/dev/null 2>&1 && podman compose version >/dev/null 2>&1; then
    echo "podman compose"
  elif command -v podman-compose >/dev/null 2>&1; then
    echo "podman-compose"
  fi
}

DOCKER_CMD="$(get_docker_compose)"
PODMAN_CMD="$(get_podman_compose)"

select_compose() {
  if [ "$ENGINE_CHOICE" = "docker" ]; then
    [ -n "$DOCKER_CMD" ] || { echo "Error: 'docker compose' was not found." >&2; exit 1; }
    echo "$DOCKER_CMD"
    return
  fi

  if [ "$ENGINE_CHOICE" = "podman" ]; then
    if [ -z "$PODMAN_CMD" ]; then
      echo "Error: Neither 'podman compose' nor 'podman-compose' was found." >&2
      echo "Hint: Install 'podman-compose' (e.g. 'sudo apt install podman-compose' or 'pipx install podman-compose')." >&2
      exit 1
    fi
    echo "$PODMAN_CMD"
    return
  fi

  if [ -n "$DOCKER_CMD" ] && [ -n "$PODMAN_CMD" ]; then
    echo "Both Docker and Podman are available:" >&2
    echo "  1) $DOCKER_CMD" >&2
    echo "  2) $PODMAN_CMD" >&2
    while true; do
      read -rp "Choose container engine [1-2]: " choice
      case "$choice" in
        1) echo "$DOCKER_CMD"; return ;;
        2) echo "$PODMAN_CMD"; return ;;
        *) echo "Please enter 1 or 2." >&2 ;;
      esac
    done
  elif [ -n "$DOCKER_CMD" ]; then
    echo "$DOCKER_CMD"
  elif [ -n "$PODMAN_CMD" ]; then
    echo "$PODMAN_CMD"
  elif command -v podman >/dev/null 2>&1; then
    echo "Error: 'podman' was found, but no Compose provider is installed." >&2
    echo "Hint: Install 'podman-compose' (e.g. 'sudo apt install podman-compose' or 'pipx install podman-compose')." >&2
    exit 1
  else
    echo "Error: Neither 'docker compose' nor 'podman compose' was found." >&2
    exit 1
  fi
}

COMPOSE="$(select_compose)"

if [ -z "$PROJECT_NAME" ]; then
  read -rp "Project name [default]: " PROJECT_NAME
  PROJECT_NAME="${PROJECT_NAME:-default}"
fi

if [[ ! "$PROJECT_NAME" =~ ^[a-z0-9][a-z0-9_-]*$ ]]; then
  echo "Error: Project name must match ^[a-z0-9][a-z0-9_-]*$ (lowercase letters, digits, '-' or '_')." >&2
  exit 1
fi

COMPOSE_PROJECT="agy-${PROJECT_NAME}"

echo "==> Engine:  $COMPOSE"
echo "==> Project: $COMPOSE_PROJECT"
echo "    Volumes: ${COMPOSE_PROJECT}_gemini-data, ${COMPOSE_PROJECT}_workspace"

echo "==> Building image..."
$COMPOSE -p "$COMPOSE_PROJECT" build

echo "==> Checking Google authentication status..."
if $COMPOSE -p "$COMPOSE_PROJECT" run --rm sandbox agy login --status >/dev/null 2>&1; then
  echo "==> Already authenticated with Google."
else
  echo "==> Starting headless Google login (copy the URL to your host browser)..."
  $COMPOSE -p "$COMPOSE_PROJECT" run --rm sandbox agy login --no-browser
fi

echo "==> Starting sandbox container..."
$COMPOSE -p "$COMPOSE_PROJECT" up -d

echo ""
echo "Setup complete for '$COMPOSE_PROJECT'!"
echo "  Run agy:    $COMPOSE -p $COMPOSE_PROJECT exec sandbox agy"
echo "  Open shell: $COMPOSE -p $COMPOSE_PROJECT exec sandbox bash"
echo "  Stop:       $COMPOSE -p $COMPOSE_PROJECT stop"
