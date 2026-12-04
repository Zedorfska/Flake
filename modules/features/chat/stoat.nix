{ self, ... }: {
  flake.nixosModules.stoat = { config, lib, pkgs, ... }: 
  let
    cfg = config.device.features.chat.stoat;
  in {
    options.device.features.chat.stoat.enable = lib.mkEnableOption "Stoat";

    config = lib.mkIf cfg.enable {
      environment.systemPackages = [ 
        pkgs.stoat-desktop
      ];
    };
  };
}
