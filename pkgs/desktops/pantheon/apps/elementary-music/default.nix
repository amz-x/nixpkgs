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
  elementary-gtk-theme,
  elementary-icon-theme,
  glib,
  granite7,
  gst_all_1,
  gtk4,
  libadwaita,
}:

stdenv.mkDerivation rec {
  pname = "elementary-music";
  version = "9.0.0";

  src = fetchFromGitHub {
    owner = "elementary";
    repo = "music";
    tag = version;
    hash = "sha256-q8FPylLh4B4k9Sr8CFaismJU9SfPZaS19ANLC3SBsE8=";
  };

  patches = [
    # Fix cover image size
    # https://github.com/elementary/music/pull/856
    (fetchpatch {
      url = "https://github.com/elementary/music/commit/903b7336fb5be7ac2cf8e3021a0b215207765da2.patch";
      hash = "sha256-QCzf8frT0T6570MyPU8fGkBJvby35poTmli3MDj1aV8=";
    })

    # Don't claim audio/3gpp
    # https://github.com/elementary/music/pull/859
    (fetchpatch {
      url = "https://github.com/elementary/music/commit/3ac3237721272ee305ddd2d61b02684a9ea6127f.patch";
      hash = "sha256-TIfCMH8FevBvVqppy3FvLFTtNI6MZIFVQapzEVkdNkc=";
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
    elementary-icon-theme
    glib
    granite7
    gtk4
    libadwaita
  ]
  ++ (with gst_all_1; [
    gst-plugins-bad
    gst-plugins-base
    gst-plugins-good
    gst-plugins-ugly
    gstreamer
  ]);

  preFixup = ''
    gappsWrapperArgs+=(
      # The GTK theme is hardcoded.
      --prefix XDG_DATA_DIRS : "${elementary-gtk-theme}/share"
      # The icon theme is hardcoded.
      --prefix XDG_DATA_DIRS : "$XDG_ICON_DIRS"
    )
  '';

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Music player and library designed for elementary OS";
    homepage = "https://github.com/elementary/music";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.pantheon ];
    mainProgram = "io.elementary.music";
  };
}
