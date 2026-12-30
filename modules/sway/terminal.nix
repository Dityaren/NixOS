{ self, ... }:
{
  flake.nixosModules.sway-terminal =
    {
      config,
      lib,
      pkgs,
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

      environment.systemPackages = [ pkgs.kitty ];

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

      theme.templates.kitty = {
        out = "kitty.conf";

        text = c: ''
          font_family ${font.monospace.name}
          font_size ${toString font.sizes.terminal}

          window_padding_width 0
          background_opacity ${toString config.stylix.opacity.terminal}

          foreground #${c.base05}
          background #${c.base00}

          color0 #${c.base00}
          color1 #${c.base08}
          color2 #${c.base0B}
          color3 #${c.base0A}
          color4 #${c.base0D}
          color5 #${c.base0E}
          color6 #${c.base0C}
          color7 #${c.base05}

          color8 #${c.base03}
          color9 #${c.base08}
          color10 #${c.base0B}
          color11 #${c.base0A}
          color12 #${c.base0D}
          color13 #${c.base0E}
          color14 #${c.base0C}
          color15 #${c.base07}

          cursor #${c.base05}
          selection_foreground #${c.base00}
          selection_background #${c.base0D}

          enable_audio_bell no
          confirm_os_window_close 0
        '';
      };

      environment.etc."sway/config.d/10-terminal.conf".text = ''
        set $term ${pkgs.kitty}/bin/kitty --config ${cache}/kitty.conf
        bindsym $mod+t exec $term
      '';
    };
}
