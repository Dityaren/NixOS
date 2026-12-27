{ ... }:
{
  flake.nixosModules.virtualisation =
    { pkgs, vars, ... }:
    {
      key = "dotfiles#virtualisation";
      virtualisation = {
        libvirtd.enable = true;
        # x86 guests only; full qemu ships every architecture
        libvirtd.qemu.package = pkgs.qemu_kvm;
        docker = {
          enable = true;
          rootless = {
            enable = true;
            setSocketVariable = true;
          };
        };
      };

      users.users.${vars.username}.extraGroups = [
        "docker"
        "libvirtd"
      ];

      environment.systemPackages = with pkgs; [
        virt-manager
        docker-compose
      ];
    };
}
