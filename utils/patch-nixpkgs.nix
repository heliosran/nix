# WARNING: this is horrifyingly impure
{
  nixpkgs,
  prs,
}: let
  fetchPrPatch = id: builtins.fetchurl "https://github.com/NixOS/nixpkgs/pull/${id}.patch";
  pkgs = import nixpkgs {system = builtins.currentSystem;};
  patchedPkgs = pkgs.applyPatches {
    name = "nixpkgs-patched";
    src = nixpkgs;
    patches = map fetchPrPatch prs;
  };
in
  import patchedPkgs
