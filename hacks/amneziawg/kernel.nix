{
  stdenv,
  kernel,
  src,
}:
let
  justKernelSources = stdenv.mkDerivation {
    pname = "kernel-source-for-amneziawg";
    inherit (kernel) src version;

    dontBuild = true;

    installPhase = ''
      mkdir $out
      cp -r * $out
    '';

    dontFixup = true;
  };
in
stdenv.mkDerivation {
  pname = "amneziawg";
  version = src.rev;

  inherit src;

  nativeBuildInputs = kernel.moduleBuildDependencies;

  preBuild = ''
    cd src
    ln -s ${justKernelSources} kernel
  '';

  makeFlags = [
    "KERNELDIR=${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
    "INSTALL_MOD_PATH=${placeholder "out"}"
    "DEPMOD=true"
    # FIXME: god this is ugly and also wrong
    "KBUILD_OUTPUT=${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
  ] ++ kernel.makeFlags;
}
