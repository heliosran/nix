{
  description = "Flook?";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    nixos-hardware.url = "github:NixOS/nixos-hardware";

    nixos-wsl = {
      # https://github.com/Trundle/NixOS-WSL/pull/41
      url = "github:Hajitorus/NixOS-WSL";
      flake = false;
    };

    nixos-vscode-server = {
      url = "github:msteen/nixos-vscode-server";
      flake = false;
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    chinatsu.url = "git+ssh://git@gitlab.com/0upti.me/chinatsu";
    zero-uptime-api.url = "git+ssh://git@gitlab.com/0upti.me/api";
    zero-uptime-ui.url = "git+ssh://git@gitlab.com/0upti.me/ui";
  };

  outputs = { self, nixpkgs, nixos-hardware, nixos-wsl, nixos-vscode-server, agenix, chinatsu, zero-uptime-api, zero-uptime-ui, ... }: {
    nixosConfigurations =
      let
        syschdemdOverlay = ({ config, lib, pkgs, ... }: {
          nixpkgs.overlays = [
            (self: super: {
              syschdemd = import "${nixos-wsl}/syschdemd.nix" { defaultUser = "k900"; inherit config lib pkgs; };
            })
          ];
        });

        buildWslConfig = hostname: nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./machines/${hostname}.nix
            ./base/wsl.nix
            syschdemdOverlay
            "${nixos-vscode-server}/modules/vscode-server/default.nix"
            agenix.nixosModules.age
          ];
        };

        buildWslConfigs = hostnames: nixpkgs.lib.genAttrs hostnames buildWslConfig;
      in
      buildWslConfigs [ "sayaka" ];

    nixopsConfigurations.default = {
      nixpkgs = nixpkgs;

      network = {
        description = "0upti.me infra";
        enableRollback = true;
        storage.legacy = { };
      };

      konata = {
        deployment.targetHost = "0upti.me";
        imports = [
          ./machines/konata.nix
          agenix.nixosModules.age
          chinatsu.nixosModule
          zero-uptime-api.nixosModule
          zero-uptime-ui.nixosModule
        ];
      };

      yui = {
        deployment.targetHost = "yui.home";
        imports = [
          ./machines/yui.nix
          nixos-hardware.nixosModules.raspberry-pi-4
          agenix.nixosModules.age
        ];
      };
    };
  };
}
