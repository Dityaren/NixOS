{ ... }:
{
  flake.nixosModules.sway-rules =
    { ... }:
    let
      float = w: h: "floating enable, resize set ${w} ${h}, move position center";
      both = match: action: ''
        for_window [app_id="${match}"] ${action}
        for_window [class="${match}"] ${action}
      '';
    in
    {
      environment.etc."sway/config.d/70-rules.conf".text =
        both "(?i)^net\\.lutris\\.lutris$" (float "1100" "700")
        + both "(?i)^lutris$" (float "1100" "700")
        + both "(?i)^moe\\.launcher\\..*" (float "900" "600")
        + both "(?i)^pavucontrol$" (float "800" "500")
        + both "(?i)^(blueman-manager|\\.blueman-manager-wrapped)$" (float "600" "450")
        + both "(?i)^nm-connection-editor$" (float "700" "500")
        + both "(?i)^org\\.gnome\\.nautilus$" (float "1000" "650")
        + both "(?i)^org\\.gnome\\.loupe$" (float "900" "650")
        + ''
          for_window [window_role="(pop-up|dialog|task_dialog|bubble)"] floating enable, move position center
          for_window [title="(?i)picture-in-picture"] floating enable, sticky enable
        '';
    };
}
