{
  config,
  lib,
  pkgs,
  flakeDir,
  ...
}:
{
  # Live-editable symlinks into the repository so tweaks take effect immediately
  # without rebuilding. DMS subdirectories (~/.config/niri/dms, ~/.config/nvim/{colors,lua})
  # remain writable for DMS theme generation.
  xdg.configFile."niri/config.kdl".source =
    config.lib.file.mkOutOfStoreSymlink "${flakeDir}/home/config/niri/config.kdl";
  xdg.configFile."nvim/init.lua".source =
    config.lib.file.mkOutOfStoreSymlink "${flakeDir}/home/config/nvim/init.lua";
  xdg.configFile."nvim/coc-settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${flakeDir}/home/config/nvim/coc-settings.json";

  # Install vim-plug declaratively so :PlugInstall works on first launch
  xdg.dataFile."nvim/site/autoload/plug.vim".source = "${pkgs.vimPlugins.vim-plug}/plug.vim";

  # Seed starter DMS configs and Everforest theme only if missing, leaving them
  # user-writable so the DMS GUI and Matugen can update them live.
  home.activation.seedDmsConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    dms_dir="${config.xdg.configHome}/dms"
    niri_dms_dir="${config.xdg.configHome}/niri/dms"

    mkdir -p "$dms_dir/themes" "$niri_dms_dir"

    if [ ! -e "$dms_dir/settings.json" ]; then
      cp "${./config/dms/settings.json}" "$dms_dir/settings.json"
      chmod u+w "$dms_dir/settings.json"
    fi

    if [ ! -e "$dms_dir/clsettings.json" ]; then
      cp "${./config/dms/clsettings.json}" "$dms_dir/clsettings.json"
      chmod u+w "$dms_dir/clsettings.json"
    fi

    if [ ! -e "$dms_dir/themes/everforest" ]; then
      cp -r "${./config/dms/themes/everforest}" "$dms_dir/themes/everforest"
      chmod -R u+w "$dms_dir/themes/everforest"
    fi
  '';

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
      "application/xhtml+xml" = "firefox.desktop";
      "image/jpeg" = "feh.desktop";
      "image/png" = "feh.desktop";
    };
  };

  services.easyeffects.enable = true;
}
