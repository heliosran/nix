{ lib, pkgs, ... }:
{
  imports = [ ../shared/desktop.nix ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;

    kernelModules = [
      "kvm-intel"
      # for iwd 802.1x
      "pkcs8_key_parser"
    ];
    initrd.availableKernelModules = [
      "xhci_pci"
      "thunderbolt"
      "nvme"
      "usb_storage"
      "sd_mod"
      "rtsx_pci_sdmmc"
    ];

    lanzaboote.enable = true;
  };

  networking.networkmanager.plugins = lib.mkForce [
    pkgs.networkmanager-openconnect
    pkgs.networkmanager-openvpn
  ];

  hardware = {
    cpu.intel.updateMicrocode = true;
    enableRedistributableFirmware = true;
    graphics.extraPackages = [ pkgs.intel-media-driver ];
  };

  services = {
    # enable Thunderbolt/USB4
    hardware.bolt.enable = true;
    # enable fingerprint auth
    fprintd.enable = true;

    # xruns
    pipewire.extraConfig = {
      pipewire."99-quantum"."context.properties"."default.clock.min-quantum" = 1024;
      pipewire-pulse."99-quantum"."pulse.properties"."pulse.min.quantum" = "1024/48000";
    };

    # FIXME: sticky volume keys
    # https://www.reddit.com/r/Lenovo/comments/1qdlo9m/psa_thinkbook_16_g7_firmware_bug_sticky_volume/
    udev.extraHwdb = ''
      evdev:atkbd:dmi:*
        KEYBOARD_KEY_ae=!volumeup;
        KEYBOARD_KEY_b0=!volumedown;
    '';
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "bcachefs";
      options = [
        "version_upgrade=compatible"
        "discard"
      ];
    };

    "/boot" = {
      device = "/dev/disk/by-label/boot";
      fsType = "vfat";
      options = [
        "fmask=0077"
        "umask=0077"
      ];
    };
  };

  powerManagement.cpuFreqGovernor = "powersave";

  home-manager.users.k900.programs.plasma.input.touchpads = [
    {
      vendorId = "1267";
      productId = "12926";
      name = "ELAN06FA:00 04F3:327E Touchpad";
      naturalScroll = true;
    }
  ];

  # for avito-cli
  environment = {
    etc.hosts.mode = "0644";

    systemPackages = [
      pkgs.file
      pkgs.go
      pkgs.gopls
      pkgs.socat
      pkgs.qemu_kvm

      pkgs.kubectl
      (pkgs.openbao.override { withUi = false; })
    ];
  };
}
