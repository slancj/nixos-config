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
    ast-grep
    yq-go
    lazygit
    just
    tree-sitter
    luarocks
    python3
    uv
    gost
    nodejs_24
    bun
    pnpm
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
    postgresql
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
    llmAgents.pi
    (pkgs.writeShellScriptBin "agy-switch" ''
      set -euo pipefail
      SECRET="${pkgs.libsecret}/bin/secret-tool"
      PGREP="${pkgs.procps}/bin/pgrep"

      cmd="''${1:-list}"
      name="''${2:-}"

      ensure_idle() {
        if "$PGREP" -x agy >/dev/null 2>&1 \
           || "$PGREP" -x .agy-wrapped >/dev/null 2>&1 \
           || "$PGREP" -f '(^|/)antigravity-cli( |$)' >/dev/null 2>&1; then
          echo "Close running agy sessions first so token refresh doesn't overwrite the switch."
          exit 1
        fi
      }

      case "$cmd" in
        save)
          [ -n "$name" ] || { echo "Usage: agy-switch save <name>"; exit 1; }
          token="$("$SECRET" lookup service gemini username antigravity)" || {
            echo "No active agy login found in keyring."
            exit 1
          }
          printf '%s' "$token" | "$SECRET" store \
            --collection="/org/freedesktop/secrets/collection/login" \
            --label="Antigravity Profile ($name)" \
            service gemini-profile username "$name"
          echo "Saved current login in keyring as '$name'."
          ;;
        use)
          [ -n "$name" ] || { echo "Usage: agy-switch use <name>"; exit 1; }
          token="$("$SECRET" lookup service gemini-profile username "$name")" || {
            echo "Unknown profile: $name"
            exit 1
          }
          ensure_idle
          printf '%s' "$token" | "$SECRET" store \
            --collection="/org/freedesktop/secrets/collection/login" \
            --label="Antigravity" \
            service gemini username antigravity
          echo "Switched active agy account to '$name'."
          ;;
        add)
          [ -n "$name" ] || { echo "Usage: agy-switch add <name>"; exit 1; }
          ensure_idle
          "$SECRET" clear service gemini username antigravity || true
          echo "Sign in inside agy, then /exit to save '$name'..."
          AGY_CLI_DISABLE_AUTO_UPDATE=true agy
          token="$("$SECRET" lookup service gemini username antigravity)" || {
            echo "No login found after exiting agy."
            exit 1
          }
          printf '%s' "$token" | "$SECRET" store \
            --collection="/org/freedesktop/secrets/collection/login" \
            --label="Antigravity Profile ($name)" \
            service gemini-profile username "$name"
          echo "Saved '$name' in keyring."
          ;;
        rm)
          [ -n "$name" ] || { echo "Usage: agy-switch rm <name>"; exit 1; }
          "$SECRET" clear service gemini-profile username "$name"
          echo "Removed profile '$name'."
          ;;
        list)
          "$SECRET" search --all service gemini-profile 2>&1 \
            | sed -n 's/^attribute\.username = //p' | sort -u
          ;;
        *)
          echo "Usage: agy-switch {save|use|add|rm|list} [name]"
          exit 1
          ;;
      esac
    '')
  ];
}
