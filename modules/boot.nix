# /etc/nixos/modules/boot.nix
{ config, pkgs, lib, ... }:
{
  boot.loader.systemd-boot.enable = lib.mkForce false ;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
  };
  environment.systemPackages = with pkgs; [
    sbctl
  ];
  # linuxPackages_latest broke nvidia-open (595.71.05 fails to build
  # against kernel 7.2.1 headers) — use the default/stable series instead.
  boot.kernelPackages = pkgs.linuxPackages;

  # Set Wi-Fi regulatory domain (was stuck at world/"00", which blocks
  # active transmission/beaconing for P2P Group Owner mode - used by
  # Wi-Fi Direct/Miracast - on most 5GHz channels and 2.4GHz ch 12/14).
  boot.kernelParams = [ "cfg80211.ieee80211_regdom=IN" ];




  systemd.services.usb-wakeup-keyboard = {
    description = "Enable USB wakeup for Firefly Keyboard and its hub chain";
    wantedBy = [ "multi-user.target" ];
    after = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      for dev in 1-1 1-1.2 1-1.2.4; do
        if [ -e /sys/bus/usb/devices/$dev/power/wakeup ]; then
          echo enabled > /sys/bus/usb/devices/$dev/power/wakeup
        fi
      done
    '';
  };
}
