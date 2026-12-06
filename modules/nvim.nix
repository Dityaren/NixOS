{ inputs, ... }:
{
  flake.nixosModules.nvim =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        inputs.nvim.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
}
