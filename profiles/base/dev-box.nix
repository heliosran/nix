{ config, pkgs, inputs, ... }:
{
  time.timeZone = "Europe/Moscow";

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

      inputs.agenix.defaultPackage."${config.nixpkgs.system}"
      inputs.deploy-rs.defaultPackage."${config.nixpkgs.system}"

      nix-index
    ];

    pathsToLink = [ "/share/nix-direnv" ];
  };

  documentation.enable = true;
}
