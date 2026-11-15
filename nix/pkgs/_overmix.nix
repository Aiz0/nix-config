{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  libsForQt5,
  libpng,
  pngpp,
  zlib,
  xz,
  libjpeg_turbo,
  libraw,
  fftw,
  pugixml,
  lcms2,
  ffmpeg_6,
  boost,
  eigen,
  libxcb,
  wgpu-native,
}: let
  webgpu-headers = stdenv.mkDerivation {
    pname = "webgpu-headers";
    version = "unstable-2023-10-27";

    src = fetchFromGitHub {
      owner = "webgpu-native";
      repo = "webgpu-headers";
      rev = "d02fec1b96af29695b9f5659a91067a241f40b04";
      hash = "sha256-OWdTKVdbCNyDXe3MPbg7wvRVAmEo956lALLQVl9njtM=";
    };

    dontBuild = true;

    installPhase = ''
      runHook preInstall

      install -Dm644 webgpu.h $out/include/webgpu/webgpu.h

      runHook postInstall
    '';
  };
in
  stdenv.mkDerivation (_finalAttrs: {
    pname = "overmix";
    version = "unstable-2024-05-16";

    src = fetchFromGitHub {
      owner = "spillerrec";
      repo = "Overmix";
      rev = "ebc2d3128a4024a7cb267ad0ecec210aa772efc7";
      hash = "sha256-VYhkp2A/q2FG6MIko5DOZ757qtnwfXUw+Ri/GkovlPA=";
    };

    nativeBuildInputs = [
      cmake
      pkg-config
      libsForQt5.wrapQtAppsHook
    ];

    buildInputs = [
      libsForQt5.qtbase
      libsForQt5.qtx11extras
      libpng
      pngpp
      zlib
      xz
      libjpeg_turbo
      libraw
      fftw
      pugixml
      lcms2
      ffmpeg_6
      boost
      eigen
      libxcb
      wgpu-native
    ];

    NIX_CFLAGS_COMPILE = "-I${eigen}/include";

    cmakeFlags = [
      (lib.cmakeFeature "WEBGPU_INCLUDE_DIR" "${webgpu-headers}/include")
      (lib.cmakeFeature "PNGPP_INCLUDE_DIRS" "${pngpp}/include")
    ];

    postPatch = ''
            substituteInPlace src/gpu/GpuInstance.cpp \
              --replace-fail "wgpuDeviceSetUncapturedErrorCallback(device->Get(), onDeviceError, nullptr /* pUserData */);" "(void)onDeviceError;"

            substituteInPlace interface/gui/viewer/colorManager.cpp \
              --replace-fail "vector<ColorProfile> get_x11_icc(){" "vector<ColorProfile> get_x11_icc(){
      		if( !QX11Info::isPlatformX11() )
      			return {};"
    '';

    postInstall = ''
      install -Dm644 ../license.txt $out/share/licenses/overmix/license.txt

      install -Dm644 ${./overmix.svg} $out/share/icons/hicolor/scalable/apps/overmix.svg
      install -Dm644 ${./overmix.desktop} $out/share/applications/overmix.desktop
    '';

    meta = with lib; {
      description = "Image stitcher for anime screenshots";
      homepage = "https://github.com/spillerrec/Overmix";
      license = licenses.gpl3Plus;
      platforms = platforms.linux;
      mainProgram = "Overmix";
    };
  })
