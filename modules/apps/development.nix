{ self, ... }:
{
  flake.nixosModules.development =
    { pkgs, ... }:
    {
      key = "dotfiles#development";
      imports = with self.nixosModules; [ unstable-packages ];
      environment.systemPackages =
        (with pkgs; [
          gh
          pkg-config
          stdenv.cc.cc
          openssl
          jq
          nnn
          sqlit-tui
          tmux
        ])
        ++ (with pkgs.unstable; [
          devenv
          nodejs_24
          corepack_24
        ]);

      programs = {
        nix-ld = {
          enable = true;
          libraries = with pkgs; [
            stdenv.cc.cc
            openssl
          ];
        };

        direnv = {
          enable = true;
          nix-direnv.enable = true;
        };
      };
    };
}
