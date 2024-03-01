{
  pkgs,
  inputs,
  ...
}: let
  mapNtfs = import ../utils/map-ntfs.nix pkgs;
  nh = inputs.nixos-hardware.nixosModules;
in {
  imports = [
    ../shared/desktop.nix
    nh.asus-zephyrus-ga402
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    kernelModules = ["kvm-amd"];

    # FIXME: remove when merged
    kernelPatches = [
      {
        name = "s0ix-fix-1";
        patch = pkgs.fetchpatch {
          url = "https://github.com/torvalds/linux/commit/3a9626c816db901def438dc2513622e281186d39.diff";
          hash = "sha256-+lY8OOSDuYgt92u6BT0poLLzQksY+f1bO9jKQ+l/ziM=";
        };
      }
      {
        name = "s0ix-fix-2";
        patch = pkgs.fetchpatch {
          url = "https://github.com/torvalds/linux/commit/bbfaf2aea7164db59739728d62d9cc91d64ff856.diff";
          hash = "sha256-h6XSFE6wNffsciQO7M5GMtMbPHBkcNvCjCQODb+aMVw=";
        };
      }
    ];

    initrd.availableKernelModules = ["nvme" "xhci_pci" "usbhid" "usb_storage" "sd_mod" "sdhci_pci"];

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

    # FIXME: VCN firmware with VP9 decode fix
    firmware = let
      fw = pkgs.fetchurl {
        url = "https://gitlab.com/kernel-firmware/linux-firmware/-/raw/977332782302476e1c863b09b840f463d0378807/amdgpu/yellow_carp_vcn.bin";
        hash = "sha256-loZpa6W6dw23bgKHG4T1q21/b132IKIhrS2o/FHfkqc=";
      };
      fw_installed = pkgs.runCommand "amdgpu-fw" {} ''
        mkdir -p $out/lib/firmware/amdgpu
        cp ${fw} $out/lib/firmware/amdgpu/yellow_carp_vcn.bin
      '';
    in [
      (pkgs.lib.hiPrio fw_installed)
    ];

    # disable amd vendor driver to save some space
    amdgpu.amdvlk = false;
  };

  services = {
    asusd.enable = false;
    xserver.dpi = 120;

    # don't probe hwmon on dGPU as that causes it to wake up
    prometheus.exporters.node.extraFlags = ["--collector.hwmon.chip-exclude=03:00_0"];
  };

  fileSystems =
    {
      "/" = {
        device = "/dev/disk/by-label/nixos_root";
        fsType = "bcachefs";
        options = ["compression=zstd"];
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
