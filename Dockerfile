# Extends the prebuilt llama-swap image with the Docker CLI so llama-swap can
# spawn sibling model containers (`docker run` in a model's cmd).
#
# The base is Ubuntu and runs as root; it already has curl + tar. We drop in the
# static Docker CLI binary (no dockerd, no apt repo, ~70 MB) and keep the base
# image's ENTRYPOINT/CMD untouched.
# Built from upstream's immutable v<llama-swap>-cuda13-b<llama.cpp build> tags.
ARG LLAMA_SWAP_TAG=cuda13
FROM ghcr.io/mostlygeek/llama-swap:${LLAMA_SWAP_TAG}

ARG DOCKER_VERSION=29.8.2
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends build-essential python3-dev; \
    rm -rf /var/lib/apt/lists/*; \
    curl -fsSL "https://download.docker.com/linux/static/stable/x86_64/docker-${DOCKER_VERSION}.tgz" -o /tmp/docker.tgz; \
    tar -xzf /tmp/docker.tgz -C /tmp; \
    install -m 0755 /tmp/docker/docker /usr/local/bin/docker; \
    rm -rf /tmp/docker /tmp/docker.tgz; \
    docker --version

# ENTRYPOINT/CMD inherited from the base (llama-swap -config /app/config.yaml -watch-config)
