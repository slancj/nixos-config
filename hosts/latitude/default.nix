{ config, pkgs, inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ../../configuration.nix
  ];

  networking.hostName = "latitude";

  boot = {
    kernelParams = [ 

    ];
    plymouth = {
      enable = true;
      theme = "bgrt";
    };
    loader = {
      systemd-boot.enable = true;
      systemd-boot.configurationLimit = 10;
      efi.canTouchEfiVariables = true;
    };
    tmp.cleanOnBoot = true;
    kernelPackages = pkgs.linuxPackages_latest.extend (self: super: {
      # Work around a nixpkgs aggregator bug: it runs `cat` on every
      # module's `.ko.cer` (Secure Boot cert) and fails when an out-of-tree
      # module such as vmware's vmmon/vmnet is unsigned and has none.
      # Provide empty cert files so the aggregator's `cat` succeeds.
      vmware = pkgs.runCommand "vmware-modules-with-certs" { } ''
        cp -r ${super.vmware} $out
        chmod -R u+w $out
        find $out/lib/modules -type f -name '*.ko' |
          while read ko; do
            touch "$ko.cer"
          done
      '';
    });
  };

  # Host-specific hardware support (Intel graphics, thermald, firmware)
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      libvdpau-va-gl
    ];
  };
  services.thermald.enable = true;
  services.fwupd.enable = true;
  zramSwap.enable = true;

  # Impermanence and file system specifics
  fileSystems = {
    "/persist".neededForBoot = true;
    "/var/log".neededForBoot = true;
  };

  environment.persistence."/persist" = {
    hideMounts = true;
    directories = [
      "/var/lib/nixos"
      "/var/lib/systemd/coredump"
      "/etc/NetworkManager/system-connections"
      "/var/lib/bluetooth"
      "/var/lib/flatpak"
      "/var/lib/containers"
      "/var/lib/libvirt"
      # VMware's generated NAT/DHCP network config (regenerated from these
      # on boot). The module-managed files directly under /etc/vmware are
      # intentionally not persisted, so activation can re-link them.
      "/etc/vmware/vmnet1"
      "/etc/vmware/vmnet8"
      "/var/lib/tailscale"
      "/var/lib/sing-box"
      "/var/lib/meshcentral"
      "/var/lib/cups"
      "/var/cache/cups"
      "/var/spool/cups"
    ];
    files = [
      "/etc/machine-id"
      # VMware network definitions (the vmnet1/vmnet8 dirs hold dhcpd/nat
      # configs). Persisted as a file so --postinstall doesn't clobber them.
      "/etc/vmware/networking"
    ];
  };

  system.stateVersion = "26.11";
}
