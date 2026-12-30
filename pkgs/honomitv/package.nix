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
      rev = "986f9f61364f3084163a5e6f17bbad2fc8262dea";
      hash = "sha256-CCTr1DDnCIf55SFGT9tCpzgVJuAHZuLrmOLRuxZRKKQ=";
    };
    yarnHash = "sha256-5OQs24KjKN0hdlI0zOQThRdnBeSb1P5R0hpcUYX7/Vc=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
