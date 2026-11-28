# Hardware configuration mirrored from the current Arch Linux /dev/sda layout:
#   - /dev/sda1 (vfat): UUID=59CE-99EF -> /boot
#   - /dev/sda2 (btrfs): UUID=c5d7c1bb-2cef-403b-ba47-bd4236cf3eb9 -> @, @home, @log
#   (Arch's @pkg subvolume at /var/cache/pacman/pkg is intentionally omitted.)
#
# IMPORTANT: If you reformat or repartition disks when installing NixOS,
# regenerate this file from the live ISO with:
#   nixos-generate-config --show-hardware-config > hosts/home-pc/hardware-configuration.nix
{
  config,
  lib,
  modulesPath,
  ...
}:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ahci"
    "usbhid"
    "usb_storage"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/c5d7c1bb-2cef-403b-ba47-bd4236cf3eb9";
    fsType = "btrfs";
    options = [
      "subvol=@"
      "compress=zstd:3"
      "ssd"
      "discard=async"
      "space_cache=v2"
    ];
  };

  fileSystems."/home" = {
    device = "/dev/disk/by-uuid/c5d7c1bb-2cef-403b-ba47-bd4236cf3eb9";
    fsType = "btrfs";
    options = [
      "subvol=@home"
      "compress=zstd:3"
      "ssd"
      "discard=async"
      "space_cache=v2"
    ];
  };

  fileSystems."/var/log" = {
    device = "/dev/disk/by-uuid/c5d7c1bb-2cef-403b-ba47-bd4236cf3eb9";
    fsType = "btrfs";
    options = [
      "subvol=@log"
      "compress=zstd:3"
      "ssd"
      "discard=async"
      "space_cache=v2"
    ];
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/59CE-99EF";
    fsType = "vfat";
    options = [
      "fmask=0022"
      "dmask=0022"
    ];
  };

  swapDevices = [ ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
