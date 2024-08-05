{ pkgs, ... }:
let
  mapNtfs = import ../utils/map-ntfs.nix pkgs;
in
{
  imports = [ ../shared/desktop.nix ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    kernelModules = [ "kvm-amd" ];

    # Tested safe
    kernelParams = [ "pcie_aspm.policy=powersupersave" ];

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
    cpu.amd.updateMicrocode = true;
    enableRedistributableFirmware = true;

    # Video decode corruption fix
    # FIXME: remove when upstreamed
    graphics.package =
      (pkgs.mesa.overrideAttrs (old: {
        patches = old.patches ++ [ ../hacks/mesa-vdec.patch ];
      })).drivers;
  };

  services = {
    # WMI controls
    asusd.enable = true;
    # don't probe hwmon on dGPU as that causes it to wake up
    grafana-agent.settings.integrations.node_exporter.disable_collectors = [ "hwmon" ];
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
}
