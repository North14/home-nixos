{ ... }:
{
  imports = [
    ./shell.nix
    ./ghostty.nix
    ./desktop.nix
    ./packages.nix
  ];

  home.username = "artifact";
  home.homeDirectory = "/home/artifact";
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;
}
