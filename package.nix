################################################################################
# Mostly based on baidunetdisk-electron package from NUR (xddxdd):
# https://github.com/xddxdd/nur-packages
#
# The NUR package uses system electron_11 which has been removed from
# nixpkgs.  This version keeps the bundled electron binary from the
# official .deb instead.
################################################################################
{
  stdenv,
  lib,
  fetchurl,
  dpkg,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  libappindicator,
  libdbusmenu,
  libgbm,
  libglvnd,
  # Runtime deps needed by the bundled electron binary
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
  gtk2,
  gtk3,
  gtkmm2,
  glibmm,
  cairomm,
  pangomm,
  atkmm,
  libsigcxx,
  libdrm,
  mesa,
  libnotify,
  libpulseaudio,
  libxkbcommon,
  nspr,
  nss,
  pango,
  systemd,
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
  alsa-lib,
  xz,
}:

let
  pname = "baidunetdisk";
  version = "8.7.0";

  src = fetchurl {
    url = "http://wppkg.baidupcs.com/issue/netdisk/Linuxguanjia/${version}/baidunetdisk_${version}_amd64.deb";
    sha256 = "sha256-7HHCrRFRYJ/Q2LhtlRhMC0V9bbWqGIYeCxX8I8z+Afc=";
  };

  libraries = [
    stdenv.cc.cc.lib
    libappindicator
    libdbusmenu
    libgbm
    libglvnd
    alsa-lib
    atk
    at-spi2-atk
    at-spi2-core
    atkmm
    cairo
    cairomm
    cups
    dbus
    dbus-glib
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    glibmm
    gtk2
    gtk3
    gtkmm2
    libdrm
    libnotify
    libpulseaudio
    libsigcxx
    libx11
    libxcb
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxkbcommon
    libxrandr
    libxrender
    libxscrnsaver
    libxshmfence
    libxt
    libxtst
    mesa
    nspr
    nss
    pango
    pangomm
    systemd
    xz
  ];

  dist = stdenv.mkDerivation {
    inherit pname version src;

    dontFixup = true;

    nativeBuildInputs = [ dpkg ];

    unpackPhase = ''
      dpkg -x $src .
    '';

    installPhase = ''
      mkdir -p $out
      cp -r opt/baidunetdisk/* $out/

      pushd $out
      # Remove only the setuid sandbox and crash handler.
      # Unlike the NUR package (which uses system electron_11 and can
      # strip everything), we keep ALL bundled .so and .pak/.dat files
      # because the bundled electron binary needs them.
      rm -f \
        baidunetdiskhost \
        chrome-sandbox \
        chrome_crashpad_handler
      rm -rf LICENSE.* locales

      # Delete platform-specific .node addons (Windows/macOS).
      find resources/app.asar.unpacked -path "*/build/node_gyp_bins/*" -delete 2>/dev/null || true
      find resources/app.asar.unpacked -path "*/windows-*/*" -delete 2>/dev/null || true
      find resources/app.asar.unpacked -path "*/macos-*/*" -delete 2>/dev/null || true

      popd
    '';
  };
in
stdenv.mkDerivation {
  inherit pname version;
  dontUnpack = true;

  nativeBuildInputs = [
    makeWrapper
    copyDesktopItems
  ];

  postInstall = ''
    mkdir -p $out/bin
    makeWrapper ${dist}/baidunetdisk $out/bin/baidunetdisk \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath libraries}:${dist}" \
      --add-flags "--no-sandbox" \
      --add-flags "${dist}/resources/app.asar"

    install -Dm644 ${dist}/baidunetdisk.svg \
      $out/share/icons/hicolor/scalable/apps/baidunetdisk.svg
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "baidunetdisk";
      desktopName = "Baidu Netdisk";
      exec = "baidunetdisk %U";
      terminal = false;
      icon = "baidunetdisk";
      startupWMClass = "baidunetdisk";
      comment = "Baidu Netdisk";
      mimeTypes = [ "x-scheme-handler/baiduyunguanjia" ];
      categories = [ "Network" ];
      extraConfig = {
        "Name[zh_CN]" = "百度网盘";
        "Name[zh_TW]" = "百度網盤";
        "Comment[zh_CN]" = "百度网盘";
        "Comment[zh_TW]" = "百度網盤";
      };
    })
  ];

  meta = with lib; {
    description = "Baidu Netdisk (百度网盘)";
    homepage = "https://pan.baidu.com/";
    platforms = [ "x86_64-linux" ];
    license = licenses.unfreeRedistributable;
    mainProgram = "baidunetdisk";
  };
}
