{ pkgs, ... }:
{
  # Containers & Virtualization
  virtualisation.docker.enable = true;
  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;

  # Optional future switch from Docker to rootless Podman:
  # virtualisation.podman = {
  #   enable = true;
  #   dockerCompat = true;
  #   defaultNetwork.settings.dns_enabled = true;
  # };

  # Development, Cloud, and Kubernetes tooling
  environment.systemPackages = with pkgs; [
    kubectl
    kubernetes-helm
    kustomize
    zarf
    terraform
    gh
    sops
    age

    # AI coding agents
    antigravity-cli
    antigravity-hub
    opencode

    mise
    sqlc
    glow
    fd
    ripgrep
    watchexec
    prettier
    oras
    gcc
    gnumake
    pkg-config

    # rust
    rustc
    cargo
    rustfmt
    clippy
    rust-analyzer
  ];

  environment.sessionVariables = {
    RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
  };
}
