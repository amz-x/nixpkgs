{
  stdenvNoCC,
  stdenv,
  autoPatchelfHook,
  libxkbcommon,
  dpkg,
  makeWrapper,
  electron,
  asar,
  lib,
  version,
  pname,
  passthru,
  meta,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  inherit
    pname
    version
    passthru
    meta
    ;

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    dpkg
    makeWrapper
    asar
    autoPatchelfHook
  ];

  # Native module loaded from app.asar.unpacked
  buildInputs = [
    libxkbcommon
    (lib.getLib stdenv.cc.cc)
  ];

  src = passthru.sources.${stdenvNoCC.hostPlatform.system};

  dontConfigure = true;
  dontBuild = true;

  # Rebuild the ASAR archive, hardcoding the resourcesPath
  preInstall = ''
    asar extract usr/lib/proton-pass/resources/app.asar tmp
    rm usr/lib/proton-pass/resources/app.asar
    substituteInPlace tmp/.webpack/main/index.cjs \
      --replace-fail "process.resourcesPath" "'$out/share/proton-pass'"
    rm -r usr/lib/proton-pass/resources/app.asar.unpacked
    asar pack --unpack "*.node" tmp/ usr/lib/proton-pass/resources/app.asar
    rm -fr tmp
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/proton-pass
    cp -r usr/share/ $out/
    cp -r usr/lib/proton-pass/resources/{app.asar,app.asar.unpacked,assets} $out/share/proton-pass/
    runHook postInstall
  '';

  preFixup = ''
    makeWrapper ${lib.getExe electron} $out/bin/proton-pass \
      --add-flags $out/share/proton-pass/app.asar \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --set-default ELECTRON_FORCE_IS_PACKAGED 1 \
      --set-default ELECTRON_IS_DEV 0 \
      --inherit-argv0
  '';
})
