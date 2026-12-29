{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  dpkg,
  makeWrapper,
  ffmpeg,
  glib,
  libGL,
  libdrm,
  libpulseaudio,
  libx11,
  libxcb,
  libxcb-cursor,
  libxcb-image,
  libxcb-keysyms,
  libxcb-render-util,
  libxcb-util,
  libxcb-wm,
  libxkbcommon,
  pipewire,
  vulkan-loader,
  wayland,
  xdg-utils,
}:

let
  pname = "ladybird";
  # Official Ubuntu 24.04 (noble) APT packages bundle their own Qt 6.11, ICU 78,
  # and LGPL FFmpeg, avoiding ABI coupling to nixpkgs' Qt6.
  debVersion = "2026.51.1-1~ubuntu24.04";
  version = lib.head (lib.splitString "-" debVersion);

  architectures = {
    x86_64-linux = {
      debArch = "amd64";
      hash = "sha256-/2Ri12CF9l0HXyzqv/sXaZQjtgow4aeAUzcPXuh+q7U=";
    };
    aarch64-linux = {
      debArch = "arm64";
      hash = "sha256-mFbWOygYwgPqeds8XgORqT13FoF9bxKCHkjS8YDwD2E=";
    };
  };

  release =
    architectures.${stdenv.hostPlatform.system}
      or (throw "Unsupported system for ladybird: ${stdenv.hostPlatform.system}");

  src = fetchurl {
    url = "https://apt.ladybird.org/pool/main/l/ladybird/ladybird_${debVersion}_${release.debArch}.deb";
    inherit (release) hash;
  };
in
stdenv.mkDerivation {
  inherit pname version src;

  nativeBuildInputs = [
    autoPatchelfHook
    dpkg
    makeWrapper
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    glib
    libGL
    libdrm
    libpulseaudio
    libx11
    libxcb
    libxcb-cursor
    libxcb-image
    libxcb-keysyms
    libxcb-render-util
    libxcb-util
    libxcb-wm
    libxkbcommon
    pipewire
    vulkan-loader
    wayland
  ];

  # VideoDecoderServer/MediaServer dlopen system libavcodec for codecs excluded
  # from Ladybird's reduced LGPL build; Vulkan/EGL/GLX drivers live under
  # /run/opengl-driver/lib on NixOS.
  runtimeDependencies = [
    (lib.getLib ffmpeg)
  ];

  appendRunpaths = [
    "/run/opengl-driver/lib"
  ];

  # Optional .note.dlopen backends embedded by statically linked SDL3.
  autoPatchelfIgnoreMissingDeps = [
    "libGLES_CM.so.1"
    "libsteam_api.so"
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x "$src" source
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/opt" "$out/bin" "$out/share"
    cp -a source/opt/ladybird "$out/opt/"
    cp -a source/usr/share/. "$out/share/"

    substituteInPlace "$out/share/applications/org.ladybird.Ladybird.desktop" \
      --replace-fail "/opt/ladybird/bin/ladybird" "$out/bin/ladybird"

    substituteInPlace "$out/share/dbus-1/services/org.ladybird.Ladybird.service" \
      --replace-fail "/opt/ladybird/bin/ladybird" "$out/bin/ladybird"

    # Pin Qt plugin discovery to the bundled Qt 6.11 tree so a host KDE/Qt
    # session's QT_PLUGIN_PATH cannot inject ABI-mismatched plugins.
    makeWrapper "$out/opt/ladybird/bin/ladybird" "$out/bin/ladybird" \
      --set QT_PLUGIN_PATH "$out/opt/ladybird/Qt6/plugins" \
      --unset QT_QPA_PLATFORM_PLUGIN_PATH \
      --unset QML2_IMPORT_PATH \
      --unset QML_IMPORT_PATH \
      --prefix PATH : "${lib.makeBinPath [ xdg-utils ]}"

    runHook postInstall
  '';

  meta = {
    description = "Truly independent web browser using a novel engine based on web standards";
    homepage = "https://ladybird.org";
    downloadPage = "https://ladybird.org/download/";
    license = lib.licenses.bsd2;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = lib.attrNames architectures;
    mainProgram = "ladybird";
  };
}
