{ pkgs, agenix, deploy-rs, ... }:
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
      rustup
      yarn
      pre-commit

      gnumake
      nixopsUnstable
      deploy-rs.defaultPackage.${builtins.currentSystem}
      agenix.defaultPackage.${builtins.currentSystem}

      rnix-lsp

      direnv
      nix-direnv
    ];

    pathsToLink = [ "/share/nix-direnv" ];
  };

  nixpkgs.overlays = [
    (self: super: { nix-direnv = super.nix-direnv.override { enableFlakes = true; }; })
  ];

  documentation.enable = true;
  # documentation.nixos.enable = true;
}
