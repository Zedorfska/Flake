{ self, ... }: {
  flake.nixosModules.beep = { config, lib, pkgs, ... }: 
  let
    cfg = config.device.features.services.beep;
  in {
    options.device.features.services.beep.enable = lib.mkEnableOption "Beep!";

    config = lib.mkIf cfg.enable {
      environment.systemPackages = [ pkgs.beep ];
      users.groups.beep = { };
      users.users.${config.internal.username}.extraGroups = [ "beep" ];

      services.udev.extraRules = ''
        ACTION=="add", SUBSYSTEM=="input", ATTRS{name}=="PC Speaker", ENV{DEVNAME}!="", GROUP="beep", MODE="0620"
      '';
      boot.kernelModules = [ "pcspkr" ];
      environment.etc."modprobe.d/ubuntu.conf".source = lib.mkForce (
        pkgs.runCommand "ubuntu-blacklist-without-pcspkr.conf" { } ''
          sed '/^blacklist pcspkr$/d' ${pkgs.kmod-blacklist-ubuntu}/modprobe.conf > $out
        ''
      );
    };
  };
}
