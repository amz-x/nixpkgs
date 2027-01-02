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
  config,
  autoAddDriverRunpath,
  cudaPackages,
  # Links NVML (libnvidia-ml), which only the NVIDIA driver provides:
  # the app does not start on systems without it.
  nvidiaSupport ? config.cudaSupport,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "elementary-monitor";
  version = "8.0.1-unstable-2027-01-01";

  # nixpkgs-update: no auto update
  src = fetchFromGitHub {
    owner = "elementary";
    repo = "monitor";
    rev = "fb131cc64edd743e6b0a9d2e9498694812eb8ca8";
    hash = "sha256-1fxvdzWR36+Muikl0I6D/ZGBWti+B5juAZVfHq7OKa4=";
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
  ]
  ++ lib.optionals nvidiaSupport [
    autoAddDriverRunpath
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
  ]
  ++ lib.optionals nvidiaSupport [
    cudaPackages.cuda_nvml_dev
  ];

  env = lib.optionalAttrs nvidiaSupport {
    # Fake libnvidia-ml.so (the real one is deployed impurely)
    LDFLAGS = "-L${lib.getOutput "stubs" cudaPackages.cuda_nvml_dev}/lib/stubs";
  };

  mesonFlags = [
    "-Dindicator-wingpanel=enabled"
    (lib.mesonEnable "nvidia" nvidiaSupport)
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
