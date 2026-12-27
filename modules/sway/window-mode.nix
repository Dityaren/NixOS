{ self, ... }:
{
  flake.nixosModules.sway-window-mode =
    { pkgs, ... }:
    let
      swaymsg = "${pkgs.swayfx}/bin/swaymsg";

      windowMode = pkgs.writeShellScriptBin "window-mode" ''
        state="''${XDG_STATE_HOME:-$HOME/.local/state}/sway-window-mode"
        mkdir -p "$(dirname "$state")"
        [ -e "$state" ] || echo clean > "$state"

        if [ "$1" = toggle ]; then
          if [ "$(cat "$state")" = window ]; then echo clean > "$state"; else echo window > "$state"; fi
          toggled=1
        fi

        if [ "$(cat "$state")" = window ]; then b="normal 1"; label="Window mode"; text="title bars on"
        else b="pixel 1"; label="Clean mode"; text="title bars off"; fi

        ${swaymsg} "default_border $b; default_floating_border $b; [tiling] border $b; [floating] border $b" >/dev/null
        [ -z "$toggled" ] || ${pkgs.libnotify}/bin/notify-send -a osd -u low -t 1500 "$label" "$text"
      '';
    in
    {
      key = "dotfiles#sway-window-mode";
      imports = [ self.nixosModules.sway-core ];
      environment.systemPackages = [ windowMode ];

      environment.etc."sway/config.d/65-window-mode.conf".text = ''
        titlebar_padding 8 3
        exec_always ${windowMode}/bin/window-mode apply
        bindsym $mod+F10 exec ${windowMode}/bin/window-mode toggle
      '';
    };
}
