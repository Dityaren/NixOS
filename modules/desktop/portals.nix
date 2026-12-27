{ self, ... }:
{
  flake.nixosModules.portals =
    { pkgs, ... }:
    {
      key = "dotfiles#portals";
      imports = with self.nixosModules; [ sway-core ];
      xdg = {
        mime.enable = true;

        portal = {
          enable = true;
          xdgOpenUsePortal = true;

          wlr = {
            enable = true;
            settings.screencast = {
              chooser_type = "simple";
              chooser_cmd = "${pkgs.slurp}/bin/slurp -f %o -ro";
            };
          };
          extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

          config.common = {
            default = [ "gtk" ];
            "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
            "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
          };
        };
      };
    };
}
