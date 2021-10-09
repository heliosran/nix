{
  description = "Flook?";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    nixos-hardware.url = "github:NixOS/nixos-hardware";

    nixos-wsl = {
      url = "github:Trundle/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs";
      flake = false;
    };

    chinatsu.url = "git+ssh://git@gitlab.com/0upti.me/chinatsu";
    zero-uptime-api.url = "git+ssh://git@gitlab.com/0upti.me/api";
    zero-uptime-ui.url = "git+ssh://git@gitlab.com/0upti.me/ui";
  };

  outputs = { self, nixpkgs, nixos-hardware, nixos-wsl, chinatsu, zero-uptime-api, zero-uptime-ui, ... }: {
    nixosConfigurations =
      let
        buildWslConfig = hostname: nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./common/environment.nix
            ./base/wsl.nix
          ];

          pkgs = nixpkgs.legacyPackages.x86_64-linux // {
            syschdemd = nixpkgs.legacyPackages.x86_64-linux.callPackage "${nixos-wsl}/syschdemd.nix" {
              config = self.nixosConfigurations.${hostname}.config;
              defaultUser = "k900";
            };
          };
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
        ];
      };
    };
  };
}
