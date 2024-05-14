{ pkgs, inputs, ... }:
let
  mapNtfs = import ../utils/map-ntfs.nix pkgs;
  nh = inputs.nixos-hardware.nixosModules;
in
{
  imports = [
    ../shared/desktop.nix
    nh.asus-zephyrus-ga402
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    kernelModules = [ "kvm-amd" ];

    initrd.availableKernelModules = [
      "nvme"
      "xhci_pci"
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
    enableRedistributableFirmware = true;
    # disable amd vendor driver to save some space
    amdgpu.amdvlk = false;
  };

  services = {
    # screws with power management somehow
    # FIXME: try again after kernel 6.10
    asusd.enable = false;
    # don't probe hwmon on dGPU as that causes it to wake up
    prometheus.exporters.node.extraFlags = [ "--collector.hwmon.chip-exclude=03:00_0" ];
    # enable Thunderbolt/USB4
    hardware.bolt.enable = true;
  };

  fileSystems =
    {
      "/" = {
        device = "/dev/disk/by-label/nixos_root";
        fsType = "bcachefs";
        options = [ "compression=zstd" ];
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
}
