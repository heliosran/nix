{
  description = "A mess of NixOS configs";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    flake-utils.url = "github:numtide/flake-utils";
    flake-compat = {
      url = "github:nix-community/flake-compat";
      flake = false;
    };

    # FIXME: hack to pin minecraft-servers->flake-utils-plus->flake-utils
    flake-utils-plus = {
      url = "github:gytis-ivaskevicius/flake-utils-plus";
      inputs.flake-utils.follows = "flake-utils";
    };

    # FIXME: hack to pin conduit->crane->flake-compat
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
      };
    };

    # FIXME: hack to pin firefox->lib-aggregate->flake-utils
    lib-aggregate = {
      url = "github:nix-community/lib-aggregate";
      inputs.flake-utils.follows = "flake-utils";
    };

    crane = {
      url = "github:ipetkov/crane";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        flake-compat.follows = "flake-compat";
        rust-overlay.follows = "rust-overlay";
      };
    };

    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    firefox = {
      url = "github:nix-community/flake-firefox-nightly";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        cachix.follows = "nixpkgs";
        flake-compat.follows = "flake-compat";
        lib-aggregate.follows = "lib-aggregate";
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

    nix-ld-rs = {
      url = "github:nix-community/nix-ld-rs";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        flake-compat.follows = "flake-compat";
        rust-overlay.follows = "rust-overlay";
      };
    };

    nixseparatedebuginfod = {
      url = "github:symphorien/nixseparatedebuginfod";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
      };
    };

    jovian = {
      url = "github:Jovian-Experiments/Jovian-NixOS";
      flake = false;
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        utils.follows = "flake-utils";
        flake-compat.follows = "flake-compat";
      };
    };

    spicetify-nix = {
      url = "github:the-argus/spicetify-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
      };
    };

    rust-cross-windows = {
      url = "gitlab:K900/rust-cross-windows";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        pre-commit-hooks.follows = "pre-commit-hooks";
        fenix.follows = "fenix";
      };
    };

    winhibit = {
      url = "gitlab:K900/winhibit";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        pre-commit-hooks.follows = "pre-commit-hooks";
        cross.follows = "rust-cross-windows";
      };
    };

    poetry2nix = {
      # FIXME: unpin
      url = "github:K900/poetry2nix/new-bootstrap-fixes";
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

    fzf-tab-completion = {
      url = "github:lincheney/fzf-tab-completion";
      flake = false;
    };

    nix-index-database = {
      url = "github:Mic92/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-output-monitor = {
      url = "github:maralorn/nix-output-monitor";
      inputs = {
        # FIXME: pinned to haskell-update upstream
        # nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        pre-commit-hooks.follows = "pre-commit-hooks";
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

    linux-rockchip-collabora = {
      type = "gitlab";
      owner = "hardware-enablement%2Frockchip-3588";
      repo = "linux";
      ref = "rk3588";
      host = "gitlab.collabora.com";
      flake = false;
    };

    conduit = {
      url = "gitlab:famedly/conduit";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        crane.follows = "crane";
        fenix.follows = "fenix";
      };
    };

    # FIXME: building from master for EA App support
    lutris = {
      url = "github:lutris/lutris";
      flake = false;
    };
  };

  outputs = inputs:
    with import ./utils/mk-config.nix {
      hostSystem = "x86_64-linux";
      inherit inputs;
      patches = f:
        with f; {
          nixpkgs = [
            # kde gear 23.08.2
            (npr 260682 "sha256:01gfcxsgv6w96n9adfq5gybh89yg0gfmmc4irbhc0fdbsff5xxfy")
            # wireplumber 0.4.15
            (npr 260839 "sha256:00jp3bwm97bgd1vbnpjqj48q03sv7pvmn7pxcz8431hks20zs9ny")
            # xkb eval fix
            (npr 260779 "sha256:0j7mlzjbawaj4i51wzz9affhggm9k92jhdl33rgx3gbba9x9yws4")
          ];
          jovian = [
            # gamescope bump
            (jpr 175 "sha256:0b8map1d63qyg0fp832hw7mpxy7n0y35hx4j4jjaq330ij9frda1")
          ];
        };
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

      # weird steam deck setup
      homeConfigurations.k900 = mkHome {
        username = "k900";
        homeDirectory = "/home/deck";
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

        # Steam Deck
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

        # fake machine to build a generic ISO image
        __iso = mkSystem {
          hostname = "iso";
          system = "x86_64-linux";
        };
      };

      allMachines = let
        toLink = name: value: {
          inherit name;
          path = value.config.system.build.toplevel;
        };
        links = pkgs.lib.mapAttrsToList toLink nixosConfigurations;
      in
        pkgs.linkFarm "all-machines" (links
          ++ [
            {
              name = "shell";
              path = devShells.x86_64-linux.default.inputDerivation;
            }
          ]);

      deploy.nodes = with inputs.deploy-rs.lib; {
        gura = {
          hostname = "gura";
          sshUser = "root";
          fastConnection = true;
          profiles.system.path = x86_64-linux.activate.nixos inputs.self.nixosConfigurations.gura;
        };

        konata = {
          hostname = "konata.0upti.me";
          sshUser = "root";
          profiles.system.path = x86_64-linux.activate.nixos inputs.self.nixosConfigurations.konata;
        };

        yui = {
          hostname = "yui";
          sshUser = "root";
          fastConnection = true;
          profiles.system.path = aarch64-linux.activate.nixos inputs.self.nixosConfigurations.yui;
        };

        qb = {
          hostname = "qb";
          sshUser = "root";
          fastConnection = true;
          profiles.system.path = aarch64-linux.activate.nixos inputs.self.nixosConfigurations.qb;
        };
      };
    };
}
