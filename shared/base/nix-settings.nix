{ inputs, ... }:
{
  nix = {
    # pin all the nixpkgs to the version in the flake
    registry = {
      self.flake = inputs.self;
      nixpkgs.flake = inputs.nixpkgs;
    };

    settings = {
      show-trace = true;
      keep-going = true;

      experimental-features = [
        "nix-command"
        "flakes"
      ];

      log-lines = 9999;
      log-format = "multiline-with-logs";

      substituters = [
        "https://cache.nixos.org"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      ];

      connect-timeout = 5;

      build-dir = "/var/tmp/nix";
    };
  };
}
