# syntax=docker/dockerfile:1
# Historical game files, pinned independently from the maintained runtime below.
FROM aerya/mohaa-server-volume-enabled@sha256:8cf51943aeac17f17dada76e68e8b1e3d45dc002988420fce9236faef86e1b72 AS legacy
FROM debian:bookworm-slim
ARG TARGETARCH
RUN test "$TARGETARCH" = amd64 \
    && dpkg --add-architecture i386 \
    && apt-get update \
    && apt-get install -y --no-install-recommends libstdc++5:i386 ca-certificates rsync tini python3 \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 10001 mohaa \
    && useradd --uid 10001 --gid mohaa --home-dir /app --no-create-home mohaa
COPY --from=legacy /app/ /app/
# Discard old launch scripts, settings and macOS metadata from the legacy image.
RUN find /app -type f \( -name '._*' -o -name '.DS_Store' -o -name '.wh.*' \) -delete \
    && rm -rf /app/.mohaa \
    && rm -f /app/startup.sh /app/init.sh /app/main/server.cfg /app/main/server.cfg_orig \
    && : > /app/main/admins.ini \
    && : > /app/main/protectednamefilter.cfg \
    && mkdir -p /config /stuff/main /defaults \
    && find /app -type d -exec chmod 0755 {} + \
    && find /app -type f -exec chmod 0644 {} + \
    && chmod 0755 /app/mohaa_lnxded \
    && chown -R mohaa:mohaa /app /config /stuff
COPY server.cfg /defaults/server.cfg
COPY --chmod=0755 startup.sh /usr/local/bin/mohaa-start
COPY healthcheck.py /usr/local/lib/mohaa-healthcheck.py
WORKDIR /app
ENV HOME=/app STUFF_SYNC_INTERVAL=60
USER 10001:10001
VOLUME ["/config", "/stuff"]
EXPOSE 12203/udp 12300/udp
STOPSIGNAL SIGINT
HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 CMD ["python3", "/usr/local/lib/mohaa-healthcheck.py"]
ENTRYPOINT ["/usr/bin/tini", "-g", "--", "/usr/local/bin/mohaa-start"]
