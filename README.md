# github2telegram
Bot that can send notification of new releases to Telegram

Status
------

Alpha quality. Needs major rework. Compiles. Works. Might contain security bugs

## Quick Start with Docker

Build the image from this tree. The image on Docker Hub (`wwwlde/github2telegram`) is years old and is not what this Dockerfile produces.

The build uses the pinned Go 1.27.5 toolchain, module checksums, and a static binary. The final image is `scratch`, runs as uid 65532, and does not contain a shell or the bot token. SQLite is compiled with `sqlite_omit_load_extension`.

```console
docker build -t github2telegram:secure .
cp config.yaml.example config.yaml
mkdir -p data
```

Put the bot token and `admin_username` in `config.yaml`, then start the container. `UID` and `GID` make the SQLite directory writable by the same user that owns `./data`. Compose builds for the architecture of the machine where it runs.

```console
UID="$(id -u)" GID="$(id -g)" docker compose up -d --build
```

The same container without Compose:

```console
docker run -d --name github2telegram --restart unless-stopped \
  --user "$(id -u):$(id -g)" \
  --read-only \
  --cap-drop ALL \
  --security-opt no-new-privileges \
  --tmpfs /tmp:rw,noexec,nosuid,size=16m \
  -v "$(pwd)/config.yaml:/config.yaml:ro" \
  -v "$(pwd)/data:/data" \
  github2telegram:secure
```

Long polling does not need a published port. Leave `listen` on `127.0.0.1` and do not publish it.

###  Setup repo
It is currently not possible to set repositories through the config, only directly through the bot
