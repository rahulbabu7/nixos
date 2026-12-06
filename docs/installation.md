# Installation

From a blank SSD to the homelab config running. You do this at the laptop's
keyboard; after step 4 you can work over SSH.

## 1. Make the install USB

Download the **NixOS 26.05 minimal ISO** from <https://nixos.org/download> and
write it to a USB stick (`dd`, Balena Etcher, or Ventoy).

If the download page only offers a newer release (e.g. 26.11), use it and change
`26.05` to the new version in:
- `flake.nix` (`nixos-26.05`)
- `hosts/victus/default.nix` (`system.stateVersion`), or use the value from step 3

## 2. Install NixOS

1. **Unplug all USB HDDs.** Nothing on the install path should be able to touch them.
2. Boot from the USB (HP Victus: press `F9` at power-on for the boot menu).
3. Identify the internal SSD. It's the one with `TRAN` = `nvme`:
   ```bash
   lsblk -o NAME,SIZE,MODEL,TRAN
   ```
4. Install onto that disk only. Suggested layout:

   | Partition | Size | Type | Mount |
   |---|---|---|---|
   | EFI | 1GB | vfat | `/boot` |
   | root | rest | ext4 | `/` |

   No swap partition: zram swap in RAM is configured.
5. Create user `rahul` with a **strong** password (it's also the SSH password).
6. Reboot into the installed system and log in at the keyboard.

Without a cable, connect Wi-Fi with `nmtui`.

## 3. Get the config and fill in the machine-specific parts

```bash
nix-shell -p git
git clone -b homelab https://github.com/rahulbabu7/nixos.git ~/nixos
cd ~/nixos

# a) Real hardware config: the UUIDs of the partitions from step 2
sudo nixos-generate-config --show-hardware-config > hosts/victus/hardware-configuration.nix

# b) stateVersion: copy this value into hosts/victus/default.nix
grep stateVersion /etc/nixos/configuration.nix
```

The build refuses to run while `hardware-configuration.nix` is still the
placeholder. That way a config with the wrong disks can never be activated.

## 4. Build and switch

```bash
cd ~/nixos
nix --extra-experimental-features 'nix-command flakes' flake lock   # creates flake.lock
git add -A          # flakes only see files Git tracks
sudo nixos-rebuild build  --flake .#victus    # build only: catches errors first
sudo nixos-rebuild switch --flake .#victus
git commit -m "victus: hardware config + flake.lock"
sudo reboot
```

After the reboot, flakes are enabled system-wide; the `--extra-experimental-features`
flag is no longer needed.

**If `build` fails:** nothing has changed on the system. Read the error (it
names the file and option), fix it, `git add -A`, and build again.

Next: [post-install.md](post-install.md).
