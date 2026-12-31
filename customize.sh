#!/bin/bash
# Changes made to the base image. Runs inside the container, as root.
set -euo pipefail
export PYTHONNOUSERSITE=1

pip install --no-cache-dir lightning

# Test the result. If this fails, the image isn't saved.
python3 -c "import platform, torch, lightning; print(platform.machine(), torch.__version__, lightning.__version__)"
