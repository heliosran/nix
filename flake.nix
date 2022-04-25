{
  description = "Flook?";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    flake-utils.url = "github:numtide/flake-utils";

    nixpkgs-mozilla.url = "github:mozilla/nixpkgs-mozilla";

    nixos-wsl = {
      # FIXME: remove after we figure out interop
      url = "github:K900/NixOS-WSL";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
      };
    };

    nixos-vscode-server = {
      url = "github:msteen/nixos-vscode-server";
      flake = false;
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        utils.follows = "flake-utils";
      };
    };

    alejandra = {
      url = "github:kamadorueda/alejandra";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    winhibit = {
      url = "gitlab:K900/winhibit";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    poetry2nix = {
      url = "github:nix-community/poetry2nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
      };
    };

    chinatsu = {
      url = "git+ssh://git@gitlab.com/0upti.me/chinatsu";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        poetry2nix.follows = "poetry2nix";
      };
    };

    zero-uptime-api = {
      url = "git+ssh://git@gitlab.com/0upti.me/api";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
      };
    };

    zero-uptime-ui = {
      url = "git+ssh://git@gitlab.com/0upti.me/ui";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
      };
    };

    minecraft-servers = {
      url = "github:jyooru/nix-minecraft-servers";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
      };
    };
  };

  outputs = inputs:
    with import ./utils/mk-config.nix {
      inherit inputs;
      patches = f:
        with f; [
          (pr "168706") # Prometheus 2.35
          (pr "169600") # KDE Gear 22.04
          (pr "170201") # Nginx fix
        ];
    }; {
      nixosConfigurations = {
        sayaka = mkSystem {hostname = "sayaka";};
        sayaka-wsl = mkWslSystem {hostname = "sayaka";};

        yuki = mkSystem {hostname = "yuki";};
        yuki-wsl = mkWslSystem {hostname = "yuki";};

        konata = mkSystem {hostname = "konata";};

        misaka = mkSystem {hostname = "misaka";};

        kos-mos = mkSystem {
          hostname = "kos-mos";
          system = "aarch64-linux";
        };

        yui = mkSystem {
          hostname = "yui";
          system = "aarch64-linux";
        };
      };

      deploy.nodes = with inputs.deploy-rs.lib; {
        konata = {
          hostname = "0upti.me";
          sshUser = "root";
          profiles.system.path = x86_64-linux.activate.nixos inputs.self.nixosConfigurations.konata;
        };

        kos-mos = {
          hostname = "kos-mos.0upti.me";
          sshUser = "root";
          profiles.system.path = aarch64-linux.activate.nixos inputs.self.nixosConfigurations.kos-mos;
        };

        yui = {
          hostname = "yui.home";
          sshUser = "root";
          magicRollback = false;
          profiles.system.path = aarch64-linux.activate.nixos inputs.self.nixosConfigurations.yui;
        };
      };

      checks = builtins.mapAttrs (system: deployLib: deployLib.deployChecks inputs.self.deploy) inputs.deploy-rs.lib;
    };
}
