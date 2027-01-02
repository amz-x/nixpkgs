{
  stdenv,
  lib,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  vala,
  wayland-scanner,
  wrapGAppsHook4,
  glib,
  gnome-desktop,
  granite7,
  gtk4,
  libadwaita,
  wayland,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "elementary-dock";
  version = "9.1.0";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "elementary";
    repo = "dock";
    tag = finalAttrs.version;
    hash = "sha256-UTbs2WrM4M5U9VIsZ8BoZK8a3wmiFZPaggeh5FWdO3c=";
  };

  patches = [
    # Launcher: new context option to close all windows
    # https://github.com/elementary/dock/pull/344 (needs gala#2202)
    # Rebased: the PR targets files that have since moved and been reworked
    # (menu built in Launcher, desktop integration owned by WindowSystem).
    ./feature-close-all-windows.patch

    # Upstream bug from 7db0fd51 ("Introduce AnimatableWidget and use
    # Adw.PropertyAnimationTarget"): AnimatableWidget allocated itself from its
    # property setters, outside the layout pass, so animations starting before
    # the first layout allocated 0x0 and spammed allocation warnings; allocate
    # the child with the transform in size_allocate () instead
    ./fix-animatable-widget-allocation.patch
  ];

  depsBuildBuild = [ pkg-config ];

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    vala
    wayland-scanner
    wrapGAppsHook4
  ];

  buildInputs = [
    glib
    gnome-desktop
    granite7
    gtk4
    libadwaita
    wayland
  ];

  # Fix building with GCC 14
  # https://github.com/elementary/dock/issues/418
  env.NIX_CFLAGS_COMPILE = "-Wno-error=int-conversion";

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Elegant, simple, clean dock";
    homepage = "https://github.com/elementary/dock";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.pantheon ];
    mainProgram = "io.elementary.dock";
  };
})
