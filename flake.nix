{
  description = "Flook?";

  inputs = {
    deploy-rs.url = "github:serokell/deploy-rs";

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    nixos-hardware.url = "github:NixOS/nixos-hardware";

    chinatsu.url = "git+ssh://git@gitlab.com/0upti.me/chinatsu";
    zero-uptime-api.url = "git+ssh://git@gitlab.com/0upti.me/api";
    zero-uptime-ui.url = "git+ssh://git@gitlab.com/0upti.me/ui";
  };

  outputs = { self, deploy-rs, nixpkgs, nixos-hardware, chinatsu, zero-uptime-api, zero-uptime-ui, ... }: {
    nixosConfigurations = {
      konata = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./machines/konata.nix
          chinatsu.nixosModule
          zero-uptime-api.nixosModule
          zero-uptime-ui.nixosModule
        ];
      };
      yui = nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        modules = [
          ./machines/yui.nix
          nixos-hardware.nixosModules.raspberry-pi-4
        ];
      };
    };

    deploy.nodes = {
      konata = {
        hostname = "0upti.me";
        sshUser = "root";
        profiles.system.path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.konata;
      };

      yui = {
        hostname = "yui.home";
        sshUser = "root";
        profiles.system.path = deploy-rs.lib.aarch64-linux.activate.nixos self.nixosConfigurations.yui;
      };
    };

    checks = builtins.mapAttrs (system: deployLib: deployLib.deployChecks self.deploy) deploy-rs.lib;
  };
}
