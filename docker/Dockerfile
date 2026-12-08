# Use official Node.js LTS image as base (Node includes npm)
FROM node:20-slim

# Install system dependencies (curl, git, bash, sudo, etc.)
RUN apt-get update && apt-get install -y \
    curl \
    git \
    sudo \
    && rm -rf /var/lib/apt/lists/*

# Set working directory inside container
WORKDIR /workspace

# Copy all scripts into the container
COPY scripts/ /workspace/scripts/

# Make all scripts executable
RUN chmod +x /workspace/scripts/*.sh

# Default command opens a bash shell
CMD ["bash"]
