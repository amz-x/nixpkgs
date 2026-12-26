{
  stdenv,
  lib,
  fetchFromGitHub,
  desktop-file-utils,
  gettext,
  meson,
  ninja,
  pkg-config,
  sassc,
  vala,
  wrapGAppsHook4,
  flatpak,
  glib,
  granite7,
  gtk4,
  json-glib,
  libadwaita,
  libgee,
  libgtop,
  libx11,
  live-chart,
  pciutils,
  systemd,
  udisks,
  wingpanel,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "elementary-monitor";
  version = "8.0.1-unstable-2026-12-24";

  # nixpkgs-update: no auto update
  src = fetchFromGitHub {
    owner = "elementary";
    repo = "monitor";
    rev = "2e05fe4bbaf3ff1cc6500cae140b4876ba28b311";
    hash = "sha256-Ced0MZkYPy0eW7uW3SRD/idtRmZmSactCEtKJxaJRQk=";
  };

  patches = [
    # Load 2000 log entries at a time instead of 200
    ./feature-increase-log-chunk-size.patch

    # Journal entries without PRIORITY crashed the log view
    ./fix-log-missing-priority-crash.patch

    # Count used space of LUKS/LVM volumes on their NVMe drive
    ./fix-storage-usage.patch

    # The NVML code added for NVIDIA GPUs is built even with -Dnvidia=disabled
    ./fix-build-without-nvidia.patch
  ];

  strictDeps = true;

  nativeBuildInputs = [
    desktop-file-utils
    gettext
    meson
    ninja
    pkg-config
    sassc
    vala
    wrapGAppsHook4
  ];

  buildInputs = [
    flatpak
    glib
    granite7
    gtk4
    json-glib
    libadwaita
    libgee
    libgtop
    libx11
    live-chart
    pciutils
    systemd
    udisks
    wingpanel
  ];

  mesonFlags = [
    "-Dindicator-wingpanel=enabled"
    # NVIDIA support links NVML (libnvidia-ml), which only the NVIDIA driver provides:
    # the app would not start without it.
    "-Dnvidia=disabled"
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Manage processes and monitor system resources";
    homepage = "https://github.com/elementary/monitor";
    teams = [ lib.teams.pantheon ];
    platforms = lib.platforms.linux;
    license = lib.licenses.gpl3Plus;
    mainProgram = "io.elementary.monitor";
  };
})
