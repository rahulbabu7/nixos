# containers/

Compose stacks go here, one folder per stack, added one at a time:

```text
containers/
├── monitoring/compose.yaml   # Homepage, Uptime Kuma
├── media/compose.yaml        # Jellyfin, *arr stack
├── cloud/compose.yaml        # Immich, Nextcloud
└── ai/compose.yaml           # Open WebUI, llama.cpp, JupyterLab
```

They run as **rootless Podman** under user `rahul`:

```bash
cd ~/nixos/containers/<stack>
podman-compose up -d
podman ps
```

Rules:
- Secrets go in a `.env` next to `compose.yaml` (ignored by Git). Commit a `.env.example` with the variable names only.
- Every port you publish must also be added to
  `networking.firewall.interfaces.tailscale0.allowedTCPPorts` in `nixos/tailscale.nix`.
- Storage paths are left out until the disk layout is decided.
