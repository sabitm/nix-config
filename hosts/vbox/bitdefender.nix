{ config, lib, pkgs, ... }:

let
  cfg = config.services.bitdefenderPilot;
  installDir = "/opt/bitdefender-security-tools";
  daemonConfig = "${installDir}/etc/bdsecd.json";
  scanBase = "${installDir}/var/lib/modules/antimalware/base";
  ready = "/run/bitdefender-pilot/ready";
  childUnits = [ "bdsec-daemon.service" "bdsec-epagng.service" "bdsec-update.service" ];
  readinessConditions = {
    ConditionPathIsDirectory = scanBase;
  } // (if cfg.autoStart then {
    ConditionFileNotEmpty = [
      daemonConfig
      "${installDir}/etc/epagng/epagng.jso"
      "${scanBase}/bdcore.so.linux-x86_64"
    ];
  } else {
    ConditionPathExists = [ ready daemonConfig ];
  });

  mkDaemon =
    { description, executable, after ? [ ], preload ? false, extraConfig ? { } }:
    let
      bin = "${installDir}/bin/${executable}";
    in
    {
      inherit description;
      partOf = [ "bdsec.service" ];
      after = [ "bdsec.service" ] ++ after;
      path = [ pkgs.coreutils pkgs.systemd pkgs.util-linux pkgs.gnutar pkgs.gzip ];
      unitConfig = readinessConditions // {
        ConditionFileIsExecutable = bin;
      };
      environment = {
        BDINSTALLPATH = installDir;
        NIX_LD = pkgs.stdenv.cc.bintools.dynamicLinker;
        NIX_LD_LIBRARY_PATH = lib.makeLibraryPath [
          pkgs.stdenv.cc.cc.libgcc
          pkgs.stdenv.cc.cc.lib
        ];
      } // lib.optionalAttrs preload {
        LD_PRELOAD = "${installDir}/lib/libmimalloc.so";
      };
      serviceConfig = {
        Group = "bitdefender";
        UMask = "0077";
        ExecStart = "${bin} -c ${daemonConfig}";
        ExecStop = "${bin} -c ${daemonConfig} -k";
        Restart = "no";
      } // extraConfig;
    };
in
{
  options.services.bitdefenderPilot = {
    enable = lib.mkEnableOption "Bitdefender services for an externally prepared installation";
    autoStart = lib.mkEnableOption "Bitdefender startup at boot after the agent files are installed";
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = pkgs.stdenv.hostPlatform.system == "x86_64-linux";
        message = "The Bitdefender pilot requires an x86-64 Linux package.";
      }
      {
        assertion = config.programs.nix-ld.enable;
        message = "The Bitdefender pilot requires programs.nix-ld.enable.";
      }
    ];

    users.groups.bitdefender = { };
    users.users.bitdefender = {
      isSystemUser = true;
      group = "bitdefender";
      home = installDir;
    };

    # Boot mode checks the installed files instead of the per-boot manual marker.
    systemd.services = {
      bdsec = {
        description = "Bitdefender Security Tools pilot";
        wantedBy = lib.optional cfg.autoStart "multi-user.target";
        wants = childUnits;
        after = [ "network.target" ];
        unitConfig = readinessConditions // lib.optionalAttrs cfg.autoStart {
          ConditionFileIsExecutable = map (name: "${installDir}/bin/${name}") [
            "bdsecd"
            "epagngd"
            "updated"
          ];
        };
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${pkgs.coreutils}/bin/true";
          RemainAfterExit = true;
        };
      };

      bdsec-daemon = mkDaemon {
        description = "Bitdefender Security Tools daemon";
        executable = "bdsecd";
        preload = true;
        extraConfig = {
          Delegate = true;
          LimitNOFILE = 100000;
          LimitMEMLOCK = "infinity";
          TasksMax = 4096;
        };
      };

      bdsec-epagng = mkDaemon {
        description = "Bitdefender Security Tools communication service";
        executable = "epagngd";
        extraConfig = {
          TimeoutStartSec = 180;
          TimeoutStopSec = 180;
          ExecStop = "${installDir}/bin/epagngd -k";
        };
      };

      bdsec-update = mkDaemon {
        description = "Bitdefender Security Tools update service";
        executable = "updated";
        after = [ "bdsec-daemon.service" ];
        preload = true;
        extraConfig.ExecStop = "${installDir}/bin/updated -k";
      };
    };
  };
}
