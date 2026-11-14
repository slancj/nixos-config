{ pkgs, ... }:

let
  # Hiddify proxy client (Flutter) is not in nixpkgs, so wrap the upstream
  # AppImage. The bundle assumes host-provided libs that NixOS lacks;
  # ldd against the extracted AppImage showed exactly these missing:
  # libepoxy, libbrotlidec, libfontconfig, libharfbuzz.
  # Pinned to v4.1.1 (hash-verified against the release asset).
  hiddify = pkgs.appimageTools.wrapType2 {
    pname = "hiddify";
    version = "4.1.1";
    src = pkgs.fetchurl {
      url = "https://github.com/hiddify/hiddify-app/releases/download/v4.1.1/Hiddify-Linux-x64-AppImage.AppImage";
      hash = "sha256-6yu2wIlxuY4tCgH8W2R+KboXsWYRScyfl+2g53v1vcM=";
    };
    extraPkgs = pkgs: with pkgs; [
      libepoxy
      brotli
      fontconfig
      harfbuzz
      zstd
    ];
  };
in
{
  environment.systemPackages = [ hiddify ];
}
