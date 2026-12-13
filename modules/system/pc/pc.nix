{ ... }:

{
  flake.modules.nixos.pc = {
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
    boot.tmp.useTmpfs = true;
    zramSwap.enable = true;

    programs.nix-ld = {
      enable = true;
      libraries = [ ];
    };
  };
}
