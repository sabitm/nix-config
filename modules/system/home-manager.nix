{ config, inputs, ... }:

{
  flake.modules.nixos.home-manager = { myconf, ... }: {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
    home-manager.extraSpecialArgs = { inherit myconf; };
    home-manager.users."${myconf.username}" = {
      imports = [ config.flake.modules.homeManager.base ];
    };
  };
}
