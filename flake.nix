{
  description = "A mess of NixOS configs";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    systems.url = "github:nix-systems/default";

    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs.systems.follows = "systems";
    };

    flake-compat = {
      url = "github:nix-community/flake-compat";
      flake = false;
    };

    # FIXME: hack to pin minecraft-servers->flake-utils-plus->flake-utils
    flake-utils-plus = {
      url = "github:gytis-ivaskevicius/flake-utils-plus";
      inputs.flake-utils.follows = "flake-utils";
    };

    # FIXME: hack to pin firefox->lib-aggregate->flake-utils
    lib-aggregate = {
      url = "github:nix-community/lib-aggregate";
      inputs.flake-utils.follows = "flake-utils";
    };

    # FIXME: hack to pin conduit->attic->crane
    attic = {
      url = "github:zhaofengli/attic";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        nixpkgs-stable.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        crane.follows = "crane";
        flake-compat.follows = "flake-compat";
      };
    };

    crane = {
      url = "github:ipetkov/crane";
      inputs.nixpkgs.follows = "nixpkgs";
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
        systems.follows = "systems";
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
      url = "github:nix-community/poetry2nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        systems.follows = "systems";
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
        pre-commit-hooks.follows = "pre-commit-hooks";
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

    bootis = {
      url = "gitlab:K900/bootis";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        pre-commit-hooks.follows = "pre-commit-hooks";
      };
    };

    scd4x-exporter = {
      url = "gitlab:K900/scd4x-exporter";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        pre-commit-hooks.follows = "pre-commit-hooks";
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
      url = "github:K900/linux/rk3588-test";
      flake = false;
    };

    mesa-panthor = {
      type = "gitlab";
      host = "gitlab.freedesktop.org";
      owner = "mesa";
      repo = "mesa";
      ref = "63d2aa4eb645e32ea3d5aea453a45aa6a3412e15";
      flake = false;
    };

    conduit = {
      url = "github:girlbossceo/conduwuit";
      inputs = {
        attic.follows = "attic";
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        flake-compat.follows = "flake-compat";
        crane.follows = "crane";
        fenix.follows = "fenix";
      };
    };

    yuzu = {
      url = "git+https://codeberg.org/K900/yuzu-flake.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lix = {
      url = "git+ssh://git@git.lix.systems/lix-project/lix";
      flake = false;
    };

    lix-module = {
      url = "git+ssh://git@git.lix.systems/lix-project/nixos-module";
      inputs = {
        flake-utils.follows = "flake-utils";
        lix.follows = "lix";
        nixpkgs.follows = "nixpkgs";
      };
    };

    trackerlist = {
      url = "github:ngosang/trackerslist";
      flake = false;
    };
  };

  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://nixpkgs-unfree.cachix.org"
      "https://0uptime.cachix.org"
      "https://cache.lix.systems"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "nixpkgs-unfree.cachix.org-1:hqvoInulhbV4nJ9yJOEr+4wxhDV4xq2d1DK7S6Nj6rs="
      "0uptime.cachix.org-1:ctw8yknBLg9cZBdqss+5krAem0sHYdISkw/IFdRbYdE="
      "cache.lix.systems:aBnZUw8zA7H35Cz2RyKFVs3H4PlGTLawyY5KRbvJR8o="
    ];
  };

  outputs =
    inputs:
    with import ./utils/mk-config.nix {
      hostSystem = "x86_64-linux";
      inherit inputs;

      patches =
        f: with f; {
          nixpkgs = [
            # xwayland fix
            (npr 310784 "sha256:199021snhqs38ivb0aykzgl1k7djzpsfxi3cwpvwmykyzq2hn819")
            # greetd/plymouth fix
            (npr 310786 "sha256:1q2j3sa7njkd2nf8zss0zfa25j2nc6xg69rzinl3i2abvkdp2r72")
            # rust workspace dep fix
            (npr 310579 "sha256:0d35y2pfh1frpainr8yssgc0w29ah5lizz4hmpfq34qgc5gdgm9h")
            # asusctl fix
            (npr 310287 "sha256:1ihcqi9aj5l0mpbi0yqsi81ysa7rp7ydz5r7i4dzr7g37a6ds63z")
          ];
          jovian = [
            # Plymouth improvements
            (jpr 341 "sha256:18d1xqpcvkhf00f4pq6d0zv9gpi6swimfn8hgs9vgg3mq29pz5q7")
          ];
        };
    }; rec {
      legacyPackages = patchedNixpkgsBySystem;

      devShells.x86_64-linux.default = pkgs.mkShellNoCC {
        packages = [
          inputs.agenix.packages.x86_64-linux.agenix
          inputs.deploy-rs.packages.x86_64-linux.deploy-rs
          pkgs.cachix
          pkgs.just
        ];

        inherit (inputs.self.checks.x86_64-linux.pre-commit-check) shellHook;
      };

      checks.x86_64-linux = {
        pre-commit-check = inputs.pre-commit-hooks.lib.x86_64-linux.run {
          src = ./.;
          hooks = {
            nixfmt = {
              enable = true;
              package = pkgs.nixfmt-rfc-style;
            };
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
        sayaka = mkSystem { hostname = "sayaka"; };
        sayaka-wsl = mkWslSystem { hostname = "sayaka"; };

        # Personal laptop (new)
        akane = mkSystem { hostname = "akane"; };
        akane-wsl = mkWslSystem { hostname = "akane"; };

        # Personal laptop (old)
        yuki = mkSystem { hostname = "yuki"; };
        yuki-wsl = mkWslSystem { hostname = "yuki"; };

        # Steam Deck
        gura = mkSystem { hostname = "gura"; };

        # 0upti.me server
        konata = mkSystem { hostname = "konata"; };

        # Raspberry Pi 4 SBC
        # yui = mkSystem {
        #   hostname = "yui";
        #   system = "aarch64-linux";
        # };

        # Orange Pi 5 SBC
        qb = mkSystem {
          hostname = "qb";
          system = "aarch64-linux";
        };

        # CM3588 NAS Kit SBC
        index = mkSystem {
          hostname = "index";
          system = "aarch64-linux";
        };

        # Orange Pi 3B SBC
        morgana = mkSystem {
          hostname = "morgana";
          system = "aarch64-linux";
        };

        # fake machine to build a generic ISO image
        __iso = mkSystem {
          hostname = "iso";
          system = "x86_64-linux";
        };
      };

      allMachines =
        let
          toLink = name: value: {
            inherit name;
            path = value.config.system.build.toplevel;
          };
          realConfigurations = pkgs.lib.filterAttrs (k: _: k != "__iso") nixosConfigurations;
          links = pkgs.lib.mapAttrsToList toLink realConfigurations;
        in
        pkgs.linkFarm "all-machines" (
          links
          ++ [
            {
              name = "shell";
              path = devShells.x86_64-linux.default.inputDerivation;
            }
            {
              name = "deploy-rs-aa64";
              path = inputs.deploy-rs.packages.aarch64-linux.deploy-rs;
            }
          ]
        );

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

        # yui = {
        #   hostname = "yui";
        #   sshUser = "root";
        #   fastConnection = true;
        #   profiles.system.path = aarch64-linux.activate.nixos inputs.self.nixosConfigurations.yui;
        # };

        qb = {
          hostname = "qb";
          sshUser = "root";
          fastConnection = true;
          profiles.system.path = aarch64-linux.activate.nixos inputs.self.nixosConfigurations.qb;
        };

        morgana = {
          hostname = "morgana";
          sshUser = "root";
          fastConnection = true;
          profiles.system.path = aarch64-linux.activate.nixos inputs.self.nixosConfigurations.morgana;
        };

        index = {
          hostname = "index";
          sshUser = "root";
          fastConnection = true;
          profiles.system.path = aarch64-linux.activate.nixos inputs.self.nixosConfigurations.index;
        };

        akane = {
          hostname = "akane-l";
          sshUser = "root";
          fastConnection = true;
          profiles.system.path = x86_64-linux.activate.nixos inputs.self.nixosConfigurations.akane;
        };
      };
    };
}
