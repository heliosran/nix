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
    automountOptions = "metadata,uid=1001,gid=1000";

    # slows down completion way too much
    interop.includePath = false;
  };

  # FIXME: remove when https://github.com/nix-community/NixOS-WSL/pull/84 is merged
  boot.binfmt.registrations.WSLInterop.preserveArgvZero = true;

  environment.systemPackages = [
    inputs.winhibit.defaultPackage."${config.nixpkgs.system}"
  ];

  boot.binfmt.emulatedSystems = ["aarch64-linux"];
}
