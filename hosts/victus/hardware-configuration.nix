# PLACEHOLDER — replace this whole file after installing NixOS:
#
#   sudo nixos-generate-config --show-hardware-config \
#     > ~/nixos/hosts/victus/hardware-configuration.nix
#
# The real file holds the UUIDs of the partitions you create during install.
# Until it is replaced, building this flake fails on purpose, so a config
# with wrong disks can never be activated.
throw "hosts/victus/hardware-configuration.nix is still the placeholder. Generate it with: sudo nixos-generate-config --show-hardware-config > hosts/victus/hardware-configuration.nix"
