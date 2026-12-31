#!/bin/sh

set -eu

cd "$(dirname "$0")"

create() {
  if [ -e "$1" ]; then
    echo "skipped: $1 already exists"
  else
    cat > "$1"
    echo "created: $1"
  fi
}

create config/server.properties << 'EOM'
# See the official reference for descriptions and allowed values:
# https://learn.microsoft.com/minecraft/creator/documents/bedrockserver/server-properties

server-name=Dedicated Server
gamemode=survival
force-gamemode=false
difficulty=easy
allow-cheats=false
max-players=10
online-mode=true
allow-list=true
server-port=19132
# server-ip=
# server-public-ip=
# server-udp-ports=
enable-lan-visibility=true
view-distance=32
tick-distance=4
server-performance-warning-threshold-ms=125
server-performance-warning-cooldown-minutes=2
persistent-ticking-area-max-count=10
persistent-ticking-area-max-chunks=100
transient-ticking-area-max-chunks=300
player-idle-timeout=30
# allow-player-joining=true
max-threads=8
level-name=Bedrock level
level-seed=
default-player-permission-level=member
texturepack-required=false
content-log-file-enabled=false
content-log-console-output-enabled=false
content-log-level=info
compression-threshold=1
compression-algorithm=zlib
server-authoritative-movement-strict=false
server-authoritative-dismount-strict=false
server-authoritative-entity-interactions-strict=false
server-authoritative-entity-attack-request-validation=disabled
server-authoritative-entity-attack-range-validation=disabled
server-authoritative-entity-attack-range-tolerance=0.5
player-position-acceptance-threshold=0.5
player-movement-action-direction-threshold=0.85
server-authoritative-block-breaking-pick-range-scalar=1.5
chat-restriction=None
disable-player-interaction=false
client-side-chunk-generation-enabled=true
block-network-ids-are-hashes=true
disable-persona=false
disable-custom-skins=false
server-build-radius-ratio=Disabled
allow-outbound-script-debugging=false
allow-inbound-script-debugging=false
#force-inbound-debug-port=19144
#script-debugger-listen-address=127.0.0.1
script-debugger-auto-attach=disabled
#script-debugger-auto-attach-connect-address=localhost:19144
#script-debugger-auto-attach-timeout=0
#script-debugger-passcode=
#script-watchdog-enable=true
#script-watchdog-enable-exception-handling=true
#script-watchdog-enable-shutdown=true
#script-watchdog-hang-exception=true
#script-watchdog-hang-threshold=10000
#script-watchdog-spike-threshold=100
#script-watchdog-slow-threshold=10
#script-watchdog-memory-warning=100
#script-watchdog-memory-limit=250
#diagnostics-capture-auto-start=false
#diagnostics-capture-max-files=5
#diagnostics-capture-max-file-size=2097152
#disable-client-vibrant-visuals=true
#sentry-rate-limit-window=60
#sentry-max-events-per-window=10
#enable-profiler=true
#enable-editor-network-metrics=true
#convert-world-to-editor-project=false
EOM

create config/allowlist.json << 'EOM'
[
  { "ignoresPlayerLimit": false, "name": "<gamertag>" }
]
EOM

create config/permissions.json << 'EOM'
[]
EOM
