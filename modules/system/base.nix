{ ... }:

{
  flake.modules.nixos.base = { pkgs, myconf, ... }: {
    # Networking
    networking.networkmanager.enable = true;
    networking.hosts = {
      "127.0.0.1" = [ "localserver" ];
    };

    # Set your time zone.
    time.timeZone = "Asia/Jakarta";

    # Define a user account. Don't forget to set a password with ‘passwd’.
    users.users."${myconf.username}" = {
      isNormalUser = true;
      extraGroups = [ "wheel" ];
      shell = pkgs.fish;
    };

    # List packages installed in system profile.
    environment.systemPackages = with pkgs; [
      git
      neovim
      unzip
    ];

    # Set environment variable
    environment.variables = {
      EDITOR = "vim";
    };

    # Default shell
    programs.fish.enable = true;

    # Nixpkgs config
    nixpkgs.config = {
      # Allow unfree package
      allowUnfree = true;
    };

    # Nix settings
    nix = {
      settings = {
        auto-optimise-store = true;
        experimental-features = [ "nix-command" "flakes" ];
        trusted-users = [ myconf.username ];
        substituters = [
          "https://nix-community.cachix.org"
        ];
        trusted-public-keys = [
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        ];
      };
      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 45d";
      };
    };
  };
}
