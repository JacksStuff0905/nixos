{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.srv.zabbix-agent;
  server = "host.mon.srv.lan";
in
{
  options.srv.zabbix-agent = {
    enable = lib.mkEnableOption "zabbix agent";
    enableActive = lib.mkEnableOption "active agent";
  };

  config = lib.mkIf cfg.enable {
    services.zabbixAgent = {
      enable = true;
      openFirewall = true;
      package = pkgs.zabbix.agent2;
      server = server;
      settings = {
        ServerActive = lib.mkIf cfg.enableActive server;
      };
    };
  };
}
