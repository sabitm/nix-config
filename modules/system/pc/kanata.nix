{ ... }:

{
  flake.modules.nixos.pc = { ... }: {
    services.kanata = {
      enable = true;
      keyboards.default.configFile = ../../../data/kanata/default.kbd;
    };
  };
}
