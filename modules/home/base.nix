{ ... }:

{
  flake.modules.homeManager.base = { config, pkgs, myconf, ... }: {
    # Home Manager needs a bit of information about you and the paths it should
    # manage.
    home.username = myconf.username;
    home.homeDirectory = "/home/${myconf.username}";

    # The home.packages option allows you to install Nix packages into your
    # environment.
    home.packages = with pkgs; [ ];

    # Prepend some paths to PATH
    home.sessionPath = [
      "$HOME/.local/bin"
    ];

    # Let Home Manager install and manage itself.
    programs.home-manager.enable = true;
  };
}
