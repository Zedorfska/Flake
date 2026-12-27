{ self, inputs, ... }: {
  
  flake.nixosModules.ZnyegConfiguration = { pkgs, lib, config, ... }: {

    boot.kernelPackages = pkgs.linuxPackages_latest;

    networking.hostName = "Znyeg";
    nix.settings.experimental-features = [ "nix-command" "flakes" ];

    environment.loginShellInit = ''
      if [ -n "$XDG_VTNR" ]; then
        gnome-keyring-daemon --start --components=secrets >/dev/null
      fi
    '';

    networking.firewall.allowedTCPPorts = [
      8100 # Bluemap
      25565 25566 # Minecraft
    ];

    networking.firewall.allowedUDPPorts = [
      24454 # SVC
      9 # WOL
    ];
    networking.firewall.allowedUDPPortRanges = [
      { from = 1714; to = 1764; } # KDEConnect
    ];

    networking = {
      interfaces.enp5s0.wakeOnLan.enable = true;
      #firewall.allowedUDPPorts = [ 9 ];
    };

    environment.variables = {
      #$EDITOR is defined in nvf.nix for when nvim is default
      BROWSER = lib.mkIf config.device.features.browsers.firefox.enable "firefox";
    };

    system.stateVersion = "25.11";
    boot.loader.systemd-boot.enable = true;
        
    device.core.localisation.enable = true;
    device.features = {

      drivers.amd.enable = true;

      services = {
        beep.enable = false;
        copyparty.enable = false;
        gpu-screen-recorder.enable = true;
        kanshi.enable = true;
        pipewire.enable = true;
        mpd = {
          enable = true;
          musicDirectory = "/mnt/hdd/music";
        };
        mprisence.enable = true;
        phonto.enable = true;
        hyprpolkitagent.enable = false;
        mediawiki.enable = false;
        hedgedoc.enable = false;
        kitsu.enable = false;
        xiu.enable = true;
        sshd.enable = false;
      };

      environments = {
        hyprland.enable = true;
        dwl.enable = false;
        #hevel.enable = false;
        niri.enable = true;
      };

      filemanagers = {
        dolphin.enable = true;
      };

      shells = {
        bash.enable = true;
      };

      terminals = {
        kitty.enable = true;
        foot.enable = true;
      };

      launchers = {
        wofi.enable = false;
        wmenu.enable = true;
      };

      programming = {
        rust.enable = true;
        unity.enable = true;
      };

      scripts.enable = true;

      browsers = {
        librewolf.enable = true;
        firefox.enable = true;
        tor.enable = false;
      };

      cli = {
        fastfetch.enable = true;
        base.enable = true;
        rmpc.enable = true;
        tty-clock = {
          enable = true;
          center = true;
          twentyFour = true;
        };
        nvf.enable = true;
        yt-dlp.enable = true;
        networkmanager.enable = true;
        gitui.enable = false;
        mullvad.enable = false;
      };

      tools = {
        ffmpeg.enable = true;
	      hyprshot.enable = true;
        portals.enable = true;
        mpv.enable = true;
        qemu.enable = false;
        wshowkeys.enable = false;
        protonhax.enable = false;
      };

      software = {
        aseprite.enable = true;
        ardour =
        {
          enable = true;
          #plugins = true;
          #vstDir = "";
          #vst3Dir = "";
          #lv2Dir = "";
          #ladspaDir = "";
        };
        gimp.enable = true;
        inkscape.enable = true;
        kdeconnect.enable = true;
        kdenlive.enable = true;
        obsidian.enable = false;
        libreoffice.enable = true;
        blockbench.enable = false;
        godot.enable = true;
        sunshine.enable = false;
      };

      chat = {
        gajim.enable = true;
        mum.enable = true;
        mumble.enable = true;
        nixcord.enable = true;
        stoat.enable = false;
        tiny.enable = true;
      };

      gaming = {
        steam.enable = true;
        prism.enable = true;
        wine.enable = true;
        vintagestory.enable = false;
        bottles.enable = false;
        vr.enable = true;
      };

      themes = {
        dark.enable = true;
        #stylix.enable = true;
      };
    };
   
    imports = [
      # Hardware
      self.nixosModules.ZnyegHardware
      self.nixosModules.nvidia
      self.nixosModules.amd
      self.nixosModules.localisation
      
      # Users
      self.nixosModules.primaryUser
      
      # Home Manager
      self.nixosModules.home-manager
      
      # Fonts
      self.nixosModules.fonts
      
      # Unfree
      self.nixosModules.unfree
      
      
      #
      self.nixosModules.theme
      
      
      self.nixosModules.software-bundle
      self.nixosModules.browsers-bundle
      self.nixosModules.chat-bundle
      self.nixosModules.cli-bundle
      self.nixosModules.environments-bundle
      self.nixosModules.gaming-bundle
      self.nixosModules.launchers-bundle
      self.nixosModules.programming-bundle
      self.nixosModules.scripts
      self.nixosModules.services-bundle
      self.nixosModules.shells-bundle
      self.nixosModules.terminals-bundle
      self.nixosModules.tools-bundle
      self.nixosModules.filemanagers-bundle
    ];
  };
}
