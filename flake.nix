{
  description = "Flook?";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    chinatsu.url = "git+ssh://git@gitlab.com/0upti.me/chinatsu";
    zero-uptime-api.url = "git+ssh://git@gitlab.com/0upti.me/api";
    zero-uptime-ui.url = "git+ssh://git@gitlab.com/0upti.me/ui";
  };

  outputs = { nixpkgs, nixos-hardware, chinatsu, zero-uptime-api, zero-uptime-ui, ... }: {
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
