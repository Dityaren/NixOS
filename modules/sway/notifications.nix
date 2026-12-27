{ self, ... }:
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
      cache = config.theme.dir;
    in
    {
      key = "dotfiles#sway-notifications";
      imports = [ self.nixosModules.sway-core ];
      environment.systemPackages = [
        pkgs.mako
        pkgs.libnotify
      ];

      theme.reload = ''
        ${pkgs.mako}/bin/makoctl reload >/dev/null 2>&1 || true
      '';

      theme.templates.mako = {
        out = "mako";
        text = c: ''
          background-color=#${c.base00}d9
          text-color=#${c.base05}
          border-color=#${c.base0D}

          [urgency=high]
          border-color=#${c.base08}
        '';
      };

      environment.etc."mako/config".text = ''
        include=${cache}/mako
        font=${font.monospace.name} ${toString (font.sizes.popups - 1)}
        anchor=top-right
        margin=6
        padding=6,8
        border-size=1
        border-radius=0
        width=260
        height=80
        icons=0
        markup=1
        format=%s\n%b
        default-timeout=4000
        max-visible=3
        sort=-time
        group-by=app-name

        [urgency=low]
        default-timeout=3000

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
