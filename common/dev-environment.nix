{ pkgs, agenix, deploy-rs, ... }:
{
  environment = {
    systemPackages = with pkgs; [
      git
      gitAndTools.delta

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
      deploy-rs.defaultPackage.x86_64-linux
      agenix.defaultPackage.x86_64-linux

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
  documentation.nixos.enable = true;
}
