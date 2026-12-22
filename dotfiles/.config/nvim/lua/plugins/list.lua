local config = require("plugins.config")

return {
  -- Git and editor workflow
  { "tpope/vim-fugitive" },
  { "tpope/vim-rhubarb" },
  {
    "lewis6991/gitsigns.nvim",
    config = config.gitsigns,
  },
  {
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
    opts = {
      diff = { layout = "inline" },
      explorer = { view_mode = "tree" },
    },
  },
  { "christoomey/vim-tmux-navigator" },
  { "tpope/vim-obsession" },
  { "tpope/vim-vinegar" },
  {
    "NMAC427/guess-indent.nvim",
    event = "BufReadPre",
    config = function()
      require("guess-indent").setup({})
    end,
  },

  -- Fuzzy finding
  {
    "junegunn/fzf",
    build = "./install --bin",
    init = function()
      -- fzf 0.74 defaults to a tmux floating pane under tmux 3.7+, which picks
      -- up the tmux pane border; keep the picker inside Neovim instead.
      vim.g.fzf_layout = { window = { width = 0.9, height = 0.8 } }
    end,
  },
  { "junegunn/fzf.vim" },
  {
    "chentoast/marks.nvim",
    event = "VeryLazy",
    config = config.marks,
  },

  -- Syntax and visual structure
  {
    "folke/snacks.nvim",
    lazy = false,
    priority = 1000,
    config = config.snacks,
  },
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {},
    config = function(_, opts)
      require("tokyonight").setup(opts)
      vim.cmd.colorscheme("tokyonight")
    end,
  },
  { "nvim-tree/nvim-web-devicons" },
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = {
      "MunifTanjim/nui.nvim",
    },
    config = config.noice,
  },
  {
    "akinsho/bufferline.nvim",
    version = "*",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    config = config.bufferline,
  },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    config = config.lualine,
  },
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    config = config.indent_blankline,
  },

  -- Language support
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = config.treesitter,
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "b0o/SchemaStore.nvim",
    },
    config = config.lsp,
  },
  {
    "qvalentin/helm-ls.nvim",
    ft = "helm",
    -- Ships the ftdetect that classifies templates/values files, an ftplugin
    -- with the gotmpl commentstring, and `%` jumping between {{ if }}/{{ end }}.
    opts = {
      -- Replaces {{ }} expressions with their live hover value, hiding the
      -- real template source except on the cursor's line. Prefer always
      -- seeing the actual syntax now that treesitter highlights it properly.
      conceal_templates = { enabled = false },
    },
  },
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "L3MON4D3/LuaSnip",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-cmdline",
      "saadparwaiz1/cmp_luasnip",
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-path",
      "onsails/lspkind.nvim",
      "rafamadriz/friendly-snippets",
    },
    config = config.cmp,
  },
  {
    "stevearc/conform.nvim",
    config = config.conform,
  },
  {
    "mfussenegger/nvim-lint",
    config = config.lint,
  },
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
      "theHamsta/nvim-dap-virtual-text",
      "mfussenegger/nvim-dap-python",
      "m00qek/baleia.nvim",
    },
    keys = {
      {
        "<leader>dc",
        function()
          require("dap").continue()
        end,
        desc = "Debug continue",
      },
      {
        "<leader>db",
        function()
          require("dap").toggle_breakpoint()
        end,
        desc = "Toggle breakpoint",
      },
      {
        "<leader>di",
        function()
          require("dap").step_into()
        end,
        desc = "Debug step into",
      },
      {
        "<leader>do",
        function()
          require("dap").step_over()
        end,
        desc = "Debug step over",
      },
      {
        "<leader>dO",
        function()
          require("dap").step_out()
        end,
        desc = "Debug step out",
      },
      {
        "<leader>dr",
        function()
          require("dap").repl.toggle()
        end,
        desc = "Debug REPL",
      },
      {
        "<leader>du",
        function()
          require("dapui").toggle()
        end,
        desc = "Debug UI",
      },
      {
        "<leader>dt",
        function()
          require("dap").terminate()
        end,
        desc = "Debug terminate",
      },
    },
    config = config.dap,
  },
  {
    "folke/trouble.nvim",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    cmd = "Trouble",
    keys = {
      {
        "<leader>xx",
        "<cmd>Trouble diagnostics toggle<CR>",
        desc = "Workspace diagnostics",
      },
      {
        "<leader>xb",
        "<cmd>Trouble diagnostics toggle filter.buf=0<CR>",
        desc = "Buffer diagnostics",
      },
      {
        "<leader>xs",
        function()
          require("trouble").toggle({
            mode = "symbols",
            focus = false,
            win = {
              position = "right",
              wo = {
                wrap = true,
                linebreak = true,
              },
            },
          })
        end,
        desc = "Document symbols",
      },
      {
        "<leader>xq",
        "<cmd>Trouble qflist toggle<CR>",
        desc = "Quickfix list",
      },
      {
        "<leader>xl",
        "<cmd>Trouble loclist toggle<CR>",
        desc = "Location list",
      },
    },
    opts = {},
  },
  {
    "jmbuhr/otter.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    ft = { "yaml", "helm" },
    config = config.otter,
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",
    },
    config = config.render_markdown,
  },

  {
    "danymat/neogen",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    keys = {
      {
        "<leader>jd",
        function()
          require("neogen").generate()
        end,
        desc = "Generate docblock",
      },
    },
    config = config.neogen,
  },

  -- Testing
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-neotest/nvim-nio",
      "fredrikaverpil/neotest-golang",
      "marilari88/neotest-vitest",
      "nvim-neotest/neotest-jest",
      "nvim-neotest/neotest-python",
      "rouge8/neotest-rust",
    },
    keys = {
      {
        "<leader>nr",
        function()
          require("neotest").run.run()
        end,
        desc = "Run nearest test",
      },
      {
        "<leader>nf",
        function()
          require("neotest").run.run(vim.fn.expand("%"))
        end,
        desc = "Run test file",
      },
      {
        "<leader>ns",
        function()
          require("neotest").summary.toggle()
        end,
        desc = "Toggle test summary",
      },
      {
        "<leader>no",
        function()
          require("neotest").output.open({ enter = true })
        end,
        desc = "Open test output",
      },
      {
        "<leader>np",
        function()
          require("neotest").output_panel.toggle()
        end,
        desc = "Toggle test output panel",
      },
      {
        "<leader>nx",
        function()
          require("neotest").run.stop()
        end,
        desc = "Stop test run",
      },
    },
    config = config.neotest,
  },

  -- AI assistance
  {
    "olimorris/codecompanion.nvim",
    version = "^18.0.0",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    cmd = {
      "CodeCompanion",
      "CodeCompanionActions",
      "CodeCompanionChat",
      "CodeCompanionCLI",
      "CodeCompanionCmd",
    },
    keys = {
      {
        "<leader>aa",
        "<cmd>CodeCompanionActions<CR>",
        desc = "AI actions",
      },
      {
        "<leader>ac",
        "<cmd>CodeCompanionChat Toggle<CR>",
        desc = "AI chat",
      },
      {
        "<leader>ai",
        "<cmd>CodeCompanion<CR>",
        desc = "AI inline",
      },
      {
        "<leader>ai",
        ":'<,'>CodeCompanion<CR>",
        desc = "AI inline selection",
        mode = "v",
      },
    },
    config = config.codecompanion,
  },
}
