{ self, inputs, ... }:
{
  flake.nixosConfigurations.minimal = inputs.nixpkgs.lib.nixosSystem {
    specialArgs.vars = import ./_vars.nix;
    modules = [
      # Same laptop as andromeda. Point this elsewhere for another machine.
      ../andromeda/_hardware.nix
      self.nixosModules.profile-sway-minimal
      self.nixosModules.ly
      self.nixosModules.ideapad-conservative-mode
    ];
  };
}
