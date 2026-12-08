{ ... }:
{
  flake.nixosModules.sway-theme =
    {
      config,
      lib,
      pkgs,
      vars,
      ...
    }:
    let
      cacheDir = "/home/${vars.username}/.cache/theme";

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
      fallbackFile = n: pkgs.writeText "theme-${n}" (templates.${n}.text config.lib.stylix.colors);

      matugenConfig = pkgs.writeText "matugen-theme.toml" (
        "[config]\n\n"
        + lib.concatMapStrings (n: ''
          [templates.${n}]
          input_path = "${tplFile n}"
          output_path = "${cacheDir}/${templates.${n}.out}"

        '') names
      );

      # Same slot order as foot: 16 ANSI colors.
      ansi = c: [
        c.base00
        c.base08
        c.base0B
        c.base0A
        c.base0D
        c.base0E
        c.base0C
        c.base05
        c.base03
        c.base08
        c.base0B
        c.base0A
        c.base0D
        c.base0E
        c.base0C
        c.base07
      ];

      # Recolors terminals that are already open (OSC 4/10/11/12).
      oscScript =
        c:
        lib.concatStringsSep "\n" (
          [
            "printf '\\033]10;#${c.base05}\\033\\\\'"
            "printf '\\033]11;#${c.base00}\\033\\\\'"
            "printf '\\033]12;#${c.base05}\\033\\\\'"
          ]
          ++ lib.imap0 (i: col: "printf '\\033]4;${toString i};#${col}\\033\\\\'") (ansi c)
        )
        + "\n";

      # theme-apply [--no-reload] [--if-stale] [IMAGE]
      #   IMAGE         pick it: remember it as the wallpaper, render colors from it.
      #   (no IMAGE)    re-render from the remembered wallpaper.
      #   --if-stale    do nothing if the cache was already rendered by this build's templates.
      #   --no-reload   skip the live reload (used before sway has started).

      # theme-apply is run by sway's extraSessionCommands before sway reads its config, so it can
      # create the wallpaper include and the Stylix fallback before sway starts. It is also run
      # after a rebuild to re-render the templates if they changed since the last run.

      themeApply = pkgs.writeShellScriptBin "theme-apply" ''
        export PATH="${
          lib.makeBinPath [
            pkgs.coreutils
            pkgs.gnused
          ]
        }:$PATH"
        cache="${cacheDir}"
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
          # Nothing picked yet: the fixed Stylix fallback stays.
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

        # Commit: wallpaper include (atomic), remembered pick, stamp.
        printf 'output * bg "%s" fill\n' "$img" > "$cache/wallpaper.conf.tmp"
        mv "$cache/wallpaper.conf.tmp" "$cache/wallpaper.conf"
        if [ "$picked" = 1 ]; then
          mkdir -p "$(dirname "$state")"
          printf '{"wallpaperPath": "%s"}\n' "$img" > "$state"
        fi
        printf '%s' "$want" > "$cache/.stamp"

        [ "$reload" = 1 ] || exit 0

        ${pkgs.sway}/bin/swaymsg reload >/dev/null || true
        ${pkgs.mako}/bin/makoctl reload >/dev/null 2>&1 || true

        ${config.theme.reload}

        for t in /dev/pts/[0-9]*; do
          if [ -w "$t" ]; then
            ${pkgs.runtimeShell} "$cache/osc.sh" > "$t" 2>/dev/null || true
          fi
        done
      '';
      gtkImport = pkgs.writeText "gtk.css" ''
        @import url("file://${cacheDir}/gtk.css");
      '';
    in
    {
      options.theme.reload = lib.mkOption {
        type = lib.types.lines;
        default = "";
        description = "Shell snippets run by theme-apply after a live reload (tmux, ...).";
      };

      options.theme.templates = lib.mkOption {
        default = { };
        description = "Color templates rendered by matugen into ~/.cache/theme.";
        type = lib.types.attrsOf (
          lib.types.submodule {
            options = {
              out = lib.mkOption {
                type = lib.types.str;
                description = "File name inside ~/.cache/theme.";
              };
              text = lib.mkOption {
                type = lib.types.functionTo lib.types.str;
                description = "Function from a base16-style color set to the file contents.";
              };
            };
          }
        );
      };

      config = {
        environment.systemPackages = [ themeApply ];

        # Before sway reads its config: make sure every file exists (Stylix colors, so the
        # first login works before any wallpaper has been picked), then re-render from the
        # remembered wallpaper if the templates changed since (e.g. after a rebuild), so a login
        # never starts with stale or fallback colors next to the real wallpaper.
        programs.sway.extraSessionCommands = ''
          mkdir -p "${cacheDir}"
          ${lib.concatMapStringsSep "\n" (
            n:
            ''[ -e "${cacheDir}/${templates.${n}.out}" ] || ${pkgs.coreutils}/bin/install -m 644 ${fallbackFile n} "${cacheDir}/${templates.${n}.out}"''
          ) names}
          [ -e "${cacheDir}/wallpaper.conf" ] || : > "${cacheDir}/wallpaper.conf"
          ${themeApply}/bin/theme-apply --if-stale --no-reload || true
        '';

        theme.templates.osc = {
          out = "osc.sh";
          text = oscScript;
        };

        # GTK3/GTK4 (libadwaita, adw-gtk3): Stylix writes gtk.css as a read-only file with fixed
        # colors. Replace it with an import of the runtime file. Windows opened after a wallpaper
        # change pick the new colors up; already open GTK windows keep theirs until reopened.
        theme.templates.gtk = {
          out = "gtk.css";
          text = c: ''
            @define-color accent_color #${c.base0D};
            @define-color accent_bg_color #${c.base0D};
            @define-color accent_fg_color #${c.base00};
            @define-color destructive_color #${c.base08};
            @define-color destructive_bg_color #${c.base08};
            @define-color destructive_fg_color #${c.base00};
            @define-color success_color #${c.base0B};
            @define-color success_bg_color #${c.base0B};
            @define-color success_fg_color #${c.base00};
            @define-color warning_color #${c.base0A};
            @define-color warning_bg_color #${c.base0A};
            @define-color warning_fg_color #${c.base00};
            @define-color error_color #${c.base08};
            @define-color error_bg_color #${c.base08};
            @define-color error_fg_color #${c.base00};
            @define-color window_bg_color #${c.base00};
            @define-color window_fg_color #${c.base05};
            @define-color view_bg_color #${c.base00};
            @define-color view_fg_color #${c.base05};
            @define-color headerbar_bg_color #${c.base01};
            @define-color headerbar_fg_color #${c.base05};
            @define-color headerbar_border_color #${c.base02};
            @define-color headerbar_backdrop_color #${c.base00};
            @define-color card_bg_color #${c.base01};
            @define-color card_fg_color #${c.base05};
            @define-color dialog_bg_color #${c.base01};
            @define-color dialog_fg_color #${c.base05};
            @define-color popover_bg_color #${c.base01};
            @define-color popover_fg_color #${c.base05};
            @define-color sidebar_bg_color #${c.base01};
            @define-color sidebar_fg_color #${c.base05};
            @define-color sidebar_backdrop_color #${c.base00};
            @define-color sidebar_border_color #${c.base02};
            @define-color secondary_sidebar_bg_color #${c.base00};
            @define-color secondary_sidebar_fg_color #${c.base05};
            @define-color thumbnail_bg_color #${c.base01};
            @define-color thumbnail_fg_color #${c.base05};
          '';
        };

        home-manager.users.${vars.username}.xdg.configFile = {
          "gtk-3.0/gtk.css".source = lib.mkForce gtkImport;
          "gtk-4.0/gtk.css".source = lib.mkForce gtkImport;
        };

        theme.templates.sway-client = {
          out = "sway-client.conf";
          text = c: ''
            client.focused          #${c.base0D} #${c.base02} #${c.base05} #${c.base0D} #${c.base0D}
            client.focused_inactive #${c.base03} #${c.base01} #${c.base04} #${c.base03} #${c.base03}
            client.unfocused        #${c.base00} #${c.base00} #${c.base04} #${c.base00} #${c.base00}
            client.urgent           #${c.base08} #${c.base08} #${c.base05} #${c.base08} #${c.base08}
          '';
        };

        environment.etc."sway/config.d/06-theme.conf".text = ''
          include ${cacheDir}/sway-client.conf
          # After a rebuild + `swaymsg reload`: re-render once if the templates changed.
          exec_always ${themeApply}/bin/theme-apply --if-stale
        '';
      };
    };
}
