# Post-install

Run these after the first successful `nixos-rebuild switch` and reboot.

## 1. Verify the base system

| Check | Command | Expect |
|---|---|---|
| SSH login (from Mac) | `ssh rahul@<lan-ip>` | asks for rahul's password, logs in |
| Root refused | `ssh root@<lan-ip>` | `Permission denied` |
| No failed services | `systemctl --failed` | `0 loaded units listed` |
| Firewall | `sudo nft list ruleset \| less` | only 22/tcp + 41641/udp open |
| Lid | close the lid, `ping <lan-ip>` from Mac | still answers |
| Sleep disabled | `systemctl status sleep.target` | `masked` / inactive |
| Podman | `podman run --rm docker.io/library/hello-world` | "Hello from Docker!" |
| Rootless | `podman info \| grep rootless` | `rootless: true` |
| SMART | `sudo smartctl -H /dev/nvme0n1` | `PASSED` |
| zram | `zramctl` | one `/dev/zram0` device |

Find the LAN IP with `ip -4 addr` (look under your Ethernet/Wi-Fi interface).

## 2. NVIDIA GPU

The driver is enabled from the first build.

```bash
nvidia-smi
# Expect: "NVIDIA GeForce GTX 1650", driver version, CUDA version

podman run --rm --device nvidia.com/gpu=all docker.io/library/ubuntu nvidia-smi
# Expect: the same table, printed from inside a container
```

| Problem | Fix |
|---|---|
| `nvidia-smi`: "couldn't communicate with the NVIDIA driver" | Set `open = false;` in `nixos/nvidia.nix`, rebuild, reboot |
| Container: "unresolvable CDI devices" | `systemctl status nvidia-container-toolkit-cdi-generator`; check `/var/run/cdi/` has a JSON file |
| Boot hangs after enabling | Pick the previous generation in the boot menu, then comment out `./nvidia.nix` |

## 3. Tailscale

```bash
sudo tailscale up       # open the printed URL and log in
tailscale ip -4         # your 100.x.y.z address
tailscale status
```

1. Install Tailscale on the MacBook, Samsung S23 and Xiaomi Pad with the same account.
2. From the Mac: `ssh rahul@victus` (MagicDNS name).
3. In the [admin console](https://login.tailscale.com/admin/machines), open the
   server's `...` menu and choose **Disable key expiry**. Otherwise it drops off the
   tailnet after 180 days.

## 4. Close SSH to the LAN

Once `ssh rahul@victus` works over Tailscale:

1. In `nixos/ssh.nix` set `openFirewall = false;`
2. Rebuild:
   ```bash
   cd ~/nixos && sudo nixos-rebuild switch --flake .#victus
   ```
3. **Before logging out**, open a second terminal on the Mac and check
   `ssh rahul@victus` still works.
4. `git commit -am "ssh: tailscale only"`

SSH is now reachable only from your tailnet devices.

## Checklist

- [ ] Strong password set for `rahul` (`passwd`)
- [ ] All checks in section 1 pass
- [ ] `nvidia-smi` works on the host and in a container
- [ ] Tailscale on all devices, key expiry disabled
- [ ] SSH closed to the LAN
- [ ] `hardware-configuration.nix` + `flake.lock` committed
