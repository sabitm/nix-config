{ config, ... }:
let
  inherit (config.flake.modules) nixos;
  homeState = { myconf, ... }: {
    home-manager.users.${myconf.username}.home.stateVersion = "25.05";
  };
in
{
  flake.nixosConfigurations.vbox = config.flake.lib.mkHost {
    hostname = "vbox";
    modules = [
      ../../hosts/vbox
      nixos.base
      nixos.pc
      nixos.home-manager
      homeState
      nixos.desktop
      nixos.secrets
      nixos.ssh
      ../../hosts/vbox/hexnode-window-test.nix
      ../../hosts/vbox/bitdefender.nix
      { services.bitdefenderPilot = { enable = true; autoStart = true; }; }
    ];
  };

  flake.nixosConfigurations.vbox-min = config.flake.lib.mkHost {
    hostname = "vbox-min";
    modules = [
      ../../hosts/vbox
      nixos.base
      nixos.pc
      nixos.home-manager
      homeState
      nixos.secrets
      nixos.ssh
      # The PC profile enables zram at normal priority; mkForce opts this host out.
      ({ lib, ... }: { zramSwap.enable = lib.mkForce false; })
      # amdgpu caps GTT (GPU-usable system RAM) at half of RAM = 8 GiB by default.
      # This raise it to 13 GiB (3256738 * 4 KiB pages), leaving 3 GiB for the host.
      ({ ... }: {
        boot.kernelParams = [ "ttm.pages_limit=3256738" "ttm.page_pool_size=3256738" ];
      })
    ];
  };
}
