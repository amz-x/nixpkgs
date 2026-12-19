{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  nix-update-script,
  meson,
  ninja,
  adwaita-icon-theme,
  granite9,
  hicolor-icon-theme,
  gtk3,
  xcursorgen,
  librsvg,
}:

stdenvNoCC.mkDerivation rec {
  pname = "elementary-icon-theme";
  version = "9.0.0";

  src = fetchFromGitHub {
    owner = "elementary";
    repo = "icons";
    tag = version;
    hash = "sha256-WrZxhr7ybIx9CK5zG5Fq6udPt+0HRQIPSwxkCF2tPps=";
  };

  patches = [
    # ElementTree writes unregistered namespaces as ns0, ns1, ..., but GTK 4.22's
    # SVG parser only knows the literal xlink:href, so composited mimetype icons
    # lost their gradients and rendered blank
    ./fix-composite-svg-xlink-prefix.patch
  ];

  # 9.0.0 ships three dangling calendar symlinks (noBrokenSymlinks fails);
  # patch can't delete symlinks, so apply upstream's removal here
  # https://github.com/elementary/icons/pull/1442
  postPatch = ''
    rm apps/16/calendar.svg \
      mimes/symbolic/text-calendar-symbolic.svg \
      mimes/symbolic/vcalendar-symbolic.svg
  '';

  nativeBuildInputs = [
    gtk3
    librsvg
    meson
    ninja
    xcursorgen
  ];

  propagatedBuildInputs = [
    adwaita-icon-theme
    granite9
    hicolor-icon-theme
  ];

  dontDropIconThemeCache = true;

  mesonFlags = [
    "-Dvolume_icons=false" # Tries to install some icons to /
    "-Dpalettes=false" # Don't install gimp and inkscape palette files
  ];

  postFixup = "gtk-update-icon-cache $out/share/icons/elementary";

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Named, vector icons for elementary OS";
    longDescription = ''
      An original set of vector icons designed specifically for elementary OS and its desktop environment: Pantheon.
    '';
    homepage = "https://github.com/elementary/icons";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.pantheon ];
  };
}
