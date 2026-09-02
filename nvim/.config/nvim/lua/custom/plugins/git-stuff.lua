-- Git porcelain for Neovim
-- https://github.com/tpope/vim-fugitive
--
-- NOTE: gitsigns itself is set up in `init.lua`, and its recommended keymaps
-- come from `kickstart.plugins.gitsigns`, so only the shorthands live here.

vim.pack.add { 'https://github.com/tpope/vim-fugitive' }

vim.keymap.set('n', '<leader>gp', function() require('gitsigns').preview_hunk() end, { desc = 'Git [p]review hunk' })
vim.keymap.set('n', '<leader>gt', function() require('gitsigns').toggle_current_line_blame() end, { desc = 'Git [t]oggle line blame' })

-- jj blame: annotate split, scroll-locked to the file (gitsigns blame needs .git)
vim.keymap.set('n', '<leader>gb', function()
  local file = vim.fn.expand '%:p'
  local tmpl = 'commit.change_id().shortest(8) ++ " " ++ pad_end(12, truncate_end(12, commit.author().name()))'
    .. ' ++ " " ++ commit.author().timestamp().local().format("%Y-%m-%d") ++ "\\n"'
  local out = vim.fn.systemlist { 'jj', 'file', 'annotate', '-T', tmpl, file }
  if vim.v.shell_error ~= 0 then
    return vim.notify(table.concat(out, '\n'), vim.log.levels.ERROR)
  end

  local src_win, line = vim.api.nvim_get_current_win(), vim.fn.line '.'
  vim.cmd 'leftabove vnew'
  local buf = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, out)
  vim.bo[buf].buftype, vim.bo[buf].bufhidden, vim.bo[buf].modifiable = 'nofile', 'wipe', false
  vim.wo.number, vim.wo.relativenumber, vim.wo.wrap = false, false, false
  vim.cmd('vertical resize 34 | ' .. line)
  vim.wo.scrollbind, vim.wo.cursorbind = true, true
  vim.keymap.set('n', 'q', '<cmd>close<cr>', { buffer = buf })
  vim.keymap.set('n', '<cr>', function()
    vim.cmd('vert term jj show ' .. vim.fn.expand '<cword>')
  end, { buffer = buf })

  vim.api.nvim_set_current_win(src_win)
  vim.wo.scrollbind, vim.wo.cursorbind = true, true
  vim.cmd 'syncbind'
end, { desc = 'jj [b]lame (annotate)' })
