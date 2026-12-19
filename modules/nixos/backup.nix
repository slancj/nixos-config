{ config, pkgs, lib, ... }:

{
  # Offsite-only restic backups to Backblaze B2 (encrypted client-side).
  # Secrets live OUTSIDE the git repo under /persist/secrets (LUKS, 0700):
  #   restic-password : repository password (also escrow in password manager!)
  #   restic-env      : B2_APPLICATION_KEY_ID=... / B2_APPLICATION_KEY=...
  # Use an append-only, bucket-restricted B2 application key for the timer;
  # pruning/deleting old packs requires a full key (run manually, see notes).
  services.restic.backups.offsite = {
    paths = [
      "/persist/etc/nixos"
      "/persist/etc/NetworkManager/system-connections"
      "/persist/home/trueking/.ssh"
      "/persist/home/trueking/Safe/Proj"
      "/persist/home/trueking/Safe/Documents"
      "/persist/home/trueking/Safe/keys"
      "/persist/home/trueking/Safe/Obsidian Vault"
      "/persist/home/trueking/Safe/evidence"
      "/persist/home/trueking/Safe/documented"
      "/persist/home/trueking/Safe/ad-security-lab"
      "/persist/home/trueking/Safe/Backups/Security_backup.evtx"
      "/persist/home/trueking/Safe/cyberpatriot"
      "/persist/home/trueking/.local/share/Anki2"
      "/persist/home/trueking/.config/zen"
      "/persist/var/lib/tailscale"
      "/persist/var/lib/meshcentral"
      "/persist/var/lib/bluetooth"
    ];
    exclude = [
      "*.iso"
      "/persist/home/trueking/.config/zen/*/cache2"
    ];

    # TODO(user): replace with your real B2 bucket name.
    repository = "b2:laptop-backups";
    passwordFile = "/persist/secrets/restic-password";
    environmentFile = "/persist/secrets/restic-env";
    initialize = true;

    timerConfig = {
      OnCalendar = "daily";
      RandomizedDelaySec = "4h";
      Persistent = true;
    };

    # No pruneOpts on purpose: the timer uses an append-only B2 key,
    # which cannot delete packs. Prune monthly by hand with a full key:
    #   sudo bash -c 'set -a; . /persist/secrets/restic-env-full;
    #     restic -r b2:laptop-backups --password-file /persist/secrets/restic-password
    #     forget --prune --keep-daily 7 --keep-weekly 4 --keep-monthly 6'
  };
}
