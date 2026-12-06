# Things that belong to this one physical machine.
{ ... }:

{
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "victus";

  # Set this ONCE to the value in the /etc/nixos/configuration.nix that the
  # installer generated, then never change it. It is not "the NixOS version
  # you run"; it pins defaults for stateful data (databases, etc.).
  system.stateVersion = "26.05";
}
