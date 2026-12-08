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
          background-color=#${c.base00}
          text-color=#${c.base05}
          border-color=#${c.base0D}

          [urgency=high]
          border-color=#${c.base08}
        '';
      };

      environment.etc."mako/config".text = ''
        include=${cache}/mako
        font=${font.monospace.name} ${toString font.sizes.popups}
        border-size=2
        border-radius=0
        padding=8
        width=320
        default-timeout=5000

        [urgency=high]
        default-timeout=0

        [mode=do-not-disturb]
        invisible=1
      '';

      environment.etc."sway/config.d/20-notifications.conf".text = ''
        exec ${pkgs.mako}/bin/mako --config /etc/mako/config
      '';
    };
}
