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
          jq
          sqlit-tui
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
