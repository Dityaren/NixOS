{ inputs, ... }:
let
  inherit (inputs.nixCats) utils;

  defaultPackageName = "nvim";
  luaPath = ./nvim;

  extra_pkg_config = { };

  categoryDefinitions =
    { pkgs, ... }:
    {
      lspsAndRuntimeDeps = {
        general = with pkgs; [
          ripgrep
          fzf
          fd
          nil
          nixfmt
          deadnix
          statix
          lua-language-server
          stylua
          nodejs_24
          typescript
          vtsls
          tailwindcss-language-server
          vscode-langservers-extracted
          prettier
          yaml-language-server
          emmet-language-server
          prettierd
          vscode-js-debug
          bash-language-server
          shfmt
          marksman
          lazygit
          git
          cargo
          rustc
          clippy
          rustfmt
          rust-analyzer
          taplo
          cargo-watch
          cargo-edit
          cargo-nextest
          bacon
          clang-tools
          gcc
          cmake
          gnumake
          lldb
          gdb
          valgrind
          cppcheck
          bear
          ninja
          pkg-config
          neocmakelsp
          gersemi
          ueberzugpp
          imagemagick
        ];
      };

      startupPlugins = {
        general = with pkgs.vimPlugins; [
          plenary-nvim
          nui-nvim
          nvim-web-devicons
          kanagawa-nvim
          mini-nvim
          alpha-nvim
          image-nvim
          render-markdown-nvim
          nvim-autopairs
          luasnip
          friendly-snippets
          nvim-ts-autotag
          better-escape-nvim
          flash-nvim
          gitsigns-nvim
          which-key-nvim
          trouble-nvim
          harpoon2
          noice-nvim
          todo-comments-nvim
          vim-illuminate
          nvim-lspconfig
          blink-cmp
          cord-nvim
          lualine-nvim
          indent-blankline-nvim
          fzf-lua
          vim-sleuth
          undotree
          dropbar-nvim
          git-conflict-nvim
          nvim-bqf
          nvim-treesitter.withAllGrammars
          nvim-treesitter-textobjects
          conform-nvim
          nvim-lint
          lazydev-nvim
          rustaceanvim
          crates-nvim
          nvim-dap
          nvim-dap-ui
          nvim-nio
          nvim-dap-virtual-text
          neotest
          neotest-vitest
          neotest-jest
          neotest-gtest
          overseer-nvim
          cmake-tools-nvim
          clangd_extensions-nvim
          SchemaStore-nvim
          nvim-ts-context-commentstring
          oil-nvim
          diffview-nvim
          neogit
          aerial-nvim
          nvim-treesitter-context
          toggleterm-nvim
          persistence-nvim
          tiny-inline-diagnostic-nvim
          grug-far-nvim
        ];
      };
    };

  packageDefinitions = {
    nvim =
      { ... }:
      {
        settings = {
          wrapRc = true;
          aliases = [
            "vim"
            "nixvim"
          ];
        };
        categories = {
          general = true;
        };
      };
  };
in
{
  flake.nixosModules.nixcats = utils.mkNixosModules {
    inherit
      defaultPackageName
      luaPath
      categoryDefinitions
      packageDefinitions
      extra_pkg_config
      ;
    inherit (inputs) nixpkgs-unstable;
    dependencyOverlays = [ ];
  };
}
