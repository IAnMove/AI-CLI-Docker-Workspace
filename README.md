# AI CLI Docker Workspace

Reproducible Linux environment to work with development tools and AI clients from Docker. Includes Python 3, Node.js 22, Git, ripgrep, tmux, Codex CLI, Claude Code, Grok Build, and official SDKs for OpenAI, Anthropic, and xAI/Grok APIs.

The goal is to have a ready-to-use workspace where you can clone projects, run terminal tools, and test integrations without installing everything on your host machine.

## Requirements

- Docker Desktop or Docker Engine.
- Docker Compose v2 (i.e., the `docker compose` command).
- Internet connection during the first build.
- An account or API key from the provider(s) you want to use.

Check if you already have it:

```bash
docker --version
docker compose version
```

If both commands respond, you can jump to "Quick Start".

## Install Docker

### Windows

Install Docker Desktop for Windows from the official documentation:

```text
https://docs.docker.com/desktop/setup/install/windows-install/
```

Recommendations:

- Use the WSL 2 backend when Docker Desktop asks for it.
- Open Docker Desktop after installation and wait until the engine is running.
- For `WORKSPACE_DIR` paths, use forward slashes (`/`), for example `C:/Users/your_username/projects/my-app`.

Verify:

```powershell
docker --version
docker compose version
```

### macOS

Install Docker Desktop for Mac from the official documentation:

```text
https://docs.docker.com/desktop/setup/install/mac-install/
```

Choose the correct installer for Apple Silicon or Intel. Open Docker Desktop before running `docker compose`.

Verify:

```bash
docker --version
docker compose version
```

### Linux

On Linux you can install Docker Engine and the official Docker Compose plugin. Official guides:

```text
https://docs.docker.com/engine/install/
https://docs.docker.com/compose/install/linux/
```

Example for Ubuntu using the official Docker repository:

```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

Verify:

```bash
docker --version
docker compose version
```

If your user cannot run Docker without `sudo`, follow the official Docker post-installation guide for Linux:

```text
https://docs.docker.com/engine/install/linux-postinstall/
```

## Quick Start

Clone the repository, enter the folder, and create your local configuration:

```powershell
Copy-Item .env.example .env
docker compose up -d --build
docker compose exec ai-cli bash
```

On macOS or Linux:

```bash
cp .env.example .env
docker compose up -d --build
docker compose exec ai-cli bash
```

Once inside, you will be in `/workspace`. By default this path points to the local `workspace/` folder in this repository.

## Tools Included

AI CLIs:

```bash
codex
claude
grok
agent
```

Python SDKs already available:

```bash
python -c "import openai, anthropic, xai_sdk; print('AI SDKs OK')"
```

Development tools:

```bash
git --version
node --version
python --version
rg --version
tmux -V
```

For long working sessions:

```bash
tmux new -s work
```

## Data Persistence (important for Grok Build)

This project distinguishes two types of persistence:

### 1. WORKSPACE_DIR — Your source code

Folder mounted at `/workspace` inside the container. This is where your projects live.

Default value:

```dotenv
WORKSPACE_DIR=./workspace
```

Relative paths in `.env` are resolved from the directory that contains `docker-compose.yml`. With the default settings in this repository, Docker Compose resolves this to:

```text
K:\GROK\docker_cli\workspace -> /workspace
```

To point to an existing folder on your machine:

```dotenv
# Windows (always use forward slashes)
WORKSPACE_DIR=C:/Users/your_username/projects/my-app

# macOS / Linux
WORKSPACE_DIR=/home/your_username/projects/my-app

# Or the folder containing this docker-compose.yml
WORKSPACE_DIR=.
```

### 2. AI_CLI_HOME_DIR — AI CLI configuration (very relevant for Grok Build)

This is where **Grok Build** stores all its personal configuration:

- `~/.grok/` → configuration, authentication, preferences
- SuperGrok Heavy login
- Session history, temporary worktrees, etc.
- Any files that the CLIs (`grok`, `claude`, `codex`) save in the user's home

**By default**, an internal Docker volume called `ai_cli_home` is used (opaque, managed by Docker — you cannot easily see it on your disk).

The npm and pip caches also use internal Docker volumes by default.

**Recommendation:** If you plan to use Grok Build seriously, configure a visible folder on your host:

```dotenv
AI_CLI_HOME_DIR=./ai-cli-home
```

Create the folder once:

```bash
mkdir ai-cli-home
```

Then in `.env`:

```dotenv
AI_CLI_HOME_DIR=./ai-cli-home
```

All Grok Build related data (tokens, configuration, `~/.grok`) will now live in `./ai-cli-home` on your disk and will survive `docker compose down -v`.

Like `WORKSPACE_DIR`, a relative `AI_CLI_HOME_DIR=./ai-cli-home` is resolved from the directory that contains `docker-compose.yml`.

On Windows:

```dotenv
AI_CLI_HOME_DIR=C:/Users/your_username/ai-cli-home
```

**Quick summary:**

| Variable            | Mounted at            | What it stores                          | Recommended for Grok Build |
|---------------------|-----------------------|-----------------------------------------|----------------------------|
| `WORKSPACE_DIR`     | `/workspace`          | Your source code projects               | Yes                            |
| `AI_CLI_HOME_DIR`   | `/home/dev`           | `~/.grok`, login, CLI configuration     | **Strongly recommended**       |

If you do not define `AI_CLI_HOME_DIR`, the home directory is stored in a normal Docker volume and Grok Build configuration will persist there (but you won't see it in your filesystem).

## Keys and Login

Copy `.env.example` to `.env` and edit only your local file. `.env` is ignored by Git to avoid committing keys or private paths.

To use APIs from scripts:

```dotenv
OPENAI_API_KEY=
ANTHROPIC_API_KEY=
XAI_API_KEY=
```

Codex CLI, Claude Code and especially **Grok Build** may prompt for interactive login the first time you run them. All that configuration (tokens, `~/.grok`, etc.) is stored in the folder defined by `AI_CLI_HOME_DIR` (or in the `ai_cli_home` Docker volume if you leave it unset). See the "Data Persistence" section above for details on how to control it.

## Grok and xAI

La imagen instala el SDK oficial de xAI para Python (`xai-sdk`) y tambien el SDK de OpenAI (compatible con la API de xAI usando `base_url=https://api.x.ai/v1`).

Minimal example with the xAI SDK:

```bash
python - <<'PY'
import os
from xai_sdk import Client
from xai_sdk.chat import user

client = Client(api_key=os.environ["XAI_API_KEY"])
chat = client.chat.create(model="grok-4.3")
chat.append(user("Di hola en una frase."))
print(chat.sample().content)
PY
```

### Grok Build (Agentic CLI + TUI)

xAI provides **Grok Build**, an agentic CLI/TUI for software development currently in early beta.  
**Requires a SuperGrok Heavy subscription** (xAI's high-tier paid plan). This subscription is independent from this Docker container.

Grok Build is enabled by default. It uses a remote shell installer during the Docker build:

```dotenv
INSTALL_GROK_BUILD=true
```

To disable it, set `INSTALL_GROK_BUILD=false` in `.env` before building.

The official installer is executed during the Docker build:

```bash
curl -fsSL https://x.ai/cli/install.sh | bash
```

Once inside the container, the available commands are:

```bash
grok          # Launches the interactive TUI (recommended)
grok --help
grok -p "Explain this repository"   # Headless mode (no TUI)
```

**Windows Installation (PowerShell / Git Bash):**

1. Install Git for Windows from https://gitforwindows.org/.
2. Open **Git Bash**.
3. Run:
   ```bash
   curl -fsSL https://x.ai/cli/install.sh | bash
   ```
4. Add `C:\Users\YOUR_USERNAME\.grok\bin` to your Windows PATH so you can run `grok` from PowerShell and Windows Terminal.

Inside the container it is installed and available in the PATH by default.
The `grok` and `agent` binaries are copied to `/opt/grok/bin` during the image build so they remain available even when `/home/dev` is backed by a persistent Docker volume.

**Important note:** Grok Build is still in early beta. Many of its advanced features (parallel subagents, worktrees, rich TUI, `/imagine`, `/imagine-video`, etc.) work best with an active SuperGrok Heavy subscription.

## Ports

By default, ports are only published on your local machine:

```dotenv
BIND_ADDRESS=127.0.0.1
APP_PORT=8000
WEB_PORT=3000
VITE_PORT=5173
```

Inside the container, any web server must listen on `0.0.0.0`:

```bash
python -m http.server 8000 --bind 0.0.0.0
npm run dev -- --host 0.0.0.0 --port 5173
```

To allow access from another machine on your local network, change:

```dotenv
BIND_ADDRESS=0.0.0.0
```

Afterward, make sure your system's firewall allows the port.

## Custom Configuration

### Enable or Disable CLIs

Edit `.env` before building the image:

```dotenv
INSTALL_CODEX_CLI=true
INSTALL_CLAUDE_CODE=true
INSTALL_GROK_BUILD=true
```

### Pin Versions

By default, `latest` versions are installed to receive improvements and patches. For reproducible builds, pin specific versions:

```dotenv
CODEX_CLI_VERSION=x.y.z
CLAUDE_CODE_VERSION=x.y.z
```

Then rebuild:

```bash
docker compose build --no-cache
docker compose up -d
```

### Change User, UID or GID

Edit `.env`:

```dotenv
CONTAINER_USER=dev
USER_UID=1001
USER_GID=1001
```

If you had already created volumes with another user, you may need to recreate them:

```bash
docker compose down -v
docker compose up -d --build
```

### Install Additional Packages

Edit the `Dockerfile` and add packages to the `apt-get install` block. Then rebuild:

```bash
docker compose up -d --build
```

### Change Ports

Edit `.env`:

```dotenv
APP_PORT=8080
WEB_PORT=3001
VITE_PORT=5174
```

Recreate the container:

```bash
docker compose up -d
```

## Useful Commands

```bash
docker compose ps
docker compose logs -f ai-cli
docker compose exec ai-cli bash
docker compose stop
docker compose down
```

### `run --rm` vs `exec`

Use `exec` when the service is already running:

```bash
docker compose up -d
docker compose exec ai-cli bash
```

Use `run --rm` for one-off checks:

```bash
docker compose run --rm ai-cli grok --version
docker compose run --rm ai-cli agent --help
```

`--rm` only removes the temporary container created for that one command. It does not remove the image, this repository, `workspace/`, Git commits, or Docker volumes.

`docker compose down` removes the container but keeps the internal home volume (`ai_cli_home`) and caches. If you use `AI_CLI_HOME_DIR` pointing to a real host folder, that folder is **not deleted**. To also remove the internal Docker volumes, use:

```bash
docker compose down -v
```

## Security

- `sshd` is not started and no SSH port is published.
- The host's Docker socket (`/var/run/docker.sock`) is not mounted.
- `privileged: true` is not used.
- The user's full home directory is not mounted by default.
- Only the folder configured in `WORKSPACE_DIR` is mounted with write access (your source code).
- If you define `AI_CLI_HOME_DIR`, that folder is also mounted with write access (this is where `~/.grok` and CLI configuration live).
- Ports are bound to `127.0.0.1` by default, so they are not accessible from the local network.
- The process runs as a non-root user inside the container.
- `no-new-privileges` is enabled in Docker Compose.
- Linux capabilities are dropped by default in Docker Compose.
- API keys go in `.env`, which is ignored by Git.
- By default `WORKSPACE_DIR=./workspace` and the CLIs' home uses an internal Docker volume.
- If you define `AI_CLI_HOME_DIR`, you have full control over where `~/.grok` and Grok Build configuration are stored.
- The optional local `ai-cli-home/` folder is ignored by Git and excluded from the Docker build context.
- Codex CLI and Claude Code are installed with npm as a non-root user in `/opt/npm-global`.
- Grok Build is installed as a non-root user using the official xAI installer. You can disable it with `INSTALL_GROK_BUILD=false`.

Things to keep in mind:

- If you change `BIND_ADDRESS=0.0.0.0`, the configured ports will be accessible from other machines on your network.
- If you point `WORKSPACE_DIR` to a sensitive folder, the container will be able to read and write there. Only mount the project you want to work on.
- `.env` variables are passed to the container. Any user with access to the Docker daemon on your machine can inspect containers and could see environment variables.
- AI CLIs need outbound internet access to authenticate and call their APIs. This does not open inbound ports, but it does allow connections to the internet from the container.
- There is a root user inside the image, as in almost any Linux container. It is not used by default; if you need it occasionally: `docker compose exec --user root ai-cli bash`.

## Official References

- Codex CLI: https://developers.openai.com/codex/cli
- Claude Code: https://code.claude.com/docs/en/getting-started
- xAI API quickstart: https://docs.x.ai/developers/quickstart
- Grok Build beta: https://x.ai/news/grok-build-cli
- Docker Desktop Windows: https://docs.docker.com/desktop/setup/install/windows-install/
- Docker Desktop Mac: https://docs.docker.com/desktop/setup/install/mac-install/
- Docker Engine Linux: https://docs.docker.com/engine/install/
- Docker Compose plugin: https://docs.docker.com/compose/install/linux/

## License

MIT. See `LICENSE`.

## Structure

```text
docker-compose.yml  Services, ports, volumes and build args
Dockerfile          Linux image with dev tools and AI CLIs
.env.example        Local configuration template
LICENSE             MIT License
workspace/          Local folder mounted at /workspace by default (your code)
ai-cli-home/        (optional) Recommended folder for AI_CLI_HOME_DIR (~/.grok, login, config)
```
