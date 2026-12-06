# Modules register color templates:
#   theme.templates.<name> = { out = "file"; text = c: "...${c.base0D}..."; };
# files live in ~/.cache/theme/ ,read by the apps at runtime
{ ... }:
{
  flake.nixosModules.sway-theme =
    {
      config,
      lib,
      pkgs,
      vars,
      ...
    }:
    let
      cacheDir = "/home/${vars.username}/.cache/theme";

      slot = k: "{{colors.${k}.default.hex_stripped}}";
      matugenColors = {
        base00 = slot "surface";
        base01 = slot "surface_container";
        base02 = slot "surface_container_high";
        base03 = slot "outline";
        base04 = slot "on_surface_variant";
        base05 = slot "on_surface";
        base06 = slot "on_surface";
        base07 = slot "inverse_surface";
        base08 = slot "error";
        base09 = slot "tertiary";
        base0A = slot "secondary";
        base0B = slot "tertiary_fixed_dim";
        base0C = slot "secondary_fixed_dim";
        base0D = slot "primary";
        base0E = slot "primary_fixed_dim";
        base0F = slot "on_primary_container";
      };

      templates = config.theme.templates;
      names = builtins.attrNames templates;

      tplFile = n: pkgs.writeText "theme-${n}.tpl" (templates.${n}.text matugenColors);
      fallbackFile = n: pkgs.writeText "theme-${n}" (templates.${n}.text config.lib.stylix.colors);

      matugenConfig = pkgs.writeText "matugen-theme.toml" (
        "[config]\n\n"
        + lib.concatMapStrings (n: ''
          [templates.${n}]
          input_path = "${tplFile n}"
          output_path = "${cacheDir}/${templates.${n}.out}"

        '') names
      );

      # Same slot order as foot: 16 ANSI colors.
      ansi = c: [
        c.base00
        c.base08
        c.base0B
        c.base0A
        c.base0D
        c.base0E
        c.base0C
        c.base05
        c.base03
        c.base08
        c.base0B
        c.base0A
        c.base0D
        c.base0E
        c.base0C
        c.base07
      ];

      # Recolors terminals that are already open (OSC 4/10/11/12).
      oscScript =
        c:
        lib.concatStringsSep "\n" (
          [
            "printf '\\033]10;#${c.base05}\\033\\\\'"
            "printf '\\033]11;#${c.base00}\\033\\\\'"
            "printf '\\033]12;#${c.base05}\\033\\\\'"
          ]
          ++ lib.imap0 (i: col: "printf '\\033]4;${toString i};#${col}\\033\\\\'") (ansi c)
        )
        + "\n";

      themeApply = pkgs.writeShellScriptBin "theme-apply" ''
        set -eu
        img="''${1:?usage: theme-apply IMAGE}"
        mkdir -p "${cacheDir}"

        ${pkgs.matugen}/bin/matugen image "$img" --mode dark --prefer=saturation --config ${matugenConfig}

        ${pkgs.sway}/bin/swaymsg reload >/dev/null || true
        ${pkgs.mako}/bin/makoctl reload >/dev/null 2>&1 || true

        for t in /dev/pts/[0-9]*; do
          if [ -w "$t" ]; then
            ${pkgs.runtimeShell} "${cacheDir}/osc.sh" > "$t" 2>/dev/null || true
          fi
        done
      '';
    in
    {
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

      config = {
        environment.systemPackages = [ themeApply ];

        # Make sure every file exists (Stylix colors) before sway reads its config, so the
        # first login works before any wallpaper has been picked.
        programs.sway.extraSessionCommands = ''
          mkdir -p "${cacheDir}"
          ${lib.concatMapStringsSep "\n" (
            n:
            ''[ -e "${cacheDir}/${templates.${n}.out}" ] || ${pkgs.coreutils}/bin/install -m 644 ${fallbackFile n} "${cacheDir}/${templates.${n}.out}"''
          ) names}
        '';

        theme.templates.osc = {
          out = "osc.sh";
          text = oscScript;
        };

        theme.templates.sway-client = {
          out = "sway-client.conf";
          text = c: ''
            client.focused          #${c.base0D} #${c.base02} #${c.base05} #${c.base0D} #${c.base0D}
            client.focused_inactive #${c.base03} #${c.base01} #${c.base04} #${c.base03} #${c.base03}
            client.unfocused        #${c.base00} #${c.base00} #${c.base04} #${c.base00} #${c.base00}
            client.urgent           #${c.base08} #${c.base08} #${c.base05} #${c.base08} #${c.base08}
          '';
        };

        environment.etc."sway/config.d/06-theme.conf".text = ''
          include ${cacheDir}/sway-client.conf
        '';
      };
    };
}
