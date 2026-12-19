{
  stdenv,
  lib,
  fetchFromGitHub,
  fetchpatch,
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
  version = "9.0.0";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "elementary";
    repo = "dock";
    tag = finalAttrs.version;
    hash = "sha256-uO3hFFmc6Sbve5eN8Iwn1f8ZWbX1N30aYTZmBC3fZcw=";
  };

  patches = [
    # Follow gala's D-Bus rename (elementary/gala#3004); 9.0.0 predates it
    # https://github.com/elementary/dock/pull/631
    (fetchpatch {
      url = "https://github.com/elementary/dock/commit/8ec68933021c114c141c3241d2eea7cf9e079e12.patch";
      hash = "sha256-qrZKKgIGF6qetrfZGLWVqAwRx7LaAPG+V6NFrVrCfes=";
    })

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
