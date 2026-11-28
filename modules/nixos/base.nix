{ pkgs, flakeDir, ... }:
{
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
    trusted-users = [
      "root"
      "@wheel"
    ];
  };

  # nh manages rebuilds and periodic garbage collection (replaces nix.gc.automatic)
  programs.nh = {
    enable = true;
    flake = flakeDir;
    clean = {
      enable = true;
      extraArgs = "--keep-since 7d --keep 5";
    };
  };

  # Locale, timezone, and keyboard layout (from Arch locale.conf / vconsole.conf)
  time.timeZone = "Europe/Stockholm";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "sv-latin1";
  services.xserver.xkb = {
    layout = "se";
    model = "pc105";
    options = "terminate:ctrl_alt_bksp";
  };

  # Networking, Tailscale, and Bluetooth
  networking.networkmanager.enable = true;
  networking.firewall.checkReversePath = "loose";
  services.tailscale.enable = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Audio (PipeWire + WirePlumber)
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  # Default shell & primary user
  programs.zsh.enable = true;
  users.users.artifact = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
      "docker"
      "libvirtd"
    ];
  };

  # Core system, diagnostics, and networking utilities
  environment.systemPackages = with pkgs; [
    nix-output-monitor
    nvd
    git
    vim
    wget
    curl
    jq
    _7zz
    lm_sensors
    btrfs-progs
    smartmontools
    pciutils
    usbutils
    nmap
    dig
    whois
    traceroute
    rclone
    netcat-openbsd
  ];
}
