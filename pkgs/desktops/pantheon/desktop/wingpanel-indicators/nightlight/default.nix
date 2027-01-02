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
  wingpanel,
  libgee,
  libxml2,
}:

stdenv.mkDerivation {
  pname = "wingpanel-indicator-nightlight";
  version = "2.1.3-unstable-2026-12-11";

  # nixpkgs-update: no auto update
  src = fetchFromGitHub {
    owner = "elementary";
    repo = "panel-nightlight";
    rev = "13c1e311fe0d9b3aa47a68ff3d282c914201f004";
    hash = "sha256-7qTMScq/iWCkDLlW8jj+PdTkyu9BCFgtsV/1gIvtdJQ=";
  };

  nativeBuildInputs = [
    libxml2
    meson
    ninja
    pkg-config
    vala
  ];

  buildInputs = [
    granite7
    gtk4
    libgee
    wingpanel
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Night Light Indicator for Wingpanel";
    homepage = "https://github.com/elementary/panel-nightlight";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.pantheon ];
  };
}
