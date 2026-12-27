{ self, ... }:
{
  # Volume / brightness indicator: a thin wob bar, no text, no notification.
  flake.nixosModules.sway-osd =
    { config, pkgs, ... }:
    let
      fifo = "\"$XDG_RUNTIME_DIR/wob.fifo\"";

      daemon = pkgs.writeShellScript "osd-daemon" ''
        [ -p ${fifo} ] || ${pkgs.coreutils}/bin/mkfifo ${fifo}
        exec 3<>${fifo}
        # theme-apply kills wob to pick up new colours; this starts it again.
        while true; do
          ${pkgs.wob}/bin/wob -c ${config.theme.dir}/wob.ini <&3
          sleep 0.5
        done
      '';

      osd = pkgs.writeShellScriptBin "osd" ''
        wpctl=${pkgs.wireplumber}/bin/wpctl
        brightnessctl=${pkgs.brightnessctl}/bin/brightnessctl
        # read-write open never blocks, even if the daemon is not running
        show() { [ -p ${fifo} ] && echo "$@" 1<>${fifo}; }

        case "$1 $2" in
          "volume up") $wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 3%+ ;;
          "volume down") $wpctl set-volume @DEFAULT_AUDIO_SINK@ 3%- ;;
          "volume mute") $wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
          "brightness up") $brightnessctl -q set +5% ;;
          "brightness down") $brightnessctl -q set 5%- ;;
        esac

        case "$1" in
          volume)
            out=$($wpctl get-volume @DEFAULT_AUDIO_SINK@)
            vol=$(echo "$out" | ${pkgs.gawk}/bin/awk '{printf "%d", $2 * 100}')
            case "$out" in
              *MUTED*) show "$vol muted" ;;
              *) show "$vol" ;;
            esac
            ;;
          brightness)
            show "$($brightnessctl -m | ${pkgs.coreutils}/bin/cut -d, -f4 | ${pkgs.coreutils}/bin/tr -d %)"
            ;;
        esac
      '';
    in
    {
      key = "dotfiles#sway-osd";
      imports = [ self.nixosModules.sway-core ];

      environment.systemPackages = [ osd ];

      theme.templates.wob = {
        out = "wob.ini";
        text = c: ''
          width = 180
          height = 6
          anchor = bottom center
          margin = 32
          border_size = 0
          border_offset = 0
          bar_padding = 0
          timeout = 900
          background_color = ${c.base02}cc
          bar_color = ${c.base05}ff

          [style.muted]
          bar_color = ${c.base03}ff
        '';
      };

      theme.reload = ''
        ${pkgs.procps}/bin/pkill -x wob || true
      '';

      environment.etc."sway/config.d/55-osd.conf".text = ''
        exec ${daemon}
        bindsym --locked XF86AudioRaiseVolume exec ${osd}/bin/osd volume up
        bindsym --locked XF86AudioLowerVolume exec ${osd}/bin/osd volume down
        bindsym --locked XF86AudioMute exec ${osd}/bin/osd volume mute
        bindsym --locked XF86MonBrightnessUp exec ${osd}/bin/osd brightness up
        bindsym --locked XF86MonBrightnessDown exec ${osd}/bin/osd brightness down
      '';
    };
}
