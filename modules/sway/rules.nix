{ ... }:
{
  flake.nixosModules.sway-rules =
    { ... }:
    {
      environment.etc."sway/config.d/70-rules.conf".text = ''
        for_window [app_id="(?i)net\.lutris\.lutris"] floating enable, resize set 1100 700, move position center
        for_window [class="(?i)^lutris$"] floating enable, resize set 1100 700, move position center
        for_window [app_id="(?i)^moe\.launcher\..*"] floating enable, resize set 900 600, move position center
        for_window [app_id="(?i)pavucontrol"] floating enable, resize set 800 500, move position center
        for_window [app_id="(?i)blueman-manager|\.blueman-manager-wrapped"] floating enable, resize set 600 450, move position center
        for_window [app_id="(?i)nm-connection-editor"] floating enable, resize set 700 500, move position center
        for_window [app_id="(?i)org\.gnome\.nautilus"] floating enable, resize set 1000 650, move position center
        for_window [app_id="(?i)org\.gnome\.loupe"] floating enable, resize set 900 650, move position center
        for_window [window_role="(pop-up|dialog|task_dialog|bubble)"] floating enable, move position center
        for_window [title="(?i)picture-in-picture"] floating enable, sticky enable
      '';
    };
}
