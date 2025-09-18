{
  config,
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ./base/common-config.nix
    ./base/dev-tools.nix
    inputs.nixos-wsl.nixosModules.wsl
  ];

  boot.bootspec.enable = false;

  wsl = {
    enable = true;
    defaultUser = "k900";
    startMenuLaunchers = false;

    # slows down completion way too much
    interop.includePath = false;

    wslConf.network.hostname = config.networking.hostName;
  };

  environment = {
    etc."modules-load.d/wsl.conf".text = ''
      zram
    '';

    systemPackages = [
      inputs.winhibit.packages."${pkgs.stdenv.hostPlatform.system}".winhibit
      pkgs.wslu
    ];
  };

  networking.firewall.enable = false;

  # https://github.com/microsoft/WSL/blob/2eac1dafeca0d88320ff2260c5d5fe5dbb09cd33/src/linux/init/main.cpp#L3796
  services.chrony = {
    enable = true;
    extraConfig = ''
      makestep 1.0 3
      leapsectz right/UTC
      refclock PHC /dev/ptp0 poll 3 dpoll -2 offset 0
    '';
  };

  # very shitty OOM killer, to make up for WSL not having PSI
  systemd.services.nix-daemon.serviceConfig.MemoryMax = "95%";

  time.timeZone = "Europe/Moscow";
}
