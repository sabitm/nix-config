{ ... }:

{
  flake.modules.nixos.gopeed =
    { config, lib, pkgs, ... }:
    let
      cfg = config.services.gopeed-web;
      gopeedWeb = pkgs.callPackage ../../../packages/gopeed-web.nix { };
      stateDir = "/var/lib/gopeed";
      downloadDir = "${stateDir}/Downloads";
      gopeedConfig = pkgs.writeText "gopeed-web.json" (builtins.toJSON {
        address = cfg.listenAddress;
        inherit (cfg) port;
        username = "gopeed";
        storageDir = "${stateDir}/storage";
        whiteDownloadDirs = [ downloadDir ];
        downloadConfig.downloadDir = downloadDir;
      });
    in
    {
      options.services.gopeed-web = {
        listenAddress = lib.mkOption {
          type = lib.types.str;
          default = "127.0.0.1";
          description = "Address on which Gopeed Web listens.";
        };
        port = lib.mkOption {
          type = lib.types.port;
          default = 9999;
          description = "TCP port on which Gopeed Web listens.";
        };
      };

      config.systemd.services.gopeed = {
        description = "Gopeed Web download server";
        wantedBy = [ "multi-user.target" ];
        wants = [ "network-online.target" ];
        after = [ "network-online.target" ];

        preStart = ''
          # Gopeed disables authentication when no password is set.
          if [ -z "''${GOPEED_PASSWORD:-}" ] || [ -z "''${GOPEED_APITOKEN:-}" ]; then
            echo "Set GOPEED_PASSWORD and GOPEED_APITOKEN in /etc/gopeed.env." >&2
            exit 1
          fi
          mkdir -p ${lib.escapeShellArg downloadDir}
        '';

        serviceConfig = {
          EnvironmentFile = "/etc/gopeed.env";
          ExecStart = "${lib.getExe gopeedWeb} -c ${gopeedConfig}";
          DynamicUser = true;
          StateDirectory = "gopeed";
          StateDirectoryMode = "0700";
          WorkingDirectory = stateDir;
          ProtectHome = true;
          UMask = "0077";
          Restart = "on-failure";
          RestartSec = "5s";
        };
      };
    };
}
