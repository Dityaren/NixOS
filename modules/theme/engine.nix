{ self, ... }:
{
  # Colour templates only. Knows nothing about sway, wallpapers or home-manager.
  flake.nixosModules.theme =
    {
      config,
      lib,
      pkgs,
      vars,
      ...
    }:
    let
      dir = config.theme.dir;
      templates = config.theme.templates;
      names = builtins.attrNames templates;
      fallback = n: pkgs.writeText "theme-${n}" (templates.${n}.text config.lib.stylix.colors);
      stamp = pkgs.writeText "theme-fallbacks" (lib.concatMapStringsSep "\n" (n: "${fallback n}") names);
    in
    {
      key = "dotfiles#theme";
      imports = [ self.nixosModules.stylix ];

      options.theme.dir = lib.mkOption {
        type = lib.types.str;
        default = "/home/${vars.username}/.cache/theme";
        description = "Where rendered theme files live.";
      };

      options.theme.init = lib.mkOption {
        type = lib.types.lines;
        default = "";
        description = "Shell run by the compositor at session start.";
      };

      options.theme.reload = lib.mkOption {
        type = lib.types.lines;
        default = "";
        description = "Shell snippets run by theme-apply after a live reload (tmux, ...).";
      };

      options.theme.templates = lib.mkOption {
        default = { };
        description = "Color templates rendered by matugen into ~/.cache/theme.";
        type = lib.types.attrsOf (
          lib.types.submodule {
            options = {
              out = lib.mkOption {
                type = lib.types.str;
                description = "File name inside ~/.cache/theme.";
              };
              text = lib.mkOption {
                type = lib.types.functionTo lib.types.str;
                description = "Function from a base16-style color set to the file contents.";
              };
            };
          }
        );
      };

      config.theme.init = lib.mkBefore ''
        mkdir -p "${dir}"
        # Rewrite the defaults whenever any template changed since the last login.
        if [ "$(cat "${dir}/.fallbacks" 2>/dev/null)" != "${stamp}" ]; then
          ${lib.concatMapStringsSep "\n" (
            n: ''${pkgs.coreutils}/bin/install -m 644 ${fallback n} "${dir}/${templates.${n}.out}"''
          ) names}
          rm -f "${dir}/.stamp"
          printf '%s' "${stamp}" > "${dir}/.fallbacks"
        fi
      '';
    };
}
