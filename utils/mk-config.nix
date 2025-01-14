{
  inputs,
  patches ? _: { },
  hostSystem ? builtins.currentSystem,
  targetSystems ? [
    "x86_64-linux"
    "aarch64-linux"
  ],
  config ? { },
}:
let
  pkgsForPatching = import inputs.nixpkgs { system = hostSystem; };

  patchFetchers = rec {
    pr =
      repo: id: hash:
      pkgsForPatching.fetchpatch2 {
        url = "https://github.com/${repo}/pull/${builtins.toString id}.diff";
        inherit hash;
      };
    npr = pr "NixOS/nixpkgs";
    jpr = pr "Jovian-Experiments/Jovian-NixOS";
  };

  fetchedPatches = patches patchFetchers;

  patchInput =
    name: value:
    if (fetchedPatches.${name} or [ ]) != [ ] then
      let
        patchedSrc = pkgsForPatching.applyPatches {
          name = "source";
          src = value;
          patches = fetchedPatches.${name};
        };
      in
      # wasFlake = (value._type or "plain") == "flake";
      # if wasFlake
      # then builtins.getFlake patchedSrc
      # else patchedSrc
      patchedSrc
    else
      value;

  patchedInputs = builtins.mapAttrs patchInput inputs;

  patchedNixpkgs = import patchedInputs.nixpkgs;

  patchedNixpkgsBySystem = pkgsForPatching.lib.attrsets.genAttrs targetSystems (
    system:
    patchedNixpkgs {
      inherit system;
      config = config // {
        allowAliases = false;
        allowUnfree = true;
        # FIXME: remove when sonarr updates
        permittedInsecurePackages = [
          "aspnetcore-runtime-6.0.36"
          "aspnetcore-runtime-wrapped-6.0.36"
          "dotnet-sdk-6.0.428"
          "dotnet-sdk-wrapped-6.0.428"
        ];
      };
    }
  );
  patchedNixpkgsHost = patchedNixpkgsBySystem.${hostSystem};

  specialArgs = {
    inputs = patchedInputs;
    rawInputs = inputs;
    pkgsHost = patchedNixpkgsHost;
  };

  mkSystem =
    {
      hostname,
      extraModules ? [ ],
      system ? "x86_64-linux",
    }:
    let
      machineSpecificConfig = ../machines + "/${hostname}.nix";
      machineSpecificConfigDir = ../machines + "/${hostname}/default.nix";
      machineSpecificModules =
        if builtins.pathExists machineSpecificConfig then
          [ machineSpecificConfig ]
        else if builtins.pathExists machineSpecificConfigDir then
          [ machineSpecificConfigDir ]
        else
          [ ];
      pkgs = patchedNixpkgsBySystem.${system};
    in
    import "${patchedInputs.nixpkgs}/nixos/lib/eval-config.nix" {
      inherit system specialArgs;
      modules =
        [
          {
            networking.hostName = hostname;
            nixpkgs.pkgs = pkgs;
          }
        ]
        ++ machineSpecificModules
        ++ extraModules;
    };
  mkWslSystem =
    { hostname }:
    mkSystem {
      hostname = "${hostname}-wsl";
      extraModules = [ ../shared/wsl.nix ];
    };

  mkHome =
    {
      username,
      homeDirectory ? "/home/${username}",
      extraModules ? [ ],
      system ? "x86_64-linux",
    }:
    patchedInputs.home-manager.lib.homeManagerConfiguration {
      pkgs = patchedNixpkgsBySystem.${system};
      modules = [
        ../shared/home/standalone.nix
        {
          home = {
            inherit username homeDirectory;
          };
        }
      ] ++ extraModules;
      extraSpecialArgs = specialArgs;
    };
in
{
  inherit
    mkSystem
    mkWslSystem
    mkHome
    patchedNixpkgsBySystem
    ;
  pkgs = patchedNixpkgsHost;
}
