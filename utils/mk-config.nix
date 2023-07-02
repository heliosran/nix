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
      config = {
        allowUnfree = true;
        allowInsecurePredicate = p: p.pname == "nodejs";
      };
    });
  patchedNixpkgsHost = patchedNixpkgsBySystem.${hostSystem};
  specialArgs = {
    inputs =
      inputs
      // {
        nixpkgs = patchedNixpkgsDrv;
      };
    pkgsHost = patchedNixpkgsHost;
  };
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
          }
        ]
        ++ machineSpecificModules
        ++ extraModules;
      inherit specialArgs;
    };
  mkWslSystem = {hostname}:
    mkSystem {
      hostname = "${hostname}-wsl";
      extraModules = [../shared/wsl.nix];
    };

  mkHome = {
    username,
    homeDirectory ? "/home/${username}",
    extraModules ? [],
    system ? "x86_64-linux",
  }:
    inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = patchedNixpkgsBySystem.${system};
      modules =
        [
          ../shared/home
          ../shared/home/dev-tools.nix
          {
            home = {
              inherit username homeDirectory;
            };
            programs.home-manager.enable = true;
          }
        ]
        ++ extraModules;
      extraSpecialArgs = specialArgs;
    };
in {
  inherit mkSystem mkWslSystem mkHome patchedNixpkgsBySystem;
  pkgs = patchedNixpkgsHost;
}
