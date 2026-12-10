{ config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.nixosConfigurations.base = config.flake.lib.mkHost {
    hostname = "base";
    modules = [
      ../../hosts/lbox
      nixos.base
      nixos.pc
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
      nixos.desktop
      nixos.secrets
      nixos.remote-builder
      nixos.docker
      ../../hosts/lbox/docker-storage.nix
    ];
  };
}
