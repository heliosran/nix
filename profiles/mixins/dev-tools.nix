{
  config,
  pkgs,
  inputs,
  ...
}: {
  environment = {
    systemPackages = with pkgs; [
      broot
      fzf
      diskonaut
      keychain

      wget # vscode server

      python310
      poetry
      pre-commit

      rnix-lsp

      direnv
      nix-direnv

      gnumake
      just

      inputs.agenix.defaultPackage."${config.nixpkgs.system}"
      inputs.deploy-rs.defaultPackage."${config.nixpkgs.system}"
      inputs.alejandra.defaultPackage."${config.nixpkgs.system}"

      nix-index
      nixpkgs-review
      nix-update

      tealdeer

      gh
      glab
      git-revise

      kubectl
      kubernetes-helm
      minikube
    ];

    pathsToLink = ["/share/nix-direnv"];

    variables.SSH_AUTH_SOCK = "/run/ssh-agent.socket";
  };

  documentation.enable = true;

  virtualisation.podman.enable = true;

  systemd.services.ssh-agent = {
    wantedBy = ["multi-user.target"];
    environment.SSH_AUTH_SOCK = config.environment.variables.SSH_AUTH_SOCK;
    serviceConfig.ExecStart="${pkgs.openssh}/bin/ssh-agent -D -a $SSH_AUTH_SOCK";
  };

  systemd.services.nix-daemon.environment.SSH_AUTH_SOCK = config.environment.variables.SSH_AUTH_SOCK;
}
