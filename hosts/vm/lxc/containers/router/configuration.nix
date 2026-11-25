{
  config,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    ../../base-lxc.nix
    ../../../../../modules/nixos/srv
  ];

  config = {
    # Services
    srv = {
      server = {
        router = {
          enable = true;

          firewall = {
            enable = true;
          };

          nat = {
            enable = true;
            skipPrivate = true;
            forwardPorts = [
              {
                # Wireguard
                sourcePort = 51834;
                proto = "udp";
                destination = "192.168.10.10:51834";
              }
            ];
          };

          wan = {
            interface = "wan";

            dhcp = {
              client = true;
            };
          };

          lan = {
            bridge = {
              interfaces = [ "lan" ];
            };
          };
        };

        dhcp = {
          enable = true;
          interface = config.srv.server.router.lan.bridge.name;
          options = {
            dns-server = "192.168.10.5";
          };
        };
      };
    };
  };
}
