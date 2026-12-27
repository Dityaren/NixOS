{ self, ... }:
{
  # Compositor, keybinds and window colours. Everything else is its own module.
  flake.nixosModules.sway-core =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      swayConfig = pkgs.writeText "sway-config" ''
        set $mod Mod4

        include /etc/sway/config.d/*

        set $ws1 "1"
        set $ws2 "2"
        set $ws3 "3"
        set $ws4 "4"
        set $ws5 "5"
        set $ws6 "6"
        set $ws7 "7"
        set $ws8 "8"
        set $ws9 "9"

        font pango:monospace 10
        floating_modifier $mod

        default_border pixel 2
        default_floating_border pixel 2
        hide_edge_borders smart
        focus_follows_mouse no
        workspace_auto_back_and_forth false

        bindsym $mod+Shift+space floating toggle
        bindsym $mod+q kill
        bindsym $mod+Shift+r reload
        bindsym $mod+Shift+e exec swaynag -t warning -m 'Exit sway?' -B 'Yes' 'swaymsg exit'

        bindsym $mod+h focus left
        bindsym $mod+j focus down
        bindsym $mod+k focus up
        bindsym $mod+l focus right
        bindsym $mod+Left focus left
        bindsym $mod+Down focus down
        bindsym $mod+Up focus up
        bindsym $mod+Right focus right

        bindsym $mod+Shift+h move left
        bindsym $mod+Shift+j move down
        bindsym $mod+Shift+k move up
        bindsym $mod+Shift+l move right

        bindsym $mod+b splith
        bindsym $mod+v splitv
        bindsym $mod+f fullscreen toggle
        bindsym $mod+s layout stacking
        bindsym $mod+w layout tabbed
        bindsym $mod+e layout toggle split

        bindsym $mod+1 workspace number $ws1
        bindsym $mod+2 workspace number $ws2
        bindsym $mod+3 workspace number $ws3
        bindsym $mod+4 workspace number $ws4
        bindsym $mod+5 workspace number $ws5
        bindsym $mod+6 workspace number $ws6
        bindsym $mod+7 workspace number $ws7
        bindsym $mod+8 workspace number $ws8
        bindsym $mod+9 workspace number $ws9

        bindsym $mod+Shift+1 move container to workspace number $ws1
        bindsym $mod+Shift+2 move container to workspace number $ws2
        bindsym $mod+Shift+3 move container to workspace number $ws3
        bindsym $mod+Shift+4 move container to workspace number $ws4
        bindsym $mod+Shift+5 move container to workspace number $ws5
        bindsym $mod+Shift+6 move container to workspace number $ws6
        bindsym $mod+Shift+7 move container to workspace number $ws7
        bindsym $mod+Shift+8 move container to workspace number $ws8
        bindsym $mod+Shift+9 move container to workspace number $ws9

        bindsym $mod+bracketleft workspace prev
        bindsym $mod+bracketright workspace next

        mode "resize" {
          bindsym h resize shrink width 40 px or 4 ppt
          bindsym j resize grow height 40 px or 4 ppt
          bindsym k resize shrink height 40 px or 4 ppt
          bindsym l resize grow width 40 px or 4 ppt
          bindsym Return mode "default"
          bindsym Escape mode "default"
        }
        bindsym $mod+r mode "resize"

      '';
    in
    {
      key = "dotfiles#sway-core";
      imports = [ self.nixosModules.theme ];

      programs.sway = {
        enable = true;
        package = pkgs.swayfx;
        wrapperFeatures.gtk = true;
        extraOptions = [
          "--config"
          "${swayConfig}"
        ];
        extraPackages = [ pkgs.wl-clipboard ];
        extraSessionCommands = config.theme.init;
      };

      environment.sessionVariables.NIXOS_OZONE_WL = "1";

      theme.reload = lib.mkBefore ''
        ${pkgs.swayfx}/bin/swaymsg reload >/dev/null || true
      '';

      theme.templates.sway-bg = {
        out = "sway-bg.conf";
        text = c: ''
          output * bg #${c.base00} solid_color
        '';
      };

        theme.templates.sway-client = {
          out = "sway-client.conf";
          text = c: ''
            client.focused          #${c.base0D} #${c.base02} #${c.base05} #${c.base0D} #${c.base0D}
            client.focused_inactive #${c.base03} #${c.base01} #${c.base04} #${c.base03} #${c.base03}
            client.unfocused        #${c.base00} #${c.base00} #${c.base04} #${c.base00} #${c.base00}
            client.urgent           #${c.base08} #${c.base08} #${c.base05} #${c.base08} #${c.base08}
          '';
        };

        environment.etc."sway/config.d/04-colors.conf".text = ''
          include ${config.theme.dir}/sway-bg.conf
          include ${config.theme.dir}/sway-client.conf
        '';
    };
}
