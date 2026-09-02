vim.pack.add {
  -- `async.nvim` is only required for Neovim 0.12. If you are using Neovim 0.13, you don't need it
  'https://github.com/lewis6991/async.nvim',
  'https://github.com/theprimeagen/refactoring.nvim',
}

-- calling `require("refactoring").setup()` is not required for the plugin to work
local keymap = vim.keymap

keymap.set({ 'n', 'x' }, '<leader>rs', function()
  -- this keymap doesn't select any textobject by default, so you may need to provide one each time you use it.
  require('refactoring').select_refactor()
end, { desc = 'Select refactor' })
