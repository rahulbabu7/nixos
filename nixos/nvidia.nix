# NVIDIA GTX 1650 (Turing, TU117) for compute: CUDA, llama.cpp,
# PyTorch, Jellyfin transcoding. No display runs on it: this is a headless
# box, and the laptop panel is wired to the AMD iGPU.
#
# Not imported by default: enable it in configuration.nix once the base
# system works. Check it with:
#   nvidia-smi
#   podman run --rm --device nvidia.com/gpu=all ubuntu nvidia-smi
{ config, ... }:

{
  # NixOS only sets up the NVIDIA driver when it appears here, even with no
  # graphical session (X is not enabled).
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.graphics.enable = true;

  hardware.nvidia = {
    package = config.boot.kernelPackages.nvidiaPackages.stable;

    # Turing (GTX 16xx) is supported by NVIDIA's open kernel module, which
    # NVIDIA now recommends for this generation. If nvidia-smi fails, set
    # this to false to try the proprietary module.
    open = true;

    modesetting.enable = true;

    # Keeps the driver loaded with no display attached, so the first CUDA
    # call doesn't wait for GPU init, and nvidia-smi always answers.
    nvidiaPersistenced = true;

    # GUI settings tool: of no use on a headless server.
    nvidiaSettings = false;

    # Suspend is disabled on this machine (laptop-server.nix).
    powerManagement.enable = false;
  };

  # Writes a CDI spec (/var/run/cdi/nvidia-container-toolkit.json) so Podman
  # can hand the GPU to a container with `--device nvidia.com/gpu=all`.
  hardware.nvidia-container-toolkit.enable = true;
}
