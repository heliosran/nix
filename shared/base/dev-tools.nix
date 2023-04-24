{
  config,
  inputs,
  options,
  pkgs,
  ...
}: {
  environment = {
    systemPackages = with pkgs; [
      diskonaut
      lls

      wget # vscode server

      python310
      (poetry.withPlugins (pps: [pps.poetry-plugin-up]))
      pre-commit

      rnix-lsp
      nil

      gnumake
      just

      nixpkgs-review
      nix-update
      inputs.nixpkgs-update.packages.${pkgs.system}.default
      nix-top
      nix-diff
      alejandra
      cachix

      tealdeer

      gh
      glab
      git-revise
      git-absorb

      docker-compose
      kubectl
      kubernetes-helm
      minikube
    ];

    variables.SSH_AUTH_SOCK = "/tmp/ssh-agent.socket";
  };

  # keep build-deps around
  nix.settings = {
    keep-outputs = true;
    keep-derivations = true;
  };

  documentation.enable = true;

  virtualisation.docker = {
    enable = true;
    storageDriver = "overlay2";
    daemon.settings.dns = ["172.17.0.1"];
  };

  services.resolved = {
    enable = true;
    extraConfig = ''DNSStubListenerExtra=172.17.0.1'';
  };

  systemd.services.ssh-agent = {
    wantedBy = ["multi-user.target"];
    environment.SSH_AUTH_SOCK = config.environment.variables.SSH_AUTH_SOCK;
    serviceConfig = {
      ExecStartPre = "${pkgs.coreutils}/bin/rm -f $SSH_AUTH_SOCK";
      ExecStart = "${pkgs.openssh}/bin/ssh-agent -D -a $SSH_AUTH_SOCK";
      User = "k900";
    };
  };

  systemd.services.nix-daemon.environment.SSH_AUTH_SOCK = config.environment.variables.SSH_AUTH_SOCK;

  home-manager.users.k900 = {
    imports = [
      inputs.nix-index-database.hmModules.nix-index
    ];

    programs = {
      rbw = {
        enable = true;
        settings = {
          email = "me@0upti.me";
          base_url = "https://bw.0upti.me/";
          lock_timeout = 60 * 60 * 24;
          pinentry = "tty";
        };
      };

      ssh = {
        enable = true;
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

          "yui" = {
            hostname = "yui.home";
            user = "root";
            forwardAgent = true;
          };

          "qb" = {
            hostname = "qb.home";
            user = "root";
            forwardAgent = true;
          };
        };
      };

      direnv = {
        enable = true;
        nix-direnv.enable = true;
      };

      git = {
        delta = {
          enable = true;
          options.syntax-theme = "OneHalfDark";
        };
        lfs.enable = true;

        userName = "K900";
        userEmail = "me@0upti.me";

        aliases = {
          a = "add";
          br = "branch";
          cc = "commit -v";
          ci = "commit -a -v";
          co = "checkout";
          d = "diff";
          st = "status -s";

          ls = ''log --pretty=format:"%C(yellow)%h%Cred%d\\ %Creset%s%Cblue\\ [%cn]" --decorate'';
          ll = ''log --pretty=format:"%C(yellow)%h%Cred%d\\ %Creset%s%Cblue\\ [%cn]" --decorate --numstat'';

          filelog = "log -u";
          fl = "log -u";

          dl = "!git ll -1";

          dr = ''!f() { git diff "$1"^.."$1"; }; f'';

          fixup = "commit --fixup HEAD";
          fix = "rebase -i --autosquash";

          rhh = "reset --hard HEAD";
          alias = "config --get-regexp ^alias\\.";

          slurp = ''!f() { git add "$@"; git absorb --and-rebase; }; f'';
        };

        extraConfig = {
          color.ui = "auto";
          diff.algorithm = "histogram";
          credential.helper = "store";
          init.defaultBranch = "main";

          branch.autosetuprebase = "always";
          pull.rebase = "merges";
          rebase.autostash = true;

          push.default = "current";

          submodule.recurse = true;
          fetch.recurseSubmodules = true;
          push.recurseSubmodules = false;

          url = {
            "ssh://aur@aur.archlinux.org/".insteadOf = "aur:";
            "ssh://git@gitlab.inplatlabs.ru/".insteadOf = "ipt:";
            "ssh://git@gitlab.com/".insteadOf = "gl:";
            "ssh://git@github.com/".insteadOf = "gh:";
          };

          sendemail = {
            smtpuser = "me@0upti.me";
            smtpserver = "smtp.yandex.ru";
            smtpencryption = "tls";
            smtpserverport = 587;
          };
        };
      };

      man.enable = true;
    };
  };

  programs = {
    command-not-found.enable = false; # replaced with nix-index
    nix-ld = {
      enable = true;

      # for Slint language server
      libraries =
        options.programs.nix-ld.libraries.default
        ++ [
          pkgs.fontconfig
          pkgs.xorg.libX11
          pkgs.xorg.libXcursor
          pkgs.xorg.libXrandr
          pkgs.xorg.libXi
          pkgs.libglvnd
        ];
    };
  };

  users.users.k900.extraGroups = ["docker"];
}
