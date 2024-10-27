{ pkgs, ... }:
let
  authSettings = {
    mode = "wpa3-sae-transition";
    enableRecommendedPairwiseCiphers = true;
    wpaPassword = "beepboop";
    saePasswords = [
      {
        password = "beepboop";
      }
    ];
  };
in
{
  hardware.wirelessRegulatoryDatabase = true;

  environment.systemPackages = [ pkgs.iw ];

  systemd.network = {
    enable = true;

    links = {
      "50-wl24g" = {
        matchConfig.MACAddress = "00:0c:43:26:60:10";
        linkConfig.Name = "wl24g";
      };
      "50-wl5g" = {
        matchConfig.MACAddress = "00:0c:43:26:60:b8";
        linkConfig.Name = "wl5g";
      };
      "50-wl6g" = {
        matchConfig.MACAddress = "00:0c:43:26:60:12";
        linkConfig.Name = "wl6g";
      };
    };
  };

  services.hostapd = {
    enable = true;

    radios = {
      wl24g = {
        band = "2g";
        channel = 0;
        countryCode = "RU";

        wifi4 = {
          enable = true;
          capabilities = [
            "LDPC"
            "HT40+"
            "GF"
            "SHORT-GI-20"
            "SHORT-GI-40"
            "TX-STBC"
            "RX-STBC1"
            "MAX-AMSDU-7935"
          ];
        };

        wifi6 = {
          enable = true;
          singleUserBeamformee = true;
          singleUserBeamformer = true;
          multiUserBeamformer = true;
        };

        networks.wl24g = {
          ssid = "Test 2G";
          authentication = authSettings;
        };
      };

      wl5g = {
        band = "5g";
        channel = 0;
        countryCode = "RU";

        wifi4 = {
          enable = true;
          capabilities = [
            "LDPC"
            "HT40+"
            "GF"
            "SHORT-GI-20"
            "SHORT-GI-40"
            "TX-STBC"
            "RX-STBC1"
            "MAX-AMSDU-7935"
          ];
        };

        wifi5 = {
          enable = true;
          operatingChannelWidth = "160";
          capabilities = [
            "MAX-MPDU-11454"
            "MAX-A-MPDU-LEN-EXP7"
            "VHT160"
            "RXLDPC"
            "SHORT-GI-80"
            "SHORT-GI-160"
            "TX-STBC-2BY1"
            "RX-STBC-1"
            "SU-BEAMFORMER"
            "SU-BEAMFORMEE"
            "MU-BEAMFORMER"
            "MU-BEAMFORMEE"
            "RX-ANTENNA-PATTERN"
            "TX-ANTENNA-PATTERN"
            "SOUDING-DIMENSION-2"
            "BF-ANTENNA-3"
          ];
        };

        wifi6 = {
          enable = true;
          operatingChannelWidth = "160";
          singleUserBeamformee = true;
          singleUserBeamformer = true;
          multiUserBeamformer = true;
        };

        networks.wl5g = {
          ssid = "Test 5G";
          authentication = authSettings;
        };
      };

      wl6g = {
        # FIXME: does not send beacons whatsoever, investigate
        band = "5g";
        channel = 0;
        countryCode = "RU";

        wifi4.enable = false;
        wifi5.enable = false;

        wifi6 = {
          enable = true;
          operatingChannelWidth = "160";
          singleUserBeamformee = true;
          singleUserBeamformer = true;
          multiUserBeamformer = true;
        };

        settings = {
          # Stationary AP config indicates that the AP doesn't move hence location data
          # can be considered as always up to date. If configured, LCI data will be sent
          # as a radio measurement even if the request doesn't contain a max age element
          # that allows sending of such data. Default: 0.
          stationary_ap = 1;

          # 6 GHz Access Point type
          # This config is to set the 6 GHz Access Point type. Possible options are:
          # 0 = Indoor AP
          # 1 = Standard power AP
          # 2 = Very low power AP (default)
          # 3 = Indoor enabled AP
          # 4 = Indoor standard power AP
          # This has no impact for operation on other bands.
          he_6ghz_reg_pwr_type = 0;

          # Global operating class (IEEE 802.11, Annex E, Table E-4)
          # This option allows hostapd to specify the operating class of the channel
          # configured with the channel parameter. channel and op_class together can
          # uniquely identify channels across different bands, including the 6 GHz band.
          #
          # [This is, for some reason, required, even though hostapd has all the information
          # to figure it out. The failure mode is it looks like it works, but nothing happens.
          # 134 means 6GHz, 160MHz channel width.]
          op_class = 134;
        };

        networks.wl6g = {
          ssid = "Test 6G";
          authentication = authSettings // {
            mode = "wpa3-sae"; # hard required on 6GHz
          };
          settings = {
            # ieee80211w: Whether management frame protection (MFP) is enabled
            # 0 = disabled (default)
            # 1 = optional
            # 2 = required
            # [This needs to be set for hostapd to actually bring up the AP]
            ieee80211w = 2;

            # Beacon Protection (management frame protection for Beacon frames)
            # This depends on management frame protection being enabled (ieee80211w != 0)
            # and beacon protection support indication from the driver.
            # 0 = disabled (default)
            # 1 = enabled
            # [This is required by the spec]
            beacon_prot = 1;
          };
        };
      };
    };
  };
}
