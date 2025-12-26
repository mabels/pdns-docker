FROM debian:bookworm-slim

ARG TARGETARCH
ARG PDNS_VERSION=49

LABEL org.opencontainers.image.source="https://github.com/mabels/pdns-docker"
LABEL org.opencontainers.image.description="PowerDNS Authoritative Server with PostgreSQL backend"
LABEL org.opencontainers.image.licenses="GPL-2.0"

# Install dependencies and PowerDNS
RUN apt-get update && \
    apt-get install -y \
        curl \
        gnupg \
        ca-certificates && \
    echo "deb [arch=${TARGETARCH}] http://repo.powerdns.com/debian bookworm-auth-${PDNS_VERSION} main" > /etc/apt/sources.list.d/pdns.list && \
    curl -fsSL https://repo.powerdns.com/FD380FBB-pub.asc | gpg --dearmor -o /usr/share/keyrings/powerdns-archive-keyring.gpg && \
    sed -i 's/\] http/signed-by=\/usr\/share\/keyrings\/powerdns-archive-keyring.gpg] http/' /etc/apt/sources.list.d/pdns.list && \
    apt-get update && \
    apt-get install -y \
        pdns-server \
        pdns-backend-pgsql \
        pdns-backend-mysql \
        pdns-backend-sqlite3 \
        pdns-backend-bind \
        pdns-tools && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Create directories
RUN mkdir -p /etc/powerdns/pdns.d && \
    chown -R pdns:pdns /etc/powerdns

# Expose DNS ports
EXPOSE 53/tcp 53/udp

# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD pdns_control ping || exit 1

# Run as pdns user
USER pdns

CMD ["/usr/sbin/pdns_server", "--guardian=no", "--daemon=no", "--disable-syslog", "--log-timestamp=no", "--write-pid=no"]
