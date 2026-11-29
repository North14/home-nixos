{ pkgs, ... }:
{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = false;
    localNetworkGameTransfers.openFirewall = false;
  };

  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    mangohud
    lutris
    wineWow64Packages.stable
    umu-launcher
    chatterino2
  ];
}
