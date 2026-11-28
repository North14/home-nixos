{ lib, pkgs, ... }:
{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    defaultKeymap = "viins";

    history = {
      size = 10000;
      save = 10000;
      ignoreDups = true;
    };

    oh-my-zsh = {
      enable = true;
      # Empty theme prevents OMZ from searching its built-in themes when p10k is loaded as a plugin
      theme = "";
      plugins = [
        "git"
        "git-extras"
        "systemd"
      ];
    };

    plugins = [
      {
        name = "powerlevel10k";
        src = pkgs.zsh-powerlevel10k;
        file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
      }
    ];

    shellAliases = {
      vim = "nvim";
      vi = "nvim";
      k = "kubectl";
      w = "watch -x";
    };

    sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
      OCI_REPO = "registry.lan.artifact.se";
    };

    initContent = lib.mkMerge [
      (lib.mkBefore ''
        # Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
        if [[ -r "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh" ]]; then
          source "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh"
        fi
      '')
      ''
        # Load Powerlevel10k prompt configuration
        [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

        # Local binary paths
        export PATH="$HOME/bin:$HOME/.local/bin:$HOME/codes/commands:$PATH"

        # Guarded completions for optional tools
        command -v kubectl >/dev/null 2>&1 && source <(kubectl completion zsh)
        command -v helm >/dev/null 2>&1 && source <(helm completion zsh)
      ''
    ];
  };

  home.file.".p10k.zsh".source = ./config/zsh/p10k.zsh;

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "North14";
        email = "fandersson50@gmail.com";
      };
      init.defaultBranch = "main";
      credential."https://github.com".helper = [
        ""
        "${pkgs.gh}/bin/gh auth git-credential"
      ];
      credential."https://gist.github.com".helper = [
        ""
        "${pkgs.gh}/bin/gh auth git-credential"
      ];
    };
  };

  programs.tmux = {
    enable = true;
    mouse = true;
    baseIndex = 1;
  };

  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
  };
}
