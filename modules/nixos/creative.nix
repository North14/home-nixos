{ pkgs, ... }:
{
  # Uses binary-cached OBS Studio; NVENC works via the system NVIDIA driver.
  # Only override `cudaSupport = true` if you need CUDA-specific plugins,
  # as doing so triggers a large local build.
  programs.obs-studio = {
    enable = true;
    enableVirtualCamera = true;
  };

  environment.systemPackages = with pkgs; [
    blender
    gimp
    inkscape
    krita
    # libreoffice-still
  ];
}
