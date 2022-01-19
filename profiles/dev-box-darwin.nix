{ pkgs, ... }:
{
  imports = [
    ./base/base.nix
    ./base/dev-box.nix
  ];

  fonts = {
    fonts = [ pkgs.fira-code ];
    enableFontDir = true;
  };

  environment = {
    systemPackages = with pkgs; [
      python39  # 3.10 is broken
      podman
      qemu
      xz
    ];

    etc."containers/containers.conf.d/99-gvproxy-path.conf".text = ''
      [engine]
      helper_binaries_dir = ["${pkgs.gvproxy}/bin"]
    '';
  };
}
