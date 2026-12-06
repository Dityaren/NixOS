{
  self,
  ...
}:
{
  flake.nixosModules.hostConfiguration =
    {
      pkgs,
      vars,
      lib,
      ...
    }:
    {
      imports = [
        self.nixosModules.anime-game-launcher
        self.nixosModules.audio
        self.nixosModules.ffmpeg
        self.nixosModules.fish
        self.nixosModules.gaming
        self.nixosModules.hardware
        self.nixosModules.home-manager
        self.nixosModules.ideapad-conservative-mode
        self.nixosModules.ly
        self.nixosModules.lutris
        self.nixosModules.nixcats
        self.nixosModules.nvidia
        self.nixosModules.power-management
        self.nixosModules.screenshot
        self.nixosModules.stylix
        self.nixosModules.sway
        self.nixosModules.tmux
        self.nixosModules.unstable-packages
        self.nixosModules.xdg
        self.nixosModules.zen-browser

        # self.nixosModules.dmm
        # self.nixosModules.spicetify
      ];

      # services.tailscale.enable = true;

      nvim = {
        enable = true;
        packageNames = [ "nvim" ];
      };

      nixpkgs.config.allowUnfree = true;

      boot = {
        loader = {
          systemd-boot.enable = true;
          efi.canTouchEfiVariables = true;
        };

        kernelPackages = pkgs.linuxPackages_latest;
        supportedFilesystems = [
          "ntfs"
          "exfat"
        ];
      };

      networking = {
        hostName = vars.hostname;
        networkmanager = {
          enable = true;
          plugins = with pkgs; [
            networkmanager-openvpn
          ];
        };
        nameservers = [
          "9.9.9.9"
          "149.112.112.112"
          "2620:fe::fe"
          "2620:fe::9"
        ];
      };

      time.timeZone = "Asia/Jakarta";

      i18n.defaultLocale = "en_US.UTF-8";

      services.xserver.xkb = {
        layout = "us";
        variant = "";
      };

      users = {

        users.${vars.username} = {
          isNormalUser = true;
          description = "User ${vars.username}";

          shell = pkgs.fish;

          extraGroups = [
            "networkmanager"
            "wheel"
            "docker"
            "libvirtd"
          ];
        };
      };

      virtualisation = {
        libvirtd.enable = true;
        docker = {
          enable = true;

          rootless = {
            enable = true;
            setSocketVariable = true;
          };
        };

        podman.enable = true;
      };

      programs = {
        nix-ld = {
          enable = true;

          libraries = with pkgs; [
            stdenv.cc.cc
            openssl
          ];
        };

        direnv = {
          enable = true;
          nix-direnv.enable = true;
        };

        nm-applet.enable = true;

        obs-studio = {
          enable = true;
          package = pkgs.obs-studio.override {
            cudaSupport = true;
          };
          plugins = with pkgs.obs-studio-plugins; [
            wlrobs
            obs-pipewire-audio-capture
          ];
        };
      };

      environment = {
        environment.systemPackages =
          (with pkgs; [
            # Development
            gh
            git
            pkg-config
            stdenv.cc.cc
            openssl

            # Desktop
            brightnessctl
            sioyek

            # Multimedia
            alsa-utils
            vlc

            # Virtualization
            qemu
            virt-manager
            docker-compose

            # Utilities
            jq
            nnn
            sqlit-tui
            tmux
            wget
          ])
          ++ (with pkgs.unstable; [
            # Development
            devenv
            helix
            nodejs_24
            corepack_24

            # Multimedia / Desktop
            legcord

            # Utilities
            qbittorrent-enhanced
          ]);

        variables = {
          BROWSER = "zen-beta";
          EDITOR = "vim";
        };
      };

      fonts.packages = with pkgs; [
        nerd-fonts.fira-code
        nerd-fonts.droid-sans-mono
        nerd-fonts.fira-mono
        nerd-fonts.symbols-only
        corefonts
        vista-fonts
      ];

      system.userActivationScripts = {
        copy-fonts-local-share = {
          text = ''
            rm -rf ~/.local/share/fonts
            mkdir -p ~/.local/share/fonts
            cp ${pkgs.corefonts}/share/fonts/truetype/* ~/.local/share/fonts/
            chmod 544 ~/.local/share/fonts
            chmod 444 ~/.local/share/fonts/*
          '';
        };
      };

      swapDevices = [
        {
          device = "/swapfile";
          size = 2 * 1024;
        }
      ];
      zramSwap.enable = true;

      system.stateVersion = vars.stateVersion;
    };
}
