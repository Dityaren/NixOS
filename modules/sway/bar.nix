{ self, ... }:
{
  flake.nixosModules.sway-bar =
    {
      config,
      pkgs,
      ...
    }:
    let
      font = config.stylix.fonts;
      wpctl = "${pkgs.wireplumber}/bin/wpctl";

      waybarConfig = {
        layer = "top";
        position = "top";
        height = 20;
        spacing = 0;
        # smaller than the contents, so waybar shrinks to fit and centres itself
        width = 2;

        modules-left = [
          "sway/workspaces"
          "sway/mode"
        ];
        modules-right = [
          "tray"
          "wireplumber"
          "battery"
          "clock"
        ];

        "sway/workspaces" = {
          disable-scroll = true;
          format = "{name}";
        };

        tray = {
          spacing = 6;
          icon-size = 14;
        };

        wireplumber = {
          format = "{icon} {volume}%";
          format-icons.default = [ "󰕿" "󰖀" "󰕾" ];
          format-muted = "󰖁";
          scroll-step = 3;
          on-click = "${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle";
        };

        battery = {
          states = {
            warning = 30;
            critical = 15;
          };
          format = "{icon} {capacity}%";
          format-icons = [ "󰁺" "󰁼" "󰁾" "󰂀" "󰁹" ];
          format-charging = "󰂄 {capacity}%";
          format-plugged = "󰚥 {capacity}%";
          tooltip-format = "{timeTo}";
        };

        clock = {
          format = "󰥔 {:%H:%M}";
          tooltip-format = "<tt><small>{:%Y.%m.%d}\n{calendar}</small></tt>";
        };
      };
    in
    {
      key = "dotfiles#sway-bar";
      imports = [ self.nixosModules.sway-core ];
      environment.systemPackages = [ pkgs.waybar ];

      theme.templates.waybar = {
        out = "waybar.css";
        text = c: ''
          @define-color bg #${c.base00};
          @define-color surface #${c.base02};
          @define-color fg #${c.base05};
          @define-color dim #${c.base04};
          @define-color accent #${c.base0D};
          @define-color warn #${c.base0A};
          @define-color urgent #${c.base08};

          * {
            font-family: "${font.monospace.name}";
            font-size: ${toString (font.sizes.desktop - 1)}pt;
            border: none;
            border-radius: 0;
            min-height: 0;
            padding: 0;
            margin: 0;
            transition: none;
            animation: none;
          }

          window#waybar { background: alpha(shade(@accent, 0.25), 0.75); color: @fg; }

          .modules-right { border-left: 1px solid alpha(@fg, 0.2); }

          #workspaces button { padding: 0 5px; color: @dim; background: transparent; }
          #workspaces button + button { border-left: 1px solid alpha(@fg, 0.2); }
          #workspaces button.focused { color: @fg; box-shadow: inset 0 -2px @accent; }
          #workspaces button.urgent { color: @urgent; }

          #mode, #tray, #wireplumber, #battery, #clock { padding: 0 6px; }

          /* thin | separators; the tray one vanishes with an empty tray */
          #tray { border-right: 1px solid alpha(@fg, 0.2); }
          #battery, #clock { border-left: 1px solid alpha(@fg, 0.2); }
          #tray, #battery, #clock { margin: 1px 0; }
          #mode { color: @warn; }
          #wireplumber.muted { color: @dim; }
          #battery.warning { color: @warn; }
          #battery.critical:not(.charging) { color: @urgent; }

          tooltip { background: @bg; border: 1px solid @accent; }
          tooltip label { color: @fg; padding: 4px; }
        '';
      };

      environment.etc."waybar/config.jsonc".text = builtins.toJSON waybarConfig;

      theme.reload = ''
        ${pkgs.procps}/bin/pkill -USR2 -x '\.?waybar(-wrapped)?' || true
      '';

      environment.etc."sway/config.d/20-bar.conf".text = ''
        exec ${pkgs.waybar}/bin/waybar -c /etc/waybar/config.jsonc -s ${config.theme.dir}/waybar.css
      '';
    };
}
