{ self, ... }:
{
  # Wallpaper picker + matugen recolouring. Optional on top of the theme engine.
  flake.nixosModules.wallpaper =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cache = config.theme.dir;
      font = config.stylix.fonts.monospace.name;
      slot = k: "{{colors.${k}.default.hex_stripped}}";
      matugenColors = {
        base00 = slot "surface";
        base01 = slot "surface_container";
        base02 = slot "surface_container_high";
        base03 = slot "outline";
        base04 = slot "on_surface_variant";
        base05 = slot "on_surface";
        base06 = slot "on_surface";
        base07 = slot "inverse_surface";
        base08 = slot "error";
        base09 = slot "tertiary";
        base0A = slot "secondary";
        base0B = slot "tertiary_fixed_dim";
        base0C = slot "secondary_fixed_dim";
        base0D = slot "primary";
        base0E = slot "primary_fixed_dim";
        base0F = slot "on_primary_container";
      };

      templates = config.theme.templates;
      names = builtins.attrNames templates;

      tplFile = n: pkgs.writeText "theme-${n}.tpl" (templates.${n}.text matugenColors);

      matugenConfig = pkgs.writeText "matugen-theme.toml" (
        "[config]\n\n"
        + lib.concatMapStrings (n: ''
          [templates.${n}]
          input_path = "${tplFile n}"
          output_path = "${config.theme.dir}/${templates.${n}.out}"

        '') names
      );

      # usage: theme-apply [--no-reload] [--if-stale] [IMAGE]
      themeApply = pkgs.writeShellScriptBin "theme-apply" ''
        export PATH="${
          lib.makeBinPath [
            pkgs.coreutils
            pkgs.gnused
          ]
        }:$PATH"
        cache="${config.theme.dir}"
        state="''${XDG_STATE_HOME:-$HOME/.local/state}/wallpaper/session.json"
        want="${matugenConfig}"
        reload=1
        stale_only=0
        img=""
        picked=0

        while [ $# -gt 0 ]; do
          case "$1" in
            --no-reload) reload=0 ;;
            --if-stale) stale_only=1 ;;
            *) img="$1"; picked=1 ;;
          esac
          shift
        done

        mkdir -p "$cache"

        if [ "$stale_only" = 1 ] && [ "$(cat "$cache/.stamp" 2>/dev/null)" = "$want" ]; then
          exit 0
        fi

        if [ -z "$img" ]; then
          [ -f "$state" ] || exit 0
          img=$(sed -n 's/.*"wallpaperPath": *"\(.*\)".*/\1/p' "$state")
          [ -f "$img" ] || exit 0
        elif [ ! -f "$img" ]; then
          echo "theme-apply: no such image: $img" >&2
          exit 1
        fi

        log="$cache/apply.log"
        if ! ${pkgs.matugen}/bin/matugen image "$img" --mode dark --prefer=saturation --config ${matugenConfig} > "$log" 2>&1; then
          ${pkgs.libnotify}/bin/notify-send -u critical "theme-apply failed" "$(tail -n 5 "$log")" 2>/dev/null || true
          cat "$log" >&2
          exit 1
        fi

        printf 'output * bg "%s" fill\n' "$img" > "$cache/wallpaper.conf.tmp"
        mv "$cache/wallpaper.conf.tmp" "$cache/wallpaper.conf"
        if [ "$picked" = 1 ]; then
          mkdir -p "$(dirname "$state")"
          printf '{"wallpaperPath": "%s"}\n' "$img" > "$state"
        fi
        printf '%s' "$want" > "$cache/.stamp"

        [ "$reload" = 1 ] || exit 0

        ${config.theme.reload}
      '';
      wallpaper = pkgs.writeShellScriptBin "wallpaper" ''
        dir="''${WALLPAPER_DIR:-$HOME/Pictures/wallpapers}"
        thumbs="''${XDG_CACHE_HOME:-$HOME/.cache}/wallpaper-thumbs"
        mkdir -p "$thumbs"

        thumb_of() {
          key=$(printf '%s' "$1" | ${pkgs.coreutils}/bin/md5sum | ${pkgs.coreutils}/bin/cut -c1-16)
          printf '%s/%s-%s-sq.png' "$thumbs" "$key" "$(${pkgs.coreutils}/bin/stat -c %Y "$1")"
        }
        gen() {
          t=$(thumb_of "$1")
          [ -e "$t" ] || ${pkgs.imagemagick}/bin/magick "$1[0]" -thumbnail 400x400^ \
            -gravity center -extent 400x400 "$t" 2>/dev/null
        }
        export -f thumb_of gen
        export thumbs

        files=$(find -L "$dir" -type f \
          \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort)
        [ -n "$files" ] || { ${pkgs.libnotify}/bin/notify-send "Wallpaper" "No images in $dir"; exit 0; }

        printf '%s\n' "$files" | ${pkgs.findutils}/bin/xargs -d '\n' -P "$(${pkgs.coreutils}/bin/nproc)" -I{} bash -c 'gen "$1"' _ {}

        choice=$(printf '%s\n' "$files" | while IFS= read -r f; do
          printf '%s\0icon\x1f%s\n' "''${f#"$dir"/}" "$(thumb_of "$f")"
        done | launcher -dmenu -i -show-icons -p "> " -scroll-method 1 \
          -kb-move-char-back Control+b -kb-move-char-forward Control+f \
          -kb-row-left Left -kb-row-right Right -theme-str '
          window { location: center; anchor: center; width: 100%; }
          mainbox { children: [ listview ]; padding: 12px; }
          listview { columns: 5; lines: 1; fixed-columns: true; spacing: 12px; }
          element { orientation: vertical; children: [ element-icon ]; padding: 4px; }
          element-icon { size: 240px; horizontal-align: 0.5; }
        ') || exit 0
        [ -n "$choice" ] || exit 0
        exec theme-apply "$dir/$choice"
      '';
    in
    {
      key = "dotfiles#wallpaper";
      imports = with self.nixosModules; [ theme sway-launcher ];

      environment.systemPackages = [ themeApply wallpaper ];

      theme.init = ''
        [ -e "${cache}/wallpaper.conf" ] || : > "${cache}/wallpaper.conf"
        ${themeApply}/bin/theme-apply --if-stale --no-reload || true
      '';

      environment.etc."sway/config.d/05-wallpaper.conf".text = ''
        include ${cache}/wallpaper.conf
        exec_always ${themeApply}/bin/theme-apply --if-stale
        bindsym $mod+Shift+w exec ${wallpaper}/bin/wallpaper
      '';
    };
}
