{ pkgs, ... }:
{
  # Niri Wayland compositor + Dux Shell (DMS) + greetd Dux Greeter
  programs.niri.enable = true;

  programs.dux-shell = {
    enable = true;
    systemd.enable = true;
  };

  services.displayManager.dux-greeter = {
    enable = true;
    compositor.name = "niri";
    configHome = "/home/artifact";
  };

  # Desktop integration, Polkit, Power Profiles, DConf (EasyEffects), and Keyring (Neovim secret-tool)
  security.polkit.enable = true;
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;
  programs.dconf.enable = true;
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

  # Terminal, DMS helper tools, audio utilities, and Wayland session helpers
  environment.systemPackages = with pkgs; [
    ghostty
    easyeffects
    pavucontrol
    helvum
    xdg-user-dirs
    dgop
    matugen
    cliphist
    wl-clipboard
    cava
    libsecret
    xdg-utils
    xwayland-satellite
  ];

  # Fonts (DejaVu, Atkinson Hyperlegible Mono, Nerd Fonts, Noto + Emoji)
  fonts = {
    packages = with pkgs; [
      dejavu_fonts
      nerd-fonts.dejavu-sans-mono
      atkinson-hyperlegible-mono
      liberation_ttf
      noto-fonts
      noto-fonts-color-emoji
    ];

    fontconfig.defaultFonts = {
      sansSerif = [
        "DejaVu Sans"
        "Noto Sans"
      ];
      monospace = [
        "DejaVuSansM Nerd Font Mono"
        "DejaVu Sans Mono"
      ];
      emoji = [ "Noto Color Emoji" ];
    };
  };
}
