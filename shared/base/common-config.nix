{
  inputs,
  lib,
  pkgs,
  rawInputs,
  ...
}:
let
  keys = import ../../keys.nix;
in
{
  imports = [
    inputs.agenix.nixosModules.age
    inputs.home-manager.nixosModules.home-manager
    ./diff-on-activation.nix
    ./nix-settings.nix
    ../../hacks/nushell-wrapper.nix
    ../../shared/magic-gc/nixos.nix
  ];

  nixpkgs.overlays = [
    inputs.firefox.overlays.default

    # avoid very slow rebuilds
    (final: _: {
      electron_39 = final.electron_39-bin;
    })

    # FIXME: horrible hack for
    # - https://github.com/kanidm/kanidm/issues/3597
    # - https://github.com/opencloud-eu/desktop/issues/246
    (_: prev: {
      opencloud-desktop = prev.opencloud-desktop.overrideAttrs {
        postPatch = ''
          substituteInPlace src/libsync/theme.cpp \
            --replace-fail "OpenCloudDesktop" "opencloud" \
            --replace-fail "openid offline_access email profile" "openid email profile groups"
        '';
      };
    })

    # FIXME: hack hack horrible hack
    (final: prev: {
      netbird = prev.netbird.overrideAttrs (old: {
        patches = old.patches or [ ] ++ [
          (final.fetchpatch {
            url = "file://${inputs.netbird-awg}/patches/netbird.patch";
            excludes = [ "*.pb.go" ];
            hash = "sha256-Xf4fE2tR4YWdeyqGSyPkxTl/A0n609ASqovBvi1z084=";
          })
        ];

        nativeBuildInputs = old.nativeBuildInputs ++ [
          final.perl
          final.protobuf
          final.protoc-gen-go
          final.protoc-gen-go-grpc
        ];

        # patch things: https://github.com/spikeyspik/netbird_awg/blob/main/scripts/prepare_sources.sh
        # regenerate protobufs: https://github.com/netbirdio/netbird/blob/main/shared/management/proto/generate.sh
        postPatch = ''
          while IFS= read -r file; do
            perl -0pi -e 's#golang\.zx2c4\.com/wireguard/windows#github.com/amnezia-vpn/amneziawg-windows#g; s#golang\.zx2c4\.com/wireguard/(?!wgctrl)#github.com/amnezia-vpn/amneziawg-go/#g;' "$file"
          done < <(find -name '*.go' -or -name 'go.mod')

          pushd shared/management/proto
          protoc -I ./ ./management.proto --go_out=../ --go-grpc_out=../
          protoc -I ./ ./proxy_service.proto --go_out=../ --go-grpc_out=../
          popd
        '';

        # fetch deps: https://github.com/spikeyspik/netbird_awg/blob/main/scripts/clone_sources.sh
        passthru.overrideModAttrs = {
          preBuild = ''
            go mod edit -dropreplace=golang.zx2c4.com/wireguard
            go mod edit -dropreplace=golang.zx2c4.com/wireguard/windows

            go mod edit -droprequire=github.com/amnezia-vpn/amneziawg-windows
            go get github.com/amnezia-vpn/amneziawg-windows@fc824535670226026b63c5a46adc1476ee33852f
            go mod edit -droprequire=github.com/amnezia-vpn/amneziawg-go
            go get github.com/amnezia-vpn/amneziawg-go@449d7cffd4adf86971bd679d0be5384b443e8be5
            go mod tidy
          '';

          postInstall = ''
            cp go.mod go.sum $out
          '';
        };

        modPostBuild = ''
          patch -d vendor/github.com/amnezia-vpn/amneziawg-go -p1 -i ${inputs.netbird-awg}/patches/amneziawg-go.patch
        '';

        vendorHash = "sha256-VYcJ4GoPJFwCVPysaQgSeiAfso+AulM8Q7ZRNSoy1jk=";

        preBuild = ''
          # replace go.mod with correct one
          cp -f vendor/go.mod vendor/go.sum .
        '';
      });
    })
  ];

  boot = {
    tmp.useTmpfs = true;

    initrd.systemd = {
      enable = true;
      emergencyAccess = true;
    };

    # enable TCP BBR for hopefully better utilization
    kernel.sysctl."net.ipv4.tcp_congestion_control" = "bbr";
  };

  i18n.defaultLocale = "en_US.UTF-8";

  zramSwap.enable = true;

  services = {
    openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        AllowAgentForwarding = true;
      };
    };

    dbus.implementation = "broker";
    journald.extraConfig = "SystemMaxUse=100M";

    orca.enable = false;
    speechd.enable = false;
  };

  nix = {
    package = lib.mkDefault pkgs.lixPackageSets.latest.lix;

    nixPath = [ "nixpkgs=flake:nixpkgs" ];

    distributedBuilds = true;
    daemonCPUSchedPolicy = "batch";

    settings.trusted-users = [ "k900" ];
  };

  programs.ssh.knownHosts = lib.mapAttrs (_: v: { publicKey = v; }) (import ../../keys.nix);

  environment.shells = [ pkgs.nushell-wrapped ];

  users = {
    mutableUsers = false;

    users = {
      root = {
        shell = pkgs.nushell-wrapped;
        openssh.authorizedKeys.keys = [ keys.k900 ];
      };
      k900 = {
        isNormalUser = true;
        hashedPassword = "$y$j9T$vLsh8tc6J1/NNTt8qKE2N/$1CVRI/qDhSNXeAz.tUO/W0UF4jmgmS5V81ZDhgw/Xo4";
        extraGroups = [ "wheel" ];
        shell = pkgs.nushell-wrapped;
        openssh.authorizedKeys.keys = [ keys.k900 ];
        description = "Ilya K";
      };
    };
  };

  home-manager = {
    useGlobalPkgs = true;
    users.k900.imports = [ ../home ];
    users.root.imports = [ ../home ];
    extraSpecialArgs = {
      inherit inputs;
    };
  };

  # build takes forever
  documentation.nixos.enable = false;

  # oomd
  systemd = {
    oomd = {
      enableRootSlice = true;
      enableUserSlices = true;
    };
    # always reserve some memory for sshd just in case
    services.sshd.serviceConfig.MemoryMin = "100M";

    # Clean up /var/tmp/nix way more often
    tmpfiles.rules = [ "d /var/tmp/nix 1777 root root 1d" ];
  };

  # enable nftables based firewall
  networking.nftables.enable = true;

  # enable sudo-rs instead of C sudo
  security = {
    sudo.enable = false;
    sudo-rs.enable = true;
  };

  # Keep track of versions better
  system = {
    nixos =
      let
        meta = rawInputs.nixpkgs;
      in
      {
        versionSuffix = ".${
          lib.substring 0 8 (meta.lastModifiedDate or meta.nixpkgs.lastModified or "19700101")
        }.${meta.shortRev or "dirty"}";
        revision = meta.rev or "dirty";
      };
    configurationRevision = inputs.self.rev or "dirty";

    # DO NOT try this at home
    stateVersion = lib.trivial.release;

    # Disable some unnecessary tools
    tools = {
      nixos-build-vms.enable = false;
      nixos-enter.enable = false;
      nixos-generate-config.enable = false;
      nixos-install.enable = false;
      nixos-option.enable = false;
    };
  };
}
