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
      python39 # FIXME: python310 is broken on Darwin: https://github.com/NixOS/nixpkgs/pull/157775
      podman
      qemu
      xz
    ];

    # FIXME: podman hack, upstream this into nix-darwin?
    etc."containers/containers.conf.d/99-gvproxy-path.conf".text = ''
      [engine]
      helper_binaries_dir = ["${pkgs.gvproxy}/bin"]
    '';
  };
}
