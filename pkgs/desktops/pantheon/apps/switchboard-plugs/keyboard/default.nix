{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  nix-update-script,
  replaceVars,
  meson,
  ninja,
  pkg-config,
  vala,
  elementary-dock,
  elementary-settings-daemon,
  libadwaita,
  libgee,
  gala,
  gettext,
  gnome-settings-daemon,
  granite7,
  gsettings-desktop-schemas,
  gtk4,
  libxml2,
  libgnomekbd,
  ibus,
  mutter,
  switchboard,
  wingpanel-indicator-sound,
  xkeyboard-config,
}:

stdenv.mkDerivation rec {
  pname = "switchboard-plug-keyboard";
  version = "9.0.0";

  src = fetchFromGitHub {
    owner = "elementary";
    repo = "settings-keyboard";
    rev = version;
    hash = "sha256-IzMbEXaoQAKybvDUniPOh/Dk3gkT/0UFVYdoUbdRSvs=";
  };

  patches = [
    # Follow gala's D-Bus rename (elementary/gala#3004); 9.0.0 predates it
    # https://github.com/elementary/settings-keyboard/pull/583
    (fetchpatch {
      url = "https://github.com/elementary/settings-keyboard/commit/284178776b8c83fac2ef9606f78ef6242cb15f1e.patch";
      hash = "sha256-H9q6BOzlqBwmI8Zd1EiHppbzhZaDN1DPhk8jP/KrUA4=";
    })

    # This will try to install packages with apt.
    # https://github.com/elementary/settings-keyboard/issues/324
    ./fix-hide-install-unlisted-engines-button.patch

    (replaceVars ./fix-paths.patch {
      inherit libgnomekbd;
    })
  ];

  nativeBuildInputs = [
    gettext # msgfmt
    meson
    ninja
    pkg-config
    vala
  ];

  buildInputs = [
    elementary-dock # io.elementary.dock.keybindings
    elementary-settings-daemon # io.elementary.settings-daemon.applications
    gala # io.elementary.desktop.wm.keybindings
    gnome-settings-daemon # org.gnome.settings-daemon.plugins.media-keys
    granite7
    gsettings-desktop-schemas
    gtk4
    ibus # org.freedesktop.ibus.panel.emoji
    libadwaita
    libgee
    libxml2
    mutter # org.gnome.mutter.keybindings
    switchboard
    wingpanel-indicator-sound # io.elementary.desktop.wingpanel.sound
    xkeyboard-config
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Switchboard Keyboard Plug";
    homepage = "https://github.com/elementary/settings-keyboard";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.pantheon ];
  };
}
