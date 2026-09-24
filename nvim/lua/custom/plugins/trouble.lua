local function gh(repo) return 'https://github.com/' .. repo end

-- [[ Trouble ]]
-- A pretty list for showing diagnostics, references, quickfix, etc.
-- See https://github.com/folke/trouble.nvim
--
-- NOTE: Icons are provided by `mini.icons`' nvim-web-devicons shim
-- (see `kickstart.plugins.mini`), so no separate icon plugin is needed here.

vim.pack.add { gh 'folke/trouble.nvim' }

require('trouble').setup {
  modes = {
    -- Default diagnostic list
    diagnostics = {
      mode = 'diagnostics',
      focus = true,
    },
    -- LSP symbols
    symbols = {
      mode = 'symbols',
      focus = false,
    },
    -- LSP references
    lsp_references = {
      mode = 'lsp_references',
    },
    -- LSP definitions
    lsp_definitions = {
      mode = 'lsp_definitions',
    },
    -- Quickfix list
    quickfix = {
      mode = 'quickfix',
    },
  },
}

vim.keymap.set('n', '<leader>tt', '<cmd>Trouble diagnostics toggle<cr>', { desc = '[T]rouble [T]oggle diagnostics' })

vim.keymap.set('n', '<leader>tT', '<cmd>Trouble diagnostics toggle filter.buf=0<cr>', { desc = '[T]rouble [T]oggle buffer diagnostics' })

vim.keymap.set('n', '<leader>ts', '<cmd>Trouble symbols toggle focus=false<cr>', { desc = '[T]rouble [S]ymbols' })

vim.keymap.set('n', '<leader>tl', '<cmd>Trouble lsp toggle focus=false win.position=right<cr>', { desc = '[T]rouble [L]SP definitions/references' })

vim.keymap.set('n', '<leader>tq', '<cmd>Trouble quickfix toggle<cr>', { desc = '[T]rouble [Q]uickfix list' })

vim.keymap.set('n', '[t', function() require('trouble').prev { skip_groups = true, jump = true } end, { desc = 'Previous [T]rouble item' })

vim.keymap.set('n', ']t', function() require('trouble').next { skip_groups = true, jump = true } end, { desc = 'Next [T]rouble item' })

-- vim: ts=2 sts=2 sw=2 et
