{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  freetype,
  glfw,
  hidapi,
  libGL,
}:
let
  # Same commit as the imgui submodule, which flakes do not fetch.
  imgui = fetchFromGitHub {
    owner = "ocornut";
    repo = "imgui";
    rev = "aa23f3801b7414989093abf7388144bc4dfd221c";
    hash = "sha256-NmaZWzSU67mWQosGWPheruFjPcFQMnpDWOAfmemWCBc=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "egg-mouse-config";
  version = "0.3a-unstable-2026-12-04";

  src = lib.fileset.toSource {
    root = ./.;
    fileset =
      lib.fileset.difference
        (lib.fileset.unions [
          ./CMakeLists.txt
          (lib.fileset.fileFilter (
            file:
            lib.any file.hasExt [
              "cpp"
              "hpp"
              "h"
              "inc"
            ]
          ) ./.)
        ])
        (
          lib.fileset.unions (
            map lib.fileset.maybeMissing [
              ./imgui
              ./glfw
            ]
          )
        );
  };

  # The version normally comes from `git describe`, which has no .git to read here.
  postPatch = ''
    cp -r --no-preserve=mode ${imgui} imgui
    substituteInPlace CMakeLists.txt \
      --replace-fail /usr/include/freetype2 ${lib.getDev freetype}/include/freetype2 \
      --replace-fail 'PROJECT_VERSION="''${GIT_TAG}"' 'PROJECT_VERSION="${finalAttrs.version}"'
  '';

  strictDeps = true;

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    freetype
    glfw
    hidapi
    libGL
  ];

  meta = {
    description = "Unofficial configuration tool for EGG XM2 and OP1 8k gaming mice";
    homepage = "https://github.com/niansa/UnofficialEGGMouseConfig";
    license = lib.licenses.unlicense;
    mainProgram = "EGGMouseConfig";
    maintainers = [ lib.maintainers.BastianAsmussen ];
    platforms = lib.platforms.linux;
  };
})
