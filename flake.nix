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

    nixpkgs-mozilla.url = "github:mozilla/nixpkgs-mozilla";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        utils.follows = "flake-utils";
      };
    };

    nixos-wsl = {
      url = "github:K900/NixOS-WSL/native-systemd";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-utils.follows = "flake-utils";
        flake-compat.follows = "flake-compat";
      };
    };

    nixos-vscode-server = {
      url = "github:msteen/nixos-vscode-server";
      inputs.nixpkgs.follows = "nixpkgs";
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
      url = "github:K900/poetry2nix/hack";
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
  };

  outputs = inputs:
    with import ./utils/mk-config.nix {
      inherit inputs;
      patches = f:
        with f; [
          (pr "172237") # bootspec
          (pr "191357") # plasma 5.25.90

          (pr "193662") # FIXME: synapse build fix
        ];
    }; rec {
      nixosConfigurations = {
        sayaka = mkSystem {hostname = "sayaka";};
        sayaka-wsl = mkWslSystem {hostname = "sayaka";};

        yuki = mkSystem {hostname = "yuki";};
        yuki-wsl = mkWslSystem {hostname = "yuki";};

        yui = mkSystem {
          hostname = "yui";
          system = "aarch64-linux";
        };

        misaka = mkSystem {hostname = "misaka";};

        konata = mkSystem {hostname = "konata";};
        umaru = mkSystem {hostname = "umaru";};

        kos-mos = mkSystem {
          hostname = "kos-mos";
          system = "aarch64-linux";
        };
      };

      allMachines = let
        toToplevel = config: config.config.system.build.toplevel;
        allToplevels = map toToplevel (builtins.attrValues nixosConfigurations);
        contents = builtins.concatStringsSep "\n" allToplevels;
      in
        pkgs.writeTextFile {
          name = "all-machines";
          text = contents;
        };

      deploy.nodes = with inputs.deploy-rs.lib; {
        konata = {
          hostname = "konata.0upti.me";
          sshUser = "root";
          profiles.system.path = x86_64-linux.activate.nixos inputs.self.nixosConfigurations.konata;
        };

        kos-mos = {
          hostname = "kos-mos.0upti.me";
          sshUser = "root";
          profiles.system.path = aarch64-linux.activate.nixos inputs.self.nixosConfigurations.kos-mos;
        };

        # umaru = {
        #   hostname = "umaru.0upti.me";
        #   sshUser = "root";
        #   profiles.system.path = x86_64-linux.activate.nixos inputs.self.nixosConfigurations.umaru;
        # };

        yui = {
          hostname = "yui.home";
          sshUser = "root";
          magicRollback = false;
          profiles.system.path = aarch64-linux.activate.nixos inputs.self.nixosConfigurations.yui;
        };
      };

      # FIXME: evaluates everything on current arch even if aarch64-only
      # checks = builtins.mapAttrs (system: deployLib: deployLib.deployChecks inputs.self.deploy) inputs.deploy-rs.lib;
    };
}
