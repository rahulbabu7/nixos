# Containers (planned)

NixOS manages the host. The apps (Immich, Nextcloud, Jellyfin, the *arr stack,
Open WebUI, ...) will run as **rootless Podman** containers under user `rahul`,
defined in compose files.

## Where the compose files will go

Once the first stack is added, a `containers/` folder will be created at the
repo root, one folder per stack:

```text
containers/
├── monitoring/compose.yaml   # Homepage, Uptime Kuma
├── media/compose.yaml        # Jellyfin, *arr stack
├── cloud/compose.yaml        # Immich, Nextcloud
└── ai/compose.yaml           # Open WebUI, llama.cpp, JupyterLab
```

It is not part of the NixOS build: the flake only reads what `flake.nix` imports.
It lives in the same repo so the whole server, host plus apps, is versioned in
one place.

## Running a stack

```bash
cd ~/nixos/containers/<stack>
podman-compose up -d
podman ps
podman-compose logs -f
podman-compose down
```

Containers with `restart: unless-stopped` come back after a reboot
(`podman-restart` user service + linger are configured in `nixos/podman.nix`
and `nixos/users.nix`).

## Rules

- Secrets go in a `.env` next to `compose.yaml` (ignored by Git). Commit a
  `.env.example` with the variable names only.
- Every port you publish must also be added to
  `networking.firewall.interfaces.tailscale0.allowedTCPPorts` in
  `nixos/tailscale.nix`, so it's reachable only over Tailscale.
- Use the GPU with `devices: [ "nvidia.com/gpu=all" ]`.
- No container gets the Podman API socket.
- Storage paths are added once the disk layout is decided.
