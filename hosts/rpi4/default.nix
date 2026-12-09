{ myconf, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = myconf.hostname;
  hardware.enableRedistributableFirmware = true;

  # The firmware partition already contains U-Boot. Update only the extlinux menu on the root filesystem.
  boot.loader.grub.enable = false;
  boot.loader.generic-extlinux-compatible.enable = true;
  boot.kernelParams = [
    "console=ttyS0,115200n8"
    "console=ttyAMA0,115200n8"
    "console=tty0"
  ];

  system.stateVersion = "26.11";
}
