FROM python:3.11-slim

# Install system dependencies as root
RUN apt-get update && apt-get install -y \
    # Core utilities
    git \
    curl \
    wget \
    ca-certificates \
    gnupg \
    # Text editors
    vim \
    nano \
    # Build tools (for compiling native modules)
    build-essential \
    gcc \
    g++ \
    make \
    # Useful CLI tools
    jq \
    htop \
    tree \
    zip \
    unzip \
    # Network tools
    netcat-openbsd \
    iputils-ping \
    # Process management
    procps \
    # For better shell experience
    bash-completion \
    less \
    # Optional: for working with various file formats
    pandoc \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN groupadd -r node --gid=1000 && \
    useradd -r -g node --uid=1000 --home-dir=/home/node --shell=/bin/bash node && \
    mkdir -p /home/node && \
    chown -R node:node /home/node
COPY .codex /home/node/.codex
RUN chown -R node:node /home/node/.codex
# Use the existing node user (UID/GID 1000)
USER node
WORKDIR /home/node

# Configure npm, create directories, and set PATH
RUN mkdir -p /home/node/.npm-global /home/node/workspace \
    && npm config set prefix /home/node/.npm-global
ENV PATH=/home/node/.npm-global/bin:$PATH

# Set workspace as default directory
WORKDIR /home/node/workspace

# Install Claude Code globally as the user
RUN npm install -g @anthropic-ai/claude-code@2.0.61

# Verify installation by checking if 'claude' is in the PATH
RUN command -v claude

RUN npm install -g @openai/codex@0.65.0

RUN codex --version || echo "Codex CLI installed (auth required for full functionality)"

RUN npm install --global @google/gemini-cli@0.19.4

# Default command
CMD ["bash"]
