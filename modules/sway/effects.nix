{ self, ... }:
{
  flake.nixosModules.sway-effects =
    { ... }:
    {
      key = "dotfiles#sway-effects";
      imports = [ self.nixosModules.sway-core ];
      environment.etc."sway/config.d/60-effects.conf".text = ''
        blur enable
        blur_passes 2
        blur_radius 5
        blur_xray disable

        layer_effects "waybar" blur enable; blur_xray enable; blur_ignore_transparent enable
        layer_effects "rofi" blur enable; blur_ignore_transparent enable
        layer_effects "notifications" blur enable; blur_ignore_transparent enable
      '';
    };
}
