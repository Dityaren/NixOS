{ ... }:
{
  flake.nixosModules.sway-notifications =
    {
      config,
      pkgs,
      vars,
      ...
    }:
    let
      font = config.stylix.fonts;
      cache = "/home/${vars.username}/.cache/theme";
    in
    {
      environment.systemPackages = [
        pkgs.mako
        pkgs.libnotify
      ];

      theme.templates.mako = {
        out = "mako";
        text = c: ''
          background-color=#${c.base00}d9
          text-color=#${c.base05}
          border-color=#${c.base0D}
          progress-color=over #${c.base0D}66

          [urgency=high]
          border-color=#${c.base08}
          progress-color=over #${c.base08}66
        '';
      };

      environment.etc."mako/config".text = ''
        include=${cache}/mako
        font=${font.monospace.name} ${toString font.sizes.popups}
        anchor=top-right
        margin=12
        padding=12
        border-size=2
        border-radius=0
        width=380
        max-icon-size=40
        icons=1
        markup=1
        format=<b>%s</b>\n%b
        default-timeout=5000
        max-visible=5
        sort=-time
        group-by=app-name

        [urgency=low]
        default-timeout=3000

        [urgency=high]
        default-timeout=0

        [app-name=osd]
        anchor=bottom-center
        margin=0,0,48,0
        width=300
        default-timeout=1500
        format=<b>%s</b>   %b

        [mode=do-not-disturb]
        invisible=1
      '';

      environment.etc."sway/config.d/20-notifications.conf".text = ''
        exec ${pkgs.mako}/bin/mako --config /etc/mako/config
      '';
    };
}
