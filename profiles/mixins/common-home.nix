{ lib, config, pkgs, ... }:
{
  home = {
    packages = [
      (pkgs.writeShellScriptBin "ipt-vpn" ''
        pin=$(rbw get 'Yubikey PIN')
        sudo openconnect \
          --certificate="pkcs11:id=%01;pin-value=$pin" \
          --authgroup=Dev_"''${1:-test}" \
          --servercert=pin-sha256:88fmkeVtZklRxmd4WxSFxNy0c5n31M1YBG1U4h9Z3Gk= \
          vpn.inplatlabs.ru
      '')
    ];
    stateVersion = "22.11";
  };

  xdg.userDirs = {
    enable = true;
    desktop = "$HOME";
    documents = "$HOME";
    download = "$HOME/downloads";
    music = "$HOME";
    pictures = "$HOME";
    publicShare = "$HOME";
    templates = "$HOME";
    videos = "$HOME";
  };

  programs = {
    micro = {
      enable = true;
      settings = {
        clipboard = "internal";
        colorscheme = "one-dark";
        diffgutter = true;
        indentchar = "space";
        scrollbar = true;
      };
    };

    htop = {
      enable = true;
      settings = {
        hide_kernel_threads = 1;
        hide_userland_threads = 1;
        shadow_other_users = 1;
        show_thread_names = 1;
      } // (with config.lib.htop; leftMeters [
        (bar "AllCPUs4")
      ]) // (with config.lib.htop; rightMeters [
        (bar "Memory")
        (bar "Swap")
        (bar "DiskIO")
        (bar "NetworkIO")
        (text "Systemd")
        (text "Tasks")
        (text "LoadAverage")
      ]);
    };

    mpv = {
      config = {
        hwdec = "auto";
        ytdl-format = "bestvideo+bestaudio";
      };
    };

    rbw = {
      enable = true;
      settings = {
        email = "me@0upti.me";
        base_url = "https://bw.0upti.me/";
        lock_timeout = 60 * 60 * 24;
        pinentry = "tty";
      };
    };

    zellij = {
      enable = true;
      settings = {
        theme = "one-half-dark";
        themes.one-half-dark = {
          bg = [ 40 44 52 ];
          gray = [ 40 44 52 ];
          red = [ 227 63 76 ];
          green = [ 152 195 121 ];
          yellow = [ 229 192 123 ];
          blue = [ 97 175 239 ];
          magenta = [ 198 120 221 ];
          orange = [ 216 133 76 ];
          fg = [ 220 223 228 ];
          cyan = [ 86 182 194 ];
          black = [ 27 29 35 ];
          white = [ 233 225 254 ];
        };
      };
    };

    starship = {
      enable = true;
      settings = let darkgray = "242"; in
        {
          format = lib.concatStrings [
            "$username"
            "$hostname"
            "$directory"
            "$git_branch"
            "$git_state"
            "$git_status"
            "$git_metrics"
            "$cmd_duration"
            "$line_break"
            "$python"
            "$nix_shell"
            "$container"
            "$character"
          ];

          directory = {
            style = "blue";
            read_only = " !";
          };

          character = {
            success_symbol = "[❯](purple)";
            error_symbol = "[❯](red)";
            vicmd_symbol = "[❮](green)";
          };

          git_branch = {
            format = "[$branch]($style)";
            style = darkgray;
          };

          git_status = {
            format = "[[(*$conflicted$untracked$modified$staged$renamed$deleted)](218) ($ahead_behind$stashed)]($style) ";
            style = "cyan";
            conflicted = "​";
            untracked = "​";
            modified = "​";
            staged = "​";
            renamed = "​";
            deleted = "​";
            stashed = "≡";
          };

          git_state = {
            format = " \([$state( $progress_current/$progress_total)]($style)\) ";
            style = "dimmed";
            rebase = "rebase";
            merge = "merge";
            revert = "revert";
            cherry_pick = "pick";
            bisect = "bisect";
            am = "am";
            am_or_rebase = "am/rebase";
          };

          git_metrics.disabled = false;

          cmd_duration = {
            format = "[$duration]($style)";
            style = "yellow";
          };

          python = {
            format = "[$virtualenv]($style)";
            style = darkgray;
          };

          nix_shell = {
            format = "❄️ ";
            style = darkgray;
          };

          username = {
            format = "[$user]($style)";
            style_root = "yellow italic";
            style_user = darkgray;
          };

          hostname = {
            format = "@[$hostname]($style) ";
            style = darkgray;
          };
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

        "kosmos" = {
          hostname = "kos-mos.0upti.me";
          user = "root";
          forwardAgent = true;
        };

        "yui" = {
          hostname = "yui.home";
          user = "root";
          forwardAgent = true;
        };
      };
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    zsh = {
      enable = true;
      initExtra = builtins.readFile ./zshrc;
    };

    git = {
      enable = true;
      delta.enable = true;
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

        url = {
          "ssh://aur@aur.archlinux.org/".insteadOf = "aur:";
          "ssh://git@gitlab.vkpay.ru/".insteadOf = "ipt:";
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

    broot.enable = true;

    fzf = {
      enable = true;
      defaultOptions = [
        "--color=dark"
        "--color=fg:-1,bg:-1,hl:#c678dd,fg+:#ffffff,bg+:#4b5263,hl+:#d858fe"
        "--color=info:#98c379,prompt:#61afef,pointer:#be5046,marker:#e5c07b,spinner:#61afef,header:#61afef"
      ];
    };
  };
}
