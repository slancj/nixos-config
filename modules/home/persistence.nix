{ config, ... }:

{
  home.persistence."/persist" = {
    directories = [
      ".local/share/atuin"
      ".local/share/containers"
      ".local/share/distrobox"
      ".local/share/flatpak"
      ".local/share/keyrings"
      ".ssh"
      "Safe"
      ".config/zen"
      ".local/share/Trash"
      ".librewolf/custom"
      ".local/share/pith"
      ".local/share/Steam"
      ".config/aph"
      ".config/Antigravity"
      # agy CLI (antigravity-cli) data: ~/.gemini holds conversations,
      # brain, history.jsonl, settings and config. ~/.config/antigravity
      # (lowercase) holds the credential-user-scope file. Without these
      # they live on the ephemeral tmpfs root and are wiped on reboot.
      ".config/antigravity"
      ".gemini"
      # opencode2 data: service config + session DB/logs/shell state.
      ".config/opencode"
      ".local/share/opencode"
      # pi coding agent data: config, models, extensions, skills, sessions.
      ".pi"
      ".config/gh"
      ".config/rclone"
      ".config/treaulab"
      ".local/share/Anki2"
      ".local/share/AnkiProgramFiles"
      ".config/qBittorrent"
      ".local/share/qBittorrent"
      ".local/share/org.localsend.localsend_app"
      ".config/obs-studio"
      ".local/share/app.hiddify.com"
      # VMware Workstation settings/inventory and its default VM folder.
      # Both live in $HOME, which is otherwise ephemeral on this host.
      ".vmware"
      "vmware"
      ".kube"
      ".config/k9s"
      ".config/helm"
      ".android"
    ];
    files = [
      ".local/bin/aph"
      ".local/share/applications/aph.desktop"
      # Both flatpak installs share app ID org.mozilla.firefox (stable on
      # system/flathub, beta on user/flathub-beta) and export the same
      # org.mozilla.firefox.desktop filename. The user export shadows the
      # system one, so without overrides every Firefox launcher starts beta.
      # Fix: pin the generic entry to system/stable via this override file,
      # and pin org.mozilla.firefox-beta.desktop to user/beta (--user).
      ".local/share/applications/org.mozilla.firefox.desktop"
      ".local/share/applications/org.mozilla.firefox-beta.desktop"
      ".local/share/applications/hiddify.desktop"
      ".local/share/icons/hicolor/128x128/apps/aph.png"
    ];
  };
}
