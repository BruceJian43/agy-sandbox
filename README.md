# agy-sandbox

Run Google Antigravity CLI (`agy`) inside isolated **Docker** or **Podman** containers — one sandbox per project, with zero host directory mounts.

## Highlights

- **Zero host filesystem mounts**: code lives in per-project named volumes rather than bind-mounted host directories.
- **Multi-project isolation**: run multiple isolated sandboxes in parallel using Compose project names (`-p agy-<project>`).
- **Docker & Podman support**: pass `--docker` or `--podman`, or let `setup.sh` auto-detect / prompt when both are installed.
- **Shared Google OAuth login**: sign in once via headless `agy login --no-browser` using your host browser; credentials persist across restarts, rebuilds, and projects.

## How Volumes Work

`compose.yaml` defines two volumes:

| Volume | Behavior | Purpose |
|---|---|---|
| `agy-config` (`external: true`) | Shared across all projects | Stores your Google OAuth session & `agy` CLI config (`/home/dev/.gemini`) |
| `workspace` | Auto-prefixed by `-p` into `agy-<project>_workspace` | Isolated per-project code directory (`/workspace`) |

## Prerequisites

- **Docker** with Docker Compose (`docker compose`), **or**
- **Podman** with Podman Compose (`podman compose` or `podman-compose`)

## Quick Start

```bash
chmod +x setup.sh

# Interactive setup (prompts for project name, and engine if both Docker & Podman are available)
./setup.sh

# Or specify flags directly
./setup.sh --project webapp --docker
./setup.sh --project api --podman
```

`setup.sh` will:
1. Ensure the shared `agy-config` volume exists.
2. Build the `agy-sandbox:latest` image from `Dockerfile`.
3. Check Google auth status (and walk you through `agy login --no-browser` on first run).
4. Start the project sandbox container (`agy-<project>-sandbox-1`) and auto-create `agy-<project>_workspace`.

## Daily Usage

Replace `webapp` with your project name:

<details open>
<summary><strong>Docker</strong></summary>

```bash
# Run agy inside the sandbox
docker compose -p agy-webapp exec sandbox agy

# Open a bash shell (e.g., to clone repos or run tools)
docker compose -p agy-webapp exec sandbox bash

# Stop / restart (e.g., after a host reboot)
docker compose -p agy-webapp stop
docker compose -p agy-webapp up -d

# Inspect sandboxes and volumes
docker ps -a --filter "name=agy-"
docker volume ls --filter "name=agy-"
```

</details>

<details>
<summary><strong>Podman</strong></summary>

```bash
# Run agy inside the sandbox
podman compose -p agy-webapp exec sandbox agy

# Open a bash shell (e.g., to clone repos or run tools)
podman compose -p agy-webapp exec sandbox bash

# Stop / restart (e.g., after a host reboot)
podman compose -p agy-webapp stop
podman compose -p agy-webapp up -d

# Inspect sandboxes and volumes
podman ps -a --filter "name=agy-"
podman volume ls --filter "name=agy-"
```

</details>
