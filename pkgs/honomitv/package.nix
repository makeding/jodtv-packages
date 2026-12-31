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
    version = "0.15.0-dev-unstable-2026-12-31";
    src = fetchFromGitHub {
      owner = "makeding";
      repo = "HonomiTV";
      rev = "3a6612514ac20738b8ba62e839921af282d655be";
      hash = "sha256-jbD0z9NW6r2PF1qQEicVh5VBuk1P3rtoWRKUBZLOB8Q=";
    };
    yarnHash = "sha256-5OQs24KjKN0hdlI0zOQThRdnBeSb1P5R0hpcUYX7/Vc=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
