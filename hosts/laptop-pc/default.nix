{
  pkgs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/base.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/apps.nix
    ../../modules/nixos/dev.nix
    ../../modules/nixos/gaming.nix
    ../../modules/nixos/creative.nix
  ];

  networking.hostName = "laptop-pc";

  # Bootloader & kernel
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 10;
  };
  boot.loader.efi.canTouchEfiVariables = true;

  # Disable zswap since we use zramSwap.
  boot.kernelParams = [ "zswap.enabled=0" ];

  # ~2 GiB zstd zram swap on 8 GiB RAM
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 25;
  };

  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = [ "/" ];
  };

  # Hardware & Intel HD Graphics 520 (Skylake-U GT2 / Gen9)
  hardware.enableRedistributableFirmware = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      intel-vaapi-driver
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      intel-media-driver
      intel-vaapi-driver
    ];
  };

  services.xserver.videoDrivers = [ "modesetting" ];

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
    NIXOS_OZONE_WL = "1";
    GTK_IM_MODULE = "simple";
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data (databases, etc.) were taken.
  # Do NOT change this value after initial installation.
  system.stateVersion = "26.05";
}
