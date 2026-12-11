{ ... }:
{
  imports = [
    ../casproxyserver.nix
    ../hirakud.nix
    ../mirakc.nix
    ../mirakc-ui.nix
    ../epgstation.nix
    ./bs4k.nix
    ./card.nix
    ./services.nix
    ./tuners.nix
  ];
}
