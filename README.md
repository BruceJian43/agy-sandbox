# agy-sandbox

Run Google Antigravity CLI (`agy`) inside isolated **Docker** or **Podman** containers — one sandbox per project, with zero host directory mounts.

## Highlights

- **Zero host filesystem mounts**: code and `agy` state live in per-project named volumes rather than bind-mounted host directories.
- **Full per-project isolation**: each project gets its own container, workspace volume, and `~/.gemini` volume — keeping conversation history, Knowledge Items, and credentials completely isolated across projects.
- **Docker & Podman support**: pass `--docker` or `--podman`, or let `setup.sh` auto-detect / prompt when both are installed.
- **Headless Google OAuth**: sign in via `agy login --no-browser` using your host browser; credentials persist across restarts and rebuilds.

## How Volumes Work

`compose.yml` defines two per-project volumes (auto-prefixed by `-p agy-<project>`):

| Volume | Actual Volume Name | Purpose |
|---|---|---|
| `gemini-data` | `agy-<project>_gemini-data` | Isolated per-project Google OAuth session, conversation history, Knowledge Items, and `agy` CLI config (`/home/dev/.gemini`) |
| `workspace` | `agy-<project>_workspace` | Isolated per-project code directory (`/workspace`) |

## Prerequisites

- **Docker** with Docker Compose (`docker compose`), **or**
- **Podman** with `podman-compose` (`podman compose` or `podman-compose`)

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
1. Build the `agy-sandbox:latest` image from `Dockerfile`.
2. Auto-create the per-project volumes (`agy-<project>_gemini-data` and `agy-<project>_workspace`).
3. Check Google auth status for this project (and walk you through `agy login --no-browser` on first run).
4. Start the project sandbox container (`agy-<project>-sandbox-1`).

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

## Optional: GitHub Setup (Fine-grained PAT)

For least-privilege GitHub access, use a per-repository **Fine-grained Personal Access Token (PAT)** instead of sharing your host SSH keys:

1. On GitHub, go to **Settings → Developer settings → Personal access tokens → Fine-grained tokens → Generate new token**.
2. Under **Repository access**, select **Only select repositories** and pick the target repo.
3. Under **Repository permissions**, select the permission to grant, then generate and copy the token.
4. Open a shell inside your project sandbox (`exec sandbox bash`) and run:

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global credential.helper store

git clone https://github.com/<username>/<repo>.git
```

When prompted:
- **Username**: your GitHub username
- **Password**: paste the `github_pat_...` token (input is hidden while pasting)

Git will automatically save the credential to `~/.git-credentials` inside that project's container (outside `/workspace` and isolated from other projects).