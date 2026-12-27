{ self, ... }:
{
  flake.nixosModules.profile-sway-minimal =
    {
      key = "dotfiles#profile-sway-minimal";
      imports = with self.nixosModules; [ base audio ly sway-core sway-terminal sway-launcher sway-bar sway-notifications sway-osd sway-lock-idle ];
    };
}
