FROM debian:bookworm-slim

ARG XRCTL_VERSION=0.2.1
ARG XRCTL_LINUX_SHA256=a4a4c80790053fe29f16311025356584abbfb89c0778d4c27cebf167ba5b6927

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && curl -fsSL "https://github.com/raydeoliveira/xrctl/releases/download/v${XRCTL_VERSION}/xrctl-${XRCTL_VERSION}-linux-x86_64.tar.gz" -o /tmp/xrctl.tar.gz \
    && echo "${XRCTL_LINUX_SHA256}  /tmp/xrctl.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/xrctl.tar.gz -C /tmp \
    && install -m 0755 "/tmp/xrctl-${XRCTL_VERSION}-linux-x86_64/xrctl" /usr/local/bin/xrctl \
    && rm -rf /tmp/xrctl.tar.gz "/tmp/xrctl-${XRCTL_VERSION}-linux-x86_64" /var/lib/apt/lists/*

USER nobody
ENTRYPOINT ["xrctl", "mcp"]
