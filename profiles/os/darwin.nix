{ pkgs, ... }:
{
  nix = {
    # FIXME: 2.6 does not build: https://nixpk.gs/pr-tracker.html?pr=157596
    package = pkgs.nix_2_5;

    # FIXME: remove when nix-darwin switches to new config syntax: https://github.com/LnL7/nix-darwin/issues/433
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
