# 0004. Build the latest server locally and do not publish the image

English | [日本語](../../ja/adr/0004-build-the-latest-server-locally.md)

- Status: Accepted
- Date: 2027-01-01

## Context

Clients usually need a server of the same version, so the server must follow the latest release.

The image contains the Minecraft server software, and redistributing it may violate the Minecraft EULA.

## Decision

Publish only the source files. Each user builds the image, and the build downloads the latest server from the official site.

- Get the download URL from the API that the official download page uses. The page builds its links with JavaScript, so they are not in its HTML.
- Send the `User-Agent` of a browser, because the download fails with the default one of curl.
- Do not provide a way to choose the version.

## Consequences

- Updating requires `docker compose build --pull --no-cache`. Without `--no-cache`, Docker may reuse the old download.
- The API is undocumented and can change without notice. CI does not detect this (see 0005).
- Builds are not reproducible, and there is no easy way to go back to an older version.
