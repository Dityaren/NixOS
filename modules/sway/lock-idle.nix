{ self, ... }:
{
  flake.nixosModules.sway-lock-idle =
    {
      config,
      pkgs,
      vars,
      ...
    }:
    let
      font = config.stylix.fonts;
      cache = config.theme.dir;
      lock = "${pkgs.swaylock}/bin/swaylock -f -C ${cache}/swaylock";
      swaymsg = "${pkgs.swayfx}/bin/swaymsg";
    in
    {
      key = "dotfiles#sway-lock-idle";
      imports = [ self.nixosModules.sway-core ];
      environment.systemPackages = [
        pkgs.swaylock
        pkgs.swayidle
      ];

      security.pam.services.swaylock = { };

      theme.templates.swaylock = {
        out = "swaylock";
        text = c: ''
          font=${font.monospace.name}
          color=${c.base00}
          text-color=${c.base05}
          inside-color=${c.base00}
          inside-clear-color=${c.base0A}
          inside-ver-color=${c.base0D}
          inside-wrong-color=${c.base08}
          ring-color=${c.base03}
          ring-clear-color=${c.base0A}
          ring-ver-color=${c.base0D}
          ring-wrong-color=${c.base08}
          key-hl-color=${c.base0D}
          bs-hl-color=${c.base08}
          line-color=${c.base00}
          separator-color=${c.base00}
          indicator-radius=60
          indicator-thickness=6
          ignore-empty-password
          show-failed-attempts
        '';
      };

      environment.etc."sway/config.d/40-lock-idle.conf".text = ''
        bindsym $mod+Alt+l exec loginctl lock-session

        for_window [shell=".*"] inhibit_idle fullscreen

        exec swayidle -w \
          timeout 300 '${lock}' \
          timeout 600 '${swaymsg} "output * power off"' resume '${swaymsg} "output * power on"' \
          timeout 1200 'systemctl suspend' \
          lock '${lock}' \
          before-sleep '${lock}'
      '';
    };
}
