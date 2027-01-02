{
  lib,
  rustPackages_1_100,
  fetchFromGitHub,
  fetchurl,
  pkg-config,
  perl,
  aws-lc,
  wrapGAppsNoGuiHook,
  bubblewrap,
  xdg-dbus-proxy,
  fontconfig,
  freetype,
  glib,
  glib-networking,
  gsettings-desktop-schemas,
  libGL,
  libx11,
  libxcb,
  libxkbcommon,
  openssl,
  sqlcipher,
  vulkan-loader,
  wayland,
  wpewebkit,
  nix-update-script,
}:

let
  # The crates nimbra patches (patches/gpui.patch), from crates.io; versions and checksums as
  # scripts/gpui-patch.sh lists them. Cargo reads them from third_party/gpui ([patch.crates-io]).
  gpuiCrates =
    lib.mapAttrsToList
      (name: crate: {
        inherit name;
        src = fetchurl {
          name = "${name}-${crate.version}.tar.gz";
          url = "https://static.crates.io/crates/${name}/${name}-${crate.version}.crate";
          inherit (crate) hash;
        };
      })
      {
        gpui = {
          version = "0.3.0";
          hash = "sha256-ksiSFijjmCE4BIo/dZ0VYECkQMopnJmXeoRy5MMRA1w=";
        };
        gpui_platform_apple = {
          version = "0.3.0";
          hash = "sha256-QMZuXHYe3UcK8ABrKAZnFlvGYHZ+S68fQm7tYxXufFI=";
        };
        gpui_platform_linux = {
          version = "0.3.0";
          hash = "sha256-Zh8d28Pdd48IP0vf/JMd/BOtAsbUwba0NMS4XbzxL1E=";
        };
        gpui_platform_macos = {
          version = "0.3.0";
          hash = "sha256-yCSurbfXGNZAfHy2GRKESonpSAhUGURrZBr3N2V9Ov0=";
        };
        gpui_platform_windows = {
          version = "0.3.0";
          hash = "sha256-lSh6ioQUZ5f3gqNB+rtZZQy0M8skxbAnEUBsOlswtwA=";
        };
        gpui_renderer_d3d11 = {
          version = "0.3.0";
          hash = "sha256-RdF3qbtRss6OxAIJuJvuRj2VceTLaERUbuhFVRLgdEc=";
        };
        gpui_renderer_wgpu = {
          version = "0.3.0";
          hash = "sha256-ThjGHtb8jFh4ihTYRxOKYB+A41KYx6UcA+UGNiSrGmA=";
        };
        accesskit_unix = {
          version = "0.22.1";
          hash = "sha256-A+FW7TgC417v6JTvJnG8bIiTA9in4RC14bSPUEuRNi8=";
        };
        accesskit_atspi_common = {
          version = "0.19.1";
          hash = "sha256-Aj2g5Ql/Rt9wktUoCwLvubv42TKY2uztQmUkY+NX1jY=";
        };
        cosmic-text = {
          version = "0.19.0";
          hash = "sha256-vhe2iFENk0zhP0iivrpwDhFYPigeD9qZwiuyVqFO2nM=";
        };
      };
in
rustPackages_1_100.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nimbra";
  version = "0.1.94";

  src = fetchFromGitHub {
    owner = "nimbra-mail";
    repo = "desktop";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DSuvzkyf1QkpRsTQgQOCwGDWGBQdsvGKwerfsK5X+Y0=";
  };

  cargoHash = "sha256-zyvzQKZtZ0QgKztKqLxH4LVx4hzCjIIOcRu+xso4mV4=";

  # What scripts/gpui-patch.sh sync does: the published crates, unpacked into third_party/gpui,
  # with nimbra's patch applied.
  postPatch = ''
    mkdir -p third_party/gpui
  ''
  + lib.concatMapStrings (crate: ''
    mkdir third_party/gpui/${crate.name}
    tar -xzf ${crate.src} -C third_party/gpui/${crate.name} --strip-components=1
    rm -f third_party/gpui/${crate.name}/.cargo_vcs_info.json
  '') gpuiCrates
  + ''
    patch -p1 < patches/gpui.patch
  '';

  nativeBuildInputs = [
    pkg-config
    perl
    wrapGAppsNoGuiHook
  ];

  buildInputs = [
    aws-lc
    fontconfig
    freetype
    glib
    glib-networking
    gsettings-desktop-schemas
    libx11
    libxcb
    libxkbcommon
    openssl
    sqlcipher
    wayland
    wpewebkit
  ];

  env = {
    # Fail the build instead of falling back to nimbra's own reader without web views.
    NIMBRA_WPE_DIR = "${lib.getDev wpewebkit}";
    # What the sandbox check before WPE WebKit starts must know of our wpewebkit: the programs it
    # was built with, and the folder fix-bubblewrap-paths.patch binds. If the check fails, nimbra
    # falls back to its own reader at run time.
    NIMBRA_BWRAP = lib.getExe bubblewrap;
    NIMBRA_DBUS_PROXY = lib.getExe xdg-dbus-proxy;
    NIMBRA_SANDBOX_FOLDERS = builtins.storeDir;
  };

  # The tests drive GPUI windows and the Secret Service.
  doCheck = false;

  postInstall = ''
    # The library that links WPE WebKit; nimbra opens it from here at the first web view.
    mkdir -p $out/lib/nimbra
    mv $out/lib/libnimbra_wpe.so $out/lib/nimbra/

    install -Dm644 linux/com.riangle.nimbra.desktop -t $out/share/applications
    install -Dm644 linux/com.riangle.nimbra.metainfo.xml -t $out/share/metainfo
    for icon in linux/icons/*/com.riangle.nimbra.png; do
      size=$(basename $(dirname $icon))
      install -Dm644 $icon $out/share/icons/hicolor/$size/apps/com.riangle.nimbra.png
    done
  '';

  # GPUI opens these at run time; after wrapGAppsHook moved the binary and the RPATH was shrunk.
  postFixup = ''
    patchelf $out/bin/.nimbra-wrapped --add-rpath ${
      lib.makeLibraryPath [
        libGL
        libxkbcommon
        vulkan-loader
        wayland
      ]
    }
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Calm, fast, keyboard-driven email client";
    homepage = "https://nimbra.me";
    changelog = "https://github.com/nimbra-mail/desktop/blob/v${finalAttrs.version}/CHANGELOG.md";
    # With the app store permission in APP_STORE_EXCEPTION.md.
    license = lib.licenses.gpl3Plus;
    mainProgram = "nimbra";
    maintainers = with lib.maintainers; [ amz-x ];
    platforms = lib.platforms.linux;
  };
})
