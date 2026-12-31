# multiarch_app

An example project that builds a container image for both x86_64 and ARM
(aarch64), then picks the right one when a job runs. It works on Alpha and Beta,
with either Apptainer or enroot. The example image is NVIDIA's PyTorch image with
PyTorch Lightning added.

**For a full tutorial, see
[Building Containers for Both Alpha and Beta](https://empireai.freshdesk.com/support/solutions/articles/157000379424)
on the Empire AI support site.**

## Quick start

You only need one of the two tools. Replace `your_account` with your project
account.

1. Build both images, from an Alpha login node:

   ```bash
   ./submit_builds.sh --account=your_account          # Apptainer
   ./submit_enroot_builds.sh --account=your_account   # enroot
   ```

2. When the builds finish, test the images on a GPU. For enroot, use
   `run_enroot.sbatch` instead of `run.sbatch`.

   ```bash
   # From Alpha
   sbatch --account=your_account --partition=alpha --qos=standard run.sbatch

   # From Beta
   sbatch --account=your_account --partition=beta_test --qos=test run.sbatch
   ```

Images are saved in `images/` and job output in `logs/`.

## Files

| File | Purpose |
|---|---|
| `multiarch_app.def` | Apptainer: what goes in the image |
| `submit_builds.sh` | Apptainer: submits `build.sbatch` to the `cpu` (x86_64) and `grace` (ARM) partitions |
| `build.sbatch` | Apptainer: builds `images/multiarch_app_<arch>.sif` for the node it runs on |
| `run.sbatch` | Apptainer: picks the image for the node it runs on and runs `check_gpu.py` |
| `customize.sh` | enroot: the changes to make to the base image |
| `submit_enroot_builds.sh` | enroot: submits `build_enroot.sbatch` to `cpu` and `grace` |
| `build_enroot.sbatch` | enroot: builds `images/multiarch_app_<arch>.sqsh` for the node it runs on |
| `run_enroot.sbatch` | enroot: picks the image for the node it runs on and runs `check_gpu.py` |
| `check_gpu.py` | Prints the architecture and GPU, then runs a small GPU calculation |

## Using it for your own software

1. Put your install commands in `multiarch_app.def` (Apptainer) or `customize.sh`
   (enroot). To change the base image, edit the `From:` line in
   `multiarch_app.def` or the `enroot import` line in `build_enroot.sbatch`.
   Choose one that is published for both architectures.
2. Update the test at the end of that file to check your own software.
3. Replace the last line of `run.sbatch` or `run_enroot.sbatch` with your own
   command.
