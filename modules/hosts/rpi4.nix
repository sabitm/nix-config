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
      nixos.dns-over-https
      nixos.ssh
      nixos.home-manager
      nixos.gopeed
      ../../hosts/rpi4/gopeed.nix
      ({ myconf, ... }: {
        home-manager.users.${myconf.username}.home.stateVersion = "26.11";
      })
    ];
  };
}
