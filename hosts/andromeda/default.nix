{ self, inputs, ... }:
{
  flake.nixosConfigurations.andromeda = inputs.nixpkgs.lib.nixosSystem {
    specialArgs.vars = import ./_vars.nix;
    modules = [
      ./_hardware.nix
      ./_configuration.nix
      self.nixosModules.profile-sway-full
      self.nixosModules.greeter
      self.nixosModules.nvidia
      self.nixosModules.bluetooth
      self.nixosModules.ideapad-conservative-mode
      self.nixosModules.power-management
      self.nixosModules.fhs-compat
      self.nixosModules.fish
      self.nixosModules.tmux
      self.nixosModules.ffmpeg
      self.nixosModules.nvim
      self.nixosModules.zen-browser
      self.nixosModules.spicetify
      self.nixosModules.anime-game-launcher
      self.nixosModules.lutris
      self.nixosModules.development
      self.nixosModules.virtualisation
      self.nixosModules.desktop-apps
    ];
  };
}
