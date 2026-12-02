{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  pkg-config,
  meson,
  ninja,
  vala,
  gtk4,
  granite7,
  networkmanager,
  polkit,
  libnma-gtk4,
  wingpanel,
  libgee,
}:

stdenv.mkDerivation {
  pname = "wingpanel-indicator-network";
  version = "8.0.1-unstable-2026-11-28";

  # nixpkgs-update: no auto update
  src = fetchFromGitHub {
    owner = "elementary";
    repo = "panel-network";
    rev = "ff0e335e7a3cdaed386151d639cd4a1da63f565b";
    hash = "sha256-KRhZvS50lWJBn8TSvRjfAxagf9RoTKxdstyGKCSQvfg=";
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    vala
  ];

  buildInputs = [
    granite7
    gtk4
    libgee
    networkmanager
    polkit
    libnma-gtk4
    wingpanel
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Network Indicator for Wingpanel";
    homepage = "https://github.com/elementary/panel-network";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.pantheon ];
  };
}
