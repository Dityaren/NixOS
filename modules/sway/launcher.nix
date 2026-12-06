{ ... }:
{
  flake.nixosModules.sway-launcher =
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
      environment.systemPackages = [ pkgs.fuzzel ];

      theme.templates.fuzzel = {
        out = "fuzzel.ini";
        text = c: ''
          [colors]
          background=${c.base00}f2
          text=${c.base05}ff
          match=${c.base0D}ff
          selection=${c.base02}ff
          selection-text=${c.base05}ff
          selection-match=${c.base0D}ff
          border=${c.base0D}ff
        '';
      };

      environment.etc."fuzzel/fuzzel.ini".text = ''
        [main]
        include=${cache}/fuzzel.ini
        anchor = bottom
        font=${font.monospace.name}:size=${toString font.sizes.popups}
        terminal=${pkgs.foot}/bin/foot --config=/etc/foot/foot.ini -e
        icons-enabled=true
        prompt="> "
        width=40
        lines=10
        x-margin = 0
        y-margin = 0

        [border]
        width=0
        radius=0
      '';

      environment.etc."sway/config.d/30-launcher.conf".text = ''
        bindsym $mod+d exec ${pkgs.fuzzel}/bin/fuzzel --config /etc/fuzzel/fuzzel.ini
      '';
    };
}
