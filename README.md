# NixOS homelab: HP Victus 16

A headless NixOS server built from a flake. **NixOS manages the host. Rootless
Podman runs the apps.** This is the `homelab` branch; `main` is the desktop config.

## Docs

| Doc | What's in it |
|---|---|
| [docs/installation.md](docs/installation.md) | Blank SSD → this config running |
| [docs/post-install.md](docs/post-install.md) | Verify, NVIDIA check, Tailscale, close SSH to LAN |
| [docs/operations.md](docs/operations.md) | Rebuild, update, roll back, health checks, troubleshooting |
| [docs/security.md](docs/security.md) | Security model, decisions, where secrets live |
| [docs/containers.md](docs/containers.md) | How app stacks will be added (planned) |

## Layout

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
  users.nix                    # user rahul, sudo, linger
  networking.nix               # NetworkManager, firewall (nothing open)
  ssh.nix                      # password SSH (no root), fail2ban
  tailscale.nix                # Tailscale + ports open only on tailscale0
  podman.nix                   # rootless Podman, docker CLI alias, compose
  nvidia.nix                   # GTX 1650 + GPU access for containers
  monitoring.nix               # smartd, journald limits, health tools
  packages.nix                 # CLI tools
  maintenance.nix              # weekly GC + store optimise
docs/                          # guides (above)
```

## Quick reference

```bash
sudo nixos-rebuild switch --flake ~/nixos#victus   # apply config
sudo nixos-rebuild switch --rollback               # undo last change
cd ~/nixos && nix flake update                     # update packages
```

## Status

Done: base system, SSH, Tailscale, firewall, Podman, NVIDIA, SMART monitoring.

Not yet: storage/HDD mounts, app stacks, backups, sops-nix.
