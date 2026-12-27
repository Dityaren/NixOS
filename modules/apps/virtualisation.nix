{ ... }:
{
  flake.nixosModules.virtualisation =
    { pkgs, vars, ... }:
    {
      key = "dotfiles#virtualisation";
      virtualisation = {
        libvirtd.enable = true;
        docker = {
          enable = true;
          rootless = {
            enable = true;
            setSocketVariable = true;
          };
        };
        podman.enable = true;
      };

      users.users.${vars.username}.extraGroups = [
        "docker"
        "libvirtd"
      ];

      environment.systemPackages = with pkgs; [
        qemu
        virt-manager
        docker-compose
      ];
    };
}
