{ ... }:

{
  flake.modules.nixos.dns-over-https = {
    networking.networkmanager.dns = "none";
    networking.resolvconf.enable = false;
    environment.etc."resolv.conf".text = "nameserver 127.0.0.1\n";

    services.dnsproxy = {
      enable = true;
      settings = {
        listen-addrs = [ "127.0.0.1" ];
        listen-ports = [ 53 ];
        # Use IP endpoints so the DNS service does not need a resolver to start.
        upstream = [
          "https://1.1.1.1/dns-query"
          "https://1.0.0.1/dns-query"
        ];
      };
    };
  };
}
