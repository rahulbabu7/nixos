# Settings that turn a laptop into a box that stays up 24/7 with the lid shut.
{ ... }:

{
  # Closing the lid must not suspend the machine.
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };

  # Never sleep or hibernate, whatever asks for it.
  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };

  # Blank the built-in screen after 60s on the text console (saves the panel).
  boot.kernelParams = [ "consoleblank=60" ];

  # CPU frequency is left to the kernel's amd-pstate driver (its default
  # "powersave" governor still boosts under load).
  powerManagement.enable = true;

  # Keeps firmware (Wi-Fi, CPU microcode, GPU) available.
  hardware.enableRedistributableFirmware = true;
}
