local function gh(repo) return 'https://github.com/' .. repo end

-- [[ Markdown Preview ]]
-- Live browser preview for markdown files, including Mermaid diagrams inside
-- ```mermaid fenced code blocks. See https://github.com/iamcco/markdown-preview.nvim
--
-- NOTE: The build step (npm install in app/) runs from the PackChanged
-- autocmd in pack.lua, same as the other plugins that need a build step.

vim.pack.add { gh 'iamcco/markdown-preview.nvim' }

vim.g.mkdp_filetypes = { 'markdown' }

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  callback = function(args) vim.keymap.set('n', '<leader>mp', '<cmd>MarkdownPreviewToggle<cr>', { buffer = args.buf, desc = '[M]arkdown [P]review toggle' }) end,
})

-- vim: ts=2 sts=2 sw=2 et
