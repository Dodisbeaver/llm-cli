FROM python:3.11-slim

# Install system dependencies as root
RUN apt-get update && apt-get install -y \
    git \
    curl \
    ca-certificates \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*i

RUN groupadd -r node --gid=1000 && \
    useradd -r -g node --uid=1000 --home-dir=/home/node --shell=/bin/bash node && \
    mkdir -p /home/node && \
    chown -R node:node /home/node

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
RUN npm install -g @anthropic-ai/claude-code@2.0.32

# Verify installation by checking if 'claude' is in the PATH
RUN command -v claude

# Default command
CMD ["bash"]
