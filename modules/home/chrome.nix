{ ... }:

{
  flake.modules.homeManager.desktop =
    { config, lib, ... }:
    let
      psd = lib.getExe' config.services.psd.package "profile-sync-daemon";
      psdEnvironment = lib.mkForce [
        "LAUNCHED_BY_SYSTEMD=1"
        "PATH=/run/wrappers/bin:/run/current-system/sw/bin"
      ];
    in
    {
      programs.google-chrome.enable = true;

      services.psd = {
        enable = true;
        browsers = [ "google-chrome" ];
      };

      systemd.user = {
        services.psd = {
          Unit.Wants = lib.mkForce [ "psd-resync.timer" ];
          # The initial mount must belong to the service that stays active.
          Service.ExecStartPost = "${psd} resync";
          Service.Environment = psdEnvironment;
        };

        services.psd-resync = {
          Unit.Wants = lib.mkForce [ ];
          Unit.BindsTo = [ "psd.service" ];
          Install.WantedBy = lib.mkForce [ ];
          Service.Environment = psdEnvironment;
        };

        timers.psd-resync = {
          Unit.PartOf = lib.mkForce [ "psd.service" ];
          Timer.OnActiveSec = "1min";
        };
      };
    };
}
