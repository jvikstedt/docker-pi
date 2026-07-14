FROM ubuntu:26.04@sha256:b7f48194d4d8b763a478a621cdc81c27be222ba2206ca3ca6bc42b49685f3d9e

RUN apt-get update
RUN apt-get install -y --no-install-recommends \
    ca-certificates \
    iproute2 \
    iptables \
    ripgrep \
    fd-find \
    git \
    curl

RUN curl -fsSL https://deb.nodesource.com/setup_24.x | bash - && \
    apt-get install -y nodejs && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /home/ubuntu/.pi/agent && chown -R ubuntu:ubuntu /home/ubuntu/.pi

COPY --chown=ubuntu:ubuntu pi-agent/ /home/ubuntu/.pi/agent/

RUN curl -fsSL https://pi.dev/install.sh | sh

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

COPY certs/ /usr/local/share/ca-certificates/
RUN update-ca-certificates

ENV NODE_EXTRA_CA_CERTS=/etc/ssl/certs/ca-certificates.crt

RUN git config --system --add safe.directory /workspace

WORKDIR /workspace
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
