{ pkgs, ... }:
{
  hardware.wirelessRegulatoryDatabase = true;

  environment.systemPackages = [ pkgs.iw ];

  services.hostapd = {
    enable = true;

    radios = {
      wlp1s0 = {
        band = "2g";
        channel = 6;
        countryCode = "RU";
        wifi4 = {
          enable = true;
          capabilities = [
            "LDPC"
            "HT40+"
            "HT40-"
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
        networks.wlp1s0 = {
          ssid = "Test 2G";
          authentication = {
            mode = "wpa3-sae-transition";
            enableRecommendedPairwiseCiphers = true;
            wpaPassword = "beepboop";
            saePasswords = [
              {
                password = "beepboop";
              }
            ];
          };
        };
      };
    };
  };
}
