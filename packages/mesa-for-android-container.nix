{
  autoPatchelfHook,
  expat,
  fetchurl,
  lib,
  libdisplay-info,
  libdrm,
  libffi,
  libglvnd,
  libx11,
  libxau,
  libxcb,
  libxdamage ? xorg.libXdamage,
  libxdmcp,
  libxext,
  libxfixes,
  libxrandr,
  libxrender,
  libxshmfence,
  libxxf86vm,
  lm_sensors,
  llvmPackages_19,
  stdenv,
  systemdMinimal,
  wayland,
  xorg,
  zlib,
  zstd,
}:

stdenv.mkDerivation rec {
  pname = "mesa-for-android-container";
  version = "26.2.0-devel-20260621";

  src = fetchurl {
    url = "https://github.com/lfdevs/mesa-for-android-container/releases/download/mesa-${version}/${pname}_${version}_debian_trixie_arm64.tar.gz";
    hash = "sha256-Y1EIwaUt36bF4AcpVwPt2xtpJr4S/4gr3z9B3x5quUo=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
  ];

  buildInputs = [
    expat
    libdisplay-info
    libdrm
    libffi
    libglvnd
    libx11
    libxau
    libxcb
    libxdamage
    libxdmcp
    libxext
    libxfixes
    libxrandr
    libxrender
    libxshmfence
    libxxf86vm
    lm_sensors
    llvmPackages_19.libllvm
    stdenv.cc.cc.lib
    systemdMinimal
    wayland
    zlib
    zstd
  ];

  dontConfigure = true;
  dontBuild = true;

  unpackPhase = ''
    runHook preUnpack
    tar -xzf "$src"
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/lib" "$out/share"
    cp -a usr/lib/aarch64-linux-gnu/. "$out/lib/"
    cp -a usr/share/. "$out/share/"

    substituteInPlace "$out/share/vulkan/icd.d/freedreno_icd.aarch64.json" \
      --replace-fail "/usr/lib/aarch64-linux-gnu/libvulkan_freedreno.so" \
      "$out/lib/libvulkan_freedreno.so"

    runHook postInstall
  '';

  meta = {
    description = "Mesa Turnip build for Android containers with Qualcomm Adreno KGSL";
    homepage = "https://github.com/lfdevs/mesa-for-android-container";
    license = lib.licenses.mit;
    platforms = [ "aarch64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
