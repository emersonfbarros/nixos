{
  flake.modules.nixos.neovim-minimal =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        bash-language-server
        pyright
        tree-sitter
        vscode-langservers-extracted
        yaml-language-server
      ];

      programs.neovim = {
        enable = true;
        defaultEditor = true;
        viAlias = true;
        vimAlias = true;

        # Native Neovim 0.11+ LSP server definitions (no nvim-lspconfig required)
        runtime = {
          "lsp/bashls.lua".text = ''
            return {
              cmd = { 'bash-language-server', 'start' },
              filetypes = { 'bash', 'sh' },
              root_markers = { '.git' },
            }
          '';

          "lsp/pyright.lua".text = ''
            return {
              cmd = { 'pyright-langserver', '--stdio' },
              filetypes = { 'python' },
              root_markers = { 'pyproject.toml', 'setup.py', 'requirements.txt', '.git' },
              settings = {
                python = {
                  analysis = {
                    autoSearchPaths = true,
                    useLibraryCodeForTypes = true,
                  },
                },
              },
            }
          '';

          "lsp/jsonls.lua".text = ''
            return {
              cmd = { 'vscode-json-language-server', '--stdio' },
              filetypes = { 'json', 'jsonc' },
              init_options = { provideFormatter = true },
              root_markers = { '.git' },
              settings = {
                json = {
                  schemas = require('schemastore').json.schemas(),
                  validate = { enable = true },
                },
              },
            }
          '';

          "lsp/yamlls.lua".text = ''
            return {
              cmd = { 'yaml-language-server', '--stdio' },
              filetypes = { 'yaml', 'yaml.docker-compose' },
              root_markers = { '.git' },
              settings = {
                yaml = {
                  schemaStore = {
                    enable = false,
                    url = "",
                  },
                  schemas = require('schemastore').yaml.schemas(),
                },
              },
            }
          '';
        };

        configure = {
          packages.myVimPackage = with pkgs.vimPlugins; {
            start = [
              mini-files
              mini-pick
              mini-fuzzy
              SchemaStore-nvim
              (nvim-treesitter.withPlugins (
                p: with p; [
                  bash
                  json
                  lua
                  markdown
                  nix
                  python
                  toml
                  yaml
                ]
              ))
            ];
          };

          customLuaRC = ''
            vim.g.mapleader = ' '
            vim.g.maplocalleader = ' '

            vim.opt.number = true
            vim.opt.relativenumber = true
            vim.opt.signcolumn = 'yes'
            vim.opt.cursorline = true
            vim.opt.undofile = true
            vim.opt.ignorecase = true
            vim.opt.smartcase = true
            vim.opt.inccommand = 'split'
            vim.opt.winborder = 'simple'
            vim.opt.scrolloff = 8
            vim.opt.sidescrolloff = 8
            vim.opt.smoothscroll = true
            vim.opt.completeopt = { 'fuzzy', 'menu', 'menuone', 'noselect' }

            vim.schedule(function()
              vim.opt.clipboard = 'unnamedplus'
            end)

            require('mini.files').setup({ content = { prefix = function() end } })

            local pick = require('mini.pick')
            pick.setup({ source = { show = pick.default_show } })

            -- Enable native Neovim 0.11 LSP servers defined in runtime/lsp/*.lua
            vim.lsp.enable({ 'bashls', 'pyright', 'jsonls', 'yamlls' })

            -- Native LSP auto-completion on attach
            vim.api.nvim_create_autocmd('LspAttach', {
              callback = function(ev)
                local client = vim.lsp.get_client_by_id(ev.data.client_id)
                if client and client:supports_method('textDocument/completion') then
                  client.server_capabilities.completionProvider.triggerCharacters =
                    vim.split('abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_', "")
                  vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
                end
              end,
            })

            -- Native Tree-sitter highlighting for installed grammars
            vim.api.nvim_create_autocmd('FileType', {
              callback = function(ev)
                pcall(vim.treesitter.start, ev.buf)
              end,
            })

            local map = vim.keymap.set

            map('n', '<leader>ff', pick.builtin.files, { desc = 'Find Files' })
            map('n', '<leader>fb', pick.builtin.buffers, { desc = 'Find Buffers' })
            map('n', '<leader>fg', pick.builtin.grep_live, { desc = 'Grep Live' })
            map('n', '<leader>fh', pick.builtin.help, { desc = 'Find Help' })

            map('n', '<leader>e', function() require('mini.files').open() end, { desc = 'Mini Files' })

            map('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
            map('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
            map('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
            map('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

            map('n', '<Esc>', '<cmd>nohlsearch<CR>')
          '';
        };
      };
    };
}
