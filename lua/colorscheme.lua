vim.opt.termguicolors = true
vim.opt.background = require('utils.windows').is_light_theme() and 'light' or 'dark'

vim.g.everforest_background = 'hard'
vim.g.everforest_better_performance = 1
vim.g.everforest_enable_italic = 1
vim.g.everforest_diagnostic_line_highlight = 1

vim.cmd.colorscheme('everforest')

vim.cmd.highlight('clear CursorLine')
