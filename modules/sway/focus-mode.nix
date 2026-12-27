{ self, ... }:
{
  flake.nixosModules.sway-focus-mode =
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
    in
    {
      key = "dotfiles#sway-focus-mode";
      imports = with self.nixosModules; [ sway-core sway-notifications ];

      environment.systemPackages = [ focusMode ];

      environment.etc."sway/config.d/45-focus-mode.conf".text = ''
        bindsym $mod+F12 exec focus-mode
      '';
    };
}
