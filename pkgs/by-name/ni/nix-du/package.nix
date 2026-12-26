{
  lib,
  fetchFromGitHub,
  rustPlatform,
  nixVersions,
  nix ? nixVersions.nix_2_34,
  graphviz,
  pkg-config,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nix-du";
  version = "1.2.4";

  src = fetchFromGitHub {
    owner = "symphorien";
    repo = "nix-du";
    tag = "v${finalAttrs.version}";
    hash = "sha256-pqsBWdCdLEdkubcVMuZzF425oU2zgsMSPeDElM+zYBE=";
  };

  cargoHash = "sha256-xotbDCuWUeahVsRoOiBdZDC3JpK2a9osbSyVtUyaBrg=";

  # cli_test_dir looks for the binary next to the test executable, which
  # Cargo's new build-dir layout (Rust 1.100) moved away from it.
  postPatch = ''
    substituteInPlace tests/common.rs \
      --replace-fail 'setup_nix_env(t.cmd(), t)' \
        'setup_nix_env(Command::new(env!("CARGO_BIN_EXE_nix-du")), t)'
  '';

  doCheck = true;
  nativeCheckInputs = [
    nix
    graphviz
  ];

  buildInputs = [
    nix
  ]
  ++ nix.buildInputs;

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
  ];

  meta = {
    description = "Tool to determine which gc-roots take space in your nix store";
    homepage = "https://github.com/symphorien/nix-du";
    license = lib.licenses.lgpl3Only;
    maintainers = [ lib.maintainers.symphorien ];
    platforms = lib.platforms.unix;
    mainProgram = "nix-du";
    changelog = "https://github.com/symphorien/nix-du/blob/v${finalAttrs.version}/CHANGELOG.md";
  };
})
