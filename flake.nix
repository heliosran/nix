{
  description = "A mess of NixOS configs";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";

    # Just for pinning
    systems.url = "github:nix-systems/default";

    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs.systems.follows = "systems";
    };

    flake-compat = {
      url = "github:nix-community/flake-compat";
      flake = false;
    };

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    nix-github-actions = {
      url = "github:nix-community/nix-github-actions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    crane.url = "github:ipetkov/crane";
    # End stuff just for pinning

    firefox = {
      url = "github:nix-community/flake-firefox-nightly";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-compat.follows = "flake-compat";
        lib-aggregate.inputs.flake-utils.follows = "flake-utils";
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

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
      };
    };

    winhibit = {
      url = "gitlab:K900/winhibit";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        pre-commit-hooks.follows = "pre-commit-hooks";
        cross.inputs = {
          rust-overlay.follows = "rust-overlay";
          naersk.inputs.fenix.follows = "fenix";
        };
      };
    };

    chinatsu = {
      url = "gitlab:0upti.me/chinatsu";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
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

    lanzaboote = {
      url = "git+https://git.afnix.fr/lanzaboote/lanzaboote.git";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        pre-commit-hooks-nix.follows = "pre-commit-hooks";
        crane.follows = "crane";
        flake-parts.follows = "flake-parts";
        rust-overlay.follows = "rust-overlay";
        flake-compat.follows = "flake-compat";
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

    grapevine = {
      type = "gitlab";
      host = "gitlab.computer.surgery";
      owner = "matrix";
      repo = "grapevine";
      ref = "lambda/sss";
      inputs = {
        attic.inputs = {
          crane.follows = "crane";
          flake-compat.follows = "flake-compat";
          flake-parts.follows = "flake-parts";
          nix-github-actions.follows = "nix-github-actions";
          nixpkgs.follows = "nixpkgs";
          nixpkgs-stable.follows = "nixpkgs";
        };
        crane.follows = "crane";
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        flake-compat.follows = "flake-compat";
        fenix.follows = "fenix";
      };
    };

    lix = {
      url = "git+https://gerrit.lix.systems/lix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        pre-commit-hooks.follows = "pre-commit-hooks";
        flake-compat.follows = "flake-compat";
        nix_2_18.inputs.nixpkgs.follows = "nixpkgs";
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
        rust-overlay.follows = "rust-overlay";
      };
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
      url = "github:K900/linux/bpi-r4-618";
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

    arcana = {
      url = "git+https://git.afnix.fr/arcana/arcana.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-output-monitor = {
      url = "github:maralorn/nix-output-monitor";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        git-hooks.follows = "pre-commit-hooks";
        flake-utils.follows = "flake-utils";
      };
    };
  };

  nixConfig = {
    extra-substituters = [
      "https://0uptime.cachix.org"
    ];
    extra-trusted-public-keys = [
      "0uptime.cachix.org-1:ctw8yknBLg9cZBdqss+5krAem0sHYdISkw/IFdRbYdE="
    ];
  };

  outputs =
    inputs:
    with import ./utils/mk-config.nix {
      hostSystem = "x86_64-linux";
      inherit inputs;

      patches =
        p: with p; {
          nixpkgs = [
            # Plasma 6.5.5 (required for 6.6)
            (npr 479711 "sha256-ItYv2ES/lHy2g53VOn6M4f2gTc4vAZZZZ2gKMNrm1is=")
            # p-w-p 1.20 (required for 6.6)
            (npr 479723 "sha256-ZJ1DrJ0eJn5NOGKl+cNGiLJHuoqvLfcKxX/ammaWvv8=")
            # Plasma 6.6 beta
            (npr 479797 "sha256-0YQH2P7N3zuN2oJpeD6lX6PPwkDj+sPXhrDDT2hvOMQ=")
          ];
        };
    }; {
      legacyPackages.x86_64-linux = pkgs;

      devShells.x86_64-linux.default = pkgs.mkShellNoCC {
        packages = [
          inputs.agenix.packages.x86_64-linux.agenix
          (inputs.arcana.packages.x86_64-linux.arcana.override {
            inherit (inputs.lix.packages.x86_64-linux) nix-eval-jobs;
          })
          pkgs.cachix
          pkgs.just
          pkgs.grafana-alloy # for the VSCode plugin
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
            pretty-format-json = {
              enable = true;
              args = [
                "--autofix"
                "--no-ensure-ascii"
              ];
            };
          };
        };
      };

      homeConfigurations = {
        # weird steam deck setup
        k900 = mkHome {
          username = "k900";
          homeDirectory = "/home/deck";
        };
      };

      nixosConfigurations = inputs.self.arcanaHive.nodes;

      allMachines =
        let
          toLink = name: value: {
            inherit name;
            path = value.config.system.build.toplevel;
          };
          links = pkgs.lib.mapAttrsToList toLink inputs.self.nixosConfigurations;
        in
        pkgs.linkFarm "all-machines" links;

      arcanaHive = inputs.arcana.lib.makeHive {
        meta = hiveMeta;

        # Home desktop
        sayaka = mkSystem {
          hostname = "sayaka";
          allowLocalDeployment = true;
        };
        sayaka-wsl = mkWslSystem {
          hostname = "sayaka";
        };

        # Personal laptop (new)
        akane = mkSystem {
          hostname = "akane";
          allowLocalDeployment = true;
        };
        akane-wsl = mkWslSystem {
          hostname = "akane";
        };

        # Tablet
        mami = mkSystem {
          hostname = "mami";
          allowLocalDeployment = true;
        };

        # Work laptop
        retsuko = mkSystem {
          hostname = "retsuko";
          allowLocalDeployment = true;
        };

        # Personal laptop (old)
        # yuki = mkSystem { hostname = "yuki"; };
        # yuki-wsl = mkWslSystem { hostname = "yuki"; };

        # Steam Deck
        gura = mkSystem { hostname = "gura"; };

        # 0upti.me server
        konata = mkSystem { hostname = "konata"; };

        # other 0upti.me server
        miyuki = mkSystem { hostname = "miyuki"; };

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
        # morgana = mkSystem {
        #   hostname = "morgana";
        #   system = "aarch64-linux";
        # };

        # Banana Pi R4 router
        bananya = mkSystem {
          hostname = "bananya";
          system = "aarch64-linux";
        };

        # family computer
        breadloaf = mkSystem { hostname = "breadloaf"; };
      };
    };
}
