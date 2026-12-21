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
    version = "0.15.0-dev-unstable-2026-12-21";
    src = fetchFromGitHub {
      owner = "makeding";
      repo = "HonomiTV";
      rev = "3f7b2d939f34dd8d5789032f5051b90a2699ca86";
      hash = "sha256-4xIO2u1YI55BRrmeWaT2rVxqVwdTmI+6rVKBjvJjtAk=";
    };
    yarnHash = "sha256-5OQs24KjKN0hdlI0zOQThRdnBeSb1P5R0hpcUYX7/Vc=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
