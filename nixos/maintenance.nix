{ ... }:

{
  nix.gc = {
    automatic = true;
    dates = "weekly";
    # Old generations stay bootable for 30 days, which is your rollback window.
    options = "--delete-older-than 30d";
  };

  nix.optimise = {
    automatic = true;
    dates = [ "weekly" ];
  };

  # Updates are done by hand (see README) rather than with
  # system.autoUpgrade, so nothing changes on the server while you're
  # not watching.
}
