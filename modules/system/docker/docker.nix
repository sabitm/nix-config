{ ... }:

{
  flake.modules.nixos.docker = { myconf, ... }: {
    virtualisation.docker.enable = true;
    users.users."${myconf.username}".extraGroups = [ "docker" ];
  };
}
