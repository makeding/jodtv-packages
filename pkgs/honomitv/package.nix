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
    version = "0.15.0-dev-unstable-2026-12-17";
    src = fetchFromGitHub {
      owner = "makeding";
      repo = "HonomiTV";
      rev = "8c5b6114cedb688ffa38f6c427f85913c5c9a01b";
      hash = "sha256-HNzM414goQiUfVhuuMAtqLpJmLGDYXCHc9WgrN+nEGI=";
    };
    yarnHash = "sha256-rvekuNY+JmC8sNq9Vh99bR/ChwhwFkovpGS4e+KK73c=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
