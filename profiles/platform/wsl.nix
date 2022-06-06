{
  config,
  modulesPath,
  pkgs,
  inputs,
  ...
}: {
  imports = [
    "${modulesPath}/profiles/minimal.nix"
    "${inputs.nixos-vscode-server}/modules/vscode-server/default.nix"
    inputs.nixos-wsl.nixosModules.wsl
  ];

  wsl = {
    enable = true;
    defaultUser = "k900";
    startMenuLaunchers = false;

    # slows down completion way too much
    interop.includePath = false;

    compatibility.interopPreserveArgvZero = true;

    wslConf.network.hostname = config.networking.hostName;
  };

  environment.systemPackages = [
    inputs.winhibit.defaultPackage."${config.nixpkgs.system}"
  ];

  boot.binfmt.emulatedSystems = ["aarch64-linux"];
}
