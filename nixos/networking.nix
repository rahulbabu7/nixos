{ ... }:

{
  # NetworkManager handles both Ethernet and Wi-Fi.
  # Wi-Fi from the console: `nmtui`.
  networking.networkmanager.enable = true;

  networking.firewall = {
    enable = true;
    # Nothing is open to the LAN by default. SSH opens its own port
    # (ssh.nix). Ports for services go on the Tailscale interface only
    # (tailscale.nix), so they're never reachable from the LAN or internet.
    allowedTCPPorts = [ ];
    allowedUDPPorts = [ ];
    # Log refused connections: `journalctl -k | grep refused`.
    logRefusedConnections = true;
  };
}
