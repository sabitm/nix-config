{ config, pkgs, myconf, ... }:

{
  imports =
    [
      ./hardware-configuration.nix
    ];

  system.stateVersion = "25.05";

  # Networking
  networking.hostName = "${myconf.hostname}";
  networking.hostId = "8425e349";
}
