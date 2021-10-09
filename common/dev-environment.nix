{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    wget # vscode server

    poetry
    rustup
    yarn
    pre-commit

    gnumake
    nixopsUnstable
  ];
}
