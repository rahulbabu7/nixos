{ pkgs, ... }:

{
  boot.loader.systemd-boot = {
    enable = true;
    # Keep enough generations to roll back, but don't fill /boot.
    configurationLimit = 15;
    # Stops anyone at the keyboard from editing the kernel command line
    # (e.g. init=/bin/sh) to get a root shell.
    editor = false;
  };
  boot.loader.efi.canTouchEfiVariables = true;

  # The default kernel is the current LTS. On a server that is the right
  # choice: the NVIDIA driver is always built and tested against it, while
  # linuxPackages_latest sometimes breaks it for a few days.
  boot.kernelPackages = pkgs.linuxPackages;

  # Compressed swap in RAM. With 16GB and containers + AI models, this
  # absorbs memory spikes far faster than disk swap.
  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  boot.tmp.cleanOnBoot = true;
}
