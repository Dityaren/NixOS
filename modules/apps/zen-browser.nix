{ self, inputs, ... }:

{
  flake.nixosModules.zen-browser =
    { vars, pkgs, ... }:
    {
      key = "dotfiles#zen-browser";
      imports = [ self.nixosModules.stylix self.nixosModules.home-manager ];
      home-manager.users.${vars.username} = {
        imports = [
          inputs.zen-browser.homeModules.twilight
        ];

        stylix.targets.zen-browser.profileNames = [ "default" ];

        programs.zen-browser = {
          enable = true;
          setAsDefaultBrowser = true;

          policies = {
            DisableTelemetry = true;
            DisableFirefoxStudies = true;
            DisablePocket = true;
            DontCheckDefaultBrowser = true;
            OfferToSaveLogins = false;

            DisableRemoteImprovements = true;

            EnableTrackingProtection = {
              Value = true;
              Locked = true;
              Category = "strict";
              Fingerprinting = true;
              SuspectedFingerprinting = true;
              Cryptomining = true;
              EmailTracking = true;
              BaselineExceptions = true;
              ConvenienceExceptions = false;
            };

            HttpsOnlyMode = "force_enabled";

            DNSOverHTTPS = {
              Enabled = true;
              ProviderURL = "https://dns.quad9.net/dns-query";
              Locked = true;
              Fallback = false;
            };

            SearchSuggestEnabled = false;
          };

          profiles.default = {
            search = {
              force = true;
              default = "google";
            };

            extensions = {
              force = true;

              packages = with inputs.firefox-addons.packages.${pkgs.stdenv.hostPlatform.system}; [
                ublock-origin
                bitwarden
                vimium-c
              ];
            };
          };
        };
      };
    };
}
