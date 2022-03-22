{
  description = "Flook?";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    flake-utils.url = "github:numtide/flake-utils";

    nixpkgs-mozilla.url = "github:K900/nixpkgs-mozilla";

    nixos-wsl = {
      url = "github:nzbr/NixOS-WSL/main";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
      };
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
          # plasma 5.24.3
          (pr "164384")

          # n8n 0.169.0
          (pr "165066")

          # openconnect p11kit
          (pr "161995")

          # pipewire fixes
          (pr "165231")
        ];
    }; {
      nixosConfigurations = {
        sayaka = mkSystem {hostname = "sayaka";};
        sayaka-wsl = mkWslSystem {hostname = "sayaka";};

        yuki = mkSystem {hostname = "yuki";};
        yuki-wsl = mkWslSystem {hostname = "yuki";};

        konata = mkSystem {hostname = "konata";};

        kos-mos = mkSystem {
          hostname = "kos-mos";
          system = "aarch64-linux";
        };

        yui = mkSystem {
          hostname = "yui";
          system = "aarch64-linux";
        };
      };

      darwinConfigurations.osaka = inputs.nix-darwin.lib.darwinSystem {
        system = "x86_64-darwin";
        modules = [./machines/osaka.nix];
        specialArgs = {
          inputs =
            inputs
            // {
              nixpkgs = inputs.nixpkgs-darwin;
              darwin = inputs.nix-darwin;
            };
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
