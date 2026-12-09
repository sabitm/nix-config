{ config, inputs, ... }:
let
  # Canonical personal config (username, ...). hostname is added per host.
  myconf = import ../../config.nix;
in
{
  flake.lib = {
    inherit (myconf) username;

    # Assemble a nixosSystem from the shared aggregates plus host specifics.
    mkHost =
      {
        hostname,
        hostModule,
        system ? "x86_64-linux",
        withPc ? true,
        desktop ? withPc,
        withSops ? withPc,
        extraModules ? [ ],
      }:
      inputs.nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit inputs;
          myconf = myconf // { inherit hostname; };
        };
        modules = [
          hostModule
          config.flake.modules.nixos.base
        ]
        ++ inputs.nixpkgs.lib.optional withPc config.flake.modules.nixos.pc
        ++ inputs.nixpkgs.lib.optional desktop config.flake.modules.nixos.desktop
        ++ inputs.nixpkgs.lib.optional withSops config.flake.modules.nixos.secrets
        ++ extraModules;
      };
  };
}
