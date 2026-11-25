main:
	sudo nixos-rebuild switch --flake ./#

macbook:
	sudo nixos-rebuild switch --flake ./#macbook

framework:
	sudo nixos-rebuild switch --flake ./#framework

pc:
	sudo nixos-rebuild switch --flake ./#pc

vm-docker:
	sudo nixos-rebuild switch --flake ./#vm-docker

remote:
	sudo nixos-rebuild switch --flake .#$(config) --target-host root@$(ip) --build-host ""

srv-lan-network:
	sudo nixos-rebuild switch --flake .#ct-router --target-host root@host.router.srv.lan --build-host ""
	sudo nixos-rebuild switch --flake .#ct-adguard --target-host root@host.dns.srv.lan --build-host ""
	sudo nixos-rebuild switch --flake .#ct-traefik --target-host root@host.proxy.srv.lan --build-host ""
