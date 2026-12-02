{
  lib,
  stdenv,
  fetchurl,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  bison,
  flex,
  glslang,
  python3Packages,
  wayland-scanner,
  libdrm,
  dbus,
  wayland,
  wayland-protocols,
  libglvnd,
  libx11,
  libxcb,
  libxcb-keysyms,
  libxext,
  libxfixes,
  libxrandr,
  libxshmfence,
  libxxf86vm,
  xorgproto,
  expat,
  elfutils,
  zstd,
  zlib,
  udev,
  libdisplay-info,
  valgrind-light,
  lua5_4,
  libconfig,
  libarchive,
  libxml2,
  ncurses,
  lm_sensors,
  spirvTools,
  vulkanLoader,
}:
stdenv.mkDerivation {
  pname = "deckard-mesa";
  version = "27.0.0-devel+git4e819fca";

  src = fetchFromGitHub {
    owner = "evlaV";
    repo = "deckard-mesa";
    rev = "4e819fcaa252b5de6d726d714fe49602a6001f6a";
    hash = "sha256-++Ar1x7U8DMZBMhSjk9FOKGSDmxo80HblorjVvklUtw=";
  };

  perfettoSdk = fetchurl {
    url = "https://github.com/google/perfetto/releases/download/v56.1/perfetto-cpp-sdk-src.zip";
    hash = "sha256-kTja0as5BIph0zM+DC6/MqdJftReO32qXzoCwUdIrzg=";
  };

  postPatch = ''
    patchShebangs .
    install -Dm444 $perfettoSdk subprojects/packagecache/perfetto-cpp-sdk-src-v56.1.zip
  '';

  strictDeps = true;
  separateDebugInfo = true;
  mesonBuildType = "release";

  mesonFlags = [
    "--sysconfdir=/etc"
    "-Db_ndebug=true"
    "-Dgallium-drivers=zink"
    "-Dvulkan-drivers=freedreno"
    "-Dvulkan-layers=vram-report-limit"
    "-Dgbm=enabled"
    "-Dglvnd=enabled"
    "-Dglx=auto"
    "-Dglx-direct=true"
    "-Dplatforms=x11,wayland"
    "-Dtools=freedreno,drm-shim"
    "-Dgpuvis=true"
    "-Dperfetto=true"
    "-Dvalgrind=enabled"
    "-Dllvm=disabled"
    "-Dlibunwind=disabled"
    "-Dmicrosoft-clc=disabled"
    "-Dandroid-libbacktrace=disabled"
    "-Dandroid-libperfetto=disabled"
    "-Dgallium-va=disabled"
    "-Dgallium-mediafoundation=disabled"
    "-Dtu-build-id=e330befd62dac7af57041ffa95ba447765cb22ee"
    "-Dc_args=-march=armv8.2-a"
    "-Dcpp_args=-march=armv8.2-a"
  ];

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    bison
    flex
    (lib.getBin glslang)
    wayland-scanner
    python3Packages.python
    python3Packages.mako
    python3Packages.packaging
    python3Packages.pyyaml
    python3Packages.ply
    python3Packages.pycparser
  ];

  buildInputs = [
    libdrm
    dbus
    wayland
    wayland-protocols
    libglvnd
    libx11
    libxcb
    libxcb-keysyms
    libxext
    libxfixes
    libxrandr
    libxshmfence
    libxxf86vm
    xorgproto
    expat
    elfutils
    zstd
    zlib
    udev
    libdisplay-info
    valgrind-light
    lua5_4
    libconfig
    libarchive
    libxml2
    ncurses
    lm_sensors
    spirvTools
    python3Packages.python
  ];

  postFixup = ''
    for js in $out/share/glvnd/egl_vendor.d/*.json; do
      substituteInPlace "$js" --replace-fail '"libEGL_' '"'"$out/lib/libEGL_"
    done
    for js in $out/share/vulkan/implicit_layer.d/*.json; do
      substituteInPlace "$js" --replace-quiet '"libVkLayer_' '"'"$out/lib/libVkLayer_"
    done
    patchelf --add-rpath ${vulkanLoader}/lib $out/lib/libgallium*.so
  '';
}
