{ self, ... }:
{
  flake.nixosModules.sway-clipboard =
    { pkgs, ... }:
    {
      key = "dotfiles#sway-clipboard";
      imports = with self.nixosModules; [ sway-core sway-launcher ];
      environment.systemPackages = [ pkgs.cliphist ];

      environment.etc."sway/config.d/35-clipboard.conf".text = ''
        exec ${pkgs.wl-clipboard}/bin/wl-paste --watch ${pkgs.cliphist}/bin/cliphist store
        bindsym $mod+c exec ${pkgs.writeShellScript "clip-pick" ''
          ${pkgs.cliphist}/bin/cliphist list \
            | launcher -dmenu -i -p "> " \
            | ${pkgs.cliphist}/bin/cliphist decode \
            | ${pkgs.wl-clipboard}/bin/wl-copy
        ''}
      '';
    };
}
