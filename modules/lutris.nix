{
  flake.nixosModules.lutris =
    {
      lib,
      pkgs,
      vars,
      ...
    }:
    let
      lutris = pkgs.unstable.lutris.override {
        extraPkgs = p: [
          p.winetricks
          p.umu-launcher
          p.wineWow64Packages.staging
        ];
      };

      # no `or` fallback: fail the build if the output is missing
      dwproton = pkgs.unstable.dwproton-bin.steamcompattool;
    in
    {
      environment.systemPackages = [ lutris ];

      home-manager.users.${vars.username}.home.file.".local/share/Steam/compatibilitytools.d/dwproton".source =
        dwproton;

      hardware.graphics.enable32Bit = lib.mkDefault true;
      programs.gamemode.enable = true;
    };

}
