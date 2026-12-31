# XTPlayer server

Build or download the **Linux x86_64 AppImage from this fork with the server changes**. The Headless server workflow builds it as the xtp-linux-x86_64 artifact. Extract the artifact archive and put exactly one XTPlayer*.AppImage beside this Dockerfile. The image uses Ubuntu 24.04 and extracts the bundle at build time. No FUSE, display server or privileged mode is needed.

From this directory on a Linux host with Docker Compose v2, run as UID 1000 or make the secret readable by that UID.

```sh
export MEDIA_DIR=/srv/media
(umask 077; test -e password.txt || openssl rand -hex 24 > password.txt)
docker compose up -d --build
docker compose ps
docker compose logs -f
```

Open http://127.0.0.1:8080 and use the contents of password.txt. For a remote server, forward the port with `ssh -L 8080:127.0.0.1:8080 user@server`. Keep the listener private. The media mount is read-only. UID 1000 must be able to traverse and read the library. Configuration, cache and thumbnails live in the config volume. Keep MEDIA_DIR set for subsequent Compose commands or put it in docker/.env. Replace password.txt and run `docker compose up -d --force-recreate` to rotate the password. Stop with `docker compose down` to retain settings.

### Without Docker

```sh
XTP_MEDIA_DIR=/srv/media XTP_HTTP_PORT=8080 XTP_PASSWORD_FILE="$HOME/xtplayer-password" ./XTPlayer.AppImage --server
```

The variables are optional outside Compose. The media directory is added to saved library roots. Changing it does not remove earlier roots. The port and password override saved values on each launch. Use a protected, nonempty UTF-8 file. Leading and trailing whitespace is stripped. Without a password file, existing authentication settings apply. Restrict access to trusted hosts.

### Verification

On a disposable Linux runner with UID 1000 and a free port 8080, run `sh docker/smoke.sh`. This creates a temporary Compose project, checks health, mount access and restart, then removes its volume. It refuses to overwrite an existing password.txt.
