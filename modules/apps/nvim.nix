{ inputs, ... }:
{
  flake.nixosModules.nvim =
    { pkgs, ... }:
    {
      key = "dotfiles#nvim";
      environment.systemPackages = [
        inputs.nvim.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
}
