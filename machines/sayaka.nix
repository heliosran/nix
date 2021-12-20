{ pkgs, inputs, ... }:
let
  mapNtfs = pkgs.lib.mapAttrs' (
    name: value: pkgs.lib.nameValuePair "/mnt/${name}" {
      device = "/dev/disk/by-label/${value}";
      fsType = "ntfs3";
      options = [ "nofail" ];
    }
  );

  nh = inputs.nixos-hardware.nixosModules;
in
{
  imports = [
    ../profiles/desktop.nix
    ../profiles/dev-box-linux.nix
    nh.common-pc
    nh.common-cpu-amd
    nh.common-gpu-amd
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    initrd.availableKernelModules = [ "nvme" "xhci_pci" "ahci" "usbhid" "usb_storage" "sd_mod" ];
    kernelModules = [ "kvm-amd" ];

    loader = {
      systemd-boot = {
        enable = true;
        consoleMode = "auto";
      };
      efi.canTouchEfiVariables = false;
    };

    binfmt.emulatedSystems = [ "aarch64-linux" ];
  };

  networking.hostName = "sayaka";

  hardware.enableRedistributableFirmware = true;

  services.xserver = {
    dpi = 120;
    videoDrivers = [ "amdgpu" ];
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-uuid/1dd2f375-4366-485b-a94b-fb3a265e15d0";
      fsType = "btrfs";
    };

    "/boot" = {
      device = "/dev/disk/by-uuid/33B1-6C1D";
      fsType = "vfat";
    };
  } // mapNtfs {
    "c" = "windows_root";
    "d" = "work";
    "e" = "backups";
    "f" = "media";
    "g" = "games1";
    "h" = "games2";
  };

  nix.buildMachines = [{
    sshUser = "root";
    hostName = "yui.home";
    system = "aarch64-linux";
    maxJobs = 2;
    speedFactor = 10000;
  }];
}
