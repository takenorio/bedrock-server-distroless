# 0006. Store the allowlist and permissions in a volume

English | [日本語](../../ja/adr/0006-store-allowlist-and-permissions-in-a-volume.md)

- Status: Accepted
- Date: 2027-01-01

Supersedes [0003](0003-configure-with-mounted-files.md).

## Context

0003 mounted `server.properties`, `allowlist.json`, and `permissions.json` from the host. However, only `server.properties` has to be edited by hand. The server writes to the two JSON files itself when the allowlist or the operators are changed in the console, so they are closer to the world than to settings.

Mounting them from the host also made users create them before the first start and, on Linux, give the server write access.

A named volume is mounted on a directory, but the server reads the JSON files from its own directory, next to the executable.

## Decision

Run the server directly. Mount only `server.properties` from the host, and keep everything that the server writes in named volumes.

- Keep the JSON files in the volume `access`, mounted on `/opt/bedrock/access`. The image has symbolic links to them in `/opt/bedrock`. Docker copies the official, empty files from the image into a new volume.
- Keep the world and the identity key in the volumes `worlds` and `keys`.
- Mount `server.properties` read-only. If it is missing, stop with an error, because Docker would otherwise create a directory with its name.
- Provide `setup.sh`, which creates a template of `server.properties` in `config/` on the host. It takes no input and never overwrites the file.
- Put every property from the official `server.properties` in the template, with the official values. Link to the official reference instead of copying the descriptions.
- Exclude the files in `config/` in `.gitignore`, because they hold personal settings. Only `config/.keep` is in the repository, so that the directory exists after cloning.

Alternatives considered:

- Mounting a volume on all of `/opt/bedrock` needs no links. However, the volume would also keep the old server after an update.
- Mounting single files from a volume with `subpath` needs no links either. However, the files must already exist in the volume, so the first start would need an extra step.
- An entrypoint program could create the files from environment variables, and could also turn Docker's stop signal into a clean shutdown. However, it would be one more program to maintain.

## Consequences

- **The server does not shut down cleanly on Docker's stop signal.** Users must run `stop` in the console. `docker compose stop`, `down`, and `restart` kill the server.
- The restart policy is `on-failure`. With `unless-stopped`, the server would start again after `stop`.
- Users must run `setup.sh` and edit `server.properties` before the first start, and add players in the console after it.
- The JSON files cannot be edited directly on the host. Users change them in the console, or copy them with `docker compose cp`.
- `docker compose down -v` also deletes the allowlist and the permissions.
- The links work only while the server writes to the files in place. If a new version replaces them instead, changes are lost when the container is replaced.
- Properties change between server versions, so the template must be updated by hand. It is based on version 1.26.71.1.
