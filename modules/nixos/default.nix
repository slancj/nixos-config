{ config, pkgs, ... }:

{
  imports = [
    ./networking.nix
    ./virtualization.nix
    ./nix-ld.nix
    ./desktop.nix
    ./hiddify.nix
    ./sing-box.nix
    ./meshcentral.nix
    ./backup.nix
  ];
}
