{ self, ... }:

{
  flake.nixosModules.fish =
    {
      config,
      lib,
      vars,
      pkgs,
      ...
    }:
    let
      cache = config.theme.dir;
    in
    {
      key = "dotfiles#fish";
      imports = [ self.nixosModules.theme self.nixosModules.home-manager self.nixosModules.nvim ];
      # fzf reads its colors from here on every run, so open shells follow the wallpaper too.
      theme.templates.fzf = {
        out = "fzf";
        text = c: ''
          --color=bg:-1,bg+:-1,gutter:-1,fg:#${c.base03},fg+:#${c.base05}
          --color=hl:#${c.base0D},hl+:#${c.base0D},info:#${c.base03}
          --color=prompt:#${c.base0D},pointer:#${c.base0D},marker:#${c.base0D}
          --color=spinner:#${c.base03},header:#${c.base03},border:#${c.base02}
        '';
      };

      programs.fish.enable = true;

      environment.systemPackages = with pkgs; [
        bat
        ripgrep
        fd
        fzf
      ];

      home-manager.users.${vars.username} = {
        # if using stylix build color enable these
        stylix.targets.fish.enable = false;
        stylix.targets.starship.enable = false;
        stylix.targets.fzf.enable = false;

        home.sessionVariables = {
          BAT_THEME = "ansi";
        };

        programs.fish = {
          enable = true;

          functions = {
            initdirenv = ''
              if test -e .envrc
                echo ".envrc already exists"
                return 1
              end

              printf '%s\n' \
                'eval "$(devenv direnvrc)"' \
                'use devenv' \
                > .envrc

              direnv allow

              echo "Created and allowed .envrc"
            '';

            # man PAGE opens in nvim; plain `man` searches all pages with a preview.
            man = ''
              if test (count $argv) -gt 0
                command man $argv
                return
              end

              set -l pick (
                command man -k . 2>/dev/null |
                fzf --prompt="man> " --height=80% \
                  --preview-window="right,60%,border-left" \
                  --preview='set -l m (string match -r "^([^ ,(]+)[^(]*\(([^)]+)\)" -- {}); and env MANPAGER=cat MANWIDTH=$FZF_PREVIEW_COLUMNS man $m[3] $m[2]'
              )

              set -l m (string match -r "^([^ ,(]+)[^(]*\(([^)]+)\)" -- "$pick")
              and command man $m[3] $m[2]
              commandline -f repaint 2>/dev/null
            '';

            fzf_file_widget = ''
              set -l selected (
                fd \
                  --type f \
                  --hidden \
                  --follow \
                  --exclude .git |
                fzf \
                  --preview 'bat --color=always --style=numbers --line-range=:300 {}'
              )

              if test -n "$selected"
                commandline -it -- "$selected"
              end

              commandline -f repaint
            '';

            fzf_directory_widget = ''
              set -l selected (
                fd \
                  --type d \
                  --hidden \
                  --follow \
                  --exclude .git |
                fzf \
                  --preview 'eza --tree --icons --level=2 {}'
              )

              if test -n "$selected"
                cd -- "$selected"
              end

              commandline -f repaint
            '';

            fzf_history_widget = ''
              set -l selected (
                history |
                fzf --tac
              )

              if test -n "$selected"
                commandline -- "$selected"
              end

              commandline -f repaint
            '';
          };

          shellAliases = {
            cat = "bat";
            grep = "rg";
            find = "fd";
            f = "fzf";

            vi = "nvim";
            vim = "nvim";

            gs = "git status";
            ga = "git add";
            gc = "git commit";
            gp = "git push";
            gl = "git log --oneline --graph --decorate";

            l = "eza -l --git";
            tree = "eza --tree";

            c = "clear";
            ".." = "cd ..";
            "..." = "cd ../..";
          };

          shellAbbrs = {
            rebuild = "sudo nixos-rebuild switch --impure --flake ${vars.flakeRoot}#${vars.hostname}";
            update = "nix flake update --flake ${vars.flakeRoot}";
          };

          interactiveShellInit = lib.mkMerge [
            (''
              set -g fish_greeting

              fish_vi_key_bindings

              set -gx EDITOR nvim
              set -gx VISUAL nvim

              set -gx PAGER less
              set -gx MANPAGER "nvim +Man!"
              set -gx LESS "-R"

              set -gx DEVENV_TUI false

              # Wallpaper colors for fzf (only if the sway session has rendered them).
              test -f ${cache}/fzf; and set -gx FZF_DEFAULT_OPTS_FILE ${cache}/fzf

              starship init fish | source

              bind -M insert \ct fzf_file_widget
              bind -M insert \ec fzf_directory_widget
              bind -M insert \cr fzf_history_widget
            '')

            # Runs after every other init snippet (mkAfter), including Stylix's base16 hook if
            # it is ever active: re-apply the wallpaper palette so a new shell never leaves the
            # terminal on the fixed scheme. Skipped inside tmux (tmux owns its pane palette).
            (lib.mkAfter ''
              if test -z "$TMUX"; and test -f ${cache}/osc.sh
                sh ${cache}/osc.sh
              end
            '')
          ];

          plugins = [
            {
              name = "autopair";
              src = pkgs.fishPlugins.autopair.src;
            }

            {
              name = "done";
              src = pkgs.fishPlugins.done.src;
            }

            {
              name = "sponge";
              src = pkgs.fishPlugins.sponge.src;
            }
          ];
        };

        programs.eza = {
          enable = true;
          enableFishIntegration = true;
          icons = "auto";
          git = true;
          extraOptions = [
            "--group-directories-first"
            "--time-style=long-iso"
          ];
        };

        programs.fzf = {
          enable = true;

          enableFishIntegration = false;

          defaultCommand = "fd --type f --hidden --follow --exclude .git";

          defaultOptions = [
            "--height=~30%"
            "--min-height=6"
            "--layout=reverse"
            "--border=none"
            "--margin=0,1"
            "--info=inline-right"
            "--no-scrollbar"
            "--prompt=> "
            "--pointer=>"
            "--marker=+"
            "--preview-window=right,50%,border-left,hidden"
            "--bind=alt-p:toggle-preview"
          ];
        };

        programs.starship = {
          enable = true;

          settings = {
            add_newline = true;

            # one line: path, git, arrow. Extras sit on the right.
            format = "$hostname$directory$git_branch$git_status$character";
            right_format = "$cmd_duration$nix_shell";

            hostname = {
              ssh_only = true;
              format = "[$hostname](bright-black) ";
            };

            directory = {
              style = "bold blue";
              truncation_length = 2;
              truncate_to_repo = true;
              format = "[$path]($style) ";
            };

            git_branch.format = "[$branch](bright-black) ";

            git_status = {
              format = "([$all_status$ahead_behind](yellow) )";
              modified = "~";
              untracked = "?";
              staged = "+";
              deleted = "-";
              stashed = "";
            };

            cmd_duration = {
              min_time = 2000;
              format = "[$duration](bright-black) ";
            };

            nix_shell.format = "[nix](cyan)";

            character = {
              success_symbol = "[›](bold blue)";
              error_symbol = "[›](bold red)";
              vimcmd_symbol = "[‹](bold purple)";
            };
          };
        };
      };
    };
}
