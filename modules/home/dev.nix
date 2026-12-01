{ config, pkgs, inputs, ... }:

let
  llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in

{
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;

    enableBashIntegration = true;

    enableZshIntegration = true;
  };

  programs.vscode = {
    enable = true;
  };

  programs.git = {
    enable = true;
    settings.user = {
      name = "TrueKing";
      email = "samuellance73@gmail.com";
    };
  };

  home.packages = with pkgs; [
    nixd
    github-cli
    neovim
    fd
    lazygit
    just
    tree-sitter
    luarocks
    python3
    uv
    gost
    nodejs_24
    bun
    go
    rustc
    cargo
    godot_4
    git-lfs
    scrcpy
    android-tools
    age
    sops
    restic
    rclone
    sqlite
    imagemagick
    opentofu
    ansible
    ansible-lint
    kubectl
    k9s
    kubernetes-helm
    helmfile
    llmAgents.opencode2
    llmAgents.antigravity-cli
    llmAgents.antigravity-hub
  ];
}
