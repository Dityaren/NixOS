{ self, ... }:
{
  flake.nixosModules.sway-pomodoro =
    { pkgs, ... }:
    let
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
    in
    {
      key = "dotfiles#sway-pomodoro";
      imports = with self.nixosModules; [ sway-core sway-terminal sway-notifications ];

      environment.systemPackages = [ pomodoro ];

      environment.etc."sway/config.d/45-pomodoro.conf".text = ''
        bindsym $mod+p exec $term -a pomodoro pomodoro
        for_window [app_id="pomodoro"] floating enable, resize set 420 180, move position center
      '';
    };
}
