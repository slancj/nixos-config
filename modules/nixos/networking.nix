{ config, pkgs, lib, ... }:

let
  zapretSchoolParams = [
    "--dpi-desync=fake"
    "--dpi-desync-ttl=3"
    "--dpi-desync-fake-tls=0x00000000"
    "--dpi-desync-fake-tls=!"
    "--dpi-desync-fake-tls-mod=rnd,rndsni,dupsid"
  ];

  zapretHomeParams = [
    "--dpi-desync=split2"
    "--dpi-desync-split-pos=midsld"
    "--dpi-desync-fooling=md5sig"
    "--hostcase"
  ];
in
{
  networking = {
    networkmanager.enable = true;
    hosts = {
      "0.0.0.0" = [
        "www.arras.io"
        "arras.io"
        "www.arrax.io"
        "arrax.io"
        "www.evowars.io"
        "evowars.io"
        "www.gats.io"
        "gats.io"
        "www.buildroyale.io"
        "buildroyale.io"
        "wyoutube.com"
        "www.wyoutube.com"
        "www.shellshock.io"
        "shellshock.io"
        "florr.io"
        "www.florr.io"
      ];
    };
    nameservers = [ "127.0.0.1" ];
    networkmanager = {
      dns = "none";
      # Global default for all Wi-Fi profiles (incl. newly created ones):
      # fresh random MAC on each connect. GreenTiger overrides this
      # per-profile to "preserve" in its NM connection (nmcli con mod).
      wifi.macAddress = "random";
      # Don't broadcast the system hostname (or accept one from the
      # network) by default. 0 = false/no for these ternary/enum
      # globals in [connection]. GreenTiger overrides dhcp-send-hostname
      # per-profile to send it to the trusted home router only.
      connectionConfig = {
        "ipv4.dhcp-send-hostname" = 0;
        "ipv6.dhcp-send-hostname" = 0;
        "hostname.from-dhcp" = 0;
        "hostname.from-dns-lookup" = 0;
        "connection.mdns" = 0;
        "connection.llmnr" = 0;
      };
    };
    firewall.checkReversePath = "loose";
    firewall.allowedTCPPorts = [ 53317 ];
    firewall.allowedUDPPorts = [ 53317 ];
  };

  # Lossy-uplink survival kit (home WAN drops ~30% of packets past the
  # modem): BBR models delivery rate instead of treating every loss as
  # congestion, so it holds throughput where cubic collapses. fq is BBR's
  # required companion qdisc. Disabling slow-start-after-idle keeps
  # interactive/bursty connections from re-probing from scratch.
  boot.kernelModules = [ "tcp_bbr" ];
  boot.kernel.sysctl = {
    "net.ipv4.tcp_congestion_control" = "bbr";
    "net.core.default_qdisc" = "fq";
    "net.ipv4.tcp_slow_start_after_idle" = 0;
  };

  services.cloudflare-warp.enable = true;
  services.cloudflared.enable = true;

  services.zapret = {
    enable = true;
    configureFirewall = false; # Managed below to exclude LAN / Tailscale
    params = zapretSchoolParams; # default / base config = school
  };

  networking.firewall = {
    extraCommands = ''
      ip46tables -t mangle -D POSTROUTING -j ZAPRET 2>/dev/null || true
      ip46tables -t mangle -F ZAPRET 2>/dev/null || true
      ip46tables -t mangle -X ZAPRET 2>/dev/null || true

      ip46tables -t mangle -N ZAPRET
      ip46tables -t mangle -A ZAPRET -o tailscale0 -j RETURN
      ip46tables -t mangle -A ZAPRET -o lo -j RETURN

      for net in 10.0.0.0/8 172.16.0.0/12 192.168.0.0/16 100.64.0.0/10 127.0.0.0/8 169.254.0.0/16; do
        iptables -t mangle -A ZAPRET -d "$net" -j RETURN
      done
      for net in ::1/128 fc00::/7 fe80::/10; do
        ip6tables -t mangle -A ZAPRET -d "$net" -j RETURN
      done

      for port in 443 80; do
        ip46tables -t mangle -A ZAPRET -p tcp --dport "$port" \
          -m connbytes --connbytes-dir=original --connbytes-mode=packets --connbytes 1:6 \
          -m mark ! --mark 0x40000000/0x40000000 \
          -j NFQUEUE --queue-num 200 --queue-bypass
      done

      ip46tables -t mangle -I POSTROUTING -j ZAPRET
    '';
    extraStopCommands = ''
      ip46tables -t mangle -D POSTROUTING -j ZAPRET 2>/dev/null || true
      ip46tables -t mangle -F ZAPRET 2>/dev/null || true
      ip46tables -t mangle -X ZAPRET 2>/dev/null || true
    '';
  };

  # Build the home profile once, then switch without rebuilding or editing:
  #   zapret-home    (school -> home)
  #   zapret-school  (home -> school/base)
  specialisation.zapret-home.configuration = {
    services.zapret.params = lib.mkForce zapretHomeParams;
  };

  environment.systemPackages = [
    (pkgs.writeShellScriptBin "zapret-home" ''
      exec sudo /nix/var/nix/profiles/system/specialisation/zapret-home/bin/switch-to-configuration test
    '')
    (pkgs.writeShellScriptBin "zapret-school" ''
      exec sudo /nix/var/nix/profiles/system/bin/switch-to-configuration test
    '')
  ];

  services.dnscrypt-proxy = {
    enable = true;
    settings = {
      require_dnssec = true;
      require_nolog = true;
      server_names = [ "cloudflare" "google" ];
    };
  };
}
