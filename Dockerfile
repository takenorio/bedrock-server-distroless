FROM debian:trixie-slim AS builder

WORKDIR /work

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# The download fails with the default User-Agent of curl
ARG USER_AGENT='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36'
# The official download page gets its links from this undocumented API
ARG DOWNLOAD_API='https://net-secondary.web.minecraft-services.net/api/v1.0/download/links'
ARG DOWNLOAD_TYPE='serverBedrockLinux'

RUN apt-get -qq update \
    && DEBIAN_FRONTEND=noninteractive apt-get -qq install -y --no-install-recommends \
        ca-certificates=* \
        curl=8.14.1-* \
        jq=1.7.1-* \
        unzip=6.0-* \
    && curl -fsSL "$DOWNLOAD_API" \
        | jq -er --arg type "$DOWNLOAD_TYPE" \
            '.result.links[] | select(.downloadType == $type) | .downloadUrl' \
        | xargs curl -fsSL -A "$USER_AGENT" -o bedrock-server.zip \
    && unzip -q bedrock-server.zip -d bedrock \
    && chmod +x bedrock/bedrock_server \
    && mkdir lib lib64 bedrock/access bedrock/keys bedrock/worlds \
    # A volume can only be mounted on a directory, but the server reads and writes these files
    # next to its executable. Keep them in a directory of their own and link to them.
    && mv bedrock/allowlist.json bedrock/permissions.json bedrock/access \
    && ln -s access/allowlist.json access/permissions.json bedrock \
    # Copy only the shared libraries that the server needs, because the final image has none.
    # ldd prints "libm.so.6 => /lib/x86_64-linux-gnu/libm.so.6 (0x...)", and grep extracts the path.
    && ldd bedrock/bedrock_server > ldd.txt \
    # ldd succeeds even if a library is missing, so stop the build here
    && ! grep 'not found' ldd.txt \
    && grep -oP '(?<= => )\S+?(?= \()' ldd.txt \
        | xargs -I{} cp {} lib \
    # ldd prints the dynamic loader without "=>", so grep does not match it
    && cp /lib64/ld-linux-x86-64.so.2 lib64


FROM gcr.io/distroless/static-debian13:nonroot

WORKDIR /opt/bedrock

COPY --from=builder --chown=nonroot:nonroot /work/bedrock/ /opt/bedrock
COPY --from=builder /work/lib/ /lib
COPY --from=builder /work/lib64/ /lib64

USER 65532

EXPOSE 19132/tcp
EXPOSE 19132/udp

ENTRYPOINT ["/opt/bedrock/bedrock_server"]
