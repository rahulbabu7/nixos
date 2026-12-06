# Operations

Everyday commands: changing the config, updating, rolling back, checking health.

## Change the config

```bash
cd ~/nixos
# edit files under nixos/ ...
git add -A                                    # new files must be tracked
sudo nixos-rebuild build  --flake .#victus    # does it build?
sudo nixos-rebuild test   --flake .#victus    # apply until next reboot (try-out)
sudo nixos-rebuild switch --flake .#victus    # apply and make it the boot default
git commit -m "what changed"
```

`test` is the safe option for risky changes (firewall, SSH, networking): if it
locks you out, a reboot brings back the previous config.

## Update (every ~2 weeks)

```bash
cd ~/nixos
nix flake update                               # new nixpkgs revision in flake.lock
nixos-rebuild build --flake .#victus           # builds ./result, no sudo needed
nvd diff /run/current-system result            # what versions change
sudo nixos-rebuild switch --flake .#victus
git commit -am "flake update"
```

The kernel or NVIDIA driver changed? Reboot: `sudo reboot`.

## Roll back

```bash
nixos-rebuild list-generations                 # see what's there
sudo nixos-rebuild switch --rollback           # back one generation
```

If the system doesn't boot, pick an older entry in the systemd-boot menu (shown
at power-on), then fix the config and rebuild. Old generations are kept for 30
days (`nixos/maintenance.nix`).

## Health

```bash
systemctl --failed                 # failed services
journalctl -p err -b               # errors since boot
journalctl -u sshd -f              # follow a service's log
btop                               # CPU, RAM, disk, network
sensors                            # CPU / NVMe temperature
nvidia-smi                         # GPU temp, VRAM, utilisation
watch -n1 nvidia-smi               # live
df -h                              # disk space
ncdu /                             # what uses the space
sudo smartctl -a /dev/nvme0n1      # SSD health
sudo fail2ban-client status sshd   # banned IPs
tailscale status                   # tailnet peers
```

## Containers

```bash
podman ps -a                       # all containers
podman logs -f <name>              # follow logs
podman stats                       # live CPU/RAM per container
podman system df                   # space used by images/volumes
podman-tui                         # terminal UI
```

## Troubleshooting

| Symptom | Look at |
|---|---|
| Can't SSH over Tailscale | `tailscale status` on both ends; `sudo systemctl status tailscaled` |
| Can't SSH at all | Log in at the keyboard; `systemctl status sshd`; `sudo fail2ban-client status sshd` (banned?) |
| Build error "file not found" | You forgot `git add` on a new file |
| Build error about an option | The option was renamed in this NixOS release; search it at <https://search.nixos.org/options> |
| Disk full | `nix-collect-garbage -d` (frees old generations), `podman system prune -a` |
| Service won't start | `journalctl -u <service> -b` |
