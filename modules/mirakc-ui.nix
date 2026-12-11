{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.mirakc-ui;
in
{
  options.services.mirakc-ui = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = lib.attrByPath [ "services" "mirakc" "enable" ] false config;
      defaultText = lib.literalExpression "config.services.mirakc.enable or false";
      description = "Enable the mirakc web interface; enabled by default with mirakc.";
    };
    package = lib.mkPackageOption pkgs "mirakc-ui" { };
    mirakcUrl = lib.mkOption {
      type = lib.types.str;
      default = "http://127.0.0.1:40772";
      description = "URL of the mirakc server.";
    };
    port = lib.mkOption {
      type = lib.types.port;
      default = 8000;
      description = "HTTP listening port.";
    };
    openFirewall = lib.mkEnableOption "the mirakc-ui HTTP port in the firewall";
  };

  config = lib.mkIf cfg.enable {
    networking.firewall.allowedTCPPorts = lib.optional cfg.openFirewall cfg.port;
    systemd.services.mirakc-ui = {
      description = "mirakc web interface";
      wantedBy = [ "multi-user.target" ];
      after = [ "network-online.target" ] ++ lib.optional (lib.attrByPath [ "services" "mirakc" "enable" ] false config) "mirakc.service";
      environment = {
        MIRAKC_URL = cfg.mirakcUrl;
        API_PORT = toString cfg.port;
        DATA_DIR = "/var/lib/mirakc-ui";
        NODE_ENV = "production";
      } // lib.optionalAttrs (config.time.timeZone != null) { TZ = config.time.timeZone; };
      serviceConfig = {
        DynamicUser = true;
        StateDirectory = "mirakc-ui";
        ExecStart = lib.getExe cfg.package;
        Restart = "on-failure";
      };
    };
  };
}
