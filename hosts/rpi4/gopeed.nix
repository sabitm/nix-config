{ config, lib, ... }:

let
  gopeed = config.services.gopeed-web;
in
{
  services.gopeed-web.listenAddress = "192.168.1.5";
  networking.firewall.extraCommands = ''
    iptables -w -A nixos-fw -i wlan0 -s 192.168.1.0/24 -d ${lib.escapeShellArg gopeed.listenAddress} \
      -p tcp --dport ${toString gopeed.port} -j nixos-fw-accept
  '';
  systemd.services.gopeed = {
    requires = [ "firewall.service" ];
    after = [ "firewall.service" ];
  };
}
