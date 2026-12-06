# Host health. Dashboards (Homepage, Uptime Kuma) come later as containers.
{ pkgs, ... }:

{
  # SMART disk health monitoring. With no device list it watches every disk
  # it can detect, the internal NVMe included. Per-disk rules for the USB
  # HDDs get added once the storage layout is decided.
  services.smartd = {
    enable = true;
    autodetect = true;
    notifications.wall.enable = true; # warnings show in your SSH session
  };

  # Keep logs on the SSD from growing without limit.
  services.journald.extraConfig = ''
    SystemMaxUse=1G
    MaxRetentionSec=1month
  '';

  environment.systemPackages = with pkgs; [
    smartmontools # smartctl -a /dev/nvme0n1
    lm_sensors # sensors: CPU / NVMe temperatures
    btop # CPU, RAM, disk, network at a glance
    iotop # which process is hitting the disk
    nvme-cli # nvme smart-log /dev/nvme0n1
    pciutils # lspci
    usbutils # lsusb
    sysstat # iostat, mpstat
  ];
}
