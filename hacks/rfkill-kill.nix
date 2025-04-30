{ pkgs, ... }:
{
  # Disable kernel's built-in rfkill-input handling
  # to remap KEY_WLAN to something useful instead.
  # Magic number:
  #    #define RFKILL_IOC_MAGIC 'R'
  #    #define RFKILL_IOC_NOINPUT 1

  systemd.services.rfkill-kill = {
    wantedBy = [ "multi-user.target" ];
    serviceConfig.ExecStart = pkgs.writers.writePython3 "rfkill-kill" { } ''
      import fcntl
      import signal

      with open('/dev/rfkill') as fd:
          fcntl.ioctl(fd, ord('R') << 8 | 1)
          signal.pause()
    '';
  };
}
