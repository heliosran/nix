{
  config,
  options,
  pkgs,
  ...
}: {
  # keep build-deps around
  nix.settings = {
    keep-outputs = true;
    keep-derivations = true;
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
  environment.variables.SSH_AUTH_SOCK = "/tmp/ssh-agent.socket";

  # enable docker
  virtualisation.docker = {
    enable = true;
    storageDriver = "overlay2";
    daemon.settings.dns = ["172.17.0.1"];
  };

  # sneak systemd-resolved into docker
  services.resolved = {
    enable = true;
    extraConfig = ''DNSStubListenerExtra=172.17.0.1'';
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

  home-manager.users.k900.imports = [../home/dev-tools.nix];

  users.users.k900.extraGroups = ["docker"];
}
