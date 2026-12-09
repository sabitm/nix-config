{ inputs, ... }:
let
  # Canonical personal config (username, ...). hostname is added per host.
  myconf = import ../../config.nix;
in
{
  flake.lib = {
    inherit (myconf) username;

    mkHost = { hostname, modules }:
      inputs.nixpkgs.lib.nixosSystem {
        inherit modules;
        specialArgs = {
          inherit inputs;
          myconf = myconf // { inherit hostname; };
        };
      };
  };
}
