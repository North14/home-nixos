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
    k9s
    kubernetes-helm
    kustomize
    argocd
    kind
    minikube
    terraform
    hcloud
    gh
    sops
    age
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
  ];
}
