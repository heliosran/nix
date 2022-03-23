{
  pkgs,
  inputs,
  ...
}: let
  mapNtfs = import ../utils/map-ntfs.nix pkgs;
  nh = inputs.nixos-hardware.nixosModules;
in {
  imports = [
    ../profiles/desktop.nix
    ../profiles/mixins/kosmos-builder.nix
    nh.common-pc
    nh.common-cpu-amd
    nh.common-gpu-amd
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    initrd.availableKernelModules = ["nvme" "xhci_pci" "ahci" "usbhid" "usb_storage" "sd_mod"];
    blacklistedKernelModules = ["acpi-cpufreq"];
    kernelModules = ["kvm-amd" "amd-pstate"];
    extraModprobeConfig = ''
      options amd_pstate shared_mem=1
    '';

    loader = {
      systemd-boot = {
        enable = true;
        consoleMode = "auto";
      };
      efi.canTouchEfiVariables = false;
    };

    binfmt.emulatedSystems = ["aarch64-linux"];
  };

  hardware.enableRedistributableFirmware = true;

  services.xserver = {
    dpi = 120;
    videoDrivers = ["amdgpu"];
  };

  fileSystems =
    {
      "/" = {
        device = "/dev/disk/by-uuid/1dd2f375-4366-485b-a94b-fb3a265e15d0";
        fsType = "btrfs";
      };

      "/boot" = {
        device = "/dev/disk/by-uuid/33B1-6C1D";
        fsType = "vfat";
      };
    }
    // mapNtfs {
      "c" = "windows_root";
      "d" = "work";
      "e" = "backups";
      "f" = "media";
      "g" = "games1";
      "h" = "games2";
    };
}
