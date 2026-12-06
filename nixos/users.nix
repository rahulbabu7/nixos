{ ... }:

{
  users.users.rahul = {
    isNormalUser = true;
    description = "rahul";
    extraGroups = [ "wheel" "networkmanager" "video" "render" ];

    # Keeps your rootless Podman containers running after you log out,
    # and starts them at boot.
    linger = true;
  };

  # The login password is set with `passwd` on the machine and never stored
  # in Git. It is used for SSH login and for sudo. Pick a strong one.
  security.sudo.wheelNeedsPassword = true;
  # Only members of wheel can even run the sudo binary.
  security.sudo.execWheelOnly = true;
}
