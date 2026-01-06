{
  inputs,
  pkgs,
  ...
}:
{
  imports = [ inputs.nix-index-database.homeModules.nix-index ];

  home = {
    packages = with pkgs; [
      libarchive # for bsdtar
      bat
      dua
      lls
      lurk

      wget # vscode server

      python3
      poetry
      uv

      nil

      nixpkgs-review
      nix-update
      nix-diff
      nix-init
      nix-tree
      nixfmt
      inputs.nix-output-monitor.packages.${pkgs.stdenv.hostPlatform.system}.default
      hydra-check

      gitoxide
      glab
      git-revise
      git-absorb
      git-gr

      perf

      ast-grep

      docker-compose

      android-tools
    ];
  };

  programs = {
    difftastic = {
      enable = true;
      git.enable = true;
      options = {
        background = "dark";
        display = "inline";
      };
    };

    rbw = {
      enable = true;
      settings = {
        email = "me@0upti.me";
        base_url = "https://bw.0upti.me/";
        lock_timeout = 60 * 60 * 24;
        pinentry = pkgs.pinentry-tty;
      };
    };

    ssh = {
      enable = true;
      # to be deprecated
      enableDefaultConfig = false;

      matchBlocks = {
        "r0" = {
          hostname = "0upti.me";
          user = "root";
          forwardAgent = true;
        };

        "konata" = {
          hostname = "konata.0upti.me";
          user = "root";
          forwardAgent = true;
        };

        "miyuki" = {
          hostname = "miyuki.0upti.me";
          user = "root";
          forwardAgent = true;
        };

        "yui" = {
          hostname = "yui";
          user = "root";
          forwardAgent = true;
        };

        "qb" = {
          hostname = "qb";
          user = "root";
          forwardAgent = true;
        };

        "morgana" = {
          hostname = "morgana";
          user = "root";
          forwardAgent = true;
        };

        "index" = {
          hostname = "index";
          user = "root";
          forwardAgent = true;
        };

        "gura" = {
          hostname = "gura";
          user = "root";
          forwardAgent = true;
        };

        "bananya" = {
          hostname = "bananya";
          user = "root";
          forwardAgent = true;
        };
      };
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
      # this is to hide most of the logspam
      config.log_filter = "ignore-everything-forever";
    };

    gh = {
      enable = true;
      gitCredentialHelper.enable = true;
    };

    man.enable = true;

    nix-index.enable = true;
    nix-index-database.comma.enable = true;

    nushell.environmentVariables = rec {
      # HACK to make rbw not spawn its own agent
      # if the systemd-managed one hasn't started yet
      RBW_AGENT = "true";
      # always use rootless podman
      CONTAINER_HOST = "unix:///run/user/1000/podman/podman.sock";
      DOCKER_HOST = CONTAINER_HOST;
    };
  };

  systemd.user.services = {
    rbw-agent = {
      Unit.Description = "rbw agent";

      Service = {
        Type = "simple";
        RuntimeDirectory = "rbw";
        ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p %h/.local/share/rbw/";
        ExecStart = "${pkgs.rbw}/bin/rbw-agent --no-daemonize";
      };

      Install.WantedBy = [ "default.target" ];
    };

    adb-server = {
      Unit.Description = "adb server daemon";

      Service = {
        Type = "simple";
        ExecStart = "${pkgs.android-tools}/bin/adb -a nodaemon server start";
      };

      Install.WantedBy = [ "default.target" ];
    };
  };
}
