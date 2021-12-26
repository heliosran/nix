{ pkgs, ... }:
{
  imports = [
    ./base/base.nix
    ./base/dev-box.nix
  ];

  environment = {
    systemPackages = with pkgs; [
      fira-code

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
