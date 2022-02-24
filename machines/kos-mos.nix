{ pkgs, modulePath, ... }:
{
  imports = [
    ../profiles/hardware/oci.nix
    ../profiles/server.nix

    ../applications/minecraft.nix
    ../applications/mtg.nix
  ];
}
