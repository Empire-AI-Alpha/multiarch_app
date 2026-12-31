#!/bin/bash -l
#SBATCH --job-name=build-multiarch_app
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --mem=64G
#SBATCH --time=01:00:00
#SBATCH --output=logs/%x-%j.out

# On grace, this module has to be loaded before apptainer is available
if [[ "$SLURM_JOB_PARTITION" == "grace" || "$SLURM_JOB_PARTITION" == "hopper" ]]; then
    module load module-releases/2026b
fi
module load apptainer
set -euo pipefail
cd "$SLURM_SUBMIT_DIR"

arch=$(uname -m)                              # x86_64 or aarch64
image="images/multiarch_app_${arch}.sif"
partial="images/.multiarch_app_${arch}.${SLURM_JOB_ID}.sif"

echo "Node: $(hostname)   Architecture: $arch   $(apptainer --version)"

# Build on the node's own disk, and clean up however the job ends
workdir=$(mktemp -d "/tmp/${USER}-build-XXXXXX")
cleanup() {
    chmod -R u+rwX "$workdir" 2>/dev/null || true
    rm -rf "$workdir" "$partial"
}
trap cleanup EXIT
mkdir "$workdir/tmp" "$workdir/cache"
export APPTAINER_TMPDIR="$workdir/tmp"
export APPTAINER_CACHEDIR="$workdir/cache"

# This also runs %test. The old image is only replaced if everything succeeds.
apptainer build "$partial" multiarch_app.def
mv -f "$partial" "$image"

echo "Finished: $image"
