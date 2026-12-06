{ pkgs, ... }:

{
  programs.git.enable = true;
  programs.tmux.enable = true; # keep long jobs alive over SSH
  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };

  environment.systemPackages = with pkgs; [
    curl
    wget
    rsync
    ripgrep
    fd
    jq
    tree
    unzip
    file
    lsof
    dnsutils # dig
    nmap
    ncdu # what's using the disk
    fastfetch
    nixpkgs-fmt
    nvd # compare two generations: nvd diff /run/booted-system /run/current-system
  ];
}
