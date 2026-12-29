{
  appimageTools,
  fetchurl,
  glib,
  lib,
  libayatana-appindicator,
  libnotify,
  pipewire,
  procps,
  pulseaudio,
  systemd,
  wl-clipboard,
  wtype,
}:
let
  pname = "wispr-flow";
  version = "1.6.1843";

  # Official release feed: https://dl.wisprflow.com/wispr-flow/linux/x64/latest.json
  src = fetchurl {
    url = "https://dl.wisprflow.com/wispr-flow/linux/x64/WisprFlow-${version}-x64.AppImage";
    hash = "sha256-p7KHX3Ym9zoaJD/vpLCHivsS9FgyE9vBkvJI7L3a0O0=";
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraPkgs = _pkgs: [
    glib
    libayatana-appindicator
    libnotify
    pipewire
    procps
    pulseaudio
    systemd
    wl-clipboard
    wtype
  ];

  extraInstallCommands = ''
    # Reverse-DNS desktop ID matches upstream install.sh (required by portals/GNOME).
    install -Dm644 ${appimageContents}/ai.wispr.Flow.desktop \
      $out/share/applications/ai.wispr.Flow.desktop
    substituteInPlace $out/share/applications/ai.wispr.Flow.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=${pname}'
    printf 'Actions=quit;\n\n[Desktop Action quit]\nName=Quit Wispr Flow\nExec=${pname} --quit-app\n' \
      >> $out/share/applications/ai.wispr.Flow.desktop

    install -Dm444 ${appimageContents}/usr/share/icons/hicolor/512x512/apps/wispr-flow.png \
      $out/share/icons/hicolor/512x512/apps/wispr-flow.png
  '';

  meta = {
    description = "Voice dictation powered by AI";
    homepage = "https://wisprflow.ai";
    license = lib.licenses.unfree;
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
