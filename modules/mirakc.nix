{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.mirakc;
  format = pkgs.formats.yaml { };
  settings = lib.recursiveUpdate { epg.cache-dir = "/var/lib/mirakc"; } cfg.settings;
  configFile = format.generate "mirakc.yml" settings;
in
{
  options.services.mirakc = {
    enable = lib.mkEnableOption "mirakc tuner and EPG server";
    package = lib.mkPackageOption pkgs "mirakc" { };
    settings = lib.mkOption {
      type = format.type;
      default = { };
      description = "mirakc configuration, including channels and tuners.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.mirakc = {
      description = "mirakc tuner and EPG server";
      wantedBy = [ "multi-user.target" ];
      after = [ "network-online.target" ];
      serviceConfig = {
        DynamicUser = true;
        StateDirectory = "mirakc";
        SupplementaryGroups = [ "video" ];
        ExecStart = "${lib.getExe cfg.package} --config ${configFile}";
        Restart = "on-failure";
      };
    };
  };
}
