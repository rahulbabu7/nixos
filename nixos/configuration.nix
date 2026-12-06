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

    # GTX 1650 for the AI lab (CUDA, llama.cpp, PyTorch, Jellyfin).
    # If the driver ever breaks boot, pick the previous generation in the
    # systemd-boot menu, then comment this out.
    ./nvidia.nix
  ];

  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    # Only root is a trusted Nix user. A trusted user can add unsigned store
    # paths and pick binary caches, which amounts to root WITHOUT the sudo
    # password, so rahul is deliberately left out. rahul can still build
    # and use packages; system changes go through `sudo nixos-rebuild`.
    trusted-users = [ "root" ];
  };
}
