local function gh(repo) return 'https://github.com/' .. repo end

-- [[ Undotree ]]
-- Visualize the undo history and switch between undo branches.
-- See https://github.com/jiaoshijie/undotree

vim.pack.add {
  gh 'nvim-lua/plenary.nvim',
  gh 'jiaoshijie/undotree',
}

require('undotree').setup {}

vim.keymap.set('n', '<leader>u', function() require('undotree').toggle() end, { desc = 'Toggle [U]ndotree' })

-- vim: ts=2 sts=2 sw=2 et
