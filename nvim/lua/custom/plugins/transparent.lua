local function gh(repo) return 'https://github.com/' .. repo end

-- [[ Transparent background ]]
-- See https://github.com/xiyaowong/transparent.nvim

vim.pack.add { gh 'xiyaowong/transparent.nvim' }

require('transparent').setup {}

-- NOTE: `setup()` only configures options, it does NOT enable transparency.
-- The plugin is driven entirely by `vim.g.transparent_enabled`, which it
-- persists across restarts in `stdpath('data') .. '/transparent_cache'`.
-- Force it on by default here so it works out of the box on a fresh install
-- (this overrides whatever was cached, if anything).
vim.g.transparent_enabled = true

vim.keymap.set('n', '<leader>tr', '<cmd>TransparentToggle<cr>', { desc = '[T]oggle background t[r]ansparency' })

-- vim: ts=2 sts=2 sw=2 et
