FROM debian:trixie-slim

# Prosody 13.0.x from trixie-backports (point releases newer than trixie's 13.0.1)
RUN echo 'deb http://deb.debian.org/debian trixie-backports main' > /etc/apt/sources.list.d/backports.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends -t trixie-backports prosody \
 && apt-get install -y --no-install-recommends \
      prosody-modules lua-sec lua-expat lua-socket lua-filesystem lua-unbound ca-certificates \
 && rm -rf /var/lib/apt/lists/*

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# c2s, s2s, http_file_share (all >1024, runs unprivileged)
EXPOSE 5222 5269 5281

ENTRYPOINT ["/entrypoint.sh"]
