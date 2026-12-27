{ ... }:
{
  flake.nixosModules.fonts =
    { pkgs, ... }:
    {
      key = "dotfiles#fonts";
      fonts.packages = with pkgs; [
        nerd-fonts.fira-code
        nerd-fonts.droid-sans-mono
        nerd-fonts.fira-mono
        nerd-fonts.symbols-only
        noto-fonts-cjk-sans
        corefonts
        vista-fonts
      ];

      system.userActivationScripts = {
        copy-fonts-local-share = {
          text = ''
            rm -rf ~/.local/share/fonts
            mkdir -p ~/.local/share/fonts
            cp ${pkgs.corefonts}/share/fonts/truetype/* ~/.local/share/fonts/
            chmod 544 ~/.local/share/fonts
            chmod 444 ~/.local/share/fonts/*
          '';
        };
      };
    };
}
