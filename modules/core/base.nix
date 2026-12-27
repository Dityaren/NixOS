{ self, ... }:
{
  flake.nixosModules.base =
    { pkgs, vars, ... }:
    {
      key = "dotfiles#base";
      imports = with self.nixosModules; [ nixSettings ];
      boot.loader = {
        systemd-boot.enable = true;
        efi.canTouchEfiVariables = true;
      };

      networking = {
        hostName = vars.hostname;
        networkmanager.enable = true;
        nameservers = [
          "9.9.9.9"
          "149.112.112.112"
          "2620:fe::fe"
          "2620:fe::9"
        ];
      };

      time.timeZone = "Asia/Jakarta";
      i18n.defaultLocale = "en_US.UTF-8";
      services.xserver.xkb.layout = "us";

      users.users.${vars.username} = {
        isNormalUser = true;
        description = "User ${vars.username}";
        extraGroups = [
          "networkmanager"
          "wheel"
        ];
      };

      environment.systemPackages = with pkgs; [
        git
        vim
        wget
      ];

      documentation.nixos.enable = false;
      documentation.doc.enable = false;
      environment.defaultPackages = [ ];
      boot.loader.systemd-boot.configurationLimit = 5;
      zramSwap.enable = true;
      system.stateVersion = vars.stateVersion;
    };
}
