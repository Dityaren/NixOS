{ self, ... }:

{
  flake.nixosModules.sway-lock-idle =
    {
      config,
      pkgs,
      ...
    }:
    let
      font = config.stylix.fonts;
      cache = config.theme.dir;
      swaylock = "${pkgs.swaylock-effects}/bin/swaylock";
      lock = "${swaylock} -f -C ${cache}/swaylock";
      swaymsg = "${pkgs.swayfx}/bin/swaymsg";
      loginctl = "${pkgs.systemd}/bin/loginctl";
      systemctl = "${pkgs.systemd}/bin/systemctl";
    in
    {
      key = "dotfiles#sway-lock-idle";

      imports = [ self.nixosModules.sway-core ];

      environment.systemPackages = [
        pkgs.swaylock-effects
        pkgs.swayidle
      ];

      security.pam.services.swaylock = { };

      theme.templates.swaylock = {
        out = "swaylock";
        text = c: ''
          font=${font.monospace.name}
          font-size=${toString font.sizes.applications}

          screenshots
          clock
          indicator
          show-failed-attempts
          ignore-empty-password

          effect-blur=8x5
          effect-vignette=0.5:0.5
          fade-in=0.3

          timestr=%H:%M
          datestr=%A, %d %B %Y

          color=000000
          text-color=${c.base05}

          inside-color=${c.base00}cc
          inside-clear-color=${c.base02}cc
          inside-ver-color=${c.base02}cc
          inside-wrong-color=${c.base08}cc

          ring-color=${c.base03}
          ring-clear-color=${c.base0C}
          ring-ver-color=${c.base0D}
          ring-wrong-color=${c.base08}

          text-clear-color=${c.base0C}
          text-ver-color=${c.base0D}
          text-wrong-color=${c.base08}

          key-hl-color=${c.base0D}
          bs-hl-color=${c.base08}

          line-color=00000000
          separator-color=00000000

          indicator-radius=100
          indicator-thickness=8
        '';
      };

      environment.etc."sway/config.d/40-lock-idle.conf".text = ''
        bindsym $mod+Alt+l exec ${loginctl} lock-session

        for_window [shell=".*"] inhibit_idle fullscreen

        exec swayidle -w \
          timeout 300 '${lock}' \
          timeout 1200 '${systemctl} suspend' \
          lock '${lock}' \
          before-sleep '${loginctl} lock-session'
      '';
    };
}
