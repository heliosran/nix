{
  description = "Flook?";

  inputs = {
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.utils.follows = "flake-utils";
    };

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    flake-utils.url = "github:numtide/flake-utils";

    nixos-wsl = {
      # https://github.com/Trundle/NixOS-WSL/pull/41
      url = "github:ajgrf/NixOS-WSL/env-passthru";
      flake = false;
    };

    nix-darwin = {
      url = "github:lnl7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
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

  outputs = inputs: {
    nixosConfigurations = with inputs.nixpkgs.lib; {
      sayaka = nixosSystem {
        system = "x86_64-linux";
        modules = [ ./machines/sayaka.nix ];
        specialArgs = { inherit (inputs) agenix deploy-rs nixos-wsl nixos-vscode-server; };
      };

      yuki = nixosSystem {
        system = "x86_64-linux";
        modules = [ ./machines/yuki.nix ];
        specialArgs = { inherit (inputs) agenix deploy-rs nixos-wsl nixos-vscode-server; };
      };

      konata = nixosSystem {
        system = "x86_64-linux";
        modules = [ ./machines/konata.nix ];
        specialArgs = { inherit (inputs) agenix chinatsu zero-uptime-api zero-uptime-ui; };
      };

      yui = nixosSystem {
        system = "aarch64-linux";
        modules = [ ./machines/yui.nix ];
        specialArgs = { inherit (inputs) agenix nixos-hardware; };
      };
    };

    darwinConfigurations.osaka = inputs.nix-darwin.lib.darwinSystem {
      system = "x86_64-darwin";
      modules = [ ./machines/osaka.nix ];
      specialArgs = { inherit (inputs) agenix deploy-rs; };
    };

    deploy.nodes = with inputs.deploy-rs.lib; {
      konata = {
        hostname = "0upti.me";
        sshUser = "root";
        profiles.system.path = x86_64-linux.activate.nixos inputs.self.nixosConfigurations.konata;
      };

      yui = {
        hostname = "yui.home";
        sshUser = "root";
        profiles.system.path = aarch64-linux.activate.nixos inputs.self.nixosConfigurations.yui;
      };
    };

    checks = builtins.mapAttrs (system: deployLib: deployLib.deployChecks inputs.self.deploy) inputs.deploy-rs.lib;
  };
}
