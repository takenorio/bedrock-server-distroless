# 0002. Copy shared libraries into a distroless static image

English | [日本語](../../ja/adr/0002-use-distroless-static-with-copied-libraries.md)

- Status: Accepted
- Date: 2027-01-01

## Context

The image should contain as few files as possible. The server is dynamically linked, so it needs glibc and `libgcc_s` at run time.

## Decision

Use `gcr.io/distroless/static-debian13:nonroot`, which has no shared libraries. In the builder stage, find the libraries that the server needs with `ldd`, and copy only those.

- Use the same Debian release in both stages.
- Install the server in `/opt/bedrock`, following the Filesystem Hierarchy Standard.
- Run as the non-root user of the base image. Write it as `USER 65532`, because Trivy and hadolint check for an explicit user.

Alternative considered:

- `cc-debian13` includes the libraries, so nothing has to be copied. However, it adds about 22 MB of files that the server does not need, such as OpenSSL and libstdc++.

## Consequences

- New library dependencies are picked up automatically if the builder stage has them. Otherwise, the build fails, and the package must be added to the builder stage. `ldd` does not find libraries loaded with `dlopen`.
- Vulnerability scanners may miss the copied libraries in the final image. Scan the builder stage to check them.
- The final image has no shell, so commands such as `docker exec ... sh` do not work.
- Both stages must move to a new Debian release together.
