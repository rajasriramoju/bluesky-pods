#!/usr/bin/env bash
set -e
set -o xtrace

# Resolve path to script directory
parent_path=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)

# Optional override of BLUESKY_PROFILE_DIR
if [ -n "$BLUESKY_PROFILE_DIR" ]; then
    echo "BLUESKY_PROFILE_DIR is set to $BLUESKY_PROFILE_DIR"
else
    export BLUESKY_PROFILE_DIR="$parent_path/../../bluesky_config/ipython/profile_default"
fi

# Set container image and command defaults
imagename="${1:-bluesky}"
CMD="${2:-ipython3 --ipython-dir=/usr/local/share/ipython}"

# Run the container inside the pod with necessary mounts and environment
podman run --pod pod_acq-pod \
       --net acq-pod_default \
       --network-alias sneaky \
       -ti --rm \
       -v "$(pwd)":/app -w /app \
       -v "${BLUESKY_PROFILE_DIR}":/usr/local/share/ipython/profile_default \
       -v "$parent_path/../../bluesky_config/ipython/localdevs.py":/usr/local/share/ipython/localdevs.py \
       -v "$parent_path/../../bluesky_config/databroker/mad.yml":/usr/local/share/intake/mad.yml \
       -v "$parent_path/../../bluesky_config/databroker/mad-tiled.yml":/usr/etc/tiled/profiles/mad-tiled.yml \
       -v "$parent_path/../../bluesky_config/happi":/usr/local/share/happi \
       -v "$parent_path/../bluesky-adaptive":/src/bluesky-adaptive \
       -e XDG_RUNTIME_DIR=/tmp/runtime-$USER \
       -e EPICS_CA_AUTO_ADDR_LIST=YES \
       -e PYTHONPATH=/usr/local/share/ipython:/src/bluesky-adaptive \
       -e QSERVER_ZMQ_CONTROL_ADDRESS=tcp://queue_manager:60615 \
       -e QSERVER_ZMQ_INFO_ADDRESS=tcp://queue_manager:60625 \
       "$imagename" $CMD