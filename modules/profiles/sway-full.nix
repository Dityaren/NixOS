{ self, ... }:
{
  flake.nixosModules.profile-sway-full =
    {
      key = "dotfiles#profile-sway-full";
      imports = with self.nixosModules; [ profile-sway-minimal wallpaper gtk-colors portals files fonts sway-clipboard sway-screenshot sway-rules sway-effects sway-window-mode sway-tray sway-focus-mode sway-pomodoro sway-special ];
    };
}
