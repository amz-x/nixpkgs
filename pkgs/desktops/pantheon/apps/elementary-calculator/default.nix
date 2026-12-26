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
  granite7,
  gtk4,
  libgee,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "elementary-calculator";
  version = "9.0.0";

  src = fetchFromGitHub {
    owner = "elementary";
    repo = "calculator";
    tag = finalAttrs.version;
    hash = "sha256-d2bNxNYFTlflrMNHW4JwyArWLTfZcGuU4NWwZ2KpNto=";
  };

  patches = [
    # Button: Remove image-button class to look better with text buttons
    # https://github.com/elementary/calculator/pull/313
    (fetchpatch {
      url = "https://github.com/elementary/calculator/commit/db503aa54a1b2bb1bf2802a441f7e2c6bb81c8f4.patch";
      hash = "sha256-fj2nQVJKjq3NhuPNOWv9hZ6S+PKuk7Hjae86gJClCn0=";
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
    granite7
    gtk4
    libgee
  ];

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
    homepage = "https://github.com/elementary/calculator";
    description = "Calculator app designed for elementary OS";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.pantheon ];
    mainProgram = "io.elementary.calculator";
  };
})
