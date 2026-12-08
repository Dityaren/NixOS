{ ... }:
{
  flake.nixosModules.sway-terminal =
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
      environment.systemPackages = [ pkgs.foot ];

      # The whole foot config is the runtime template (no include), and the colors are given
      # for both color themes so foot looks the same whichever one it picks.
      theme.templates.foot = {
        out = "foot.ini";
        text =
          c:
          let
            colors = ''
              alpha=${toString config.stylix.opacity.terminal}
              foreground=${c.base05}
              background=${c.base00}
              regular0=${c.base00}
              regular1=${c.base08}
              regular2=${c.base0B}
              regular3=${c.base0A}
              regular4=${c.base0D}
              regular5=${c.base0E}
              regular6=${c.base0C}
              regular7=${c.base05}
              bright0=${c.base03}
              bright1=${c.base08}
              bright2=${c.base0B}
              bright3=${c.base0A}
              bright4=${c.base0D}
              bright5=${c.base0E}
              bright6=${c.base0C}
              bright7=${c.base07}
            '';
          in
          ''
            [main]
            font=${font.monospace.name}:size=${toString font.sizes.terminal}
            pad=8x8

            [colors-dark]
            ${colors}
            [colors-light]
            ${colors}
          '';
      };

      # No foot server: a server loads its colors once, a plain `foot` reads them on every start.
      environment.etc."sway/config.d/10-terminal.conf".text = ''
        set $term ${pkgs.foot}/bin/foot --config=${cache}/foot.ini
        bindsym $mod+t exec $term
      '';
    };
}
