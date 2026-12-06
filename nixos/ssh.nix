{ ... }:

{
  services.openssh = {
    enable = true;

    # Port 22 is open on every interface for now, so you can SSH in over the
    # LAN while setting up. Your router does not forward it, so it is not on
    # the internet. Once Tailscale works, set this to false: tailscale.nix
    # already opens 22 on tailscale0, and that becomes the only way in.
    openFirewall = true;

    settings = {
      # Log in with rahul's password (no SSH keys set up). The port is never
      # reachable from the internet, and fail2ban bans password guessers.
      PasswordAuthentication = true;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = [ "rahul" ];
    };
  };

  # Bans IPs that keep failing to log in. Little cost, catches LAN noise.
  services.fail2ban = {
    enable = true;
    maxretry = 5;
    ignoreIP = [ "100.64.0.0/10" ]; # Tailscale address range
  };
}
