{ ... }:
{
  programs.ghostty = {
    enable = true;
    enableZshIntegration = true;

    # Matches your current Everforest / DMS palette from alacritty/dank-theme.toml
    themes.everforest-dark-medium = {
      background = "#2d353b";
      foreground = "#d3c6aa";
      cursor-color = "#a7c080";
      cursor-text = "#2d353b";
      selection-background = "#6c8446";
      selection-foreground = "#d3c6aa";
      palette = [
        "0=#232a2e"
        "1=#dc7763"
        "2=#67c060"
        "3=#f0dd6b"
        "4=#99b66d"
        "5=#6c8446"
        "6=#a7c080"
        "7=#c4c9bd"
        "8=#595c53"
        "9=#ffaf9f"
        "10=#9ce695"
        "11=#fff2a5"
        "12=#bbd397"
        "13=#e2f9bf"
        "14=#f0ffd8"
        "15=#fcfff8"
      ];
    };

    settings = {
      # Switch to `theme = "dankcolors";` if you want DMS/Matugen dynamic wallpaper theming
      # once DMS generates ~/.config/ghostty/themes/dankcolors.
      theme = "everforest-dark-medium";
      font-family = "DejaVuSansM Nerd Font Mono";
      window-decoration = false;
      window-padding-x = 12;
      window-padding-y = 12;
      scrollback-limit = 10000;
      cursor-style = "block";
      cursor-style-blink = true;
      mouse-hide-while-typing = true;
      app-notifications = "no-clipboard-copy,no-config-reload";
      keybind = [
        "shift+enter=text:\\n"
        "ctrl+shift+enter=text:\\x1b\\r"
      ];
    };
  };
}
