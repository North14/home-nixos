{ pkgs, ... }:
{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };

  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    mangohud
    lutris
    wineWow64Packages.stable
    umu-launcher
    rusty-path-of-building
    chatterino2 # Swap for `chatterino7` if you want built-in 7TV emotes
  ];
}
