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

    interop = {
      register = true;
      # slows down completion way too much
      includePath = false;
      preserveArgvZero = true;
    };

    wslConf.network.hostname = config.networking.hostName;
  };

  environment.systemPackages = [
    inputs.winhibit.defaultPackage."${config.nixpkgs.system}"
    pkgs.wslu
  ];

  # FIXME: workaround for bootspec
  system.build = {
    initialRamdisk = "null";
    initialRamdiskSecretAppender = "null";
  };
}
