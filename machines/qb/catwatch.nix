{ lib, pkgs, ... }:
{
  services = {
    go2rtc = {
      enable = true;
      settings = {
        streams.cat = "ffmpeg:device?video=/dev/v4l/by-id/usb-ANYKA_FHD_Camera_12345-video-index0&input_format=h264";
        ffmpeg.bin = lib.getExe pkgs.ffmpeg;
        webrtc.candidates = [ "100.64.0.4:8555" ];
      };
    };

    nginx = {
      clientMaxBodySize = "500M";

      virtualHosts."catwatch.ts.0upti.me".locations."/" = {
        proxyPass = "http://localhost:1984";
        proxyWebsockets = true;
      };
    };
  };

  # allow webrtc
  networking.firewall = {
    allowedTCPPorts = [ 8555 ];
    allowedUDPPorts = [ 8555 ];
  };
}
