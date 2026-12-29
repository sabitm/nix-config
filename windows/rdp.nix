{ config, lib, ... }:

{
  options.windows.rdp.enable = lib.mkEnableOption "Remote Desktop on the private local subnet";

  config.system.activationScripts.rdpFirewall = {
    elevated = true;
    phase = "post";
    text = ''
      $desiredRdpConnections = ${if config.windows.rdp.enable then "1" else "0"}
      ${builtins.readFile ./rdp/configure-firewall.ps1}
    '';
  };
}
