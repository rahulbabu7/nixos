{ config, ... }:

{
  users.users.rahul = {
    isNormalUser = true;
    description = "rahul";
    extraGroups = [ "wheel" "networkmanager" "video" "render" ];

    # Public keys only (safe to commit). Paste the contents of
    # ~/.ssh/id_ed25519.pub from your MacBook here.
    openssh.authorizedKeys.keys = [
      # "ssh-ed25519 AAAA... rahul@macbook"
    ];

    # Keeps your rootless Podman containers running after you log out,
    # and starts them at boot.
    linger = true;
  };

  # The login password is set with `passwd` on the machine and never stored
  # in Git. sudo still asks for it.
  security.sudo.wheelNeedsPassword = true;

  # Password SSH login is off (see ssh.nix), so with no key here you could
  # only log in at the keyboard. Refuse to build in that state.
  assertions = [
    {
      assertion = config.users.users.rahul.openssh.authorizedKeys.keys != [ ];
      message = "Add your MacBook's SSH public key to users.users.rahul.openssh.authorizedKeys.keys in nixos/users.nix before building.";
    }
  ];
}
