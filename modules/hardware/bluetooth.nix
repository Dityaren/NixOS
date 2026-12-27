{ ... }:
{
  flake.nixosModules.bluetooth =
    {
      key = "dotfiles#bluetooth";
      hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;
      };
    };
}
