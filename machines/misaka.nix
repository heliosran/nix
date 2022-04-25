{
  pkgs,
  inputs,
  ...
}: let
  nh = inputs.nixos-hardware.nixosModules;
in {
  imports = [
    ../profiles/desktop.nix
    nh.common-pc
    nh.common-cpu-intel
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    initrd.availableKernelModules = ["nvme" "xhci_pci" "ahci" "usbhid" "usb_storage" "sd_mod"];
    kernelModules = ["kvm-intel"];

    loader = {
      systemd-boot = {
        enable = true;
        consoleMode = "auto";
      };
    };
  };

  hardware.enableRedistributableFirmware = true;

  services = {
    xserver = {
      dpi = 120;
      videoDrivers = ["modesetting"];
    };
    power-profiles-daemon.enable = true;
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos_root";
      fsType = "btrfs";
    };

    "/boot" = {
      device = "/dev/disk/by-label/boot";
      fsType = "vfat";
    };
  };

  powerManagement.cpuFreqGovernor = "powersave";

  security.pki.certificates = [
    ''
      mitmproxy
      =========
      -----BEGIN CERTIFICATE-----
      MIIDNTCCAh2gAwIBAgIUPePOXthqQsrajh1ZXAmzvOIAAEcwDQYJKoZIhvcNAQEL
      BQAwKDESMBAGA1UEAwwJbWl0bXByb3h5MRIwEAYDVQQKDAltaXRtcHJveHkwHhcN
      MjIwNDIzMjE0MzAwWhcNMzIwNDIyMjE0MzAwWjAoMRIwEAYDVQQDDAltaXRtcHJv
      eHkxEjAQBgNVBAoMCW1pdG1wcm94eTCCASIwDQYJKoZIhvcNAQEBBQADggEPADCC
      AQoCggEBAMJaGoz7ZmOTfrPR+o5Osd6kIpCo/uPZi8ghQkD1uW8ctZv8Li/M89qz
      7KRV9GuPbW/97UESOgqioQXRenaGJ+k8jfJBZZ84RuMetGStLMS6ilKaGh2ghj6O
      MNx/s//POaN5Zi4Nolss8Y/cz4kSpOFJKeUk1wzk60qQ1BEDvRSOr/IIql9rF/Ct
      DupBjcKYGbrXtyQ2sAE2pAMv/3VoK3WcnahtBXeNpYmZpj86upJBVWrKOvk3zWIV
      lXePhu5XCDwbSj7rMxWjAQ8n7/PocH1yaoU5ENivPN+jhmZoYvleZlScFh7e9O9U
      wzRmWI8B4WOPzUeNgV16NnjNrY3zl8cCAwEAAaNXMFUwDwYDVR0TAQH/BAUwAwEB
      /zATBgNVHSUEDDAKBggrBgEFBQcDATAOBgNVHQ8BAf8EBAMCAQYwHQYDVR0OBBYE
      FFbWPZ/2GxOzvrtlqEbtUJFWlL6oMA0GCSqGSIb3DQEBCwUAA4IBAQB/Eenh+VHz
      5dBqse9hVc3P2FmYLym4mAbvlFNgAs9RZTcuvoi95Xj/4GE6LzjX7puJi50QNf+A
      7Guz00XCOqzcUQrZrVK6XRw4DGEEw9zsIJY6HFdePUrH5dgeR/4IGayHsaYaYfKr
      1g87serO8a2U52VP8OX9op0PT8FAd9YrAYM2Wu09KwuyAuZLzhNhvlKHmGvdopzF
      T2VT22vCrg2+RGzTNMgJKWypA1a+rbgJa4uVH871fxq7kUDrHjvUrhxCNMajlQWF
      0zcNGsMVTUBBUheZEAmV9Lanc8w80kOqIVvugpcPwT7yt/E8p3BvTTaP6lFVP/3d
      CL1wtujtCpXO
      -----END CERTIFICATE-----
    ''
  ];
}
