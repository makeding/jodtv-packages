{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule {
  pname = "hiraku";
  version = "unstable-2026-12-05";

  src = fetchFromGitHub {
    owner = "makeding";
    repo = "Hiraku";
    rev = "bd73e9a7edae436d81d0782de9a8e5dd44a246fe";
    hash = "sha256-Y10sQX9/1zfDXjz4TG+PAXMWY2WtxhnI1s6PcZ5YM/8=";
  };

  subPackages = [
    "cmd/hiraku"
    "cmd/hirakud"
  ];

  vendorHash = null;

  ldflags = [
    "-s"
    "-w"
  ];

  meta = with lib; {
    description = "Small command relay agent for exposing selected local command templates over TCP";
    homepage = "https://github.com/makeding/Hiraku";
    license = licenses.mit;
    mainProgram = "hiraku";
    platforms = platforms.unix;
    maintainers = [ lib.maintainers.huggy ];
  };
}
