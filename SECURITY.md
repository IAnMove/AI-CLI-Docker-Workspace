# Security Notes

This image is intended for local development with AI and coding CLIs. It is not a hardened multi-tenant sandbox and should not be exposed as a public service.

## Default Posture

- Runs as an unprivileged `dev` user.
- Does not mount the host Docker socket.
- Does not use `privileged: true`.
- Binds published ports to `127.0.0.1` by default.
- Enables `no-new-privileges` in Docker Compose.
- Drops Linux capabilities in Docker Compose.
- Keeps `.env`, `workspace/` contents, and optional `ai-cli-home/` out of Git.
- Excludes `.env`, `workspace/`, and optional `ai-cli-home/` from the Docker build context.
- Installs Grok Build by default using the official remote shell installer during the Docker build.

## Before Publishing or Releasing

- Do not commit `.env`, API keys, CLI tokens, or a populated `ai-cli-home/`.
- Keep `BIND_ADDRESS=127.0.0.1` unless LAN access is intentional.
- Pin package versions for reproducible releases instead of using `latest`.
- Review the Grok Build remote installer before publishing a release.
- Rebuild the image from a clean checkout and run the smoke checks from the README.
- Scan the built image with your normal container scanner before publishing it to a registry.

## Sensitive Data

API keys passed through Compose are visible to users with access to the Docker daemon. Prefer short-lived keys, keep real values only in local `.env`, and rotate credentials if they may have been exposed.
