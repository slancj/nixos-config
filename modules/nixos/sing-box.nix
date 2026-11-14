{ config, pkgs, lib, ... }:

{
  # sing-box universal proxy (https://sing-box.sagernet.org).
  # Loopback-only by default so it can't fight other TUN/proxy tools,
  # zapret, dnscrypt (127.0.0.1:53), warp or cloudflared.
  # Add your own outbounds in `settings.outbounds` below;
  # secrets go via `{ _secret = "/path/to/file"; }`, never inline.
  services.sing-box = {
    enable = true;
    settings = {
      log.level = "info";
      dns.servers = [
        {
          tag = "system";
          type = "udp";
          server = "127.0.0.1";
          # NOTE: do NOT set detour = "direct" here.
          # Since sing-box 1.12, new DNS servers use a dialer by default
          # (= empty direct). Explicit detour to empty direct is FATAL:
          # "detour to an empty direct outbound makes no sense".
        }
      ];
      inbounds = [
        {
          type = "mixed";
          tag = "mixed-in";
          listen = "127.0.0.1";
          listen_port = 2080;
        }
      ];
      outbounds = [
        { type = "direct"; tag = "direct"; }
        { type = "block"; tag = "block"; }
        # Example (fill in via sops, do not commit secrets):
        # {
        #   type = "vless";
        #   tag = "proxy";
        #   server = "example.com";
        #   server_port = 443;
        #   uuid._secret = "/run/secrets/sing-box-uuid";
        #   tls.enabled = true;
        # }
      ];
      route = {
        final = "direct";
        auto_detect_interface = true;
      };
      # TUN is intentionally off. To use sing-box TUN instead,
      # add a `tun` inbound here plus:
      # systemd.services.sing-box.serviceConfig += {
      #   AmbientCapabilities = [ "CAP_NET_ADMIN" "CAP_NET_RAW" ];
      # };
    };
  };
}
