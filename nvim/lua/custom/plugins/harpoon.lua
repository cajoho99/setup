local function gh(repo) return 'https://github.com/' .. repo end

-- [[ Harpoon ]]
-- Harpoon lets you mark files and jump straight back to them.
-- See https://github.com/ThePrimeagen/harpoon/tree/harpoon2

vim.pack.add {
  gh 'nvim-lua/plenary.nvim',
  gh 'nvim-telescope/telescope.nvim',
  { src = gh 'ThePrimeagen/harpoon', version = 'harpoon2' },
}

local harpoon = require 'harpoon'

-- REQUIRED
harpoon:setup()
-- REQUIRED

vim.keymap.set('n', '<leader>a', function() harpoon:list():add() end, { desc = '[A]dd to harpoon' })

vim.keymap.set('n', '<C-e>', function() harpoon.ui:toggle_quick_menu(harpoon:list()) end, { desc = 'Toggle harpoon menu' })

-- NOTE: These override the default window navigation keybinds
-- If you want window navigation, consider using different keys
vim.keymap.set('n', '<C-h>', function() harpoon:list():select(1) end, { desc = 'Harpoon file 1' })

vim.keymap.set('n', '<C-j>', function() harpoon:list():select(2) end, { desc = 'Harpoon file 2' })

vim.keymap.set('n', '<C-k>', function() harpoon:list():select(3) end, { desc = 'Harpoon file 3' })

vim.keymap.set('n', '<C-l>', function() harpoon:list():select(4) end, { desc = 'Harpoon file 4' })

-- Toggle previous & next buffers stored within Harpoon list
vim.keymap.set('n', '<C-S-P>', function() harpoon:list():prev() end, { desc = 'Harpoon prev' })

vim.keymap.set('n', '<C-S-N>', function() harpoon:list():next() end, { desc = 'Harpoon next' })

-- vim: ts=2 sts=2 sw=2 et
