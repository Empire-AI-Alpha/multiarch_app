#!/bin/bash
# Run on an Alpha login node. Extra options are passed on to sbatch.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p images logs

for partition in cpu grace; do                # cpu = x86_64, grace = aarch64
    sbatch --partition="$partition" --qos=standard --export=NONE "$@" build_enroot.sbatch
done
