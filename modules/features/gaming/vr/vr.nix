{ self, ... }: {
  flake.nixosModules.vr = { config, lib, pkgs, ... }:
  let
    cfg = config.device.features.gaming.vr;

    wayvr = pkgs.wayvr.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        substituteInPlace wayvr/src/overlays/watch.rs \
          --replace-fail 'vec3(-0.03, -0.01, 0.125)' 'vec3(-0.03, -0.01, 0.18)'
      '';
    });

    wivrnDashboardConf = pkgs.writeText "wivrn-dashboard.conf" ''
      [General]
      auto_connect_usb=true
      first_run=false
    '';
  in {
    options.device.features.gaming.vr.enable = lib.mkEnableOption "VR";

    config = lib.mkIf cfg.enable {
      environment.systemPackages = [
        pkgs.android-tools
        pkgs.xrizer
        wayvr

        # TODO: IF MPD MODULE IS ON, ONLY THEN DO THE FOLLOWING:
        pkgs.mpc
      ];

      services.wivrn = {
        enable = true;
        autoStart = true;
        openFirewall = true;
        highPriority = true;
        steam = {
          enable = true;
          importOXRRuntimes = true;
        };
        config = {
          enable = true;
          json.application = [ wayvr ];
        };

      };

      systemd.user.tmpfiles.rules = [
        "d %h/.config/wayvr/theme/gui 0755 - - -"
        "L+ %h/.config/wayvr/theme/gui/watch.xml - - - - ${./wayvr-watch.xml}"
        "d %h/.config/wivrn 0755 - - -"
        "L+ %h/.config/wivrn/wivrn-dashboard.conf - - - - ${wivrnDashboardConf}"
      ];
    };
  };
}
