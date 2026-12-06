# Container runtime. NixOS manages the host; the app stacks live as compose
# files under containers/ and run as rootless Podman under user rahul.
{ config, pkgs, ... }:

{
  virtualisation.containers.enable = true;

  virtualisation.podman = {
    enable = true;

    # Gives you a `docker` command that runs Podman, so the docs for each
    # app work as written. No Docker daemon is installed.
    dockerCompat = true;

    # Containers on the same compose network find each other by name
    # (e.g. sonarr reaches prowlarr at http://prowlarr:9696).
    defaultNetwork.settings.dns_enabled = true;

    # Weekly removal of unused images and stopped containers. This covers
    # root's containers only; rahul's rootless ones are pruned by the user
    # timer below.
    autoPrune = {
      enable = true;
      dates = "weekly";
      flags = [ "--all" ];
    };

    # The Podman API socket is NOT enabled: apps that ask for
    # /var/run/docker.sock would get control of every container.
  };

  # Lets rootless containers restart themselves after a reboot
  # (`podman generate systemd` / quadlet / restart policies).
  systemd.user.services.podman-restart.wantedBy = [ "default.target" ];

  # Weekly prune of unused images for rootless users (rahul). Without it,
  # old image layers pile up in ~/.local/share/containers on the SSD.
  systemd.user.services.podman-prune-rootless = {
    description = "Prune unused rootless Podman images";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${config.virtualisation.podman.package}/bin/podman system prune --all --force";
    };
  };
  systemd.user.timers.podman-prune-rootless = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "weekly";
      Persistent = true;
    };
  };

  environment.systemPackages = with pkgs; [
    podman-compose # `podman-compose up -d` in a compose folder
    dive # look inside image layers
    podman-tui # terminal UI for containers
  ];
}
