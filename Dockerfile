FROM ubuntu:24.04

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive
ARG USERNAME=dev
ARG USER_UID=1001
ARG USER_GID=1001
ARG INSTALL_CODEX_CLI=true
ARG INSTALL_CLAUDE_CODE=true
ARG INSTALL_GROK_BUILD=true
ARG CODEX_CLI_VERSION=latest
ARG CLAUDE_CODE_VERSION=latest

RUN set -eux; \
    apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        bash \
        ca-certificates \
        curl \
        git \
        gnupg \
        jq \
        less \
        nano \
        openssh-client \
        pkg-config \
        python3 \
        python3-pip \
        python3-venv \
        ripgrep \
        tmux \
        unzip \
        vim-tiny \
        wget \
        xz-utils \
        zip \
    && install -d -m 0755 /etc/apt/keyrings \
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
        | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_22.x nodistro main" \
        > /etc/apt/sources.list.d/nodesource.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends nodejs \
    && corepack enable \
    && groupadd --gid "${USER_GID}" "${USERNAME}" \
    && useradd --uid "${USER_UID}" --gid "${USER_GID}" -m -s /bin/bash "${USERNAME}" \
    && python3 -m venv /opt/ai-python \
    && /opt/ai-python/bin/pip install --no-cache-dir --upgrade pip setuptools wheel \
    && /opt/ai-python/bin/pip install --no-cache-dir xai-sdk openai anthropic \
    && mkdir -p /workspace /opt/npm-global "/home/${USERNAME}/.cache" "/home/${USERNAME}/.npm" \
    && chown -R "${USERNAME}:${USERNAME}" /workspace /opt/ai-python /opt/npm-global "/home/${USERNAME}" \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

ENV USERNAME="${USERNAME}" \
    NPM_CONFIG_PREFIX="/opt/npm-global" \
    PATH="/opt/grok/bin:/home/${USERNAME}/.grok/bin:/opt/npm-global/bin:/opt/ai-python/bin:/home/${USERNAME}/.local/bin:${PATH}" \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    NODE_ENV=development

USER ${USERNAME}
WORKDIR /workspace

RUN set -eux; \
    if [ "${INSTALL_CODEX_CLI}" = "true" ]; then \
        npm install -g "@openai/codex@${CODEX_CLI_VERSION}"; \
    fi; \
    if [ "${INSTALL_CLAUDE_CODE}" = "true" ]; then \
        npm install -g "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}"; \
    fi; \
    if [ "${INSTALL_GROK_BUILD}" = "true" ]; then \
        curl -fsSL https://x.ai/cli/install.sh | bash; \
    fi; \
    npm cache clean --force

USER root

RUN set -eux; \
    if [ "${INSTALL_GROK_BUILD}" = "true" ]; then \
        install -d -m 0755 /opt/grok/bin; \
        cp -L "/home/${USERNAME}/.grok/bin/grok" /opt/grok/bin/grok; \
        cp -L "/home/${USERNAME}/.grok/bin/agent" /opt/grok/bin/agent; \
        chmod 0755 /opt/grok/bin/grok /opt/grok/bin/agent; \
    fi

USER ${USERNAME}

CMD ["sleep", "infinity"]
