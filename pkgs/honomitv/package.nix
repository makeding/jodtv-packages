args@{
  callPackage,
  fetchFromGitHub,
  python313,
  pyproject-nix,
  uv2nix,
  pyproject-build-systems,
  pythonInterpreter ? python313,
  ...
}:
callPackage ./build.nix (
  builtins.removeAttrs args [ "fetchFromGitHub" ]
  // {
    inherit
      pyproject-nix
      uv2nix
      pyproject-build-systems
      pythonInterpreter
      ;
    pname = "honomitv";
    generateLogos = true;
    version = "0.15.0-dev-unstable-2026-12-19";
    src = fetchFromGitHub {
      owner = "makeding";
      repo = "HonomiTV";
      rev = "fc2a097ba617a75ef4dd4acd30b2130da128f818";
      hash = "sha256-31hA3gXssqIZgs+v95C3DiM1gb6zqszHBykvc0wLnSs=";
    };
    yarnHash = "sha256-5OQs24KjKN0hdlI0zOQThRdnBeSb1P5R0hpcUYX7/Vc=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
