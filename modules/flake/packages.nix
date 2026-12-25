{ inputs, ... }:

{
  perSystem = { pkgs, system, ... }: {
    packages = {
      gopeed-web = pkgs.callPackage ../../packages/gopeed-web.nix { };
      rbw = pkgs.callPackage ../../packages/rbw.nix { };
    } // pkgs.lib.optionalAttrs (system == "x86_64-linux") {
      crossover = pkgs.callPackage ../../packages/crossover.nix { };
      dbdelve = pkgs.callPackage ../../packages/dbdelve.nix { };
      droidcam = pkgs.callPackage ../../packages/droidcam.nix { };
      elyprismlauncher = pkgs.callPackage ../../packages/elyprismlauncher.nix { };
      gtranslate = pkgs.callPackage ../../packages/gtranslate.nix { };
      ladybird = pkgs.callPackage ../../packages/ladybird.nix { };
      nix-index-database = inputs.nix-index-database.packages.${system}.default;
      prism = pkgs.callPackage ../../packages/prism.nix { };
      spread = pkgs.callPackage ../../packages/spread.nix { };
      steam-run = pkgs.callPackage ../../packages/steam-run.nix { };
      whatsapp-web = pkgs.callPackage ../../packages/whatsapp-web.nix { };
    };
  };
}
