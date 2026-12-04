{ self, inputs, ... }: {
  
  flake.nixosModules.ZnyegConfiguration = { pkgs, lib, config, ... }: {

    boot.kernelPackages = pkgs.linuxPackages_latest;

    networking.hostName = "Znyeg";
    nix.settings.experimental-features = [ "nix-command" "flakes" ];

    networking.firewall.allowedTCPPorts = [
      443 80 # Webserver
      8100 # Bluemap
      8080 #
      25565 25566 # Minecraft
      47984 47989 48010 # Sunshine
    ];
    networking.firewall.allowedTCPPortRanges = [
      { from = 1714; to = 1764; } # KDEConnect
    ];

    networking.firewall.allowedUDPPorts = [
      24454 # SVC
      47998 47999 48000 48002 48010 # Sunshine
    ];
    networking.firewall.allowedUDPPortRanges = [
      { from = 1714; to = 1764; } # KDEConnect
    ];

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
        wofi.enable = true;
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
        tor.enable = true;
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
        mullvad.enable = true;
      };

      tools = {
        ffmpeg.enable = true;
	      hyprshot.enable = true;
        portals.enable = true;
        mpv.enable = true;
        qemu.enable = false;
        wshowkeys.enable = true;
        protonhax.enable = true;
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
        obsidian.enable = true;
        libreoffice.enable = true;
        blockbench.enable = true;
        godot.enable = true;
        sunshine.enable = true;
      };

      chat = {
        nixcord.enable = true;
        stoat.enable = true;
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
