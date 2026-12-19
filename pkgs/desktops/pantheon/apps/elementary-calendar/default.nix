{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  nix-update-script,
  meson,
  ninja,
  pkg-config,
  vala,
  wrapGAppsHook4,
  evolution-data-server-gtk4,
  folks,
  geoclue2,
  geocode-glib_2,
  granite7,
  gtk4,
  libadwaita,
  libgee,
  libical,
  libportal-gtk4,
  libshumate,
}:

stdenv.mkDerivation rec {
  pname = "elementary-calendar";
  version = "9.0.0";

  src = fetchFromGitHub {
    owner = "elementary";
    repo = "calendar";
    tag = version;
    hash = "sha256-oLyxHj8JakWb+D+6qZe/VJI+YQsU3qO2wGO87Oo2cuU=";
  };

  patches = [
    # Fix recurring event start date when editing
    # https://github.com/elementary/calendar/pull/981
    (fetchpatch {
      url = "https://github.com/elementary/calendar/commit/18779161ecb5bafb0a45d2b28fd31600bb08c7c8.patch";
      hash = "sha256-QTFAduQjlpHxvHwd3g62yvpPc1iE/GZCEriA/n2N5kY=";
    })

    # Fix duplicate events in month view
    # https://github.com/elementary/calendar/pull/980
    (fetchpatch {
      url = "https://github.com/elementary/calendar/commit/5b8eb3c40dbe1856b19c536c6e09886f618901cb.patch";
      hash = "sha256-JAtHNz8/gbt02hGSh/hvXHEnVSB0FZWWEVefj7vfZow=";
    })

    # Fix duplicate events in agenda view
    # https://github.com/elementary/calendar/pull/979
    (fetchpatch {
      url = "https://github.com/elementary/calendar/commit/9c9136ead315e61715fdbe44fd8de24ff538cda9.patch";
      hash = "sha256-FxbuCLig7DqmHkuMF4IsHo4Z6FrPORJiJYwo3i150Tw=";
    })

    # CalendarView: handle all popover actions
    # https://github.com/elementary/calendar/pull/990
    (fetchpatch {
      url = "https://github.com/elementary/calendar/commit/1c3c2ad68ba2d1bb20e99f3c7bc1b89d9d28d9b9.patch";
      hash = "sha256-pdLe1iRfLgKg9Lqqm065P2s+OQT/5mSR6t1YT6ziIqI=";
    })
  ];

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    vala
    wrapGAppsHook4
  ];

  buildInputs = [
    evolution-data-server-gtk4
    folks
    geoclue2
    geocode-glib_2
    granite7
    gtk4
    libadwaita
    libgee
    libical
    libportal-gtk4
    libshumate
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Desktop calendar app designed for elementary OS";
    homepage = "https://github.com/elementary/calendar";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.pantheon ];
    mainProgram = "io.elementary.calendar";
  };
}
