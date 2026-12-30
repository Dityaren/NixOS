{ self, ... }:
{
  flake.nixosModules.files =
    { pkgs, ... }:
    {
      key = "dotfiles#files";
      imports = with self.nixosModules; [ sway-terminal ];
      xdg = {
        mime = {
          enable = true;

          defaultApplications = {
            "inode/directory" = "org.gnome.Nautilus.desktop";
            "application/zip" = "org.gnome.FileRoller.desktop";
            "application/x-7z-compressed" = "org.gnome.FileRoller.desktop";
            "image/png" = "org.gnome.Loupe.desktop";
            "image/jpeg" = "org.gnome.Loupe.desktop";
            "image/webp" = "org.gnome.Loupe.desktop";
            "application/pdf" = "org.gnome.Evince.desktop";
          };
        };
      };

      programs = {
        dconf.enable = true;

        nautilus-open-any-terminal = {
          enable = true;
          terminal = "kitty";
        };
      };

      services = {
        gvfs.enable = true;
        udisks2.enable = true;

        gnome = {
          gnome-keyring.enable = true;
          sushi.enable = true;
        };

        tumbler.enable = true;
      };

      environment.systemPackages = with pkgs; [
        nautilus
        file-roller
        unzip
        zip
        p7zip
        xdg-utils
        ffmpegthumbnailer
        ntfs3g
        exfatprogs
        loupe
        evince
      ];
    };
}
