{ ... }:
{
  flake.nixosModules.sway-wallpaper =
    {
      config,
      pkgs,
      vars,
      ...
    }:
    let
      cache = "/home/${vars.username}/.cache/theme";
      font = config.stylix.fonts.monospace.name;

      wallpaper = pkgs.writeShellScriptBin "wallpaper" ''
        dir="''${WALLPAPER_DIR:-$HOME/Pictures/wallpapers}"
        thumbs="''${XDG_CACHE_HOME:-$HOME/.cache}/wallpaper-thumbs"
        mkdir -p "$thumbs"

        thumb_of() {
          key=$(printf '%s' "$1" | ${pkgs.coreutils}/bin/md5sum | ${pkgs.coreutils}/bin/cut -c1-16)
          printf '%s/%s-%s.png' "$thumbs" "$key" "$(${pkgs.coreutils}/bin/stat -c %Y "$1")"
        }
        gen() {
          t=$(thumb_of "$1")
          [ -e "$t" ] || ${pkgs.imagemagick}/bin/magick "$1[0]" -thumbnail 480x270^ \
            -gravity center -extent 480x270 "$t" 2>/dev/null
        }
        export -f thumb_of gen
        export thumbs

        files=$(find -L "$dir" -type f \
          \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort)
        [ -n "$files" ] || { ${pkgs.libnotify}/bin/notify-send "Wallpaper" "No images in $dir"; exit 0; }

        printf '%s\n' "$files" | ${pkgs.findutils}/bin/xargs -d '\n' -P "$(${pkgs.coreutils}/bin/nproc)" -I{} bash -c 'gen "$1"' _ {}

        choice=$(printf '%s\n' "$files" | while IFS= read -r f; do
          printf '%s\0icon\x1f%s\n' "''${f#"$dir"/}" "$(thumb_of "$f")"
        done | launcher -dmenu -i -show-icons -p "> " -theme-str '
          window { width: 1000px; }
          listview { columns: 3; lines: 3; fixed-columns: true; fixed-height: true; spacing: 8px; }
          element { orientation: vertical; padding: 8px; spacing: 4px; }
          element-icon { size: 260px; horizontal-align: 0.5; }
          element-text { font: "${font} 10"; horizontal-align: 0.5; }
        ') || exit 0
        [ -n "$choice" ] || exit 0
        exec theme-apply "$dir/$choice"
      '';
    in
    {
      environment.systemPackages = [ wallpaper ];

      theme.templates.sway-bg = {
        out = "sway-bg.conf";
        text = c: ''
          output * bg #${c.base00} solid_color
        '';
      };

      environment.etc."sway/config.d/05-wallpaper.conf".text = ''
        include ${cache}/sway-bg.conf
        include ${cache}/wallpaper.conf
        bindsym $mod+Shift+w exec ${wallpaper}/bin/wallpaper
      '';
    };
}
