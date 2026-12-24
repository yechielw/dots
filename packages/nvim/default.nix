{
  inputs,
  pkgs,
  localSystem ? pkgs.stdenv.hostPlatform.system,
  ...
}:
let
  nvim =
    (inputs.omniflake.pinned.nixcats-nvim.utils.baseBuilder ./nvim
      {
        system = localSystem;
        inherit (inputs) nixpkgs;

        dependencyOverlays = [
          (inputs.omniflake.pinned.nixcats-nvim.utils.standardPluginOverlay inputs)
        ];

        extra_pkg_config = {
          allowUnfree = true;
        };
      }
      ({ pkgs, ... }: {
        lspsAndRuntimeDeps.general =
          (with pkgs; [
            universal-ctags
            ripgrep
            fd
            stdenv.cc.cc
            nix-doc
            lua-language-server
            nixd
            stylua
            phpactor
            gopls
            gofumpt
            pyright
            basedpyright
            nodejs
            dotnetCorePackages.sdk_10_0-bin
            omnisharp-roslyn
            roslyn
            delve
            markdownlint-cli
          ])
          ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.csharp-ls ];

        startupPlugins.general = with pkgs.vimPlugins; [
          inputs.omniflake.pinned.cx-ast-nvim.packages.${localSystem}.default
          nvim-colorizer-lua
          neogit
          diffview-nvim
          undotree
          vim-sleuth
          lazy-nvim
          comment-nvim
          gitsigns-nvim
          which-key-nvim
          telescope-nvim
          telescope-fzf-native-nvim
          telescope-ui-select-nvim
          nvim-web-devicons
          plenary-nvim
          nvim-lspconfig
          lazydev-nvim
          fidget-nvim
          conform-nvim
          blink-cmp-copilot
          blink-cmp
          friendly-snippets
          luasnip
          cmp_luasnip
          cmp-nvim-lsp
          cmp-path
          tokyonight-nvim
          todo-comments-nvim
          mini-nvim
          nvim-treesitter.withAllGrammars
          render-markdown-nvim
          CopilotChat-nvim
          copilot-lua
          copilot-cmp
          vim-dotenv
          promise-async
          rose-pine
          amp-nvim
          omnisharp-extended-lsp-nvim
          roslyn-nvim
          dressing-nvim
          img-clip-nvim
          nvim-dap
          nvim-dap-ui
          nvim-dap-go
          nvim-nio
          indent-blankline-nvim
          nvim-lint
          nvim-autopairs
          neo-tree-nvim
          nui-nvim
        ];
      })
      {
        nvim = _: {
          settings.wrapRc = true;
          categories.general = true;
        };
      }
    )
      "nvim";
in
# Neovim 0.13 renamed its desktop file. Keep nixCats' output name unchanged.
nvim.overrideAttrs (old: {
  buildPhase =
    builtins.replaceStrings
      [ "${pkgs.neovim-unwrapped}/share/applications/nvim.desktop" ]
      [ "${pkgs.neovim-unwrapped}/share/applications/org.neovim.nvim.desktop" ]
      old.buildPhase;
})
