#!/bin/bash -l
#SBATCH --job-name=run-multiarch_app-enroot
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=8
#SBATCH --time=00:20:00
#SBATCH --output=logs/%x-%j.out

set -euo pipefail
cd "$SLURM_SUBMIT_DIR"

image="images/multiarch_app_$(uname -m).sqsh"  # checked on the compute node

if [[ ! -f "$image" ]]; then
    echo "No image for $(uname -m): $image not found. Run submit_enroot_builds.sh first." >&2
    exit 1
fi

echo "Node: $(hostname)   Image: $image   enroot $(enroot version)"

# Unpack the image on the node's own disk, and clean up however the job ends
workdir=$(mktemp -d "/tmp/${USER}-enroot-XXXXXX")
cleanup() {
    chmod -R u+rwX "$workdir" 2>/dev/null || true
    rm -rf "$workdir"
}
trap cleanup EXIT
mkdir "$workdir"/{data,cache,run,tmp}
export ENROOT_DATA_PATH="$workdir/data"
export ENROOT_CACHE_PATH="$workdir/cache"
export ENROOT_RUNTIME_PATH="$workdir/run"
export ENROOT_TEMP_PATH="$workdir/tmp"
export ENROOT_MOUNT_HOME=no

enroot create --name multiarch_app "$image"
enroot start --env PYTHONNOUSERSITE=1 --mount "$PWD:/work:none:x-create=dir,bind,rw" multiarch_app python3 /work/check_gpu.py
