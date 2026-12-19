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
  version = "8.0.1-unstable-2026-12-11";

  # nixpkgs-update: no auto update
  src = fetchFromGitHub {
    owner = "elementary";
    repo = "panel-network";
    rev = "ec0aea42b751288980cee3ac423cfe26df834e74";
    hash = "sha256-xL8uIeDRefeLAuyLspF7fI3E6i8F3qEyqlXq8C3DDqg=";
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
