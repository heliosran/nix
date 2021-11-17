{ pkgs, ... }:
{
  time.timeZone = "Europe/Moscow";

  environment = {
    systemPackages = with pkgs; [
      broot
      fzf
      diskonaut
      keychain

      wget # vscode server

      python39
      poetry
      pre-commit

      rnix-lsp

      direnv
      nix-direnv
    ];

    pathsToLink = [ "/share/nix-direnv" ];
  };

  documentation.enable = true;
}
