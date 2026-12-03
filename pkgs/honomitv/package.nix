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
    version = "0.15.0-dev-unstable-2026-12-03";
    src = fetchFromGitHub {
      owner = "makeding";
      repo = "HonomiTV";
      rev = "8df233b0049d84edc5d8a912e8c9c01c0d383512";
      hash = "sha256-vIyP6+/BRIoGYnScbTTKHQrrlXVRDuePO2rtqrtrVZs=";
    };
    yarnHash = "sha256-RVZ8OcFgt115hCffq7UPMjy02QMU68hQmdnFdOMoje4=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
