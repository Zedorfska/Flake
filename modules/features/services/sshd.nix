{ self, ... }: {
  flake.nixosModules.sshd = { config, lib, pkgs, ... }: 
  let
    cfg = config.device.features.services.sshd;
  in {
    options.device.features.services.sshd.enable = lib.mkEnableOption "SSH Daemon";

    config = lib.mkIf cfg.enable {
      services.openssh = {
        enable = true;
        openFirewall = false;
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = "no";
          AllowUsers = [ "${config.internal.username}@192.168.100.0/24" ];
        };
      };

      networking.firewall.extraCommands = ''
        iptables -A nixos-fw -p tcp -s 192.168.100.0/24 --dport 22 -j nixos-fw-accept
      '';

      users.users.${config.internal.username}.openssh.authorizedKeys.keys = [
        ""
      ];
    };
  };
}
