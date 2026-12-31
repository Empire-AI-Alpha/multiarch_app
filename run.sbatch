#!/bin/bash -l
#SBATCH --job-name=run-multiarch_app
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=8
#SBATCH --time=00:10:00
#SBATCH --output=logs/%x-%j.out

module load apptainer
set -euo pipefail
cd "$SLURM_SUBMIT_DIR"

image="images/multiarch_app_$(uname -m).sif"   # checked on the compute node

if [[ ! -f "$image" ]]; then
    echo "No image for $(uname -m): $image not found. Run submit_builds.sh first." >&2
    exit 1
fi

echo "Node: $(hostname)   Image: $image"
apptainer exec --nv --bind "$PWD" --pwd "$PWD" "$image" python3 check_gpu.py
