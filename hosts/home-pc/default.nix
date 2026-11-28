{
  config,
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

  networking.hostName = "home-pc";

  # Bootloader & kernel
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 10;
  };
  boot.loader.efi.canTouchEfiVariables = true;

  # Disable zswap since we use zramSwap (matching Arch's zswap.enabled=0).
  # Note: if `it87` fails to bind due to an ACPI resource conflict on newer
  # kernels, add "acpi_enforce_resources=lax" to boot.kernelParams.
  boot.kernelParams = [ "zswap.enabled=0" ];

  # Motherboard hardware monitoring (ITE Super I/O chip used by DMS widgets)
  boot.extraModulePackages = [ config.boot.kernelPackages.it87 ];
  boot.kernelModules = [ "it87" ];

  # ~8 GiB zstd zram swap on 32 GiB RAM (matches Arch zram-generator.conf)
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

  # Hardware & NVIDIA GeForce GTX 1080 (Pascal / GP104)
  hardware.enableRedistributableFirmware = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [ nvidia-vaapi-driver ];
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    # Pascal GPUs (GTX 10-series) do not support the open kernel modules
    open = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
  };

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    NVD_BACKEND = "direct";
    NIXOS_OZONE_WL = "1";
    GTK_IM_MODULE = "simple";
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data (databases, etc.) were taken.
  # Do NOT change this value after initial installation.
  system.stateVersion = "26.05";
}
