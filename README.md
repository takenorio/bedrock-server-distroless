# Bedrock Dedicated Server on Docker

English | [日本語](README.ja.md)

> NOT AN OFFICIAL MINECRAFT PRODUCT. NOT APPROVED BY OR ASSOCIATED WITH MOJANG OR MICROSOFT.

Run the official [Bedrock Dedicated Server](https://www.minecraft.net/en-us/download/server/bedrock) for Minecraft
on machines that cannot run it natively, such as Macs with Apple silicon.

## Purpose

The official server is available only for Windows and Linux on x86-64.
This project runs the Linux version in Docker, using x86-64 emulation where the CPU is different.

That is its only purpose. If your machine can run the official server natively, consider doing that instead.

- The image contains only the server and the shared libraries it needs, on top of a [distroless](https://github.com/GoogleContainerTools/distroless) base.
- The server runs as a non-root user.
- You configure the server with its own settings file and console commands.

No prebuilt image is provided. You build it yourself, and the build downloads the latest server from the official site.
The server software is subject to the [Minecraft EULA](https://www.minecraft.net/en-us/eula). Do not redistribute the image.

## Prerequisites

This README assumes that the server and the players are on the same network. It does not cover the setup for playing over the Internet.

This project has been tested only on a Mac with Apple silicon.

You need:

- Docker with Docker Compose
- Support for running `linux/amd64` containers, such as Docker Desktop on Apple silicon

## Getting started

### 1. Create the settings file

```bash
./setup.sh
```

This creates `config/server.properties`. If the file already exists, it is not changed.

### 2. Edit the settings file

In `config/server.properties`, uncomment `server-public-ip` and set it to the local IP address of the machine that runs Docker, for example `server-public-ip=192.168.1.10`.

- Despite its name, this is the address that the server tells players to connect to. Do not use your global IP address.
- Without it, the server tells players its address inside the container, which they cannot reach.

### 3. Start the server

```bash
docker compose up -d --build
```

### 4. Set up the server in the console

Open the [console](#console). Allow each player to join, and save the server's identity key:

```text
allowlist add <gamertag>
serveridentity save
```

You need to do this only once. The allowlist is empty at first, so nobody can join until you add a player. Without a saved key, the server gets a new identity each time it starts, and players have to trust it again.

### 5. Connect

In Minecraft, add a server with the address you set in `server-public-ip` and port `19132`.

If you cannot connect, run this on another device in the same network. The server is reachable if it returns JSON:

```bash
curl http://192.168.1.10:19132/v1/join
```

If it does not, check that the firewall allows port `19132` for **both TCP and UDP**. TCP starts the connection, and UDP carries the gameplay.
If it does, check `server-public-ip`, UDP port `19132`, and the allowlist (`allowlist list`).

## Console

```bash
docker compose attach bedrock
```

To leave the console, press `Ctrl-P`, then `Ctrl-Q`. **`Ctrl-C` does not detach.**

| Command | Description |
| --- | --- |
| `allowlist add <gamertag>` | Allow a player to join |
| `allowlist remove <gamertag>` | Remove a player from the allowlist |
| `allowlist list` | Show the allowlist |
| `op <gamertag>` | Make a connected player an operator |
| `serveridentity save` | Save the server's identity key |
| `stop` | Save the world and stop the server |

## Stopping the server

**Always run `stop` in the console.** The server does not shut down cleanly on Docker's stop signal, so
`docker compose stop`, `down`, and `restart` kill it while it is running.

To start it again:

```bash
docker compose up -d
```

## Changing settings

Edit `config/server.properties`, run `stop` in the console, and start the server again.
The [official reference](https://learn.microsoft.com/minecraft/creator/documents/bedrockserver/server-properties) describes the properties.

- If a property is not in the file, the server uses its default value.
- If you change `server-port`, also change `ports` in `compose.yaml`.

## Updating the server

Clients usually need a server of the same version. First, build an image with the latest server:

```bash
docker compose build --pull --no-cache
```

`--no-cache` is required. Without it, Docker may reuse the server that it downloaded before.

Then run `stop` in the console, and start the new version:

```bash
docker compose up -d
```

## Data

The server's data is stored in Docker volumes, which are kept when you update the server or remove the container.

| Volume | Contents |
| --- | --- |
| `access` | Allowlist and permissions, such as operators |
| `keys` | Identity key |
| `worlds` | World |

> **Warning:** `docker compose down -v` deletes all of them.

## Contributing

- Write pull request titles in English, following [Conventional Commits](https://www.conventionalcommits.org/), for example `fix: correct the volume path`.
- Build the image and start the server before opening a pull request, because CI does not.

The reasons behind the design are in the [decision records](docs/en/adr).

## License

The files in this repository are available under the [MIT License](LICENSE).
It does not cover the Minecraft server software, which is downloaded at build time.
