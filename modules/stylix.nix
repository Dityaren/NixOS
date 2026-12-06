{ inputs, ... }:

{
  flake.nixosModules.stylix =
    { pkgs, ... }:
    {
      imports = [ inputs.stylix.nixosModules.stylix ];

      stylix = {
        enable = true;
        autoEnable = true;
        polarity = "dark";

        # Fixed scheme. It only colors what cannot recolor at runtime (tmux, fish, zen,
        # spicetify, slurp, ...). The sway desktop (sway, bar, foot, fuzzel, mako, swaylock)
        # takes its colors from the wallpaper at runtime, see modules/sway/theme.nix.
        # No wallpaper is read at build time, so a normal (pure) rebuild works.
        image = null;
        base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";

        fonts = {
          monospace = {
            package = pkgs.nerd-fonts.jetbrains-mono;
            name = "JetBrainsMono Nerd Font";
          };
          sansSerif = {
            package = pkgs.noto-fonts;
            name = "Noto Sans";
          };
          serif = {
            package = pkgs.noto-fonts;
            name = "Noto Serif";
          };
          emoji = {
            package = pkgs.noto-fonts-color-emoji;
            name = "Noto Color Emoji";
          };
          sizes = {
            terminal = 18;
            applications = 11;
            desktop = 11;
            popups = 11;
          };
        };

        cursor = {
          package = pkgs.bibata-cursors;
          name = "Bibata-Modern-Ice";
          size = 24;
        };

        opacity.terminal = 1.0;
      };
    };
}
