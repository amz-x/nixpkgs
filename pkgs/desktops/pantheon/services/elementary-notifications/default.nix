{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  meson,
  ninja,
  pkg-config,
  vala,
  gtk4,
  glib,
  granite7,
  libadwaita,
  libcanberra,
  wayland-scanner,
  wrapGAppsHook4,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "elementary-notifications";
  version = "9.0.0";

  src = fetchFromGitHub {
    owner = "elementary";
    repo = "notifications";
    tag = finalAttrs.version;
    hash = "sha256-Suj8vSlVaXyEImv7JKfBwc7yrsmQ8Rlmidv4+HRKA4o=";
  };

  patches = [
    # Close button icon inherits the dark .osd fg in dark mode on a black background
    ./fix-close-button-dark-icon.patch
  ];

  strictDeps = true;
  __structuredAttrs = true;

  depsBuildBuild = [
    pkg-config
  ];

  nativeBuildInputs = [
    glib # for glib-compile-schemas
    meson
    ninja
    pkg-config
    vala
    wayland-scanner
    wrapGAppsHook4
  ];

  buildInputs = [
    glib
    granite7
    gtk4
    libadwaita
    libcanberra
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "GTK notification server for Pantheon";
    homepage = "https://github.com/elementary/notifications";
    license = lib.licenses.gpl3Plus;
    teams = [ lib.teams.pantheon ];
    platforms = lib.platforms.linux;
    mainProgram = "io.elementary.notifications";
  };
})
