{ self, ... }:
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
      cache = config.theme.dir;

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
          font: "${font.monospace.name} ${toString font.sizes.applications}";
        }

        window {
          location: south;
          anchor: south;
          width: 470px;
          background-color: @bg;
          border: 0;
          border-radius: 14px;
        }

        mainbox {
          padding: 6px;
          spacing: 4px;
          children: [ inputbar, listview ];
        }

        inputbar {
          children: [ prompt, entry ];
          spacing: 0;
          padding: 0 0 2px 0;
          border: 0 0 0 0;
          border-color: @dim;
        }

        prompt {
          text-color: @accent;
        }

        entry {
          placeholder: "SEARCH_APPLICATION";
        }

        listview {
          lines: 6;
          columns: 1;
          fixed-height: false;
          scrollbar: false;
          spacing: 0;
        }

        element {
          padding: 1px 4px;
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
      key = "dotfiles#sway-launcher";
      imports = [
        self.nixosModules.sway-core
        self.nixosModules.sway-terminal
      ];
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
          show-icons: true;
          drun-display-format: "{name}";
          display-drun: "> ";
          display-run: "> ";
          display-window: "> ";
          terminal: "${pkgs.kitty}/bin/kitty --config ${cache}/kitty.conf";
        }
      '';

      environment.etc."sway/config.d/30-launcher.conf".text = ''
        bindsym $mod+d exec ${launcher}/bin/launcher -show drun
        bindsym $mod+Tab exec ${launcher}/bin/launcher -show window
      '';
    };
}
