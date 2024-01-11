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

    # FIXME: workaround, remove after kernel update?
    kernelParams = ["pcie_aspm.policy=performance"];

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

    # FIXME: experimental VCN firmware with VP9 decode fix
    firmware = let
      fw = pkgs.fetchurl {
        url = "https://gitlab.freedesktop.org/mesa/mesa/uploads/24ea6debb6fc3b6cee04b9b8640fc171/yellow_carp_vcn.bin";
        hash = "sha256-eat0nFFjzSQrOe1q9Tk/Hfv5vtIkzUjQ52SvYtDFqpE=";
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
    asusd.enable = true;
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

  powerManagement.cpuFreqGovernor = "schedutil";
}
