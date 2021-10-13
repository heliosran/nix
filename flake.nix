{
  description = "Flook?";

  inputs = {
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.utils.follows = "flake-utils";
    };

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    flake-utils.url = "github:numtide/flake-utils";

    nixos-wsl = {
      # https://github.com/Trundle/NixOS-WSL/pull/41
      url = "github:ajgrf/NixOS-WSL/env-passthru";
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

    chinatsu = {
      url = "git+ssh://git@gitlab.com/0upti.me/chinatsu";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };

    zero-uptime-api = {
      url = "git+ssh://git@gitlab.com/0upti.me/api";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };

    zero-uptime-ui = {
      url = "git+ssh://git@gitlab.com/0upti.me/ui";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };
  };

  outputs = { self, deploy-rs, nixpkgs, agenix, nixos-wsl, nixos-vscode-server, chinatsu, zero-uptime-api, zero-uptime-ui, nixos-hardware, ... }: {
    nixosConfigurations = {
      sayaka = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [ ./machines/sayaka.nix ];
        specialArgs = { inherit agenix deploy-rs nixos-wsl nixos-vscode-server; };
      };

      yuki = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [ ./machines/yuki.nix ];
        specialArgs = { inherit agenix deploy-rs nixos-wsl nixos-vscode-server; };
      };

      konata = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [ ./machines/konata.nix ];
        specialArgs = { inherit agenix chinatsu zero-uptime-api zero-uptime-ui; };
      };

      yui = nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        modules = [ ./machines/yui.nix ];
        specialArgs = { inherit agenix nixos-hardware; };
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
