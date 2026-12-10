{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.snowball.programs.neovim;
  inherit (lib) mkIf mkEnableOption optionals;

  isDesktop = config.snowball.roles.desktop.enable;
in
{
  options.snowball.programs.neovim.enable = mkEnableOption "Enable neovim with its default options.";

  config = mkIf cfg.enable {
    programs.nixvim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      withNodeJs = true;
      withPython3 = true;
      nixpkgs.useGlobalPackages = true;
      extraPackages =
        with pkgs;
        [
          nixfmt
          vale
          shellcheck
          eslint
          ripgrep
        ]
        ++ optionals isDesktop [
          biber
          bibtex-tidy
        ];

      # Global settings
      opts = {
        number = true;
        relativenumber = true;
        tabstop = 2;
        shiftwidth = 2;
        expandtab = true;
        termguicolors = true;
        laststatus = 2;
        backup = false;
        writebackup = false;
        signcolumn = "yes";
        completeopt = [
          "menu"
          "menuone"
          "noselect"
        ];
        wrap = true;
        linebreak = true;
        showbreak = "↪ ";
        textwidth = 0;
      };

      # Global variables
      globals = {
        loaded_netrw = 1;
        loaded_netrwPlugin = 1;
        mapleader = " ";
        loaded_matchit = 1;
      };

      # Clipboard
      clipboard.providers.wl-copy.enable = true;

      colorschemes.catppuccin = {
        enable = config.snowball.themes.catppuccin.enable;
        settings = {
          term_colors = true;
          transparent_background = true;
          integrations = {
            native_lsp = {
              enabled = true;
              virtual_text = {
                errors = [ "italic" ];
                hints = [ "italic" ];
                warnings = [ "italic" ];
                information = [ "italic" ];
              };
              underlines = {
                errors = [ "underline" ];
                hints = [ "underline" ];
                warnings = [ "underline" ];
                information = [ "underline" ];
              };
            };
            indent_blankline = {
              enable = true;
              colored_indent_levels = true;
            };
            cmp = true;
            treesitter = true;
            treesitter_context = true;
            nvimtree = true;
          };
        };
      };

      # diagnostic
      diagnostic.settings = {
        virtual_text = false;
        signs.text = {
          "__rawKey__vim.diagnostic.severity.ERROR" = "▲";
          "__rawKey__vim.diagnostic.severity.WARN" = "◬";
          "__rawKey__vim.diagnostic.severity.INFO" = "●";
          "__rawKey__vim.diagnostic.severity.HINT" = "◼";
        };
      };

      # LSP
      lsp = {
        codelens.enable = true;
        inlayHints.enable = true;

        luaConfig.pre = mkIf isDesktop ''
          -- Load LanguageTool credentials if there
          local ltp = (function()
            local c = { username = "", apikey = "", uri = "" }
            local f = io.open(vim.fn.expand("~/.config/ltp.conf"), "r")
            if not f then return c end
            for line in f:lines() do
              if not line:match("^%s*#") then
                local k, v = line:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
                if k then
                  v = v:gsub("^[\"']", ""):gsub("[\"']$", "")
                  c[k:lower()] = v
                end
              end
            end
            f:close()
            if c.username ~= "" and c.apikey ~= "" then
              c.uri = "https://api.languagetoolplus.com"
            end
            return c
          end)()
        '';
        servers = {
          # LaTeX / Markdown
          ltex_plus = {
            enable = lib.mkDefault isDesktop;
            config.settings.ltex = {
              language = "auto";
              languageToolHttpServerUri.__raw = "ltp.uri";
              languageToolHttpServerOfflineFallback = true;
              languageToolOrg = {
                username.__raw = "ltp.username";
                apiKey.__raw = "ltp.apikey";
              };
              disabledRules = {
                "en-GB" = [
                  "OXFORD_SPELLING_NOUNS"
                  "OXFORD_SPELLING_VERBS"
                  "OXFORD_SPELLING_ADJECTIVES"
                  "OXFORD_SPELLING_ADVERBS"
                  "OXFORD_SPELLING_Z_NOT_S"
                ];
              };
            };
          };
          texlab = {
            enable = lib.mkDefault isDesktop;
            config.settings.texlab.experimental.verbatimEnvironments = [
              "minted"
              "codebox"
            ];
          };

          # Python
          basedpyright = {
            enable = true;
            config.basedpyright.analysis.inlayHints = {
              callArgumentNames = true;
              variableTypes = true;
              returnTypes = true;
            };
          };

          # TypeScript/JavaScript
          ts_ls = {
            enable = true;
            config = {
              typescript.inlayHints = {
                includeInlayParameterNameHints = "all";
                includeInlayParameterNameHintsWhenArgumentMatchesName = true;
                includeInlayFunctionParameterTypeHints = true;
                includeInlayVariableTypeHints = true;
                includeInlayPropertyDeclarationTypeHints = true;
                includeInlayFunctionLikeReturnTypeHints = true;
                includeInlayEnumMemberValueHints = true;
              };
              javascript.inlayHints = {
                includeInlayParameterNameHints = "all";
                includeInlayParameterNameHintsWhenArgumentMatchesName = true;
                includeInlayFunctionParameterTypeHints = true;
                includeInlayVariableTypeHints = true;
                includeInlayPropertyDeclarationTypeHints = true;
                includeInlayFunctionLikeReturnTypeHints = true;
                includeInlayEnumMemberValueHints = true;
              };
            };
          };
          biome.enable = true;

          # Web
          phpantom.enable = true;
          html.enable = true;
          emmet_language_server.enable = true;
          cssls.enable = true;
          tailwindcss.enable = true;

          # Structured Data
          jsonls.enable = true;
          yamlls.enable = true;

          # Docker
          dockerls.enable = true;

          # Bash
          bashls.enable = true;

          # PostgreSQL
          postgres_lsp.enable = true;

          # Vim
          lua_ls = {
            enable = true;
            config = {
              telemetry.enable = false;
              Lua.hint = {
                enable = true;
                arrayIndex = "Enable";
                await = true;
                paramName = "All";
                paramType = true;
                setType = true;
              };
            };
          };
          vimls.enable = true;

          # Nix
          nixd = {
            enable = true;
            config.cmd = [
              "${lib.getExe pkgs.nixd}"
              "--inlay-hints"
              "--semantic-tokens=true"
            ];
          };
          statix.enable = true;
        };
      };

      plugins = {
        # File explorer
        nvim-tree = {
          enable = true;
          openOnSetup = true;
          settings = {
            filters = {
              dotfiles = true;
              custom = [ "^.git$" ];
            };
          };
        };

        # Fuzzy Finder
        telescope = {
          enable = true;
          extensions = {
            file-browser.enable = true;
            fzf-native.enable = true;
          };
        };

        # LSP UI enhancements
        lsp-lines.enable = true;
        lspconfig.enable = true;

        tiny-inline-diagnostic = {
          enable = true;
          settings = {
            preset = "powerline";
            options = {
              multilines = true;
              add_messages = {
                display_count = true;
              };
              show_source = {
                enabled = true;
              };
              use_icons_from_diagnostic = false;
            };
          };
        };

        # Syntax highlighting
        treesitter = {
          enable = true;
          nixGrammars = true;
          grammarPackages = lib.filter (
            g: g.name != "tree-sitter-latex"
          ) pkgs.vimPlugins.nvim-treesitter.allGrammars;
          highlight = {
            enable = true;
            disable = [ "latex" ];
          };
          indent = {
            enable = true;
            disable = [ "latex" ];
          };
        };

        rainbow-delimiters = {
          enable = true;
          settings.highlight = [
            "RainbowDelimiterRed"
            "RainbowDelimiterYellow"
            "RainbowDelimiterBlue"
            "RainbowDelimiterOrange"
            "RainbowDelimiterGreen"
            "RainbowDelimiterViolet"
            "RainbowDelimiterCyan"
          ];
        };

        # Autocompletion
        cmp = {
          enable = true;
          autoEnableSources = true;

          settings = {
            snippet.expand = ''
              function(args)
                require('luasnip').lsp_expand(args.body)
              end
            '';

            mapping = {
              "<C-Space>" = "cmp.mapping.complete()";
              "<C-e>" = "cmp.mapping.close()";
              "<S-Tab>" = "cmp.mapping(cmp.mapping.select_prev_item(), {'i', 's'})";
              "<Tab>" = "cmp.mapping(cmp.mapping.select_next_item(), {'i', 's'})";
              "<A-CR>" = "cmp.mapping.confirm({ select = true })";
            };

            sources = [
              { name = "nvim_lsp"; }
              { name = "luasnip"; }
              { name = "async_path"; }
              { name = "buffer"; }
              { name = "tmux"; }
              { name = "treesitter"; }
              { name = "nixpkgs_maintainers"; }
            ]
            ++ lib.optional isDesktop { name = "vimtex"; };
          };
        };

        # Git
        gitgutter = {
          enable = true;
          settings = {
            highlight_lines = true;
            highlight_linenrs = true;
            preview_win_floating = true;
            sign_priority = 20;
          };
        };

        vimtex = {
          enable = lib.mkDefault isDesktop;
          texlivePackage = pkgs.texlive.withPackages (
            texPkgs: with texPkgs; [
              scheme-medium
              citation-style-language
              luatex
              upquote
              makecell
              multirow
              xltabular
              booktabs
              ltablex
              titlesec
              tocloft

              # biblatex
              biblatex
              biblatex-ieee
              csquotes
              xurl

              # minted
              minted
              float
              fancyvrb
              xstring
              lineno
              tcolorbox
              pdfcol
            ]
          );
          settings = {
            compiler_method = "latexmk";
            compiler_latexmk_engines = {
              _ = "-lualatex";
              xelatex = "-xelatex";
              lualatex = "-lualatex";
            };
            compiler_latexmk = {
              options = [
                "-file-line-error"
                "-synctex=1"
                "-interaction=nonstopmode"
                "-shell-escape"
              ];
            };
            syntax_custom_envs = [
              {
                "name" = "codebox";
                "region" = "texCodeboxZone";
                "nested" = {
                  "python" = "python";
                  "nix" = "nix";
                  "js" = "js";
                  "ts" = "ts";
                  "yml" = "yml";
                  "html" = "html";
                  "css" = "css";
                  "json" = "json";
                };
              }
            ];
          };
        };

        # Ui
        web-devicons.enable = true;
        lualine.enable = true;

        # Markdown
        markdown-preview = {
          enable = lib.mkDefault isDesktop;
          settings = {
            auto_close = 0;
          };
        };

        # Navigation
        tmux-navigator.enable = config.snowball.programs.tmux.enable;

        # Nix
        nix.enable = true;

        # Formatting
        conform-nvim = {
          enable = true;
          settings = {
            formatters_by_ft = {
              python = [ "black" ];
              javascript = [ "prettier" ];
              typescript = [ "prettier" ];
              html = [ "prettier" ];
              css = [ "prettier" ];
              json = [ "prettier" ];
              yaml = [ "prettier" ];
              markdown = [ "prettier" ];
              nix = [ "nixfmt" ];
              bib = [ "bibtex-tidy" ];
            };
            format_on_save = {
              lsp_fallback = true;
              timeout_ms = 500;
            };
            formatters.bibtex-tidy = mkIf isDesktop {
              command = "${pkgs.bibtex-tidy}/bin/bibtex-tidy";
              args = [
                "--modify"
                "$FILENAME"
              ];
              stdin = false;
            };
          };
        };

        # Linting
        lint = {
          enable = true;
          lintersByFt = {
            javascript = [ "eslint" ];
            typescript = [ "eslint" ];
            markdown = [ "vale" ];
            sh = [ "shellcheck" ];
          };
        };

        # Multi-cursor support
        visual-multi = {
          enable = true;
          settings = {
            maps = {
              "Find Under" = "<C-d>";
              "Find Subword Under" = "<C-d>";
            };
          };
        };

        # Surround
        vim-surround.enable = true;

        # Indent
        indent-blankline = {
          enable = true;
          settings.indent.highlight = [
            "RainbowDelimiterRed"
            "RainbowDelimiterYellow"
            "RainbowDelimiterBlue"
            "RainbowDelimiterOrange"
            "RainbowDelimiterGreen"
            "RainbowDelimiterViolet"
            "RainbowDelimiterCyan"
          ];
        };
      };
      # Key mappings
      keymaps = [
        # Telescope
        {
          mode = "n";
          key = "<leader>ff";
          action = "<cmd>Telescope find_files<CR>";
          options = {
            silent = true;
            desc = "Telescope find_files";
          };
        }
        {
          mode = "n";
          key = "<leader>fg";
          action = "<cmd>Telescope live_grep<CR>";
          options = {
            silent = true;
            desc = "Telescope live_grep";
          };
        }
        {
          mode = "n";
          key = "<leader>fb";
          action = "<cmd>Telescope buffers<CR>";
          options = {
            silent = true;
            desc = "Telescope buffers";
          };
        }
        {
          mode = "n";
          key = "<leader>dg";
          action = "<cmd>Telescope diagnostic<CR>";
          options = {
            silent = true;
            desc = "Telescope diagnostics";
          };
        }
        {
          mode = "n";
          key = "<leader>qf";
          action = "<cmd>Telescope quickfix<CR>";
          options = {
            silent = true;
            desc = "Telescope quickfix";
          };
        }
        # NvimTree
        {
          mode = "n";
          key = "<C-n>";
          action = "<cmd>NvimTreeToggle<CR>";
          options = {
            silent = true;
            desc = "Toggle NvimTree";
          };
        }

        # Markdown Preview
        {
          mode = "n";
          key = "<M-m>";
          action = "<cmd>MarkdownPreview<CR>";
          options = {
            desc = "Toggle MarkdownPreview";
          };
        }

        # Window resizing
        {
          mode = "n";
          key = "<C-Right>";
          action = "<cmd>vert res +5<CR>";
          options = {
            silent = true;
            noremap = true;
            desc = "Grow window vertically";
          };
        }
        {
          mode = "n";
          key = "<C-Left>";
          action = "<cmd>vert res -5<CR>";
          options = {
            silent = true;
            noremap = true;
            desc = "Shrink window vertically";
          };
        }
        {
          mode = "n";
          key = "<C-Up>";
          action = "<cmd>res +5<CR>";
          options = {
            silent = true;
            noremap = true;
            desc = "Grow window horizontally";
          };
        }
        {
          mode = "n";
          key = "<C-Down>";
          action = "<cmd>res -5<CR>";
          options = {
            silent = true;
            noremap = true;
            desc = "Shrink window horizontally";
          };
        }
        # Quit commands
        {
          mode = "n";
          key = "<C-c>";
          action = "<cmd>quitall<CR>";
          options = {
            desc = "Quitall";
          };
        }
        {
          mode = "n";
          key = "<C-q>";
          action = "<cmd>q<CR>";
          options = {
            desc = "Quit";
          };
        }
        {
          mode = "i";
          key = "<C-q>";
          action = "<Esc><cmd>q<CR>";
          options = {
            desc = "Quit";
          };
        }

        # Save
        {
          mode = "n";
          key = "<A-w>";
          action = "<cmd>w<CR>";
          options = {
            desc = "Save";
          };
        }
        {
          mode = "i";
          key = "<A-w>";
          action = "<Esc><cmd>w<CR>";
          options = {
            desc = "Save";
          };
        }

        # Split windows
        {
          mode = "n";
          key = "\"";
          action = "<cmd>split<CR>";
          options = {
            silent = true;
            noremap = true;
            desc = "Split window horizontally";
          };
        }
        {
          mode = "n";
          key = "%";
          action = "<cmd>vsplit<CR>";
          options = {
            silent = true;
            noremap = true;
            desc = "Split window vertically";
          };
        }

        # Navigation
        {
          mode = "n";
          key = "j";
          action = "gj";
        }
        {
          mode = "n";
          key = "k";
          action = "gk";
        }
      ];

      # Extra configuration
      extraConfigVim = ''
        " Open on last line before closed
        autocmd BufRead * autocmd FileType <buffer> ++once
          \ if &ft !~# 'commit\|rebase' && line("'\"") > 1 && line("'\"") <= line("$") | exe 'normal! g`"' | endif
      '';

      extraConfigLua = ''
        local hooks = require "ibl.hooks"
        hooks.register(
          hooks.type.SCOPE_HIGHLIGHT,
          hooks.builtin.scope_highlight_from_extmark
        )
      '';
    };
  };
}
