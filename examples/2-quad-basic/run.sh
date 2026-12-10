#!/bin/sh
# Plays or tears down this example's pods with `podman kube play`.
#
# Prerequisites: ./build.sh (builds cosmos-oms, rcal_radio_bridge, and seeds
# the rcal-configs volume) and ../build_common.sh (ardupilot_sitl,
# rcal_ardupilot) have already been run, and the cosmos-project submodule is
# checked out (git submodule update --init ../../cosmos-project).
#
# Usage:
#   ./run.sh          # play all three pods
#   ./run.sh --down   # tear all three pods down
#
# Network topology:
#   quad-1-net  : quad-1 system, DDS domain 1 (sitl + rcal-ardupilot in one
#                 pod for localhost MAVLink; radio-bridge in its own pod).
#   quad-2-net  : quad-2 system, DDS domain 2 (same split).
#   radio-net   : shared cross-system ENet radio link; each radio-bridge pod
#                 is connected to it in addition to its system's network, so
#                 it can reach radio-bridge-gcs1.
#
# Each quad's radio-bridge is split into its own pod so its DDS domain-1/2
# participant does not share a network namespace (and therefore a
# SO_REUSEPORT-bound 0.0.0.0:7650 discovery socket) with rcal-ardupilot's
# participant — that split was dropping SPDP/SEDP discovery and preventing
# any DATA from reaching the reader.
set -eu
cd "$(dirname "$0")"

if [ "${1:-}" = "--down" ]; then
    echo "Stopping pods..."
    podman kube play gcs-1/pod.yaml --down
    podman kube play quad-2/pod.yaml --down
    podman kube play quad-1/pod.yaml --down
    exit 0
elif [ "${1:-}" = "--clean" ]; then
    echo "Deleting all networks..."
    podman network rm -f quad-1-net quad-2-net radio-net
    echo "Deleting all volumes..."
    podman volume rm -f rcal-configs quad1-sitl-data quad2-sitl-data openc3-object-v openc3-tsdb-tmp-v openc3-tsdb-v openc3-redis-v openc3-redis-ephemeral-v openc3-cmd-tlm-api-tmp-v openc3-gems-v openc3-script-runner-api-tmp-v openc3-init-tmp-v openc3-operator-tmp-v
    exit 0
fi

podman volume exists rcal-configs || podman volume create rcal-configs
podman run --rm -v rcal-configs:/config -v "$(cd .. && pwd)":/src:ro,z \
  docker.io/library/debian:bookworm-slim cp -r /src/. /config/

podman network exists quad-1-net || podman network create quad-1-net
podman network exists quad-2-net || podman network create quad-2-net
podman network exists radio-net || podman network create radio-net

# ── quad-1 ──────────────────────────────────────────────────────────────
podman kube play --network quad-1-net quad-1/pod.yaml ||
    { echo "ERROR: failed to start quad-1 pods" >&2; exit 1; }
# Connect the radio-bridge to radio-net for the ENet link to gcs-1.
podman network connect radio-net \
    "$(podman ps --filter 'name=radio-bridge-quad1' --format '{{.Names}}' | head -1)" \
    >/dev/null 2>&1 || true

# ── quad-2 ──────────────────────────────────────────────────────────────
podman kube play --network quad-2-net quad-2/pod.yaml ||
    { echo "ERROR: failed to start quad-2 pods" >&2; exit 1; }
podman network connect radio-net \
    "$(podman ps --filter 'name=radio-bridge-quad2' --format '{{.Names}}' | head -1)" \
    >/dev/null 2>&1 || true

# ── gcs-1 (cosmos stack + cosmos-oms + radio-bridge-gcs1 stay in one pod) ─
podman kube play --network radio-net gcs-1/pod.yaml ||
    { echo "ERROR: failed to start gcs-1 pod" >&2; exit 1; }

# Wait for COSMOS to finish initializing (traefik answers on localhost:2900).
URL=http://localhost:2900
for i in $(seq 1 60); do
    if curl -sf "$URL" >/dev/null 2>&1; then
        echo
        echo "System started. Open $URL in your browser."
        exit 0
    fi
    echo -n "."
    sleep 2
done

echo
echo "ERROR: system did not start within 120 seconds ($URL unreachable)." >&2
podman ps --format '{{.Names}}\t{{.Status}}' 2>/dev/null || true
exit 1
