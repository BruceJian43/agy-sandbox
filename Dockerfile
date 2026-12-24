FROM debian:trixie-slim

RUN apt-get update && apt-get upgrade -y && apt-get install -y --no-install-recommends \
    curl ca-certificates git openssh-client \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash dev \
    && mkdir -p /home/dev/.gemini /workspace \
    && chown -R dev:dev /home/dev/.gemini /workspace
USER dev
WORKDIR /home/dev

RUN curl -fsSL https://antigravity.google/cli/install.sh | bash
ENV PATH="/home/dev/.local/bin:${PATH}"

WORKDIR /workspace