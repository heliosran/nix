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

    # FIXME: unpin
    mozilla.url = "github:K900/nixpkgs-mozilla";

    firefox = {
      url = "github:colemickens/flake-firefox-nightly";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        cachix.follows = "nixpkgs";
        flake-compat.follows = "flake-compat";
        mozilla.follows = "mozilla";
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

    winhibit = {
      url = "gitlab:K900/winhibit";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        pre-commit-hooks.follows = "pre-commit-hooks";
      };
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

    nix-output-monitor = {
      url = "github:maralorn/nix-output-monitor";
      inputs = {
        nixpkgs.follows = "nixpkgs";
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
          # kde gear update
          (pr 231421 "sha256:0s44kp076jmcyd715pkpxz3d9irxydl184wmgmp4s2xv8zv81xa5")
          # kf5 update
          (pr 231652 "sha256:15qdjr6c1wq3vq95j6z675im12djqdh5mxx474fvmasf9wd7g0kn")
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
        deck = mkHome {username = "deck";};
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
