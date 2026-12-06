# Security

How the server is protected, and the decisions behind it.

## Model

| Layer | Setting | Where |
|---|---|---|
| Internet | Nothing exposed. No port forwarding, tunnels or public reverse proxy. | router |
| LAN | Only SSH (22), until Tailscale works. Then closed. | `nixos/ssh.nix` |
| Tailnet | SSH + each service port, listed explicitly. | `nixos/tailscale.nix` |
| Firewall | Deny by default; refused connections logged. | `nixos/networking.nix` |
| SSH | Password login, no root login, only user `rahul`. | `nixos/ssh.nix` |
| Brute force | fail2ban bans an IP after 5 failed logins (tailnet exempt). | `nixos/ssh.nix` |
| sudo | Needs the password; only wheel members can run it. | `nixos/users.nix` |
| Nix daemon | Only `root` is a trusted user. | `nixos/configuration.nix` |
| Boot | systemd-boot menu can't be edited (no `init=/bin/sh` root shell). | `nixos/boot.nix` |
| Containers | Rootless Podman; no Docker daemon; no API socket given to apps. Published ports still go through the firewall. | `nixos/podman.nix` |
| Secrets | Never in Git. | `.gitignore` |

## Decisions

**Password SSH instead of keys.** Chosen for simplicity. The password is the only
factor, so it must be strong. The risk is limited because SSH is never reachable
from the internet and is closed to the LAN once Tailscale works.

**No disk encryption.** Chosen so the server reboots unattended with no
passphrase prompt. Trade-off: if the laptop is stolen, the SSD can be read. To add
it later, the SSD has to be reinstalled with LUKS (optionally auto-unlocked by
the TPM via `systemd-cryptenroll`).

**`trusted-users = [ "root" ]` only.** A trusted Nix user can import unsigned
store paths and choose binary caches, which amounts to root without the sudo
password. `rahul` can still build and run packages, and system changes go
through `sudo nixos-rebuild`.

**Manual updates.** No `system.autoUpgrade`, so nothing changes while you're not
watching. Security fixes arrive only when you update (see
[operations.md](operations.md)), so update about every 2 weeks.

**No container API socket.** Apps that ask for `/var/run/docker.sock` (some
dashboards, Watchtower) would control every container. Give it only to a
specific app, deliberately, if ever needed.

## Where secrets live

| Secret | Location |
|---|---|
| User password | `/etc/shadow`, set with `passwd` |
| Tailscale login | `/var/lib/tailscale` |
| App passwords/API keys (later) | `.env` files next to each compose file, ignored by Git; or sops-nix |

Never commit: `.env`, private keys, tokens, `secrets/`. `.gitignore` covers these,
but check `git status` before every commit.

## Hardening still open

- [ ] Close SSH to the LAN after Tailscale works ([post-install.md](post-install.md))
- [ ] Disable Tailscale key expiry for the server
- [ ] BIOS/UEFI admin password (stops booting other media without it)
- [ ] sops-nix, once apps need secrets
