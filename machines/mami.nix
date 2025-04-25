{ pkgs, ... }:
let
  mapNtfs = import ../utils/map-ntfs.nix pkgs;
in
{
  imports = [ ../shared/desktop.nix ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    kernelModules = [ "kvm-amd" ];

    initrd.availableKernelModules = [
      "nvme"
      "xhci_pci"
      "thunderbolt"
      "usbhid"
      "usb_storage"
      "sd_mod"
      "sdhci_pci"
    ];

    loader.bootis = {
      extraEntries."Windows 11".loader = "/EFI/Microsoft/Boot/bootmgfw.efi";

      refind.theme.regular = {
        size = "m";
        font.size = 28;
      };
    };
  };

  hardware = {
    cpu.amd.updateMicrocode = true;
    enableRedistributableFirmware = true;
    sensor.iio.enable = true;
  };

  services = {
    # WMI controls
    asusd.enable = true;
    # enable Thunderbolt/USB4
    hardware.bolt.enable = true;
  };

  fileSystems =
    {
      "/" = {
        device = "/dev/disk/by-label/nixos_root";
        fsType = "bcachefs";
        options = [ "compression=zstd,version_upgrade=compatible,discard" ];
      };

      "/boot" = {
        device = "/dev/disk/by-label/boot";
        fsType = "vfat";
      };
    }
    // mapNtfs {
      "c" = "windows_root";
      "d" = "data";
    };

  powerManagement.cpuFreqGovernor = "powersave";

  home-manager.users.k900.programs.plasma.input.touchpads = [
    {
      vendorId = "2821";
      productId = "6704";
      name = "ASUSTeK Computer Inc. GZ302EA-Keyboard Touchpad";
      naturalScroll = true;
    }
  ];

  environment.systemPackages = [
    pkgs.maliit-framework
    pkgs.maliit-keyboard
  ];
}
