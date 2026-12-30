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
    version = "0.15.0-dev-unstable-2026-12-30";
    src = fetchFromGitHub {
      owner = "makeding";
      repo = "HonomiTV";
      rev = "9f1b43cf73bd9d622ce4122e7ee41456e3638295";
      hash = "sha256-kmTLfFEQGyL1S/qCPbt6xDeYSnVNZM365aXC7DfLxSs=";
    };
    yarnHash = "sha256-5OQs24KjKN0hdlI0zOQThRdnBeSb1P5R0hpcUYX7/Vc=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
