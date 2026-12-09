{ config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.nixosConfigurations.rpi4 = config.flake.lib.mkHost {
    hostname = "rpi4";
    modules = [
      ../../hosts/rpi4
      nixos.base
      nixos.ssh
    ];
  };
}
