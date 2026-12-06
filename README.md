# NixOS homelab: HP Victus 16

A headless NixOS server built from a flake. **NixOS manages the host. Rootless
Podman runs the apps.** This is the `homelab` branch; `main` is the desktop config.

## What's here

```text
flake.nix                      # inputs (nixos-26.05 + unstable) → nixosConfigurations.victus
hosts/victus/
  default.nix                  # hostname, stateVersion
  hardware-configuration.nix   # PLACEHOLDER: generated on the machine
nixos/
  configuration.nix            # imports + nix settings
  boot.nix                     # systemd-boot, LTS kernel, zram
  laptop-server.nix            # lid closed = keep running, never sleep
  locale.nix                   # timezone, locale
  users.nix                    # user rahul, SSH public key, linger
  networking.nix               # NetworkManager, firewall (nothing open)
  ssh.nix                      # key-only SSH, fail2ban
  tailscale.nix                # Tailscale + ports open only on tailscale0
  podman.nix                   # rootless Podman, docker CLI alias, compose
  nvidia.nix                   # GTX 1650 + CDI for containers (off by default)
  monitoring.nix               # smartd, journald limits, health tools
  packages.nix                 # CLI tools
  maintenance.nix              # weekly GC + store optimise
containers/                    # compose stacks (added later)
```

Not done yet, on purpose: storage/HDD mounts, app stacks, backups, secrets (sops-nix).

## Security model

| Layer | Setting |
|---|---|
| Internet | Nothing exposed. No port forwarding, no tunnels. |
| LAN | Only SSH (22), key-only, until Tailscale works. Then closed. |
| Tailnet | SSH + each service port, listed in `nixos/tailscale.nix`. |
| SSH | No passwords, no root login, only `rahul`. fail2ban on. |
| Containers | Rootless Podman. No Docker/Podman socket given to apps. |
| Secrets | Never in Git. Passwords set with `passwd`, Tailscale login in `/var/lib/tailscale`. |

---

## Install

### 1. Install NixOS (minimal ISO)

Boot the **NixOS 26.05 minimal ISO** and install as usual (graphical or manual).
Erase only the internal SSD (check with `lsblk -o NAME,SIZE,MODEL,TRAN`;
the internal one is `nvme`, the HDDs are `usb`). **Unplug the USB HDDs during install.**

Suggested SSD layout: 1GB EFI (vfat) + the rest ext4 for `/`. No swap partition is
needed (zram is configured).

Give the installed system a password for `rahul` (or `root`), reboot, and log in at the keyboard.

### 2. Get this repo onto the server

```bash
nix-shell -p git
git clone -b homelab https://github.com/rahulbabu7/nixos.git ~/nixos
cd ~/nixos
```

### 3. Fill in the two machine-specific things

```bash
# a) Real hardware config (the partition UUIDs from step 1)
sudo nixos-generate-config --show-hardware-config > hosts/victus/hardware-configuration.nix

# b) stateVersion: copy the value from the installer's file
grep stateVersion /etc/nixos/configuration.nix   # put it in hosts/victus/default.nix
```

c) Put your MacBook's public key in `nixos/users.nix`. On the Mac, print it with:
`cat ~/.ssh/id_ed25519.pub` (make one first with `ssh-keygen -t ed25519` if needed).

The build refuses to run while the hardware file is still the placeholder or the
key list is empty. That way you can't lock yourself out.

### 4. Build and switch

```bash
cd ~/nixos
nix --extra-experimental-features 'nix-command flakes' flake lock   # creates flake.lock
sudo nixos-rebuild build  --flake .#victus   # build only: catches errors
sudo nixos-rebuild switch --flake .#victus
sudo passwd rahul                             # if you didn't set it at install
git add -A && git commit -m "victus: hardware config + flake.lock"
```

Reboot once, to check it comes up on its own: `sudo reboot`.

### 5. Verify

| Check | Command | Expect |
|---|---|---|
| SSH key login (from Mac) | `ssh rahul@<lan-ip>` | logs in, no password prompt |
| Passwords refused | `ssh -o PubkeyAuthentication=no rahul@<lan-ip>` | `Permission denied (publickey)` |
| Firewall | `sudo nft list ruleset \| less` | only 22 + Tailscale UDP open |
| Lid | close lid, `ping` from Mac | still answers |
| Podman | `podman run --rm docker.io/library/hello-world` | "Hello from Docker!" |
| Rootless | `podman info \| grep rootless` | `rootless: true` |
| SMART | `sudo smartctl -H /dev/nvme0n1` | `PASSED` |
| Services failed | `systemctl --failed` | 0 units |

### 6. Tailscale

```bash
sudo tailscale up          # open the printed URL, log in
tailscale ip -4            # 100.x.y.z
tailscale status
```

Install Tailscale on the MacBook, S23 and Xiaomi Pad with the same account, then
from the Mac: `ssh rahul@victus` (MagicDNS name).

Once that works, close SSH to the LAN: in `nixos/ssh.nix` set `openFirewall = false;`,
then rebuild. SSH stays open on `tailscale0`. **Test `ssh rahul@victus` over Tailscale
before you log out.**

You can also turn off key expiry for this machine in the Tailscale admin console, so
the server doesn't drop off the tailnet after 180 days.

### 7. NVIDIA (when the base is stable)

Uncomment `./nvidia.nix` in `nixos/configuration.nix`, then:

```bash
sudo nixos-rebuild switch --flake .#victus && sudo reboot
nvidia-smi                                                        # GTX 1650 listed
podman run --rm --device nvidia.com/gpu=all docker.io/library/ubuntu nvidia-smi   # GPU inside a container
```

If `nvidia-smi` fails: try `open = false;` in `nvidia.nix`. If boot breaks: choose the
previous generation in the boot menu.

---

## Daily operations

```bash
# Change config → test → apply
sudo nixos-rebuild build  --flake ~/nixos#victus
sudo nixos-rebuild switch --flake ~/nixos#victus
# Or apply only until the next reboot (safe for risky changes):
sudo nixos-rebuild test   --flake ~/nixos#victus

# Update packages
cd ~/nixos && nix flake update
sudo nixos-rebuild build --flake .#victus && nvd diff /run/current-system result
sudo nixos-rebuild switch --flake .#victus
git commit -am "flake update"

# Roll back
sudo nixos-rebuild switch --rollback     # or pick an older entry in the boot menu
nixos-rebuild list-generations

# Health
systemctl --failed
journalctl -p err -b
btop
sudo smartctl -a /dev/nvme0n1
sensors
```

You can also rebuild from the MacBook, with no checkout on the server:
`nixos-rebuild switch --flake .#victus --target-host rahul@victus --use-remote-sudo`
(this needs Nix on the Mac).
