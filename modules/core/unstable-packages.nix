{ self, inputs, ... }: {
  flake.nixosModules.unstable-packages = { pkgs, ... }: {
      key = "dotfiles#unstable-packages";
    nixpkgs.overlays = [
      (final: prev: {
        unstable = import inputs.nixpkgs-unstable {
          system = prev.stdenv.hostPlatform.system;
          config = prev.config;
        };
      })
    ];
  };
}
