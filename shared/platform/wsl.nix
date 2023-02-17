{
  config,
  pkgs,
  inputs,
  ...
}: {
  imports = [
    inputs.nixos-vscode-server.nixosModules.default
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

  services.vscode-server = {
    enable = true;
    enableFHS = true;
  };

  environment.systemPackages = [
    inputs.winhibit.packages."${config.nixpkgs.system}".winhibit
    pkgs.wslu
  ];

  systemd.services."user-runtime-dir@".serviceConfig = {
    ExecStart = ["" "${pkgs.coreutils}/bin/true"];
    ExecStop = ["" "${pkgs.coreutils}/bin/true"];
  };
}
