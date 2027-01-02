{
  lib,
  stdenv,
  fetchFromGitHub,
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

stdenv.mkDerivation (finalAttrs: {
  pname = "elementary-calendar";
  version = "9.0.0";

  src = fetchFromGitHub {
    owner = "elementary";
    repo = "calendar";
    tag = finalAttrs.version;
    hash = "sha256-oLyxHj8JakWb+D+6qZe/VJI+YQsU3qO2wGO87Oo2cuU=";
  };

  patches = [
    # Fix reminder duration parsing
    # https://github.com/elementary/calendar/pull/974
    ./fix-reminder-duration-parsing.patch

    # Fix saving recurring events
    # https://github.com/elementary/calendar/pull/976
    ./fix-saving-recurring-events.patch

    # Fix duplicate events in agenda view
    # https://github.com/elementary/calendar/pull/979
    ./fix-duplicate-events-agenda-view.patch

    # Fix duplicate events in month view
    # https://github.com/elementary/calendar/pull/980
    ./fix-duplicate-events-month-view.patch

    # Fix recurring event start date when editing
    # https://github.com/elementary/calendar/pull/981
    ./fix-recurring-event-start-date.patch

    # CalendarView: handle all popover actions
    # https://github.com/elementary/calendar/pull/990
    ./fix-calendarview-popover-actions.patch
  ];

  strictDeps = true;
  __structuredAttrs = true;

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
})
