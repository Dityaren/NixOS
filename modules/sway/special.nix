{ self, ... }:
{
  # A Hyprland-style special workspace, built on the scratchpad.
  flake.nixosModules.sway-special =
    { pkgs, ... }:
    let
      special = pkgs.writeShellScriptBin "special" ''
        sm=${pkgs.swayfx}/bin/swaymsg
        jq=${pkgs.jq}/bin/jq
        if [ "$1" = watch ]; then
          $sm -m -t subscribe '["window"]' \
            | $jq --unbuffered -r 'select(.change == "new") | .container.id' \
            | while IFS= read -r id; do "$0" adopt "$id"; done
          exit
        fi

        marked='.. | objects | select(any(.marks[]?; startswith("_special_"))) | .id'

        ws=$($sm -t get_workspaces | $jq -c '.[] | select(.focused)')
        all=$($sm -t get_tree | $jq -r "$marked")
        here=$($sm -t get_tree | $jq -r --arg ws "$(echo "$ws" | $jq -r .name)" \
          ".. | objects | select(.type == \"workspace\" and .name == \$ws) | $marked")

        # All members live in one floating tabbed container; any marked
        # window is a handle to the whole group.
        first=$(echo "$all" | head -n1)
        visible() { [ -n "$here" ]; }
        place() { # centre the group at 80% of the workspace
          set -- $(echo "$ws" | $jq -r '.rect | "\(.x) \(.y) \(.width) \(.height)"')
          # separate calls: criteria would pin every command to the child
          # showing restores the last used tab: note it before moving the group
          last=$($sm -t get_tree | $jq -r '.. | objects | select(.focused == true) | .id')
          $sm "[con_id=$first] focus"
          $sm "focus parent"
          $sm "resize set $(($3 * 80 / 100)) px $(($4 * 80 / 100)) px, move absolute position $(($1 + $3 / 10)) px $(($2 + $4 / 10)) px"
          $sm "[con_id=$last] focus"
        }

        case "$1" in
          send) # add the focused window, or take it back out
            id=$($sm -t get_tree | $jq -r '.. | objects | select(.focused == true and .pid != null) | .id')
            [ -n "$id" ] || exit 0
            if echo "$all" | grep -qx "$id"; then
              # via a temporary workspace, so it leaves the group on its own
              $sm "[con_id=$id] unmark _special_$id, move container to workspace special-tmp"
              $sm "[con_id=$id] move container to workspace $(echo "$ws" | $jq -r .name), focus"
            elif [ -z "$all" ]; then
              # float, wrap in a container, make that container tabbed
              $sm "[con_id=$id] floating enable, splitv, layout tabbed, mark --add _special_$id"
              $sm "[con_id=$id] focus, focus parent, move scratchpad"
            else
              visible || $sm "[con_id=$first] scratchpad show"
              $sm "[con_id=$id] move container to mark _special_$first, mark --add _special_$id"
              visible || $sm "[con_id=$first] scratchpad show"
            fi
            ;;
          adopt) # a new window: it joins the group if the group is on screen
            visible || exit 0
            # already a tab of the group (opened with the group focused)?
            inside=$($sm -t get_tree | $jq --argjson id "$2" \
              '[.. | objects | select(.type == "floating_con" and any(.. | .marks? // empty | .[]; startswith("_special_"))) | .. | objects | select(.id == $id)] | length')
            [ "$inside" != 0 ] || $sm "[con_id=$2] move container to mark _special_$first"
            $sm "[con_id=$2] mark --add _special_$2, focus"
            ;;
          toggle)
            if [ -z "$all" ]; then
              ${pkgs.libnotify}/bin/notify-send -a special "Special workspace is empty" "Add a window with Super+Shift+S"
              exit 0
            fi
            $sm "[con_id=$first] scratchpad show"
            visible || place
            ;;
        esac
      '';
    in
    {
      key = "dotfiles#sway-special";
      imports = [ self.nixosModules.sway-core ];

      environment.systemPackages = [ special ];

      environment.etc."sway/config.d/46-special.conf".text = ''
        exec ${special}/bin/special watch
        bindsym $mod+s exec ${special}/bin/special toggle
        bindsym $mod+Shift+s exec ${special}/bin/special send
      '';
    };
}
