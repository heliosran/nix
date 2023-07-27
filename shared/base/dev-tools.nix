{
  config,
  inputs,
  options,
  pkgs,
  ...
}: {
  imports = [inputs.nixseparatedebuginfod.nixosModules.default];
  services.nixseparatedebuginfod.enable = true;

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
  environment.variables.SSH_AUTH_SOCK = "/tmp/ssh-agent.socket";

  # enable podman, pretend it's docker
  virtualisation.podman = {
    enable = true;
    defaultNetwork.settings.dns_enabled = true;
    dockerSocket.enable = true;
  };
  security.sudo.extraConfig = ''
    %podman ALL=(ALL) NOPASSWD: /run/current-system/sw/bin/podman
  '';
  environment.variables.CONTAINER_HOST = "unix:///run/podman/podman.sock";

  programs = {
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
  };

  home-manager.users.k900.imports = [../home/dev-tools.nix];

  users.users.k900.extraGroups = ["podman"];
}
