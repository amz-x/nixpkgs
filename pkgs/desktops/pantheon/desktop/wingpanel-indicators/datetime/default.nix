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
  evolution-data-server,
  libadwaita,
  libical,
  libgee,
  libhandy,
  libxml2,
}:

stdenv.mkDerivation {
  pname = "wingpanel-indicator-datetime";
  version = "2.4.2-unstable-2026-11-28";

  # nixpkgs-update: no auto update
  src = fetchFromGitHub {
    owner = "elementary";
    repo = "panel-datetime";
    rev = "d3351cc382c960ac71cc876149fcba583fd37d38";
    hash = "sha256-C2YT+DG0s5RMfm6Fv4UEQQVPLEz/XeJc4LLLqBwe0K0=";
  };

  nativeBuildInputs = [
    libxml2
    meson
    ninja
    pkg-config
    vala
  ];

  buildInputs = [
    evolution-data-server
    granite7
    gtk4
    libadwaita
    libgee
    libhandy
    libical
    wingpanel
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Date & Time Indicator for Wingpanel";
    homepage = "https://github.com/elementary/panel-datetime";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.pantheon ];
  };
}
