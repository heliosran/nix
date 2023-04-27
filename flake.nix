{
  description = "A mess of NixOS configs";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    flake-utils.url = "github:numtide/flake-utils";
    flake-compat = {
      url = "github:edolstra/flake-compat";
      flake = false;
    };

    # FIXME: hack to pin flake-utils
    flake-utils-plus = {
      url = "github:gytis-ivaskevicius/flake-utils-plus";
      inputs.flake-utils.follows = "flake-utils";
    };

    firefox = {
      url = "github:colemickens/flake-firefox-nightly";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        cachix.follows = "nixpkgs";
        flake-compat.follows = "flake-compat";
      };
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        flake-compat.follows = "flake-compat";
      };
    };

    # FIXME: unfork
    jovian = {
      url = "github:K900/Jovian-NixOS/haxes";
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
        flake-compat.follows = "flake-compat";
      };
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
        pre-commit-hooks.follows = "pre-commit-hooks";
      };
    };

    zero-uptime-api = {
      url = "git+ssh://git@gitlab.com/0upti.me/api";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        pre-commit-hooks.follows = "pre-commit-hooks";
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
        utils.follows = "flake-utils-plus";
      };
    };

    jq-zsh-plugin = {
      url = "github:reegnz/jq-zsh-plugin";
      flake = false;
    };

    poetry-zsh-plugin = {
      url = "gitlab:K900/poetry-zsh-plugin";
      flake = false;
    };

    fzf-tab-completion = {
      url = "github:lincheney/fzf-tab-completion";
      flake = false;
    };

    nix-index-database = {
      url = "github:Mic92/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # FIXME: hack to pin mmdoc
    mmdoc = {
      url = "github:ryantm/mmdoc";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixpkgs-update = {
      url = "github:ryantm/nixpkgs-update";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        mmdoc.follows = "mmdoc";
      };
    };

    bootis = {
      url = "gitlab:K900/bootis";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
      };
    };

    scd4x-exporter = {
      url = "gitlab:K900/scd4x-exporter";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
      };
    };

    pre-commit-hooks = {
      url = "github:cachix/pre-commit-hooks.nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        flake-compat.follows = "flake-compat";
      };
    };

    mesa-panfork = {
      url = "gitlab:panfork/mesa/csf";
      flake = false;
    };

    linux-rockchip = {
      url = "github:armbian/linux-rockchip/rockchip-5.10";
      flake = false;
    };
  };

  outputs = inputs:
    with import ./utils/mk-config.nix {
      hostSystem = "x86_64-linux";
      inherit inputs;
      patches = f:
        with f; [
          # tdesktop fix
          (pr 228410 "sha256:1c4k9fr9v0vim6cskxig73sisrvadii99kkmzqbgmil2cs51maz4")
          # tempo update
          (pr 228381 "sha256:11im719v05wwv7z5d4fvcibfcpbqkbdh8db846yqgm1k70vfjr5s")
        ];
    }; rec {
      legacyPackages = patchedNixpkgsBySystem;

      devShells.x86_64-linux.default = pkgs.mkShellNoCC {
        packages = [
          inputs.agenix.packages.x86_64-linux.agenix
          inputs.deploy-rs.packages.x86_64-linux.deploy-rs
        ];

        inherit (inputs.self.checks.x86_64-linux.pre-commit-check) shellHook;
      };

      checks.x86_64-linux = {
        pre-commit-check = inputs.pre-commit-hooks.lib.x86_64-linux.run {
          src = ./.;
          hooks = {
            alejandra.enable = true;
            deadnix.enable = true;
            statix.enable = true;
          };
        };
      };

      homeConfigurations = {
        # default user on Steam Deck / SteamOS
        deck = inputs.home-manager.lib.homeManagerConfiguration {
          pkgs = patchedNixpkgsBySystem.x86_64-linux;
          modules = [
            ./shared/home
            ./shared/home/dev-tools.nix
            {
              home = {
                username = "deck";
                homeDirectory = "/home/deck";
              };
              programs.home-manager.enable = true;
            }
          ];
          extraSpecialArgs = {inherit inputs;};
        };
      };

      nixosConfigurations = {
        # Home desktop
        sayaka = mkSystem {hostname = "sayaka";};
        sayaka-wsl = mkWslSystem {hostname = "sayaka";};

        # Personal laptop (new)
        akane = mkSystem {hostname = "akane";};
        akane-wsl = mkWslSystem {hostname = "akane";};

        # Personal laptop (old)
        yuki = mkSystem {hostname = "yuki";};
        yuki-wsl = mkWslSystem {hostname = "yuki";};

        # Work laptop
        misaka = mkSystem {hostname = "misaka";};

        # Steam Deck (unused)
        gura = mkSystem {hostname = "gura";};

        # 0upti.me server
        konata = mkSystem {hostname = "konata";};

        # Raspberry Pi 4 SBC
        yui = mkSystem {
          hostname = "yui";
          system = "aarch64-linux";
        };

        # Orange Pi 5 SBC
        qb = mkSystem {
          hostname = "qb";
          system = "aarch64-linux";
        };
      };

      allMachines = let
        toLink = name: value: {
          inherit name;
          path = value.config.system.build.toplevel;
        };
        links = pkgs.lib.mapAttrsToList toLink nixosConfigurations;
      in
        pkgs.linkFarm "all-machines" links;

      deploy.nodes = with inputs.deploy-rs.lib; {
        gura = {
          hostname = "gura.home";
          sshUser = "root";
          profiles.system.path = x86_64-linux.activate.nixos inputs.self.nixosConfigurations.gura;
        };

        konata = {
          hostname = "konata.0upti.me";
          sshUser = "root";
          profiles.system.path = x86_64-linux.activate.nixos inputs.self.nixosConfigurations.konata;
        };

        yui = {
          hostname = "yui.home";
          sshUser = "root";
          magicRollback = false;
          profiles.system.path = aarch64-linux.activate.nixos inputs.self.nixosConfigurations.yui;
        };

        qb = {
          hostname = "qb.home";
          sshUser = "root";
          profiles.system.path = aarch64-linux.activate.nixos inputs.self.nixosConfigurations.qb;
        };
      };
    };
}
