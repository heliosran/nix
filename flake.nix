{
  description = "A mess of NixOS configs";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    systems.url = "github:nix-systems/default";

    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs.systems.follows = "systems";
    };

    flake-compat = {
      url = "github:nix-community/flake-compat";
      flake = false;
    };

    # FIXME: hack to pin firefox->lib-aggregate->flake-utils
    lib-aggregate = {
      url = "github:nix-community/lib-aggregate";
      inputs.flake-utils.follows = "flake-utils";
    };

    # FIXME: hack to pin grapevine->attic->crane
    attic = {
      url = "github:zhaofengli/attic";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        nixpkgs-stable.follows = "nixpkgs";
        crane.follows = "crane";
        flake-compat.follows = "flake-compat";
      };
    };

    crane.url = "github:ipetkov/crane";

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
      url = "github:Gerg-L/spicetify-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-compat.follows = "flake-compat";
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

    chinatsu = {
      url = "gitlab:0upti.me/chinatsu";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        pre-commit-hooks.follows = "pre-commit-hooks";
      };
    };

    zero-uptime-api = {
      url = "gitlab:0upti.me/api";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        pre-commit-hooks.follows = "pre-commit-hooks";
      };
    };

    zero-uptime-ui = {
      url = "gitlab:0upti.me/ui";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        pre-commit-hooks.follows = "pre-commit-hooks";
      };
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
        flake-compat.follows = "flake-compat";
      };
    };

    linux-rockchip-collabora = {
      url = "github:K900/linux/rk3588-test";
      flake = false;
    };

    grapevine = {
      type = "gitlab";
      host = "gitlab.computer.surgery";
      owner = "matrix";
      repo = "grapevine-fork";
      inputs = {
        attic.follows = "attic";
        # FIXME: unpin
        # nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        flake-compat.follows = "flake-compat";
        crane.follows = "crane";
        fenix.follows = "fenix";
      };
    };

    lix = {
      url = "git+https://gerrit.lix.systems/lix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        pre-commit-hooks.follows = "pre-commit-hooks";
        flake-compat.follows = "flake-compat";
      };
    };

    trackerlist = {
      url = "github:ngosang/trackerslist";
      flake = false;
    };

    aagl = {
      url = "github:ezKEa/aagl-gtk-on-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-compat.follows = "flake-compat";
      };
    };

    amneziawg-linux-kernel-module = {
      url = "github:amnezia-vpn/amneziawg-linux-kernel-module";
      flake = false;
    };

    amneziawg-tools = {
      url = "github:amnezia-vpn/amneziawg-tools";
      flake = false;
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    uboot-bpi-r4 = {
      url = "github:K900/u-boot/bpi-r4";
      flake = false;
    };

    linux-bpi-r4 = {
      url = "github:K900/linux/bpi-r4";
      flake = false;
    };

    splitbrain = {
      url = "gitlab:K900/splitbrain";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        pre-commit-hooks.follows = "pre-commit-hooks";
      };
    };

    ecuador = {
      url = "gitlab:K900/ecuador";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        pre-commit-hooks.follows = "pre-commit-hooks";
      };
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
            # KDE Gear 24.08.3
            (npr 354436 "sha256-7L9PL3A5UAESDMDSFyBaGR1FXi/5QxRoL7hMscrHqC0=")
            # Libreoffice updates
            (npr 354456 "sha256-uc3d2MDOOJvrY151Nb9XoVWqcNXBi3jvmUSgFz7uCjE=")
            # matter fixes
            (npr 354491 "sha256-bRSY9+iHXP0rMUqavJT5He72BDqmPOCxXzHYPzmK59A=")
            # KF 6.8.0
            (npr 354560 "sha256-GnaFYWxT2ABLYPxXRFZxvBdmOwnSIecm9d2Ww5v+ftM=")
            # kernel updates
            (npr 354564 "sha256-1rpj8NphRB1PF2kX8FzzPXmyi8xL4vVI3DJXHXVTfJw=")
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
            nixfmt-rfc-style.enable = true;
            deadnix.enable = true;
            statix.enable = true;
          };
        };
      };

      homeConfigurations = {
        # weird steam deck setup
        k900 = mkHome {
          username = "k900";
          homeDirectory = "/home/deck";
        };
        # work laptop setup
        "i.katsnelson" = mkHome {
          username = "i.katsnelson";
        };
      };

      nixosConfigurations = {
        # Home desktop
        sayaka = mkSystem { hostname = "sayaka"; };
        sayaka-wsl = mkWslSystem { hostname = "sayaka"; };

        # Personal laptop (new)
        akane = mkSystem { hostname = "akane"; };
        akane-wsl = mkWslSystem { hostname = "akane"; };

        # Personal laptop (old)
        # yuki = mkSystem { hostname = "yuki"; };
        # yuki-wsl = mkWslSystem { hostname = "yuki"; };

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

        # Banana Pi R4 router
        bananya = mkSystem {
          hostname = "bananya";
          system = "aarch64-linux";
        };

        # family computer
        breadloaf = mkSystem { hostname = "breadloaf"; };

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

        bananya = {
          hostname = "bananya";
          sshUser = "root";
          fastConnection = true;
          profiles.system.path = aarch64-linux.activate.nixos inputs.self.nixosConfigurations.bananya;
        };

        akane = {
          hostname = "akane";
          sshUser = "root";
          fastConnection = true;
          profiles.system.path = x86_64-linux.activate.nixos inputs.self.nixosConfigurations.akane;
        };

        breadloaf = {
          hostname = "breadloaf";
          sshUser = "root";
          profiles.system.path = x86_64-linux.activate.nixos inputs.self.nixosConfigurations.breadloaf;
        };
      };
    };
}
