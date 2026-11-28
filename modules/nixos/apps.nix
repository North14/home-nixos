{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # Browsers & Communication
    firefox
    bitwarden-desktop
    obsidian
    discord
    spotify

    # Media, Viewers & Downloads
    mpv
    feh
    zathura
    qbittorrent

    # Terminal & System Monitors
    tmux
    yazi
    fastfetch
    htop
    nvtopPackages.nvidia

    # Neovim plugin runtime dependencies (vim-plug, coc.nvim, fzf.vim, vim-prettier)
    nodejs
    yarn
    fzf
    # tectonic
  ];
}
