{ ... }:

{
  flake.nixosModules.nixSettings =
    {
      vars,
      pkgs,
      ...
    }:
    {
      key = "dotfiles#nixSettings";
      nixpkgs.config.allowUnfree = true;

      nix.gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 7d";
      };

      nix.settings = {
        auto-optimise-store = true;
        substituters = [
          # status: https://mirrors.tuna.tsinghua.edu.cn/
          # "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
          #
          # # status: https://mirrors.ustc.edu.cn/status/
          # "https://mirrors.ustc.edu.cn/nix-channels/store"

          # "https://mirror.sjtu.edu.cn/nix-channels/store" # Shanghai Jiao Tong University - best for Asia
          "https://cache.nixos.org" # Official global cache
          "https://nix-community.cachix.org" # Community packages
          "https://ezkea.cachix.org"
        ];
        trusted-public-keys = [
          "ezkea.cachix.org-1:ioBmUbJTZIKsHmWWXPe1FSFbeVe+afhfgqgTSNd34eI="
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        ];

        extra-substituters = [
          "https://snow-nixos.cachix.org"
        ];

        extra-trusted-public-keys = [
          "snow-nixos.cachix.org-1:4yIeHkzcKdeen7hGABbpUlI8bOLDS7V010mvIbT91YI="
        ];

        experimental-features = [
          "nix-command"
          "flakes"
        ];
        trusted-users = [
          "root"
          "${vars.username}"
        ];
      };
    };
}
