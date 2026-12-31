{ ... }:
{
  imports = [
    ../casproxyserver.nix
    ../hirakud.nix
    ../mirakc.nix
    ../mirakc-ui.nix
    ../epgstation.nix
    ./card.nix
    ./services.nix
    ./tuners.nix
  ];
}
