import platform
import torch

print("Architecture:", platform.machine())
print("PyTorch:", torch.__version__)

if not torch.cuda.is_available():
    raise SystemExit("No usable GPU found")

print("GPU:", torch.cuda.get_device_name(0))
x = torch.rand(2000, 2000, device="cuda")
print("Test calculation:", (x @ x).sum().item())
