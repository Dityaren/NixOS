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
      pkill = "${pkgs.procps}/bin/pkill";

      waybarConfig = {
        layer = "top";
        position = "bottom";
        height = 36;
        spacing = 0;

        modules-center = [
          "sway/workspaces"
          "sway/mode"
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
          spacing = 8;
          icon-size = 15;
        };

        wireplumber = {
          format = "{icon} {volume}%";
          format-icons.default = [
            "󰕿"
            "󰖀"
            "󰕾"
          ];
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
          format-icons = [
            "󰁺"
            "󰁼"
            "󰁾"
            "󰂀"
            "󰁹"
          ];
          format-charging = "󰂄 {capacity}%";
          format-plugged = "󰚥 {capacity}%";
          tooltip-format = "{timeTo}";
        };

        clock = {
          format = "󰥔 {:%H:%M}";
          format-alt = "󰃭 {:%a, %d %b %Y}";
          tooltip-format = "<tt><small>{:%A, %d %B %Y}\n{:%H:%M:%S}</small></tt>";
          on-click = "${pkill} -USR1 -x '\\.?waybar(-wrapped)?'";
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
          @define-color surface #${c.base01};
          @define-color surface-hover #${c.base02};
          @define-color border #${c.base03};
          @define-color fg #${c.base05};
          @define-color dim #${c.base04};
          @define-color accent #${c.base0D};
          @define-color accent-hover #${c.base0C};
          @define-color warn #${c.base0A};
          @define-color urgent #${c.base08};
          @define-color success #${c.base0B};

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

          window#waybar {
            background: transparent;
            color: @fg;
          }

          .modules-center {
            background: alpha(@bg, 0.94);
            border: 0px solid alpha(@border, 0.85);
            border-radius: 14px;
            margin-top: 3px;
            margin-bottom: 3px;
            padding: 0 10px;
          }

          #workspaces {
            padding: 0 4px;
          }

          #workspaces button {
            min-width: 24px;
            padding: 0 7px;
            margin: 5px 2px;
            color: @dim;
            background: transparent;
            border-radius: 8px;
          }

          #workspaces button:hover {
            color: @fg;
            background: @surface-hover;
          }

          #workspaces button.focused {
            color: @bg;
            background: @accent;
          }

          #workspaces button.urgent {
            color: @urgent;
            background: alpha(@urgent, 0.15);
          }

          #mode,
          #tray,
          #wireplumber,
          #battery,
          #clock {
            padding: 0 8px;
          }

          #mode {
            color: @warn;
            font-weight: bold;
          }

          #tray {
            padding-right: 10px;
          }

          #wireplumber {
            color: @accent-hover;
          }

          #wireplumber.muted {
            color: @dim;
          }

          #battery {
            color: @success;
          }

          #battery.warning {
            color: @warn;
          }

          #battery.critical:not(.charging) {
            color: @urgent;
          }

          #clock {
            color: @accent;
            padding-left: 10px;
            font-weight: bold;
          }

          #clock:hover {
            color: @accent-hover;
          }

          tooltip {
            background: @bg;
            border: 1px solid @border;
            border-radius: 10px;
          }

          tooltip label {
            color: @fg;
            padding: 5px 7px;
          }
        '';
      };

      environment.etc."waybar/config.jsonc".text = builtins.toJSON waybarConfig;

      theme.reload = ''
        ${pkill} -USR2 -x '\.?waybar(-wrapped)?' || true
      '';

      environment.etc."sway/config.d/20-bar.conf".text = ''
        exec ${pkgs.waybar}/bin/waybar \
          -c /etc/waybar/config.jsonc \
          -s ${config.theme.dir}/waybar.css
      '';
    };
}
