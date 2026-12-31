#!/bin/bash -l
#SBATCH --job-name=build-multiarch_app-enroot
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --mem=64G
#SBATCH --time=01:00:00
#SBATCH --output=logs/%x-%j.out

set -euo pipefail
cd "$SLURM_SUBMIT_DIR"

arch=$(uname -m)                              # x86_64 or aarch64
image="images/multiarch_app_${arch}.sqsh"
partial="images/.multiarch_app_${arch}.${SLURM_JOB_ID}.sqsh"

echo "Node: $(hostname)   Architecture: $arch   enroot $(enroot version)"

# Keep enroot's files on the node's own disk, and clean up however the job ends
workdir=$(mktemp -d "/tmp/${USER}-enroot-XXXXXX")
cleanup() {
    chmod -R u+rwX "$workdir" 2>/dev/null || true
    rm -rf "$workdir" "$partial"
}
trap cleanup EXIT
mkdir "$workdir"/{data,cache,run,tmp}
export ENROOT_DATA_PATH="$workdir/data"
export ENROOT_CACHE_PATH="$workdir/cache"
export ENROOT_RUNTIME_PATH="$workdir/run"
export ENROOT_TEMP_PATH="$workdir/tmp"
export ENROOT_MOUNT_HOME=no

# The build nodes have no GPUs, so turn off enroot's GPU setup
export NVIDIA_VISIBLE_DEVICES=void

# Download the base image, unpack it, change it, and save the result
enroot import --output "$workdir/base.sqsh" docker://nvcr.io#nvidia/pytorch:26.10-py3
enroot create --name multiarch_app "$workdir/base.sqsh"
rm "$workdir/base.sqsh"
enroot start --root --rw --mount "$PWD:/work:none:x-create=dir,bind,rw" multiarch_app bash /work/customize.sh
enroot export --output "$partial" multiarch_app
mv -f "$partial" "$image"

echo "Finished: $image"
