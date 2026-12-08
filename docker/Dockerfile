# Use official Node.js LTS image as base (Node includes npm)
FROM node:20-alpine

# Install system dependencies (curl, git, su, etc.)
RUN apk update && apk add --no-cache \
    curl \
    git \
    su \
    && rm -rf /var/cache/apk/*

# Set working directory inside container
WORKDIR /workspace

# Copy all scripts into the container
COPY scripts/ /workspace/scripts/

# Make all scripts executable
RUN chmod +x /workspace/scripts/*.sh

# Default command opens a bash shell
CMD ["bash"]
