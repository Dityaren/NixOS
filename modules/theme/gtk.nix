{ self, ... }:
{
  flake.nixosModules.gtk-colors =
    { config, lib, pkgs, vars, ... }:
    {
      key = "dotfiles#gtk-colors";
      imports = with self.nixosModules; [ theme home-manager ];
        theme.templates.gtk = {
          out = "gtk.css";
          text = c: ''
            @define-color accent_color #${c.base0D};
            @define-color accent_bg_color #${c.base0D};
            @define-color accent_fg_color #${c.base00};
            @define-color destructive_color #${c.base08};
            @define-color destructive_bg_color #${c.base08};
            @define-color destructive_fg_color #${c.base00};
            @define-color success_color #${c.base0B};
            @define-color success_bg_color #${c.base0B};
            @define-color success_fg_color #${c.base00};
            @define-color warning_color #${c.base0A};
            @define-color warning_bg_color #${c.base0A};
            @define-color warning_fg_color #${c.base00};
            @define-color error_color #${c.base08};
            @define-color error_bg_color #${c.base08};
            @define-color error_fg_color #${c.base00};
            @define-color window_bg_color #${c.base00};
            @define-color window_fg_color #${c.base05};
            @define-color view_bg_color #${c.base00};
            @define-color view_fg_color #${c.base05};
            @define-color headerbar_bg_color #${c.base01};
            @define-color headerbar_fg_color #${c.base05};
            @define-color headerbar_border_color #${c.base02};
            @define-color headerbar_backdrop_color #${c.base00};
            @define-color card_bg_color #${c.base01};
            @define-color card_fg_color #${c.base05};
            @define-color dialog_bg_color #${c.base01};
            @define-color dialog_fg_color #${c.base05};
            @define-color popover_bg_color #${c.base01};
            @define-color popover_fg_color #${c.base05};
            @define-color sidebar_bg_color #${c.base01};
            @define-color sidebar_fg_color #${c.base05};
            @define-color sidebar_backdrop_color #${c.base00};
            @define-color sidebar_border_color #${c.base02};
            @define-color secondary_sidebar_bg_color #${c.base00};
            @define-color secondary_sidebar_fg_color #${c.base05};
            @define-color thumbnail_bg_color #${c.base01};
            @define-color thumbnail_fg_color #${c.base05};
          '';
        };

home-manager.users.${vars.username}.xdg.configFile =
        let
          gtkImport = pkgs.writeText "gtk.css" ''
            @import url("file://${config.theme.dir}/gtk.css");
          '';
        in
        {
          "gtk-3.0/gtk.css".source = lib.mkForce gtkImport;
          "gtk-4.0/gtk.css".source = lib.mkForce gtkImport;
        };
    };
}
