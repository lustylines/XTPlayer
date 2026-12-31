FROM ubuntu:24.04 AS extract
COPY XTPlayer*.AppImage /tmp/
RUN set -eu; set -- /tmp/XTPlayer*.AppImage; test "$#" -eq 1; chmod +x "$1"; "$1" --appimage-extract >/dev/null; \
    chmod -R a+rX /squashfs-root; chmod a+x /squashfs-root/apprun-hooks/*.sh

FROM ubuntu:24.04
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    ca-certificates curl ffmpeg libgl1 libegl1 libfontconfig1 libgpg-error0 libpulse0 \
    libxkbcommon-x11-0 libxcb-cursor0 libva-drm2 libva-x11-2 libusb-1.0-0 libopengl0 \
    && rm -rf /var/lib/apt/lists/* && mkdir /config /media/xtplayer && chown 1000:1000 /config
COPY --from=extract /squashfs-root /opt/xtplayer
# The extracted launcher resolves its web root relative to AppRun.
RUN test -s /opt/xtplayer/usr/bin/www/index.html && ln -s usr/bin/www /opt/xtplayer/www
ENV LANG=C.UTF-8 APPDIR=/opt/xtplayer HOME=/config XDG_CONFIG_HOME=/config/settings XDG_DATA_HOME=/config/data \
    XDG_CACHE_HOME=/config/cache QT_QPA_PLATFORM=offscreen XTP_MEDIA_DIR=/media/xtplayer XTP_HTTP_PORT=8080
WORKDIR /config
USER 1000:1000
EXPOSE 8080
HEALTHCHECK --interval=5s --timeout=5s --start-period=45s --retries=4 \
  CMD curl -fsS --max-time 4 -o /dev/null "http://127.0.0.1:$XTP_HTTP_PORT/"
ENTRYPOINT ["/opt/xtplayer/AppRun", "--server"]
