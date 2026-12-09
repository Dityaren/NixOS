{ ... }:
{
  flake.nixosModules.sway-bar =
    {
      config,
      lib,
      pkgs,
      vars,
      ...
    }:
    let
      font = config.stylix.fonts;
      cache = "/home/${vars.username}/.cache/theme";
      wpctl = "${pkgs.wireplumber}/bin/wpctl";

      waybarConfig = {
        layer = "top";
        position = "top";
        height = 30;
        spacing = 0;

        modules-left = [
          "custom/launcher"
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
          format = "{icon}";
          format-icons = {
            "1" = "一";
            "2" = "二";
            "3" = "三";
            "4" = "四";
            "5" = "五";
            "6" = "六";
            "7" = "七";
            "8" = "八";
            "9" = "九";
          };
          # always show 1-9
          persistent-workspaces = builtins.listToAttrs (
            map (n: {
              name = toString n;
              value = [ ];
            }) (lib.range 1 9)
          );
        };

        "custom/launcher" = {
          format = "󰀻";
          tooltip = false;
          on-click = "launcher -show drun";
        };

        "sway/mode".format = "{}";

        tray.spacing = 8;

        wireplumber = {
          format = "VOL {volume}%";
          format-muted = "VOL mute";
          scroll-step = 3;
          on-click = "${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle";
        };

        battery = {
          states = {
            warning = 30;
            critical = 15;
          };
          format = "BAT {capacity}%";
          format-charging = "BAT {capacity}%+";
          format-plugged = "BAT {capacity}%+";
          tooltip-format = "{timeTo}";
        };

        clock = {
          format = "{:%Y.%m.%d  %H:%M}";
          tooltip-format = "<tt><small>{calendar}</small></tt>";
        };
      };
    in
    {
      environment.systemPackages = [ pkgs.waybar ];

      fonts.packages = [
        pkgs.noto-fonts-cjk-sans
        pkgs.nerd-fonts.shure-tech-mono
      ];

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
            font-family: "ShureTechMono Nerd Font", "Noto Sans CJK SC";
            font-size: ${toString (font.sizes.desktop + 1)}pt;
            border: none;
            border-radius: 0;
            min-height: 0;
            transition: none;
            animation: none;
          }

          window#waybar {
            background: alpha(@bg, 0.55);
            color: @fg;
          }

          #custom-launcher,
          #workspaces {
            margin: 4px 4px 4px 6px;
            background: alpha(@surface, 0.6);
          }

          #custom-launcher {
            padding: 0 12px;
            color: @fg;
          }

          #workspaces {
            margin-left: 0;
            padding: 2px;
          }

          #workspaces button {
            padding: 0 10px;
            margin: 0 1px;
            color: @fg;
            background: transparent;
          }

          #workspaces button:hover {
            background: alpha(@fg, 0.12);
          }

          #workspaces button.focused {
            color: @bg;
            background: @fg;
            font-weight: bold;
          }

          #workspaces button.urgent {
            color: @bg;
            background: @urgent;
          }

          #mode {
            padding: 0 10px;
            color: @warn;
          }

          #tray,
          #wireplumber,
          #battery,
          #clock {
            padding: 0 10px;
          }

          #clock {
            margin-right: 6px;
          }

          #wireplumber.muted {
            color: @dim;
          }

          #battery.charging,
          #battery.plugged {
            color: @accent;
          }

          #battery.warning {
            color: @warn;
          }

          #battery.critical:not(.charging) {
            color: @urgent;
          }

          #tray > .passive {
            -gtk-icon-effect: dim;
          }

          #tray > .needs-attention {
            -gtk-icon-effect: highlight;
          }

          tooltip {
            background: @bg;
            border: 1px solid @accent;
          }

          tooltip label {
            color: @fg;
          }
        '';
      };

      environment.etc."waybar/config.jsonc".text = builtins.toJSON waybarConfig;

      theme.reload = ''
        ${pkgs.procps}/bin/pkill -USR2 -x '\.?waybar(-wrapped)?' || true
      '';

      environment.etc."sway/config.d/20-bar.conf".text = ''
        exec ${pkgs.waybar}/bin/waybar -c /etc/waybar/config.jsonc -s ${cache}/waybar.css
      '';
    };
}
