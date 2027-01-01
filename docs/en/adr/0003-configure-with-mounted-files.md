# 0003. Configure the server with mounted files

English | [日本語](../../ja/adr/0003-configure-with-mounted-files.md)

- Status: Superseded by [0006](0006-store-allowlist-and-permissions-in-a-volume.md)
- Date: 2027-01-01

## Context

The server reads its settings from `server.properties`, `allowlist.json`, and `permissions.json`. It writes to the two JSON files when the allowlist or the operators are changed in the console.

The files hold personal settings, such as IP addresses and gamertags. The world and the server's identity key must also survive when the container is replaced.

## Decision

Run the server directly, and mount its own settings files from the host.

- Mount `server.properties` read-only, and the JSON files writable. If a file is missing, stop with an error, because Docker would otherwise create a directory with its name.
- Keep the world and the identity key in named volumes.
- Provide `setup.sh`, which creates templates of the three files in `config/` on the host. It takes no input and never overwrites a file.
- Put every property from the official `server.properties` in the template, with the official values. Link to the official reference instead of copying the descriptions.
- Keep the three files in `config/`, apart from the files of the repository, and exclude them in `.gitignore`. Only `config/.keep` is in the repository, so that the directory exists after cloning.

Alternative considered:

- An entrypoint program could create the files from environment variables, and could also turn Docker's stop signal into a clean shutdown. However, it would be one more program to maintain, for settings that the server can already read from files.

## Consequences

- **The server does not shut down cleanly on Docker's stop signal.** Users must run `stop` in the console. `docker compose stop`, `down`, and `restart` kill the server.
- The restart policy is `on-failure`. With `unless-stopped`, the server would start again after `stop`.
- Users must run `setup.sh` and edit the files before the first start.
- On Linux, users must give UID 65532 write access to the JSON files.
- Properties change between server versions, so the template must be updated by hand. It is based on version 1.26.71.1.
