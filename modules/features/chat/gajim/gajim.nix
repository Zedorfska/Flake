{ self, ... }: {
  flake.nixosModules.gajim = { config, lib, pkgs, ... }:
  let
    cfg = config.device.features.chat.gajim;
    user = config.internal.username;

    sounds = {
      first_message_received = ./sounds/dm.wav;
      muc_message_received = ./sounds/group.wav;
      muc_message_highlight = ./sounds/mention.wav;
      #message_sent = ./sounds/sent.wav;
      #incoming-call-sound = ./sounds/call.wav;
    };

    workspaces = {
      zedorfska = { name = "Zedorfska"; color = "rgb(196,90,117)"; icon = ./workspace-icons/trowel.png; };
      beton = { name = "Istankuća u Povijesti Betona"; color = "rgb(60,69,79)"; icon = ./workspace-icons/beton.png; };
      tlg = { name = "The Local Group"; color = "rgb(46,47,48)"; icon = ./workspace-icons/tlg.png; };
    };

    workspaceFile = pkgs.writeText "gajim-workspaces.json" (builtins.toJSON {
      soundevents = lib.mapAttrs (_: file: { enabled = true; path = "${file}"; }) sounds;
      app.workspace_order = [ "zedorfska" "beton" "tlg" ];
      app.show_header_bar = false;
      app.roster_theme = "zed";
      app.preview_max_file_size = 30 * 1024 * 1024;
      accounts."zedorfska.net".account = {
        address = "zed@zedorfska.net";
        account_label = "Zedorfska";
        active = true;
        account_color = "rgb(196, 90, 117)";
        encryption_default = "OMEMO";
        publish_tune = true;
        answer_receipts = false;
        update_timezone = false;
      };
      workspaces = lib.mapAttrs (_: w: {
        inherit (w) name;
        color = w.color or "";
        avatar_sha = lib.optionalString (w ? icon) (builtins.hashFile "sha1" w.icon);
      }) workspaces;
    });

    gajim = pkgs.symlinkJoin {
      name = "gajim";
      paths = [ pkgs.gajim ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/gajim \
          --run '${pkgs.gajim}/bin/gajim --configure ${workspaceFile} || true'
      '';
    };
  in {
    options.device.features.chat.gajim.enable = lib.mkEnableOption "Gajim (XMPP client)";

    config = lib.mkIf cfg.enable {
      environment.systemPackages = [ gajim ];

      environment.etc."gajim/app-overrides.json".text = builtins.toJSON {
        action_on_close = "quit";
        notify_on_reaction_default = false;
        gc_notify_on_reaction_default = false;
      };

      home-manager.users.${user}.home.file = lib.listToAttrs (map (w: {
        name = ".cache/gajim/avatars/${builtins.hashFile "sha1" w.icon}";
        value.source = w.icon;
      }) (lib.filter (w: w ? icon) (lib.attrValues workspaces))) // {
        ".config/gajim/theme/zed.css".text = ''
          .gajim-outgoing-nickname { color: #c45a75; }
        '';
      };
    };
  };
}
