{ config, ... }:
let
  inherit (config.flake.modules) nixos;
  homeState = { myconf, ... }: {
    home-manager.users.${myconf.username}.home.stateVersion = "25.05";
  };
in
{
  flake.nixosConfigurations.base = config.flake.lib.mkHost {
    hostname = "base";
    modules = [
      ../../hosts/lbox
      nixos.base
      nixos.pc
      nixos.home-manager
      homeState
      nixos.desktop
      nixos.remote-builder
    ];
  };

  flake.nixosConfigurations.lbox = config.flake.lib.mkHost {
    hostname = "lbox";
    modules = [
      ../../hosts/lbox
      nixos.base
      nixos.pc
      nixos.home-manager
      homeState
      nixos.desktop
      nixos.secrets
      nixos.remote-builder
      nixos.docker
      ../../hosts/lbox/docker-storage.nix
      { services.tailscale.enable = true; }
    ];
  };
}
