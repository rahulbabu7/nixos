{ config, ... }:

{
  # Join the tailnet once, by hand, after the first boot:
  #   sudo tailscale up
  # (open the link it prints and log in). The login is stored in
  # /var/lib/tailscale, not in Git.
  services.tailscale.enable = true;

  networking.firewall = {
    # Allow Tailscale's own WireGuard traffic in.
    allowedUDPPorts = [ config.services.tailscale.port ];

    # Tailscale routes traffic in ways the strict reverse-path filter drops.
    checkReversePath = "loose";

    # Ports reachable ONLY from your tailnet devices (MacBook, S23, Xiaomi Pad).
    # Add each service's port here when you deploy it.
    interfaces.tailscale0 = {
      allowedTCPPorts = [
        22 # SSH
      ];
      allowedUDPPorts = [ ];
    };
  };
}
