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

      theme = c: ''
        * {
          bg: #${c.base00}d9;
          bg-solid: #${c.base00};
          fg: #${c.base05};
          dim: #${c.base04};
          accent: #${c.base0D};
          urgent: #${c.base08};

          background-color: transparent;
          text-color: @fg;
          font: "${font.monospace.name} ${toString font.sizes.terminal}";
        }

        window {
          location: center;
          width: 50%;
          background-color: @bg;
          border: 2px;
          border-color: @accent;
          border-radius: 0;
        }

        mainbox {
          padding: 8px;
          spacing: 8px;
          children: [ inputbar, listview ];
        }

        inputbar {
          children: [ prompt, entry ];
          spacing: 0;
          padding: 0 0 8px 0;
          border: 0 0 1px 0;
          border-color: @dim;
        }

        prompt {
          text-color: @accent;
        }

        entry {
          placeholder: "";
        }

        listview {
          lines: 10;
          columns: 1;
          fixed-height: false;
          scrollbar: false;
          spacing: 0;
        }

        element {
          padding: 2px 4px;
          border-radius: 0;
        }

        element selected.normal, element selected.active {
          background-color: @accent;
          text-color: @bg-solid;
        }

        element selected.urgent {
          background-color: @urgent;
          text-color: @bg-solid;
        }

        element-text {
          background-color: transparent;
          text-color: inherit;
        }

        element-icon {
          background-color: transparent;
        }
      '';

      fallbackTheme = pkgs.writeText "rofi-fallback.rasi" (theme config.lib.stylix.colors);

      launcher = pkgs.writeShellScriptBin "launcher" ''
        theme=${cache}/rofi.rasi
        [ -r "$theme" ] || theme=${fallbackTheme}
        exec ${pkgs.rofi}/bin/rofi -config /etc/rofi/config.rasi -theme "$theme" "$@"
      '';
    in
    {
      environment.systemPackages = [
        pkgs.rofi
        launcher
      ];

      theme.templates.rofi = {
        out = "rofi.rasi";
        text = theme;
      };

      environment.etc."rofi/config.rasi".text = ''
        configuration {
          modi: "drun,run,window";
          show-icons: false;
          drun-display-format: "{name}";
          display-drun: "> ";
          display-run: "> ";
          display-window: "> ";
          terminal: "${pkgs.foot}/bin/foot --config=${cache}/foot.ini";
        }
      '';

      environment.etc."sway/config.d/30-launcher.conf".text = ''
        bindsym $mod+d exec ${launcher}/bin/launcher -show drun
        bindsym $mod+Tab exec ${launcher}/bin/launcher -show window
      '';
    };
}
