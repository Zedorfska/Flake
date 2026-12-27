{ self, ... }: {
  flake.nixosModules.mumble = { config, lib, pkgs, ... }: 
  let
    cfg = config.device.features.chat.mumble;
  in {
    options.device.features.chat.mumble.enable = lib.mkEnableOption "Mumble";

    config = lib.mkIf cfg.enable {
      environment.systemPackages = [ 
        pkgs.mumble
      ];
    };
  };
}
