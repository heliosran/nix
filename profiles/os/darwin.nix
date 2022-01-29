{ pkgs, ... }:
{
  nix = {
    # FIXME: move this back to common when 2.6 builds on Darwin
    package = pkgs.nix_2_5;

    binaryCaches = [
      "https://nix-community.cachix.org"
    ];

    binaryCachePublicKeys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];

    extraOptions = ''
      experimental-features = nix-command flakes
      builders-use-substitutes = true
    '';

    trustedUsers = [ "k900" ];
  };

  services.nix-daemon.enable = true;
}
