local function gh(repo) return 'https://github.com/' .. repo end

-- [[ Colorscheme ]]
-- You can easily change to a different colorscheme.
-- Change the name of the colorscheme plugin below, and then
-- change the command under that to load whatever the name of that colorscheme is.
--
-- If you want to see what colorschemes are already installed, you can use `:Telescope colorscheme`.
vim.pack.add { gh 'rebelot/kanagawa.nvim' }
require('kanagawa').setup {
  compile = false,
  undercurl = true,
  commentStyle = { italic = false },
  functionStyle = {},
  keywordStyle = { italic = false },
  statementStyle = { bold = true },
  typeStyle = {},
  transparent = false,
  dimInactive = false,
  terminalColors = true,
  theme = 'dragon',
  background = {
    dark = 'dragon',
    light = 'lotus',
  },
}

-- Load the colorscheme here.
-- Like many other themes, this one has different styles, and you could load
-- any other, such as 'kanagawa-wave' or 'kanagawa-lotus'.
vim.cmd.colorscheme 'kanagawa-dragon'

-- vim: ts=2 sts=2 sw=2 et
