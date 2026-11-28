{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # Browsers & Communication
    firefox
    bitwarden-desktop
    obsidian
    (discord.override { withVencord = true; })
    spotify

    # Media, Viewers & Downloads
    mpv
    feh
    zathura
    qbittorrent

    # Audio & System UI / Monitors
    pavucontrol
    helvum
    fastfetch
    htop
    nvtopPackages.nvidia

    # Neovim & runtime deps for vim-plug, coc.nvim, fzf.vim, vim-prettier
    neovim
    nodejs
    yarn
    fzf
    # tectonic # Uncomment if you use vimtex in home/config/nvim/init.lua
  ];
}
