{ pkgs, modulePath, ... }:
{
  imports = [
    ../platform/oci.nix
    ../profiles/server.nix
  ];
}
