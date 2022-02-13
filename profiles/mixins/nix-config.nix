{ pkgs, inputs, ... }:
{
  nixpkgs.config.allowUnfree = true;

  nix = {
    package = pkgs.nix_2_6;

    distributedBuilds = true;

    gc = {
      automatic = true;
      options = "--delete-older-than 1d";
    };

    # pin all the nixpkgs to the version in the flake
    registry.nixpkgs.flake = inputs.nixpkgs;
    nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
  };
}
