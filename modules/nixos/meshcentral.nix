{ config, lib, ... }:

{
  # Self-hosted MeshCentral server for remote device management.
  # The service runs unprivileged, so it cannot bind ports below 1024 and
  # listens on 4430 instead; HTTP redirects are disabled (redirPort = 0).
  #
  # State (devices, users, certificates, backups) lives in
  # /var/lib/meshcentral and is persisted by the host's impermanence config.
  #
  # First visit: https://<host>:4430/ — the first account created gets site
  # admin. Self-registration of additional accounts is disabled.
  services.meshcentral = {
    enable = true;
    settings = {
      settings = {
        cert = config.networking.hostName;
        port = 4430;
        redirPort = 0;
      };
      domains = {
        "" = {
          title = "MeshCentral";
          title2 = config.networking.hostName;
          newAccounts = false;
        };
      };
    };
  };

  # The upstream module runs MeshCentral as a DynamicUser. That conflicts
  # with impermanence mounting the persisted /var/lib/meshcentral: systemd
  # sees a pre-existing public state directory, tries to migrate it to
  # /var/lib/private/meshcentral, and fails with "Device or resource busy".
  # A static system user lets StateDirectory use the bind-mounted directory
  # directly, with stable ownership across reboots.
  users.groups.meshcentral = { };
  users.users.meshcentral = {
    isSystemUser = true;
    group = "meshcentral";
  };
  systemd.services.meshcentral.serviceConfig = {
    DynamicUser = lib.mkForce false;
    User = "meshcentral";
    Group = "meshcentral";
    StateDirectoryMode = "0700";
  };

  networking.firewall.allowedTCPPorts = [ 4430 ];
}
