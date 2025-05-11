{ pkgs, ... }:
let
  mapNtfs = import ../utils/map-ntfs.nix pkgs;
in
{
  imports = [
    ../shared/desktop.nix
    ../shared/touch.nix
    ../hacks/rfkill-kill.nix
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    kernelModules = [ "kvm-amd" ];
    kernelParams = [ "asus_nb_wmi.tablet_mode_sw=1" ];

    kernelPatches = [
      {
        name = "z13-fixes";
        patch = pkgs.fetchurl {
          url = "https://lore.kernel.org/platform-driver-x86/20250325184601.10990-1-lkml@antheas.dev/t.mbox.gz";
          hash = "sha256-xzW57cdXQMs/PSWfJi1Ep8oJXNZKUxtJRi3GU9K9l1s=";
        };
      }
      {
        name = "mt7925-mdns";
        patch = pkgs.fetchurl {
          url = "https://lore.kernel.org/linux-mediatek/20250509010421.403022-1-mingyen.hsieh@mediatek.com/raw";
          hash = "sha256-pYVGXwGQFurlGs5qU1n66AGVA0zu3/mH0eWW6O6M0oA=";
        };
      }
    ];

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

    # ignore Asus input device thing for tablet mode
    udev.extraRules = ''
      SUBSYSTEMS=="usb", ATTRS{idVendor}=="0b05", ATTRS{idProduct}=="18c6", TAG+="kwin-ignore-tablet-mode"
    '';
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

  environment = {
    systemPackages = [
      pkgs.heroic
    ];

    etc."libinput/local-overrides.quirks".text = ''
      [Asus ROG Flow Z13 2025 volume buttons]
      MatchName=AT Translated Set 2 keyboard
      MatchDMIModalias=dmi:*svnASUSTeKCOMPUTERINC.:pnROGFlowZ13GZ302EA_GZ302EA:*
      ModelTabletModeNoSuspend=1
    '';
  };
}
