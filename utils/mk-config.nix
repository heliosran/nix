{
  inputs,
  patches ? _: {},
  hostSystem ? builtins.currentSystem,
  targetSystems ? ["x86_64-linux" "aarch64-linux"],
}: let
  patchFetchers = rec {
    pr = repo: id: hash:
      builtins.fetchurl {
        url = "https://github.com/${repo}/pull/${builtins.toString id}.diff";
        sha256 = hash;
      };
    npr = pr "NixOS/nixpkgs";
    jpr = pr "Jovian-Experiments/Jovian-NixOS";
  };

  pkgsForPatching = import inputs.nixpkgs {system = hostSystem;};

  fetchedPatches = patches patchFetchers;

  patchInput = name: value:
    if (fetchedPatches.${name} or []) != []
    then let
      patchedSrc = pkgsForPatching.applyPatches {
        name = "${name}-patched";
        src = value;
        patches = fetchedPatches.${name};
      };
      # wasFlake = (value._type or "plain") == "flake";
    in
      # if wasFlake
      # then builtins.getFlake patchedSrc
      # else patchedSrc
      patchedSrc
    else value;

  patchedInputs = builtins.mapAttrs patchInput inputs;

  patchedNixpkgs = import patchedInputs.nixpkgs;

  patchedNixpkgsBySystem = pkgsForPatching.lib.attrsets.genAttrs targetSystems (system:
    patchedNixpkgs {
      inherit system;
      config = {
        allowUnfree = true;
        allowInsecurePredicate = p: p.pname == "nodejs" || p.pname == "openssl";
      };
    });
  patchedNixpkgsHost = patchedNixpkgsBySystem.${hostSystem};

  specialArgs = {
    inputs = patchedInputs;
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
    import "${patchedInputs.nixpkgs}/nixos/lib/eval-config.nix" {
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
    patchedInputs.home-manager.lib.homeManagerConfiguration {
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
