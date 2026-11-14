{ config, lib, pkgs, ... }:

let
  # nixpkgs' autoPatchelfHook corrupts VMware's vmnet-natd: it rewrites the
  # ELF interpreter to a long store path and leaves PT_INTERP/PT_PHDR outside
  # any PT_LOAD segment. The binary then segfaults in ld.so, which makes
  # vmware-networks.service fail and leaves vmnet1/vmnet8 (and NAT) down.
  # Patch everything else normally, then restore the original natd and only
  # add its RUNPATH (its short /lib64 interpreter is provided by nix-ld).
  vmwareWorkstation = pkgs.vmware-workstation.overrideAttrs (old: {
    dontAutoPatchelf = true;
    postFixup = (old.postFixup or "") + ''
      mv $out/bin/vmnet-natd $TMPDIR/vmnet-natd.orig
      autoPatchelf $out
      mv $TMPDIR/vmnet-natd.orig $out/bin/vmnet-natd
      chmod u+w $out/bin/vmnet-natd
      patchelf --set-rpath $out/lib/vmware-ovftool $out/bin/vmnet-natd
    '';
  });
in
{
  programs.virt-manager.enable = true;

  virtualisation = {
    podman = {
      enable = true;
      dockerCompat = true;
      defaultNetwork.settings.dns_enabled = true;
    };

    # VMware Workstation Pro (host). Enabling the NixOS module (rather than
    # just installing pkgs.vmware-workstation) is what wires up the matching
    # vmmon/vmnet kernel modules for linuxPackages_latest, the SUID
    # vmware-vmx wrapper, and the auth/network/USB services.
    vmware.host = {
      enable = true;
      package = vmwareWorkstation;
    };

    libvirtd = {
      enable = true;
      qemu = {
        package = pkgs.qemu_kvm;
        runAsRoot = true;
        swtpm.enable = true;
      };
    };
  };

  # The nixpkgs vmware-host module documents this workaround: without it,
  # vmware-vmx can send kcompactd into long stalls when THP is enabled.
  boot.kernelParams = lib.mkIf config.virtualisation.vmware.host.enable [
    "transparent_hugepage=never"
  ];
}
