# Only what is specific to this machine. Features are picked in default.nix.
{ pkgs, vars, ... }:
{
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.supportedFilesystems = [
    "ntfs"
    "exfat"
  ];

  networking.networkmanager.plugins = [ pkgs.networkmanager-openvpn ];

  users.users.${vars.username}.shell = pkgs.fish;

  environment.variables = {
    BROWSER = "zen-beta";
    EDITOR = "vim";
  };

  swapDevices = [
    {
      device = "/swapfile";
      size = 1 * 1024;
    }
  ];
}
