{
  config,
  inputs,
  options,
  pkgs,
  ...
}: {
  imports = [inputs.nixseparatedebuginfod.nixosModules.default];

  services = {
    nixseparatedebuginfod.enable = true;
    pcscd.enable = true;
  };

  # shared ssh-agent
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

  virtualisation = {
    podman = {
      enable = true;
      defaultNetwork.settings.dns_enabled = true;
      dockerSocket.enable = true;
    };

    libvirtd = {
      enable = true;
      qemu = {
        ovmf.packages = [pkgs.OVMFFull.fd];
        swtpm.enable = true;
      };
    };
  };

  programs = {
    adb.enable = true;
    command-not-found.enable = false; # replaced with nix-index
    nix-ld = {
      enable = true;
      package = inputs.nix-ld-rs.packages.${pkgs.system}.nix-ld-rs;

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
    wireshark = {
      enable = true;
      package = pkgs.wireshark-qt;
    };
  };

  environment = {
    # FIXME: makes yubikeys work with openconnect, upstream into nixpkgs?
    etc."gnutls/pkcs11.conf".text = "load=${pkgs.opensc}/lib/pkcs11/opensc-pkcs11.so";

    systemPackages = with pkgs; [virt-manager];

    variables = {
      # always use rootful podman
      CONTAINER_HOST = "unix:///run/podman/podman.sock";
      # use shared ssh agent
      SSH_AUTH_SOCK = "/tmp/ssh-agent.socket";
    };
  };

  # allow podman without sudo for minikube
  security.sudo.extraConfig = ''
    %podman ALL=(ALL) NOPASSWD: /run/current-system/sw/bin/podman
  '';

  home-manager.users.k900.imports = [../home/dev-tools.nix];

  users.users.k900.extraGroups = ["adbusers" "libvirtd" "podman" "wireshark"];
}
