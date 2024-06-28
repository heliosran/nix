{ lib, pkgs, ... }:
{
  imports = [ ../shared/desktop.nix ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    kernelModules = [ "kvm-intel" ];

    initrd.availableKernelModules = [
      "xhci_pci"
      "ahci"
      "usbhid"
      "usb_storage"
      "sd_mod"
    ];

    loader.bootis = {
      refind.theme.regular = {
        size = "m";
        font.size = 28;
      };
      installAsFallback = true;
    };
  };

  hardware = {
    enableRedistributableFirmware = true;
    graphics.extraPackages = [ pkgs.intel-media-driver ];
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos_root";
      fsType = "bcachefs";
      options = [ "compression=zstd,version_upgrade=compatible,discard" ];
    };

    "/boot" = {
      device = "/dev/disk/by-label/boot";
      fsType = "vfat";
    };
  };

  powerManagement.cpuFreqGovernor = "performance";

  users.users.marina = {
    isNormalUser = true;
    description = "Марина";
  };

  home-manager.users.marina = {
    imports = [ ../shared/home/graphical.nix ];
    home.stateVersion = "24.05";
  };

  services.displayManager.autoLogin.user = lib.mkForce "marina";

  i18n = {
    defaultLocale = lib.mkForce "ru_RU.UTF-8";
    extraLocaleSettings.LC_TIME = lib.mkForce "ru_RU.UTF-8";
  };
  time.timeZone = lib.mkForce "Europe/Samara";

  system = {
    autoUpgrade = {
      enable = true;
      flake = "gitlab:K900/nix";
      operation = "boot";
      persistent = true;
    };

    stateVersion = lib.mkForce "24.05";
  };
}
