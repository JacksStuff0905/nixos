{
  config,
  pkgs,
  inputs,
  ...
}:
let
  nasIP = "192.168.10.6";
  nfsPath = "/mnt/Main4TB";
in
{
  imports = [
    ../../base-lxc.nix
    ../../../../../modules/nixos/srv
  ];

  config = {
    networking.enableIPv6 = false;

    fileSystems = {
      "/var/lib/immich" = {
        device = "${nasIP}:${nfsPath}/Files/Media";
        fsType = "nfs";
      };
    };

    srv.syncthing = {
      enable = true;
      auth = {
        mode = "proxy";
        group = "netusers";
        proxyHeader = "Remote-User";
      };

      configDir = "/var/lib/syncthing-users";

      users.jacek = {
        id = "SZK7J52-D7XBZ5P-HI2DVH2-RAHCOYF-SQOWB3Z-BOGKG3U-DMQIVTS-H4IARQK";

        devices.extraDevices = {
          "jacek S21FE" = {
            id = "MVRIPLU-SETOKVI-BEDFUGD-RU4BQRE-H3LCJTZ-6VLJSRD-ETOA2U2-JEYHFAS";
          };
        };

        folders = {
          projects = {
            enable = true;
            path = "${config.srv.server.filebrowser-quantum.fbRoot}/Users/jacek/Projects";
          };

          secret.enable = true;
          secret.devices.extraDevices = [ "jacek S21FE" ];
        };

        keySecret = ./secrets/syncthing-key.age;

        cert = ''
          -----BEGIN CERTIFICATE-----
          MIIBoDCCAVKgAwIBAgIJAL/xCSBzJhXpMAUGAytlcDBKMRIwEAYDVQQKEwlTeW5j
          dGhpbmcxIDAeBgNVBAsTF0F1dG9tYXRpY2FsbHkgR2VuZXJhdGVkMRIwEAYDVQQD
          EwlzeW5jdGhpbmcwHhcNMjYwNDI4MDAwMDAwWhcNNDYwNDIzMDAwMDAwWjBKMRIw
          EAYDVQQKEwlTeW5jdGhpbmcxIDAeBgNVBAsTF0F1dG9tYXRpY2FsbHkgR2VuZXJh
          dGVkMRIwEAYDVQQDEwlzeW5jdGhpbmcwKjAFBgMrZXADIQDdqsW9zsQ6KnDcyXD8
          TYgC+EECgJznzY9BMyYImdx7PKNVMFMwDgYDVR0PAQH/BAQDAgWgMB0GA1UdJQQW
          MBQGCCsGAQUFBwMBBggrBgEFBQcDAjAMBgNVHRMBAf8EAjAAMBQGA1UdEQQNMAuC
          CXN5bmN0aGluZzAFBgMrZXADQQCPma/fDKh1abyWgiARunTMxBSCBWk/C/a2+CPJ
          9hlYlk0MFrF+8/hHF1/AhGJ9yRUvUxIO9Oyn3+nKuW4uktcC
          -----END CERTIFICATE-----
        '';
      };
    };

    srv.ldap = {
      enable = true;
      overrideHomeDir = "${config.srv.server.filebrowser-quantum.fbRoot}/Users";
    };

    # Services
    srv.server = {
      samba = {
        enable = true;
        openFirewall = true;

        ldapUser = "samba";

        domain = "srv.lan";
        ldapHost = "host.auth.srv.lan";

        secret.ldap-password = ../../../../../secrets/ldap-users/samba-service-password.age;
      };

      filebrowser-quantum = {
        enable = true;
        openFirewall = false; # IP based firewall below
        secret.directory = ../../../../../secrets/filebrowser;
        sources = {
          userDrives = "${nasIP}:${nfsPath}/Files/UserDrives";
          extra = [
            {
              path = "VM-Data";
              name = "vm data";
              defaultEnabled = false;
              mounts = {
                "Data" = {
                  remote = "${nasIP}:${nfsPath}/VM-Data/Data";
                  type = "nfs";
                };
                "Proxmox" = {
                  remote = "${nasIP}:${nfsPath}/VM-Data/Proxmox";
                  type = "nfs";
                };
              };
            }
            #"Backups" = "//${nasIP}/Backups";
            #"Files/Games" = "//${nasIP}/Games";
          ];
        };
        sambaShares = {
          userDrives = {
            enable = true;
            nfs4 = true;
          };
        };
      };

      immich = {
        enable = false;
        openFirewall = true;
        secret.directory = ../../../../../secrets/filebrowser;
        group = {
          name = "filebrowser";
        };
      };
    };

    networking.firewall = {
      enable = true;
      extraCommands = ''
        # Block external access to FileBrowser port
        iptables -A INPUT -p tcp --dport ${toString config.srv.server.filebrowser-quantum.port} -s 192.168.10.9 -j ACCEPT
        iptables -A INPUT -p tcp --dport ${toString config.srv.server.filebrowser-quantum.port} -j DROP

        # Block external access to Syncthing port
        iptables -A INPUT -p tcp --dport ${toString config.srv.syncthing.proxyPort} -s 192.168.10.9 -j ACCEPT
        iptables -A INPUT -p tcp --dport ${toString config.srv.syncthing.proxyPort} -j DROP
      '';

      extraStopCommands = ''
        iptables -D INPUT -p tcp --dport ${toString config.srv.server.filebrowser-quantum.port} -s 192.168.10.9 -j ACCEPT 2>/dev/null || true
        iptables -D INPUT -p tcp --dport ${toString config.srv.server.filebrowser-quantum.port} -j DROP 2>/dev/null || true

        iptables -D INPUT -p tcp --dport ${toString config.srv.syncthing.proxyPort} -s 192.168.10.9 -j ACCEPT 2>/dev/null || true
        iptables -D INPUT -p tcp --dport ${toString config.srv.syncthing.proxyPort} -j DROP 2>/dev/null || true
      '';
    };

    # Allow unfree packages
    nixpkgs.config = {
      allowUnfree = true;
    };
  };
}
