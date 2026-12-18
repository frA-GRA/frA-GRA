#!/bin/sh
# Plays or tears down this example's pods with `podman kube play`.
#
# Prerequisites: ./build.sh (builds cosmos-oms, rcal_radio_bridge, and seeds
# the rcal-configs volume) and ../build_common.sh (ardupilot_sitl,
# rcal_ardupilot) have already been run, and the cosmos-project submodule is
# checked out (git submodule update --init ../../cosmos-project).
#
# Usage:
#   ./run.sh          # play all pods
#   ./run.sh --down   # tear all pods down
#   ./run.sh --clean  # tear down and wipe all networks and volumes
#
# The cosmos-plugins directory must exist with proper permissions for the
# initContainer to create plugin volumes. This is set up below.
#
# Network topology (declared via io.podman.annotations.network in pod.yaml):
#   quad-1-net  : quad-1 system, DDS domain 1. sitl + rcal-ardupilot-quad1
#                 share one pod (localhost MAVLink). radio-bridge-quad1 runs
#                 in its own pod on this network so its DDS participant does
#                 not share a network namespace (and therefore a
#                 SO_REUSEPORT-bound 0.0.0.0:7650 discovery socket) with
#                 rcal-ardupilot's participant — that split was dropping
#                 SPDP/SEDP discovery and preventing any DATA from reaching
#                 the reader.
#   quad-2-net  : quad-2 system, DDS domain 2 (same split).
#   radio-net   : shared cross-system ENet radio link. Each radio-bridge is
#                 on both its system's network (DDS) and radio-net
#                 (ENet relay to radio-bridge-gcs1).
#
# gcs-1 pod: cosmos containers + cosmos-oms/oms_ingest on radio-net.
# radio-bridge-gcs1 pod: radio-bridge-gcs1 alone on radio-net.
# radio-bridge-quad1/quad2: on their system's network AND radio-net.
#
# All pod specs live in pod.yaml (one file). run.sh creates the three
# networks and runs `podman kube play pod.yaml`; each pod joins its declared
# network(s) via io.podman.annotations.network.
set -eu
cd "$(dirname "$0")"

cleanup_networks() {
    podman network rm -f quad-1-net quad-2-net radio-net >/dev/null 2>&1 || true
}
cleanup_volumes() {
    podman volume rm -f rcal-configs quad1-sitl-data quad2-sitl-data \
        openc3-object-v openc3-tsdb-tmp-v openc3-tsdb-v openc3-redis-v \
        openc3-redis-ephemeral-v openc3-gems-v openc3-cmd-tlm-api-tmp-v \
        openc3-script-runner-api-tmp-v openc3-operator-tmp-v \
        openc3-init-tmp-v >/dev/null 2>&1 || true
}

if [ "${1:-}" = "--clean" ]; then
    podman kube play pod.yaml --down >/dev/null 2>&1 || true
    cleanup_networks
    cleanup_volumes
    echo "All networks and volumes removed."
    exit 0
fi

if [ "${1:-}" = "--down" ]; then
    podman kube play pod.yaml --down
    exit 0
fi

podman volume exists rcal-configs || podman volume create rcal-configs

# Ensure the plugins directory exists with proper permissions for the
# initContainer to create plugin volumes. The pod.yaml uses hostPath pointing
# to ../../cosmos-project/plugins, so we need to ensure the DEFAULT subdirectory
# exists there.
mkdir -p ../../cosmos-project/plugins/DEFAULT
chmod 777 ../../cosmos-project/plugins/DEFAULT

podman run --rm -v rcal-configs:/config -v "$(cd .. && pwd)":/src:ro,z \
  docker.io/library/debian:bookworm-slim cp -r /src/. /config/

podman network exists quad-1-net || podman network create quad-1-net
podman network exists quad-2-net || podman network create quad-2-net
podman network exists radio-net || podman network create radio-net

# Play all pods from pod.yaml; each pod joins its declared network(s) via
# io.podman.annotations.network.
podman kube play pod.yaml ||
    { echo "ERROR: failed to play pod.yaml" >&2; exit 1; }

# Wait for COSMOS to finish initializing (traefik answers on localhost:2900).
URL=http://localhost:2900
for i in $(seq 1 60); do
   if curl -sf "$URL" >/dev/null 2>&1; then
       echo
       echo "System started. Open $URL in your browser."
       echo ""
       echo "=== Quick Status ==="
       podman ps --format '{{.Names}}\t{{.Status}}' 2>/dev/null || echo "No pods found"
       echo ""
       exit 0
   fi
   echo -n "."
   sleep 2
done

echo
echo "ERROR: system did not start within 120 seconds ($URL unreachable)." >&2
podman ps --format '{{.Names}}\t{{.Status}}' 2>/dev/null || true
podman network ls 2>/dev/null || true
podman volume ls 2>/dev/null || true
exit 1
