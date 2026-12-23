{ config, ... }:
let
  inherit (config.flake.modules) nixos;
  homeState = { myconf, ... }: {
    home-manager.users.${myconf.username}.home.stateVersion = "26.11";
  };
in
{
  flake.nixosConfigurations.rpi4 = config.flake.lib.mkHost {
    hostname = "rpi4";
    modules = [
      ../../hosts/rpi4
      nixos.base
      nixos.dns-over-https
      nixos.ssh
      nixos.home-manager
      homeState
      nixos.gopeed
      ../../hosts/rpi4/gopeed.nix
    ];
  };
}
