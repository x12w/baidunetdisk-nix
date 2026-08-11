{
  stdenv,
  lib,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  # Electron/chrome runtime dependencies
  libappindicator,
  libdbusmenu,
  libgbm,
  libglvnd,
  libdrm,
  mesa,
  alsa-lib,
  atk,
  at-spi2-core,
  at-spi2-atk,
  cairo,
  cups,
  dbus,
  dbus-glib,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gtk3,
  # GTK2/gtkmm2 stack — libbrowserengine.so links against these
  gtk2,
  gtkmm2,
  glibmm,
  cairomm,
  pangomm,
  atkmm,
  libsigcxx,
  libnotify,
  libpulseaudio,
  libxkbcommon,
  nspr,
  nss,
  pango,
  systemd,
  # X11 libs — use post-deprecation flat names
  libx11,
  libxscrnsaver,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxrandr,
  libxrender,
  libxt,
  libxtst,
  libxcb,
  libxshmfence,
  xz,
  # Optional: override the deb URL for CI/GitHub Releases
  debUrl ? null,
  debHash ? null,
}:

let
  pname = "baidunetdisk";
  version = "8.7.0";

  officialUrl = "http://wppkg.baidupcs.com/issue/netdisk/Linuxguanjia/${version}/baidunetdisk_${version}_amd64.deb";
  officialHash = "sha256-7HHCrRFRYJ/Q2LhtlRhMC0V9bbWqGIYeCxX8I8z+Afc=";

  src = fetchurl {
    url = if debUrl != null then debUrl else officialUrl;
    sha256 = if debHash != null then debHash else officialHash;
  };

  runtimeLibs = [
    stdenv.cc.cc.lib
    alsa-lib
    atk
    at-spi2-core
    at-spi2-atk
    cairo
    cups
    dbus
    dbus-glib
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk2
    gtk3
    libappindicator
    libdbusmenu
    libdrm
    libgbm
    libglvnd
    libnotify
    libpulseaudio
    libxkbcommon
    mesa
    nspr
    nss
    pango
    systemd
    # X11
    libx11
    libxscrnsaver
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxrandr
    libxrender
    libxt
    libxtst
    libxcb
    libxshmfence
    xz
    # gtkmm2
    gtkmm2
    glibmm
    cairomm
    pangomm
    atkmm
    libsigcxx
  ];

in
stdenv.mkDerivation {
  inherit pname version src;

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = runtimeLibs;

  dontStrip = true;

  unpackPhase = ''
    dpkg -x $src .
  '';

  installPhase = ''
    mkdir -p $out/lib/baidunetdisk $out/bin $out/share/applications

    cp -r opt/baidunetdisk/* $out/lib/baidunetdisk/

    pushd $out/lib/baidunetdisk

    # Delete platform-specific .node addons (Windows/macOS) before
    # autoPatchelfHook scans — they reference libpython3.6m etc.
    find resources/app.asar.unpacked -path "*/build/node_gyp_bins/*" -delete 2>/dev/null || true
    find resources/app.asar.unpacked -path "*/windows-notification-state/*" -delete 2>/dev/null || true
    find resources/app.asar.unpacked -path "*/macos-notification-state/*" -delete 2>/dev/null || true
    find resources/app.asar.unpacked -path "*/windows-quiet-hours/*" -delete 2>/dev/null || true

    # Only delete the setuid sandbox and crash handler.
    # Keep ALL bundled .so and resource files — the electron runtime
    # needs them (Vulkan/SwiftShader for GPU fallback, ffmpeg for media).
    rm -f chrome-sandbox chrome_crashpad_handler

    popd

    makeWrapper $out/lib/baidunetdisk/baidunetdisk $out/bin/baidunetdisk \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}" \
      --add-flags "--no-sandbox" \
      --add-flags "--ozone-platform=x11" \
      --add-flags "--in-process-gpu" \
      --add-flags "$out/lib/baidunetdisk/resources/app.asar"

    cat > $out/share/applications/baidunetdisk.desktop << 'DESKTOP_EOF'
[Desktop Entry]
Name=Baidu Netdisk
Name[zh_CN]=百度网盘
Name[zh_TW]=百度網盤
Comment=Baidu Netdisk
Comment[zh_CN]=百度网盘
Comment[zh_TW]=百度網盤
Exec=baidunetdisk %U
Terminal=false
Type=Application
Icon=baidunetdisk
StartupWMClass=baidunetdisk
MimeType=x-scheme-handler/baiduyunguanjia;
Categories=Network;
DESKTOP_EOF

    install -Dm644 $out/lib/baidunetdisk/baidunetdisk.svg \
      $out/share/icons/hicolor/scalable/apps/baidunetdisk.svg
  '';

  meta = with lib; {
    description = "Baidu Netdisk (百度网盘)";
    homepage = "https://pan.baidu.com/";
    platforms = [ "x86_64-linux" ];
    license = licenses.unfreeRedistributable;
    mainProgram = "baidunetdisk";
  };
}
