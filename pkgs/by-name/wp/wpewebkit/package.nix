{
  lib,
  clangStdenv,
  fetchurl,
  replaceVars,
  addDriverRunpath,
  perl,
  python3,
  ruby,
  bison,
  gperf,
  cmake,
  ninja,
  pkg-config,
  gettext,
  glib,
  unifdef,
  at-spi2-core,
  bubblewrap,
  enchant,
  expat,
  freetype,
  fontconfig,
  harfbuzzFull,
  icu,
  lcms2,
  libavif,
  libdrm,
  libepoxy,
  libgbm,
  libgcrypt,
  libgpg-error,
  libjpeg,
  libpng,
  libseccomp,
  libsoup_3,
  libtasn1,
  libwebp,
  libxkbcommon,
  libxml2,
  sqlite,
  woff2,
  xdg-dbus-proxy,
  zlib,
  testers,
  directoryListingUpdater,
}:

# The WPE port of WebKit with the WPE Platform API (wpe-webkit-2.0, wpe-platform-2.0), headless
# platform only, and without media (GStreamer): what an application that composites the pages
# itself needs, such as nimbra.
clangStdenv.mkDerivation (finalAttrs: {
  pname = "wpewebkit";
  version = "2.54.5";

  outputs = [
    "out"
    "dev"
  ];

  # https://github.com/NixOS/nixpkgs/issues/153528
  separateDebugInfo = !clangStdenv.hostPlatform.is32bit;

  src = fetchurl {
    url = "https://wpewebkit.org/releases/wpewebkit-${finalAttrs.version}.tar.xz";
    hash = "sha256-+bi60Z0oc6WkM7LWmHcxmtHZEMsQ/OfTXirorEL293w=";
  };

  patches = [
    (replaceVars ./fix-bubblewrap-paths.patch {
      inherit (builtins) storeDir;
      inherit (addDriverRunpath) driverLink;
    })
    # Links in /etc to outside it (/etc/fonts -> /.host-etc/fonts in some containers) dangle
    # in the web process's sandbox, which binds only /etc and the store: no fonts config.
    ./fix-sandbox-etc-symlinks.patch
  ];

  nativeBuildInputs = [
    bison
    cmake
    gettext
    gperf
    ninja
    perl
    perl.pkgs.FileCopyRecursive
    pkg-config
    python3
    ruby
    glib # for gdbus-codegen
    unifdef
  ];

  buildInputs = [
    at-spi2-core
    enchant
    expat
    fontconfig
    freetype
    harfbuzzFull
    icu
    lcms2
    libavif
    libdrm
    libepoxy
    libgbm
    libgcrypt
    libgpg-error
    libjpeg
    libpng
    libseccomp
    libtasn1
    libwebp
    libxkbcommon
    libxml2
    sqlite
    woff2
    zlib
  ];

  propagatedBuildInputs = [
    glib
    libsoup_3
  ];

  cmakeFlags = [
    (lib.cmakeFeature "PORT" "WPE")

    (lib.cmakeBool "ENABLE_WPE_PLATFORM" true)
    (lib.cmakeBool "ENABLE_WPE_PLATFORM_HEADLESS" true)
    (lib.cmakeBool "ENABLE_WPE_PLATFORM_DRM" false)
    (lib.cmakeBool "ENABLE_WPE_PLATFORM_WAYLAND" false)
    (lib.cmakeBool "ENABLE_WPE_LEGACY_API" false)
    (lib.cmakeBool "ENABLE_WPE_QT_API" false)
    (lib.cmakeBool "ENABLE_WPE_1_1_API" false)
    (lib.cmakeBool "USE_GBM" true)
    (lib.cmakeBool "USE_LIBDRM" true)

    (lib.cmakeBool "ENABLE_SPELLCHECK" true)
    (lib.cmakeBool "USE_ATK" true)
    (lib.cmakeBool "USE_AVIF" true)
    (lib.cmakeBool "USE_WOFF2" true)
    (lib.cmakeBool "USE_LCMS" true)

    (lib.cmakeBool "USE_GSTREAMER" false)
    (lib.cmakeBool "ENABLE_VIDEO" false)
    (lib.cmakeBool "ENABLE_WEB_AUDIO" false)
    (lib.cmakeBool "ENABLE_MEDIA_STREAM" false)
    (lib.cmakeBool "ENABLE_MEDIA_RECORDER" false)
    (lib.cmakeBool "ENABLE_WEB_RTC" false)
    (lib.cmakeBool "ENABLE_WEB_CODECS" false)
    (lib.cmakeBool "ENABLE_ENCRYPTED_MEDIA" false)
    (lib.cmakeBool "ENABLE_SPEECH_SYNTHESIS" false)
    (lib.cmakeBool "USE_FLITE" false)

    (lib.cmakeBool "ENABLE_GAMEPAD" false)
    (lib.cmakeBool "ENABLE_WEBDRIVER" false)
    (lib.cmakeBool "ENABLE_PDFJS" false)
    (lib.cmakeBool "ENABLE_XSLT" false)
    (lib.cmakeBool "ENABLE_MINIBROWSER" false)
    (lib.cmakeBool "ENABLE_COG" false)
    (lib.cmakeBool "ENABLE_DOCUMENTATION" false)
    (lib.cmakeBool "ENABLE_INTROSPECTION" false)
    (lib.cmakeBool "ENABLE_JOURNALD_LOG" false)
    (lib.cmakeBool "ENABLE_API_TESTS" false)
    (lib.cmakeBool "USE_JPEGXL" false)
    (lib.cmakeBool "USE_LIBHYPHEN" false)
    (lib.cmakeBool "USE_LIBBACKTRACE" false)
    (lib.cmakeBool "USE_SYSPROF_CAPTURE" false)

    (lib.cmakeBool "ENABLE_BUBBLEWRAP_SANDBOX" true)
    (lib.cmakeFeature "BWRAP_EXECUTABLE" (lib.getExe bubblewrap))
    (lib.cmakeFeature "DBUS_PROXY_EXECUTABLE" (lib.getExe xdg-dbus-proxy))
  ];

  postPatch = ''
    patchShebangs .
  '';

  requiredSystemFeatures = [ "big-parallel" ];

  passthru = {
    tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
    updateScript = directoryListingUpdater { };
  };

  meta = {
    description = "Web content rendering engine, WPE port with the WPE Platform API";
    homepage = "https://wpewebkit.org/";
    license = lib.licenses.bsd2;
    pkgConfigModules = [
      "wpe-webkit-2.0"
      "wpe-platform-2.0"
      "wpe-platform-headless-2.0"
    ];
    maintainers = [ lib.maintainers.amz-x ];
    platforms = lib.platforms.linux;
  };
})
