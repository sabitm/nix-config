{ ... }:

{
  flake.modules.nixos.pc = { myconf, ... }: {
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
    boot.tmp.useTmpfs = true;
    zramSwap.enable = true;

    programs.nix-ld = {
      enable = true;
      libraries = [ ];
    };

    virtualisation.docker.enable = true;
    users.users."${myconf.username}".extraGroups = [ "docker" ];
  };
}
