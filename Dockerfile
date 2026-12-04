FROM debian:trixie-slim

# Prosody 13.0.x from the upstream Prosody repo: Debian ships 13.0.1 and backports 13.0.6, both
# missing the 22 fixes in the 2026-11-25 advisory (13.0.8). prosody-modules stays from Debian.
RUN apt-get update \
 && apt-get install -y --no-install-recommends curl ca-certificates \
 && install -d /etc/apt/keyrings \
 && curl -fsS https://prosody.im/files/prosody-debian-packages.key -o /etc/apt/keyrings/prosody.key \
 && echo 'deb [signed-by=/etc/apt/keyrings/prosody.key] https://packages.prosody.im/debian trixie main' > /etc/apt/sources.list.d/prosody.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends prosody \
 && apt-get install -y --no-install-recommends \
      prosody-modules lua-sec lua-expat lua-socket lua-filesystem lua-unbound \
 && apt-get purge -y curl && apt-get autoremove -y \
 && rm -rf /var/lib/apt/lists/*

# c2s, s2s, http_file_share (all >1024, runs unprivileged)
EXPOSE 5222 5269 5281

USER prosody
ENTRYPOINT ["prosody", "-F", "--config", "/etc/prosody/prosody.cfg.lua"]
