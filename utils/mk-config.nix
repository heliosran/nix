{
  inputs,
  patches,
}: let
  patchFetchers = {
    pr = id: builtins.fetchurl "https://github.com/NixOS/nixpkgs/pull/${builtins.toString id}.patch";
  };
  pkgsForPatching = import inputs.nixpkgs {system = builtins.currentSystem;};
  patchedNixpkgsDrv = pkgsForPatching.applyPatches {
    name = "nixpkgs-patched";
    src = inputs.nixpkgs;
    patches = patches patchFetchers;
  };
  patchedNixpkgs = import patchedNixpkgsDrv;
  patchedNixpkgsFor = system:
    patchedNixpkgs {
      inherit system;
      config.allowUnfree = true;
    };
  mkSystem = {
    hostname,
    machineConfigName ? hostname,
    extraModules ? [],
    system ? "x86_64-linux",
  }: let
    machineSpecificConfig = ../machines + "/${machineConfigName}.nix";
    machineSpecificModules =
      if builtins.pathExists machineSpecificConfig
      then [machineSpecificConfig]
      else [];
    pkgs = patchedNixpkgsFor system;
  in
    inputs.nixpkgs.lib.nixosSystem {
      inherit system;
      modules =
        [
          {
            networking.hostName = hostname;
            nixpkgs.pkgs = pkgs;

            # pin all the nixpkgs to the version in the flake
            nix = {
              registry.nixpkgs.flake = patchedNixpkgsDrv;
              nixPath = ["nixpkgs=${patchedNixpkgsDrv}"];
            };
          }
        ]
        ++ machineSpecificModules
        ++ extraModules;
      specialArgs = {inherit inputs;};
    };
  mkWslSystem = {hostname}:
    mkSystem {
      inherit hostname;
      machineConfigName = "${hostname}_wsl";
      extraModules = [../profiles/wsl.nix];
    };
in {
  inherit mkSystem mkWslSystem;
}
