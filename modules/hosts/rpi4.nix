{ config, ... }:

{
  flake.nixosConfigurations.rpi4 = config.flake.lib.mkHost {
    hostname = "rpi4";
    hostModule = ../../hosts/rpi4;
    system = "aarch64-linux";
    withPc = false;
    extraModules = [ config.flake.modules.nixos.ssh ];
  };
}
