{ self, ... }:
{
  flake.nixosModules.desktop-apps =
    { pkgs, ... }:
    {
      key = "dotfiles#desktop-apps";
      imports = with self.nixosModules; [ unstable-packages ];
      environment.systemPackages =
        (with pkgs; [
          brightnessctl
          sioyek
          vlc
          alsa-utils
          pavucontrol
          pwvucontrol
          pulseaudio
          playerctl
        ])
        ++ (with pkgs.unstable; [
          legcord
          qbittorrent-enhanced
        ]);

      # moved out of the sway config: only matters where Discord is installed
      environment.etc."sway/config.d/75-discord.conf".text = ''
        assign [app_id="(?i)discord"] 5
        assign [class="(?i)discord"] 5
      '';

      programs.obs-studio = {
        enable = true;
        package = pkgs.obs-studio.override { cudaSupport = true; };
        plugins = with pkgs.obs-studio-plugins; [
          wlrobs
          obs-pipewire-audio-capture
        ];
      };
    };
}
