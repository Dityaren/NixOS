{ self, ... }:
{
  flake.nixosModules.sway-terminal =
    {
      config,
      lib,
      pkgs,
      vars,
      ...
    }:
    let
      font = config.stylix.fonts;
      cache = config.theme.dir;
      ansi = c: [
        c.base00
        c.base08
        c.base0B
        c.base0A
        c.base0D
        c.base0E
        c.base0C
        c.base05
        c.base03
        c.base08
        c.base0B
        c.base0A
        c.base0D
        c.base0E
        c.base0C
        c.base07
      ];

      oscScript =
        c:
        lib.concatStringsSep "\n" (
          [
            "printf '\\033]10;#${c.base05}\\033\\\\'"
            "printf '\\033]11;#${c.base00}\\033\\\\'"
            "printf '\\033]12;#${c.base05}\\033\\\\'"
          ]
          ++ lib.imap0 (i: col: "printf '\\033]4;${toString i};#${col}\\033\\\\'") (ansi c)
        )
        + "\n";

    in
    {
      key = "dotfiles#sway-terminal";
      imports = [ self.nixosModules.sway-core ];
      environment.systemPackages = [ pkgs.foot ];

      theme.templates.osc = {
        out = "osc.sh";
        text = oscScript;
      };

      theme.reload = ''
        for t in /dev/pts/[0-9]*; do
          if [ -w "$t" ]; then
            ${pkgs.runtimeShell} "${cache}/osc.sh" > "$t" 2>/dev/null || true
          fi
        done
      '';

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

      environment.etc."sway/config.d/10-terminal.conf".text = ''
        set $term ${pkgs.foot}/bin/foot --config=${cache}/foot.ini
        bindsym $mod+t exec $term
      '';
    };
}
