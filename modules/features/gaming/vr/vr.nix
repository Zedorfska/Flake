{ self, ... }: {
  flake.nixosModules.vr = { config, lib, pkgs, ... }:
  let
    cfg = config.device.features.gaming.vr;

    # Temporary: remove once nixpkgs has WiVRn 26.11
    wivrn = pkgs.wivrn.overrideAttrs (final: old: {
      version = "26.11";
      src = pkgs.fetchFromGitHub {
        owner = "wivrn";
        repo = "wivrn";
        rev = "v${final.version}";
        hash = "sha256-eJZPjkQE+8+4pgpxsih61uTZ0IhVb+BGtPw8deR2C/I=";
      };
      monado = pkgs.applyPatches {
        inherit (old.monado) postPatch;
        src = pkgs.fetchFromGitLab {
          domain = "gitlab.freedesktop.org";
          owner = "monado";
          repo = "monado";
          rev = "8b259763fdd23c46592fd4cdd30b4eea997d4b70";
          hash = "sha256-yGkuD2jAG/ACSGkH1Cz8o23wHLtEqtNCUe2kS5OyC68=";
        };
      };
    });

    # Moves the watch further back along the forearm so it clears the in-game watch.
    # The last number is the offset from the controller in metres (upstream: 0.125);
    # raise it to go further towards the elbow, lower it to come back.
    # Builds wayvr locally. --replace-fail aborts the build if a wayvr update moves that line.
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

    wivrnConfig = pkgs.writeText "wivrn-config.json"
      (builtins.toJSON { application = [ "wayvr" ]; });
    
  in {
    options.device.features.gaming.vr.enable = lib.mkEnableOption "VR";

    config = lib.mkIf cfg.enable {
      environment.systemPackages = [
        pkgs.android-tools
        wivrn
        pkgs.xrizer
        wayvr
        pkgs.mpc # play/pause button on the watch
      ];

      services.avahi = {
        enable = true;
        publish = {
          enable = true;
          userServices = true;
        };
      };

      systemd.user.tmpfiles.rules = [
        "d %h/.config/wayvr/theme/gui 0755 - - -"
        "L+ %h/.config/wayvr/theme/gui/watch.xml - - - - ${./wayvr-watch.xml}"
        "d %h/.config/wivrn 0755 - - -"
        "L+ %h/.config/wivrn/wivrn-dashboard.conf - - - - ${wivrnDashboardConf}"
        "L+ %h/.config/wivrn/config.json - - - - ${wivrnConfig}"
      ];
    };
  };
}
