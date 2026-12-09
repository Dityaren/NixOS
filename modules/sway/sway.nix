{ self, ... }:
{
  flake.nixosModules.sway =
    { pkgs, ... }:
    let
      focusMode = pkgs.writeShellScriptBin "focus-mode" ''
        makoctl=${pkgs.mako}/bin/makoctl
        if $makoctl mode | grep -qx do-not-disturb; then
          $makoctl mode -r do-not-disturb
          ${pkgs.procps}/bin/pkill -USR1 -x '\.?waybar(-wrapped)?'
          ${pkgs.libnotify}/bin/notify-send "Focus mode" "Off"
        else
          ${pkgs.libnotify}/bin/notify-send "Focus mode" "On - notifications paused"
          sleep 2
          $makoctl mode -a do-not-disturb
          ${pkgs.procps}/bin/pkill -USR1 -x '\.?waybar(-wrapped)?'
        fi
      '';

      pomodoro = pkgs.writeShellScriptBin "pomodoro" ''
        work=''${1:-25}
        rest=''${2:-5}
        while true; do
          ${pkgs.libnotify}/bin/notify-send "Focus" "$work minutes. Go."
          sleep $((work * 60))
          ${pkgs.libnotify}/bin/notify-send -u critical "Break" "$rest minutes. Stand up, drink water."
          sleep $((rest * 60))
        done
      '';

      clipPick = pkgs.writeShellScriptBin "clip-pick" ''
        ${pkgs.cliphist}/bin/cliphist list \
          | launcher -dmenu -i -p "> " \
          | ${pkgs.cliphist}/bin/cliphist decode \
          | ${pkgs.wl-clipboard}/bin/wl-copy
      '';

      osd = pkgs.writeShellScriptBin "osd" ''
        wpctl=${pkgs.wireplumber}/bin/wpctl
        brightnessctl=${pkgs.brightnessctl}/bin/brightnessctl

        show() {
          ${pkgs.libnotify}/bin/notify-send -a osd -u low -t 1500 \
            -h string:x-canonical-private-synchronous:osd \
            -h int:value:"$2" "$1" "$3"
        }

        case "$1" in
          volume)
            case "$2" in
              up) $wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 3%+ ;;
              down) $wpctl set-volume @DEFAULT_AUDIO_SINK@ 3%- ;;
              mute) $wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
            esac
            out=$($wpctl get-volume @DEFAULT_AUDIO_SINK@)
            vol=$(echo "$out" | ${pkgs.gawk}/bin/awk '{printf "%d", $2 * 100}')
            case "$out" in
              *MUTED*) show "  Volume" 0 "muted" ;;
              *) show "  Volume" "$vol" "$vol%" ;;
            esac
            ;;
          brightness)
            case "$2" in
              up) $brightnessctl -q set +5% ;;
              down) $brightnessctl -q set 5%- ;;
            esac
            pct=$($brightnessctl -m | ${pkgs.coreutils}/bin/cut -d, -f4 | ${pkgs.coreutils}/bin/tr -d %)
            show "  Brightness" "$pct" "$pct%"
            ;;
        esac
      '';

      swayConfig = pkgs.writeText "sway-config" ''
        set $mod Mod4

        include /etc/sway/config.d/*

        set $ws1 "1"
        set $ws2 "2"
        set $ws3 "3"
        set $ws4 "4"
        set $ws5 "5"
        set $ws6 "6"
        set $ws7 "7"
        set $ws8 "8"
        set $ws9 "9"

        font pango:monospace 10
        floating_modifier $mod

        default_border pixel 2
        default_floating_border pixel 2
        hide_edge_borders smart
        focus_follows_mouse no
        workspace_auto_back_and_forth false

        assign [app_id="(?i)discord"] $ws5
        assign [class="(?i)discord"] $ws5

        bindsym $mod+Shift+space floating toggle
        bindsym $mod+q kill
        bindsym $mod+Shift+r reload
        bindsym $mod+Shift+e exec swaynag -t warning -m 'Exit sway?' -B 'Yes' 'swaymsg exit'

        bindsym $mod+c exec clip-pick
        exec wl-paste --watch cliphist store

        bindsym $mod+F12 exec focus-mode
        bindsym $mod+p exec $term -a pomodoro pomodoro
        for_window [app_id="pomodoro"] floating enable, resize set 420 180, move position center

        bindsym $mod+h focus left
        bindsym $mod+j focus down
        bindsym $mod+k focus up
        bindsym $mod+l focus right
        bindsym $mod+Left focus left
        bindsym $mod+Down focus down
        bindsym $mod+Up focus up
        bindsym $mod+Right focus right

        bindsym $mod+Shift+h move left
        bindsym $mod+Shift+j move down
        bindsym $mod+Shift+k move up
        bindsym $mod+Shift+l move right

        bindsym $mod+b splith
        bindsym $mod+v splitv
        bindsym $mod+f fullscreen toggle
        bindsym $mod+s layout stacking
        bindsym $mod+w layout tabbed
        bindsym $mod+e layout toggle split

        bindsym $mod+1 workspace number $ws1
        bindsym $mod+2 workspace number $ws2
        bindsym $mod+3 workspace number $ws3
        bindsym $mod+4 workspace number $ws4
        bindsym $mod+5 workspace number $ws5
        bindsym $mod+6 workspace number $ws6
        bindsym $mod+7 workspace number $ws7
        bindsym $mod+8 workspace number $ws8
        bindsym $mod+9 workspace number $ws9

        bindsym $mod+Shift+1 move container to workspace number $ws1
        bindsym $mod+Shift+2 move container to workspace number $ws2
        bindsym $mod+Shift+3 move container to workspace number $ws3
        bindsym $mod+Shift+4 move container to workspace number $ws4
        bindsym $mod+Shift+5 move container to workspace number $ws5
        bindsym $mod+Shift+6 move container to workspace number $ws6
        bindsym $mod+Shift+7 move container to workspace number $ws7
        bindsym $mod+Shift+8 move container to workspace number $ws8
        bindsym $mod+Shift+9 move container to workspace number $ws9

        bindsym $mod+bracketleft workspace prev
        bindsym $mod+bracketright workspace next

        mode "resize" {
          bindsym h resize shrink width 40 px or 4 ppt
          bindsym j resize grow height 40 px or 4 ppt
          bindsym k resize shrink height 40 px or 4 ppt
          bindsym l resize grow width 40 px or 4 ppt
          bindsym Return mode "default"
          bindsym Escape mode "default"
        }
        bindsym $mod+r mode "resize"

        bindsym --locked XF86AudioRaiseVolume exec osd volume up
        bindsym --locked XF86AudioLowerVolume exec osd volume down
        bindsym --locked XF86AudioMute exec osd volume mute
        bindsym --locked XF86MonBrightnessUp exec osd brightness up
        bindsym --locked XF86MonBrightnessDown exec osd brightness down
      '';
    in
    {
      imports = with self.nixosModules; [
        sway-theme
        sway-wallpaper
        sway-terminal
        sway-notifications
        sway-bar
        sway-tray
        sway-screenshot
        sway-launcher
        sway-effects
        sway-rules
        sway-window-mode
        sway-lock-idle
      ];

      programs.sway = {
        enable = true;
        package = pkgs.swayfx;
        wrapperFeatures.gtk = true;
        extraOptions = [
          "--config"
          "${swayConfig}"
        ];
        extraPackages = with pkgs; [
          wl-clipboard
          cliphist
          brightnessctl
          wireplumber
          focusMode
          pomodoro
          clipPick
          osd
        ];
      };

      environment.sessionVariables.NIXOS_OZONE_WL = "1";
    };
}
