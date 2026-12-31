{ self, ... }:
{
  flake.nixosModules.greeter =
    {
      config,
      lib,
      pkgs,
      vars,
      ...
    }:
    let
      dir = "/var/lib/greeter-wallpaper";
      colors = config.lib.stylix.colors;

      footIni = c: ''
        font=${font}:size=14
        pad=20x20

        [colors-dark]
        alpha=0.65
        background=${c.base00}
        foreground=${c.base05}
        regular0=${c.base00}
        regular4=${c.base0D}
        regular6=${c.base0C}
        regular7=${c.base05}
        bright0=${c.base04}
      '';
      font = config.stylix.fonts.monospace.name;

      sync = pkgs.writeShellScript "greeter-wallpaper-sync" ''
        [ -f ${config.theme.dir}/greeter.ini ] \
          && ${pkgs.coreutils}/bin/install -m 644 ${config.theme.dir}/greeter.ini ${dir}/foot.ini
        state="''${XDG_STATE_HOME:-$HOME/.local/state}/wallpaper/session.json"
        [ -f "$state" ] || exit 0
        img=$(${pkgs.gnused}/bin/sed -n 's/.*"wallpaperPath": *"\(.*\)".*/\1/p' "$state")
        [ -f "$img" ] || exit 0
        ${pkgs.imagemagick}/bin/magick "$img[0]" -resize '2560x2560>' png:${dir}/next.png \
          && ${pkgs.coreutils}/bin/mv -f ${dir}/next.png ${dir}/wallpaper.png
      '';

      fallback = pkgs.writeText "greeter-foot.ini" (footIni colors);

      tuigreet = pkgs.lib.escapeShellArgs [
        "${pkgs.tuigreet}/bin/tuigreet"
        "--time"
        "--time-format"
        "%H:%M  ·  %A, %d %B"
        "--greeting"
        "welcome back"
        "--greet-align"
        "center"
        "--remember"
        "--asterisks"
        "--asterisks-char"
        "•"
        "--width"
        "44"
        "--container-padding"
        "2"
        "--prompt-padding"
        "1"
        "--theme"
        "border=blue;title=blue;greet=white;prompt=blue;input=white;time=cyan;action=darkgray;button=blue"
        "--cmd"
        "sway"
      ];

      login = pkgs.writeShellScript "greeter-login" ''
        conf=${dir}/foot.ini
        [ -r "$conf" ] || conf=${fallback}
        ${pkgs.foot}/bin/foot --app-id=greeter --config="$conf" ${tuigreet}
        ${pkgs.swayfx}/bin/swaymsg exit
      '';

      swayConfig = pkgs.writeText "greeter-sway" ''
        output * bg #${colors.base00} solid_color
        output * bg ${dir}/wallpaper.png fill
        default_border none
        default_floating_border none
        for_window [app_id="greeter"] floating enable, resize set 760 380, move position center
        blur enable
        blur_passes 3
        blur_radius 6
        shadows enable
        shadow_blur_radius 40
        exec ${login}
      '';
    in
    {
      key = "dotfiles#greeter";
      imports = [
        self.nixosModules.stylix
        self.nixosModules.wallpaper
      ];

      services.greetd = {
        enable = true;
        settings.default_session = {
          command = "${pkgs.swayfx}/bin/sway --unsupported-gpu --config ${swayConfig}";
          user = "greeter";
        };
      };

      systemd.tmpfiles.rules = [
        "d ${dir} 0755 ${vars.username} users -"
        "d /var/cache/tuigreet 0755 greeter greeter -"
      ];

      systemd.services.greeter-wallpaper = {
        description = "Copy the current wallpaper for the login screen";
        wantedBy = [ "greetd.service" ];
        before = [ "greetd.service" ];
        after = [ "systemd-tmpfiles-setup.service" ];
        unitConfig.RequiresMountsFor = "/home/${vars.username}";
        environment.HOME = "/home/${vars.username}";
        serviceConfig = {
          Type = "oneshot";
          User = vars.username;
          ExecStart = sync;
        };
      };

      theme.templates.greeter = {
        out = "greeter.ini";
        text = footIni;
      };

      theme.reload = lib.mkAfter ''
        ${sync} || true
      '';

      environment.etc."sway/config.d/07-greeter-wallpaper.conf".text = ''
        exec_always ${sync}
      '';
    };
}
