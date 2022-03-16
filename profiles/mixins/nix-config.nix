{
  pkgs,
  inputs,
  patchedNixpkgs,
  ...
}: {
  nix = {
    distributedBuilds = true;

    gc = {
      automatic = true;
      options = "--delete-older-than 1d";
    };

    # pin all the nixpkgs to the version in the flake
    registry.nixpkgs.flake = patchedNixpkgs;
    nixPath = ["nixpkgs=${patchedNixpkgs}"];
  };
}
