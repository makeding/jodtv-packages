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
      rev = "6f20a85ba6d39b139f63daede09661d65648a273";
      hash = "sha256-WAWvMH518gkEueqcC58/tEZ2zrEhTd5Z8YvKln9kqj4=";
    };
    yarnHash = "sha256-rvekuNY+JmC8sNq9Vh99bR/ChwhwFkovpGS4e+KK73c=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
