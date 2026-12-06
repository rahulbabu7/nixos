# Entry point for the host configuration. Each import is one concern.
{ ... }:

{
  imports = [
    ./boot.nix
    ./laptop-server.nix
    ./locale.nix
    ./users.nix
    ./networking.nix
    ./ssh.nix
    ./tailscale.nix
    ./podman.nix
    ./monitoring.nix
    ./packages.nix
    ./maintenance.nix

    # Turn this on AFTER the base system is installed and reachable over SSH.
    # If the driver ever breaks boot, pick the previous generation in the
    # systemd-boot menu.
    # ./nvidia.nix
  ];

  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    # Only root and wheel may talk to the nix daemon with elevated trust.
    trusted-users = [ "root" "@wheel" ];
  };
}
