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
    version = "0.15.0-dev-unstable-2026-12-18";
    src = fetchFromGitHub {
      owner = "makeding";
      repo = "HonomiTV";
      rev = "7990290e602c7f25b56c33427aef19990ccd5dbc";
      hash = "sha256-6BvOPTgSIrnaoDzA9y4IYwIhyTUC2yQ7CfmgcR9JQKo=";
    };
    yarnHash = "sha256-rvekuNY+JmC8sNq9Vh99bR/ChwhwFkovpGS4e+KK73c=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
