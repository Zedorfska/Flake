{ self, ... }: {
  flake.nixosModules.mum = { config, lib, pkgs, ... }: 
  let
    cfg = config.device.features.chat.mum;
  in {
    options.device.features.chat.mum.enable = lib.mkEnableOption "Mumble CLI";

    config = lib.mkIf cfg.enable {
      environment.systemPackages = [ 
        pkgs.mum
      ];
    };
  };
}
