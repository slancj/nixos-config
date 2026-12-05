{ config, pkgs, ... }:

{
  programs.bash = {
    enable = true;
    initExtra = ''
      opencode-proxy() {
        case "$1" in
          on)
            opencode2 service set env HTTP_PROXY http://127.0.0.1:10808
            opencode2 service set env HTTPS_PROXY http://127.0.0.1:10808
            opencode2 service set env NO_PROXY localhost,127.0.0.1,::1
            opencode2 service start
            echo "==> OpenCode proxy ENABLED"
            ;;
          off)
            opencode2 service unset env HTTP_PROXY
            opencode2 service unset env HTTPS_PROXY
            opencode2 service unset env NO_PROXY
            opencode2 service start
            echo "==> OpenCode proxy DISABLED"
            ;;
          status)
            opencode2 service get env
            ;;
          *)
            echo "Usage: opencode-proxy {on|off|status}"
            ;;
        esac
      }
    '';
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [ "git" "sudo" ];
    };

    shellAliases = {
      ta = "tmux attach -t 0 || tmux new -s 0";
      tls = "tmux ls";
      tn = "tmux new -s";
      tk = "tmux kill-server";
      ls = "eza";
      ll = "eza -la";
      cat = "bat";
    };
  };

  programs.tmux = {
    enable = true;
    terminal = "tmux-256color";
    prefix = "C-a";
    baseIndex = 1;
    historyLimit = 50000;
    keyMode = "vi";
    mouse = true;
    aggressiveResize = true;
    clock24 = true;
    escapeTime = 0;
    focusEvents = true;
    sensibleOnTop = true;
    newSession = true;
    customPaneNavigationAndResize = true;
    shell = "${pkgs.zsh}/bin/zsh";
    plugins = with pkgs.tmuxPlugins; [
      yank
      vim-tmux-navigator
      pain-control
      {
        plugin = resurrect;
        extraConfig = "set -g @resurrect-capture-pane-contents 'on'";
      }
      {
        plugin = continuum;
        extraConfig = ''
          set -g @continuum-restore 'on'
          set -g @continuum-save-interval '15'
        '';
      }
    ];
    extraConfig = ''
      # Truecolor + Ghostty passthrough (yazi images, etc.)
      set -as terminal-features ",xterm-256color:RGB"
      set -as terminal-overrides ",xterm-256color:Tc"
      set -g allow-passthrough on
      set -ga update-environment " TERM TERMINFO"

      # Keep windows/panes in current path
      bind c new-window -c "#{pane_current_path}"
      bind % split-window -h -c "#{pane_current_path}"
      bind '"' split-window -v -c "#{pane_current_path}"

      # Reload with prefix + r
      bind r source-file ~/.config/tmux/tmux.conf \; display "tmux reloaded"

      # Vi copy-mode: v select, y yank
      bind -T copy-mode-vi v send -X begin-selection
      bind -T copy-mode-vi y send -X copy-selection-and-cancel

      # Status: minimal, no plugin theme needed
      set -g status-position bottom
      set -g status-interval 5
    '';
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = false;
  };

  programs.ghostty = {
    enable = true;
    settings = {
      # Ghostty defaults to TERM=xterm-ghostty, which most remote
      # servers don't have in terminfo -> tmux/vim fail until you
      # manually `export TERM=xterm-256color`.
      # Advertise a ubiquitous TERM so ssh just works everywhere.
      term = "xterm-256color";
    };
  };

  programs.zoxide = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
  };

  programs.yazi = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
  };

  programs.fzf = {
    enable = true;
  };

  programs.atuin = {
    enable = true;
    enableZshIntegration = true;
    enableBashIntegration = true;
    flags = [ "--disable-ctrl-r" ];
  };

  xdg.terminal-exec = {
    enable = true;
    settings = {
      default = [ "com.mitchellh.ghostty.desktop" ];
    };
  };
}
