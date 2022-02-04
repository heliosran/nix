{ pkgs, ... }:
{
  imports = [
    ./mixins/common-utils.nix
    ./mixins/dev-tools.nix
    ./os/darwin.nix
  ];

  fonts = {
    fonts = [ pkgs.fira-code ];
    enableFontDir = true;
  };

  time.timeZone = "Europe/Moscow";

  environment = {
    systemPackages = with pkgs; [
      python39 # FIXME: move this back into mixins/dev-tools.nix when 3.10 builds on Darwin
      podman
      qemu
      xz
    ];

    # FIXME: upstream this into nix-darwin?
    etc."containers/containers.conf.d/99-gvproxy-path.conf".text = ''
      [engine]
      helper_binaries_dir = ["${pkgs.gvproxy}/bin"]
    '';
  };
}
