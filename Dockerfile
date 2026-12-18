# A Linux desktop in the browser (XFCE + VNC + noVNC), for a pod of the platform.
# Publish this folder as a public Git repository, then either build it with the platform (new pod > "Depot Git")
# or, faster to start, let GitHub build it (.github/workflows/image.yml) and use the image ghcr.io/dimitricl/pod-desktop:latest.
# Either way: port 6080, memory 1536, user 1000, web address ticked, variable VNC_PW=<a password>.
# Open https://<server>:<web port>/vnc.html
FROM docker.io/library/debian:13-slim
# Links the published package to this repository, which makes it public like the repository.
LABEL org.opencontainers.image.source="https://github.com/dimitricl/pod-desktop"
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      xfce4-session xfwm4 xfce4-panel xfdesktop4 xfce4-terminal thunar dbus-x11 \
      tigervnc-standalone-server tigervnc-tools novnc websockify \
      fonts-dejavu-core xfonts-base ca-certificates \
    && rm -rf /var/lib/apt/lists/*
# Not root: the platform refuses it. 1000 is the user a pod runs as unless told otherwise.
RUN useradd --uid 1000 --create-home --home-dir /home/desk --shell /bin/sh desk
COPY start.sh /usr/local/bin/start.sh
RUN chmod 755 /usr/local/bin/start.sh
USER 1000
ENV HOME=/home/desk
EXPOSE 6080
CMD ["/usr/local/bin/start.sh"]
