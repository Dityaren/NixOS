{ ... }:

{
  flake.nixosModules.lutris =
    {
      lib,
      pkgs,
      vars,
      ...
    }:
    let
      lutris = pkgs.lutris.override {
        extraPkgs = p: [
          p.winetricks
          p.umu-launcher
        ];
      };

      dwproton = pkgs.dwproton-bin.steamcompattool or pkgs.dwproton-bin;
    in
    {
      environment.systemPackages = [ lutris ];

      home-manager.users.${vars.username}.home.file.".local/share/lutris/runners/proton/dwproton".source =
        dwproton;

      hardware.graphics.enable32Bit = lib.mkDefault true;

      programs.gamemode.enable = true;
    };
}
