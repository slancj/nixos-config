{ config, pkgs, inputs, ... }:

{
  imports = [
    ./modules/nixos
  ];

  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
  };

  services.journald.settings.Journal = {
    SystemMaxUse = "500M";
    SystemMaxFileSize = "50M";
    RuntimeMaxUse = "100M";
  };

  systemd.coredump.settings.Coredump = {
    Storage = "external";
    Compress = "yes";
    MaxUse = "500M";
    KeepFree = "1G";
  };

  programs.fuse.userAllowOther = true;
  services.tlp.enable = true;

  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";
  services.tailscale.enable = true;
  # Enable GNOME Keyring daemon system-wide
  services.gnome.gnome-keyring.enable = true;

  # Enable PAM auto-unlock for both tty login AND gdm graphical login
  security.pam.services = {
    login.enableGnomeKeyring = true;
    gdm.enableGnomeKeyring = true;
    gdm-password.enableGnomeKeyring = true;
  };
  security.polkit.enable = true;

  users.users = {
    root = {
      hashedPassword = "$y$j9T$FT36B0y7klaP4SEG3eAmL/$Q5BUfiiwJgJbQ.3S6nZCXBnPJVXSZw4VbT.lIqEFFg9";
    };

    trueking = {
      isNormalUser = true;
      description = "trueking";
      shell = pkgs.zsh; 
      extraGroups = [ "networkmanager" "wheel" "input" "video" ];
      hashedPassword = "$y$j9T$FT36B0y7klaP4SEG3eAmL/$Q5BUfiiwJgJbQ.3S6nZCXBnPJVXSZw4VbT.lIqEFFg9";
    };
  };

  programs = {
    mosh.enable = true;
    git.enable = true;
    kdeconnect.enable = true;
    zsh.enable = true;
    appimage = {
      enable = true;
      binfmt = true;
    };
  };

  programs.nh = {
    enable = true;
    flake = "/persist/etc/nixos";
    clean = {
      enable = true;
      dates = "daily";
      extraArgs = "--keep-since 7d --keep 5";
    };
  };

  services.flatpak.enable = true;

  environment.systemPackages = with pkgs; [
    cloudflared
    wgcf
    curl
    dnsutils
    distrobox
    steam-run
    vim
    wget
    tree
    killall
    file
    ripgrep
    fzf
    btop
    eza
    # tmux managed via home-manager programs.tmux (no system copy)
    nmap
    tcpdump
    mtr
    file-roller # The GUI archive manager
    _7zz        # Support for .7z
    unrar       # Support for .rar
    unzip       # Support for .zip
    zip
    gcc
    gnumake
    openvpn
    openssl.bin
    proxychains-ng
    sshuttle
    croc      # encrypted p2p file transfer
    pre-commit
  ];

  nixpkgs.config = {
    allowUnfree = true;

    # ############################################################################
    # #                                                                          #
    # #   TEMPORARY gtk2 WAIVER - REMOVE THIS BLOCK AS SOON AS HOME MANAGER IS   #
    # #   FIXED. DO NOT LEAVE THIS IN THE CONFIG LONG-TERM.                      #
    # #                                                                          #
    # ############################################################################
    #
    # WHAT THIS IS:
    #   A deliberate "I know this package is deprecated, build it anyway" waiver.
    #   It is NOT a fix and it does NOT remove gtk2 from the system.
    #
    # WHY IT IS HERE (applied 2026-11-03):
    #   The nixpkgs revision in flake.lock (0bb2eed...) marks gtk+-2.24.33 as
    #   broken because GTK2 is end-of-life and will be removed from nixpkgs
    #   before NixOS 27.05.
    #
    #   Home Manager's i18n.inputMethod module unconditionally adds
    #   gtk2-immodule.cache to home.packages, and that derivation depends on
    #   pkgs.gtk2. We only enable fcitx5, so this is an unwanted transitive
    #   dependency, not something this configuration actually needs.
    #
    #   Upstream tracking:
    #     - nixpkgs issue:    https://github.com/NixOS/nixpkgs/issues/410814
    #     - Home Manager bug: https://github.com/nix-community/home-manager/issues/10132
    #     - Home Manager PR:  https://github.com/nix-community/home-manager/pull/10136
    #
    # WHEN TO REMOVE:
    #   Remove the problems.handlers block below once ALL of these are true:
    #     1. Home Manager PR #10136 has been merged into home-manager master.
    #     2. `nix flake update home-manager` has pulled that fix into flake.lock.
    #     3. `nh os switch .` evaluates successfully without this waiver.
    #
    # HOW TO CHECK AFTER UPDATING HOME MANAGER:
    #   Remove this block, then run:
    #     nix eval --raw .#nixosConfigurations.latitude.config.system.build.toplevel.drvPath
    #   If that succeeds, the waiver is no longer needed. If it still fails with
    #   the gtk2 problem, leave the waiver in place until Home Manager is fixed.
    #
    #   You can also check whether gtk2 is still in the Home Manager closure:
    #     nix path-info -r .#nixosConfigurations.latitude.config.home-manager.users.trueking.home.path | grep gtk
    #   After the fix, no gtk+-2.24.33 path should appear.
    #
    # REMOVAL INSTRUCTIONS:
    #   Delete the entire `problems.handlers = { ... };` block below. Do not
    #   delete the rest of nixpkgs.config. Re-run `nh os switch .` to verify.
    #
    #   This waiver buys time; it is not a migration. GTK2 is scheduled to be
    #   deleted from nixpkgs, and at that point ignoring the problem will not
    #   keep it buildable.
    # ############################################################################

    problems.handlers = {
      "gtk+".broken = "warn"; # or "ignore"
    };
  };


  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      substituters = [
        "https://nix-community.cachix.org"
        "https://hyprland.cachix.org"
      ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      ];
      auto-optimise-store = true;
    };
  };
}
