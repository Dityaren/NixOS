{ inputs, ... }:

{
  flake.nixosModules.spicetify =
    { pkgs, ... }:
    let
      spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      imports = [
        inputs.spicetify-nix.nixosModules.default
      ];

      stylix.targets.spicetify.enable = false;

      programs.spicetify = {
        enable = true;

        theme = spicePkgs.themes.text;
        colorScheme = "RosePineMoon";

        enabledExtensions = with spicePkgs.extensions; [
          adblockify
          shuffle
          keyboardShortcut
          fullAppDisplay
          sortPlay
          extendedCopy
          bookmark
          bestMoment
        ];

        enabledCustomApps = with spicePkgs.apps; [
          lyricsPlus
          newReleases
          historyInSidebar
        ];
      };
    };
}
