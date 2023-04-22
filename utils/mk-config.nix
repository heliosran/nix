{
  inputs,
  patches ? _: [],
  hostSystem ? builtins.currentSystem,
  targetSystems ? ["x86_64-linux" "aarch64-linux"],
}: let
  patchFetchers = {
    pr = id: hash:
      builtins.fetchurl {
        url = "https://github.com/NixOS/nixpkgs/pull/${builtins.toString id}.diff";
        sha256 = hash;
      };
  };
  pkgsForPatching = import inputs.nixpkgs {system = hostSystem;};
  patchesToApply = patches patchFetchers;
  patchedNixpkgsDrv =
    if patchesToApply != []
    then
      pkgsForPatching.applyPatches {
        name = "nixpkgs-patched";
        src = inputs.nixpkgs;
        patches = patchesToApply;
      }
    else inputs.nixpkgs;
  patchedNixpkgs = import patchedNixpkgsDrv;
  patchedNixpkgsBySystem = pkgsForPatching.lib.attrsets.genAttrs targetSystems (system:
    patchedNixpkgs {
      inherit system;
      config.allowUnfree = true;
    });
  patchedNixpkgsHost = patchedNixpkgsBySystem.${hostSystem};
  mkSystem = {
    hostname,
    extraModules ? [],
    system ? "x86_64-linux",
  }: let
    machineSpecificConfig = ../machines + "/${hostname}.nix";
    machineSpecificModules =
      if builtins.pathExists machineSpecificConfig
      then [machineSpecificConfig]
      else [];
    pkgs = patchedNixpkgsBySystem.${system};
  in
    import "${patchedNixpkgsDrv}/nixos/lib/eval-config.nix" {
      inherit system;
      modules =
        [
          {
            networking.hostName = hostname;
            nixpkgs.pkgs = pkgs;

            # pin all the nixpkgs to the version in the flake
            nix = {
              registry = {
                self.flake = inputs.self;
                nixpkgs.flake = patchedNixpkgsDrv;
              };
              nixPath = ["nixpkgs=flake:nixpkgs"];
            };
          }
        ]
        ++ machineSpecificModules
        ++ extraModules;
      specialArgs = {
        inherit inputs;
        pkgsHost = patchedNixpkgsHost;
      };
    };
  mkWslSystem = {hostname}:
    mkSystem {
      hostname = "${hostname}-wsl";
      extraModules = [../shared/wsl.nix];
    };
in {
  inherit mkSystem mkWslSystem patchedNixpkgsBySystem;
  pkgs = patchedNixpkgsHost;
}
