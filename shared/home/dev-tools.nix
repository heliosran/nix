{
  lib,
  inputs,
  pkgs,
  ...
}:
{
  imports = [ inputs.nix-index-database.hmModules.nix-index ];

  home = {
    packages = with pkgs; [
      libarchive # for bsdtar
      bat
      dua
      lls

      wget # vscode server

      python3
      poetry
      uv

      nh

      nil

      nixpkgs-review
      nix-update
      nix-diff
      nix-init
      nix-tree
      nixfmt-rfc-style
      nix-output-monitor
      hydra-check

      gitoxide
      glab
      git-revise
      git-absorb
      git-gr

      linuxPackages_latest.perf

      wcurl

      ast-grep
    ];
  };

  programs = {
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
    };

    git = {
      difftastic = {
        enable = true;
        background = "dark";
        display = "inline";
      };
      lfs.enable = true;

      userName = "K900";
      userEmail = "me@0upti.me";

      signing.format = "ssh";

      aliases = {
        a = "add";
        br = "branch";
        cc = "commit -v";
        ci = "commit -a -v";
        co = "checkout";
        d = "diff";
        st = "status -s";

        ls = ''log --pretty=format:"%C(yellow)%h%Cred%d %Creset%s%Cblue [%cn]" --decorate'';
        ll = ''log --pretty=format:"%C(yellow)%h%Cred%d %Creset%s%Cblue [%cn]" --decorate --numstat'';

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

      includes = [
        {
          condition = "hasconfig:remote.*.url:tcs:*/**";
          contents.user = {
            email = "i.katsnelson@tbank.ru";
            name = "Ilya Katsnelson";
          };
        }
      ];

      extraConfig = {
        color.ui = "auto";
        diff.algorithm = "histogram";
        merge.conflictstyle = "zdiff3";
        credential = {
          helper = "store";
          "https://gitlab.com".helper = "${lib.getExe pkgs.glab} auth git-credential";
        };
        init.defaultBranch = "main";

        branch.autosetuprebase = "always";
        pull.rebase = "merges";
        rebase.autostash = true;
        rebase.updateRefs = true;

        fetch = {
          prune = true;
          recurseSubmodules = true;
        };

        commit.verbose = true;
        rerere.enabled = true;

        branch.sort = "-committerdate";
        tag.sort = "-taggerdate";
        log.date = "iso";

        push = {
          default = "current";
          autosetupremote = true;
        };

        submodule.recurse = true;
        push.recurseSubmodules = false;
        status.submoduleSummary = true;
        diff.submodule = "log";

        url = {
          "ssh://aur@aur.archlinux.org/".insteadOf = "aur:";
          "ssh://git@codeberg.org/".insteadOf = "cb:";
          "ssh://git@gitlab.freedesktop.org/".insteadOf = "fdo:";
          "ssh://git@github.com/".insteadOf = "gh:";
          "ssh://git@gitlab.com/".insteadOf = "gl:";
          "ssh://git@invent.kde.org/".insteadOf = "kde:";
          "ssh://git@git.lix.systems/".insteadOf = "lix:";
          "ssh://git@gitlab.tcsbank.ru:7999/".insteadOf = "tcs:";
        };

        sendemail = {
          smtpuser = "me@0upti.me";
          smtpserver = "smtp.yandex.ru";
          smtpencryption = "tls";
          smtpserverport = 587;
        };
      };
    };

    gh = {
      enable = true;
      gitCredentialHelper.enable = true;
    };

    man.enable = true;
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
