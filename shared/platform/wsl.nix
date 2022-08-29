{
  config,
  modulesPath,
  pkgs,
  inputs,
  ...
}: {
  imports = [
    "${modulesPath}/profiles/minimal.nix"
    inputs.nixos-vscode-server.nixosModule
    inputs.nixos-wsl.nixosModules.wsl
  ];

  wsl = {
    enable = true;
    defaultUser = "k900";
    startMenuLaunchers = false;

    # slows down completion way too much
    interop.includePath = false;

    wslConf.network.hostname = config.networking.hostName;
  };

  services.vscode-server.enable = true;

  environment.systemPackages = [
    inputs.winhibit.defaultPackage."${config.nixpkgs.system}"
    pkgs.wslu
  ];
}
