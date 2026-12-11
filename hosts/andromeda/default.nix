{ self, inputs, ... }: {
  flake.nixosConfigurations.andromeda = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = {
      vars = self.vars;
    };

    modules = [
      self.nixosModules.hostConfiguration
      self.nixosModules.nixSettings
    ];
  };
}
