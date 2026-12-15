FROM node:22-bookworm-slim

RUN apt-get update \
  && apt-get install -y --no-install-recommends git ca-certificates bash \
  && npm install --global @opencode/cli \
  && apt-get clean \
  && rm -rf /var/lib/apt/lists/*

COPY docker/entrypoint.sh /usr/local/bin/opencode-railway-entrypoint
RUN chmod +x /usr/local/bin/opencode-railway-entrypoint

ENTRYPOINT ["/usr/local/bin/opencode-railway-entrypoint"]
