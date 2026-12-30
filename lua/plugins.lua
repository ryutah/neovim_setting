local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

--- `lua/configs/<name>.lua` を読み込む関数を返す（lazy.nvim の config / init 用）
--- @param name string
local function load_config(name)
  return function()
    require('configs.' .. name)
  end
end

require("lazy").setup({
  {
    'mason-org/mason-lspconfig.nvim',
    dependencies = {
      'mason-org/mason.nvim',
      'neovim/nvim-lspconfig',
      'WhoIsSethDaniel/mason-tool-installer.nvim',
    },
    config = function()
      require('configs.mason').setup()
    end,
  },


  'b0o/schemastore.nvim',

  {
    'ray-x/lsp_signature.nvim',
    config = function()
      require('lsp_signature').setup()
    end,
  },

  {
    'hrsh7th/nvim-cmp',
    dependencies = {
      'hrsh7th/cmp-buffer',
      'hrsh7th/cmp-nvim-lsp',
      'hrsh7th/cmp-path',
      'hrsh7th/cmp-cmdline',
      'L3MON4D3/LuaSnip',
      'saadparwaiz1/cmp_luasnip',
      'honza/vim-snippets',
    },
    config = load_config('nvim_cmp'),
  },

  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    dependencies = {
      'nvim-treesitter/nvim-treesitter-context',
      -- mason で入れた tree-sitter CLI に PATH が通ってから config を実行するため
      'mason-org/mason-lspconfig.nvim',
    },
    build = ":TSUpdate",
    config = load_config('nvim_treesitter'),
  },

  -- nvim_treesitter で sqlx がサポートされていないようなので
  'andres-lowrie/vim-sqlx',

  'sainnhe/everforest',

  'nanotech/jellybeans.vim',

  'w0ng/vim-hybrid',

  {
    'vim-airline/vim-airline',
    dependencies = {
      'vim-airline/vim-airline-themes',
    },
    init = load_config('vim_airline'),
  },

  {
    'ibhagwan/fzf-lua',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = load_config('fzf_lua'),
  },

  {
    'miyakogi/seiya.vim',
    init = load_config('seiya'),
  },

  {
    'editorconfig/editorconfig-vim',
  },

  {
    'nvim-tree/nvim-tree.lua',
    dependencies = {
      'nvim-tree/nvim-web-devicons',
    },
    config = load_config('nvim_tree'),
  },

  'jiangmiao/auto-pairs',

  'tpope/vim-surround',

  'https://tpope.io/vim/repeat.git',

  {
    'https://tpope.io/vim/commentary.git',
    dependencies = {
      'JoosepAlviste/nvim-ts-context-commentstring',
    },
    config = load_config('commentary'),
  },

  {
    'https://tpope.io/vim/fugitive.git',
  },

  {
    'lewis6991/gitsigns.nvim',
    config = load_config('gitsigns'),
  },

  {
    'github/copilot.vim',
    init = load_config('copilot'),
  },

  {
    'fatih/vim-go',
    build = ':GoUpdateBinaries',
    ft = { 'go', 'gomod', 'gosum' },
    init = load_config('vim_go'),
  },

  {
    'buoto/gotests-vim',
    init = load_config('gotests'),
    ft = { 'go' },
  },

  {
    'iamcco/markdown-preview.nvim',
    cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
    ft = { "markdown" },
    -- see: https://github.com/iamcco/markdown-preview.nvim/issues/690#issuecomment-2782326124
    build = ":call mkdp#util#install()",
    init = load_config('markdown_preview'),
  },

  {
    'weirongxu/plantuml-previewer.vim',
    dependencies = {
      'aklt/plantuml-syntax',
      'tyru/open-browser.vim',
    },
    config = load_config('plantuml_previewer'),
    ft = { 'plantuml' },
  },

  {
    'vim-test/vim-test',
    init = load_config('vim_test'),
  },

  {
    'cappyzawa/trim.nvim',
    config = load_config('trim'),
  },

  {
    'junegunn/vim-easy-align',
    config = load_config('vim_easy_align'),
  },

  {
    'mattn/vim-maketable',
  },

  {
    'mfussenegger/nvim-dap',
    dependencies = {
      'leoluz/nvim-dap-go',
      'theHamsta/nvim-dap-virtual-text',
      'LiadOz/nvim-dap-repl-highlights',
    },
    config = load_config('nvim_dap'),
  },

  {
    'vinnymeller/swagger-preview.nvim',
    config = load_config('swagger_preview'),
  },

  {
    'stevearc/aerial.nvim',
    config = load_config('aerial'),
  },

  {
    'mattn/emmet-vim',
  },

  {
    'nvim-lua/plenary.nvim',
  },

  {
    'toppair/peek.nvim',
    build = 'deno task --quiet build:fast',
    config = load_config('peek'),
  },

  {
    'lukas-reineke/indent-blankline.nvim',
    config = load_config('indent_blankline'),
  },

  {
    'MeanderingProgrammer/render-markdown.nvim',
    -- dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-mini/mini.nvim' },            -- if you use the mini.nvim suite
    -- dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-mini/mini.icons' },        -- if you use standalone mini plugins
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' }, -- if you prefer nvim-web-devicons

    ---@module 'render-markdown'
    ---@type render.md.UserConfig
    opts = {},
    ft = { "markdown", "codecompanion" }
  },

  {
    "olimorris/codecompanion.nvim",
    version = "^19.0.0",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      "ravitemer/mcphub.nvim",
    },
    opts = {
      interactions = {
        -- :CodeCompanionChat で使うエージェント (ACP 経由)
        chat = { adapter = "claude_code" },
        -- :CodeCompanionCLI で使うエージェント (ターミナルで CLI をそのまま起動)
        cli = {
          agent = "claude_code",
          agents = {
            claude_code = {
              cmd = "claude",
              args = {},
              description = "Claude Code CLI",
              provider = "terminal",
            },
          },
        },
      },
      adapters = {
        acp = {
          -- 認証は CLAUDE_CODE_OAUTH_TOKEN (`claude setup-token` で発行) があればそれを、無ければ `claude` CLI のログイン状態を使う。
          -- デフォルト定義のままだと、環境変数が未設定のとき "CLAUDE_CODE_OAUTH_TOKEN" という文字列自体がトークンとして
          -- エージェントに渡され "Authentication required" になるため、未設定なら nil を返すようにしている
          claude_code = function()
            return require("codecompanion.adapters").extend("claude_code", {
              env = {
                CLAUDE_CODE_OAUTH_TOKEN = function()
                  return os.getenv("CLAUDE_CODE_OAUTH_TOKEN")
                end,
              },
            })
          end,
          gemini_cli = function()
            return require("codecompanion.adapters").extend("gemini_cli", {
              defaults = {
                auth_method = "vertex-ai",
              },
            })
          end,
        },
      },
      opts = {
        -- log_level = "DEBUG", -- TRACE|DEBUG|ERROR|INFO
      },
    },
  },
})
