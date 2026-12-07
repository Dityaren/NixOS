{ ... }:
{
  flake.nixosModules.sway-wallpaper =
    {
      pkgs,
      vars,
      ...
    }:
    let
      cache = "/home/${vars.username}/.cache/theme";

      # Only picks. `theme-apply IMAGE` remembers the choice, renders the colors, writes
      # ~/.cache/theme/wallpaper.conf and reloads sway once, so colors and wallpaper switch
      # together and survive every later reload/login without a re-apply.
      wallpaper = pkgs.writeShellScriptBin "wallpaper" ''
        dir="''${WALLPAPER_DIR:-$HOME/Pictures/wallpapers}"

        choice=$(find -L "$dir" -type f \
            \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
            | sort | sed "s|^$dir/||" \
            | ${pkgs.fuzzel}/bin/fuzzel --dmenu --config /etc/fuzzel/fuzzel.ini) || exit 0
        [ -n "$choice" ] || exit 0
        exec theme-apply "$dir/$choice"
      '';
    in
    {
      environment.systemPackages = [ wallpaper ];

      # Fallback background (no wallpaper picked yet) in the current palette, so it also
      # matches the bar/borders instead of the fixed Stylix color.
      theme.templates.sway-bg = {
        out = "sway-bg.conf";
        text = c: ''
          output * bg #${c.base00} solid_color
        '';
      };

      environment.etc."sway/config.d/05-wallpaper.conf".text = ''
        include ${cache}/sway-bg.conf
        # Written by theme-apply; overrides the solid color once a wallpaper was picked.
        include ${cache}/wallpaper.conf
        bindsym $mod+Shift+w exec ${wallpaper}/bin/wallpaper
      '';
    };
}
