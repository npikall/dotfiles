-- Highlight jj (and git) conflict markers in Neovim.
-- Loaded by lua/custom/plugins/init.lua (needs `stow -R nvim` after adding).
--
-- jj "diff" style:            git/"snapshot" style:
--   <<<<<<< Conflict 1 of 1     <<<<<<< / +++++++ / ------- / |||||||
--   %%%%%%% diff base->side     =======
--   \\\\\\\ to: side #1         >>>>>>>
--   +++++++ contents of side
--   >>>>>>> Conflict ends
-- Inside a %%%%%%% section, "+" / "-" lines get DiffAdd / DiffDelete.

local ns = vim.api.nvim_create_namespace 'jj_conflicts'

local function set_hl()
  vim.api.nvim_set_hl(0, 'JJConflictMarker', { link = 'DiffText', default = true })
  vim.api.nvim_set_hl(0, 'JJConflictAdd', { link = 'DiffAdd', default = true })
  vim.api.nvim_set_hl(0, 'JJConflictDelete', { link = 'DiffDelete', default = true })
  vim.api.nvim_set_hl(0, 'JJConflictSide', { link = 'DiffChange', default = true })
end

-- Returns the marker character and its length if `line` is a conflict marker
-- (7+ repeats, followed by end of line or a space), otherwise nil.
local function marker_char(line)
  local c = line:sub(1, 1)
  if not c:match '[<>%%%+\\%-|=]' then return nil end
  local run = line:match('^' .. vim.pesc(c) .. '+')
  if #run < 7 then return nil end
  local after = line:sub(#run + 1, #run + 1)
  if after ~= '' and after ~= ' ' then return nil end
  return c, #run
end

local function line_hl(buf, lnum, group) vim.api.nvim_buf_set_extmark(buf, ns, lnum, 0, { line_hl_group = group, priority = 200 }) end

local function highlight(buf)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  if vim.api.nvim_buf_line_count(buf) > 20000 then return end

  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local in_conflict = false
  local section = nil -- "diff" | "side"
  local marker_len = nil -- jj lengthens markers when content contains marker-like lines

  for i, line in ipairs(lines) do
    local lnum = i - 1
    local c, len = marker_char(line)
    -- Inside a conflict, only markers of the opening marker's length count;
    -- e.g. a removed "------" line shows up as "-------" in a diff section.
    if in_conflict and c and len ~= marker_len then c = nil end

    if c == '<' then
      in_conflict, section, marker_len = true, nil, len
      line_hl(buf, lnum, 'JJConflictMarker')
    elseif in_conflict and c == '>' then
      in_conflict, section = false, nil
      line_hl(buf, lnum, 'JJConflictMarker')
    elseif in_conflict and c then
      -- %%%%%%% starts a diff section; \\\\\\\ is its "to:" line.
      if c == '%' or c == '\\' then
        section = 'diff'
      else
        section = 'side'
      end
      line_hl(buf, lnum, 'JJConflictMarker')
    elseif in_conflict and section == 'diff' then
      local first = line:sub(1, 1)
      if first == '+' then
        line_hl(buf, lnum, 'JJConflictAdd')
      elseif first == '-' then
        line_hl(buf, lnum, 'JJConflictDelete')
      end
    end
  end
end

set_hl()

local group = vim.api.nvim_create_augroup('JJConflicts', { clear = true })

vim.api.nvim_create_autocmd('ColorScheme', { group = group, callback = set_hl })

vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufEnter', 'BufWritePost', 'TextChanged', 'InsertLeave' }, {
  group = group,
  callback = function(args) highlight(args.buf) end,
})

-- Jump between conflicts: ]x / [x
vim.keymap.set('n', ']x', function() vim.fn.search([[^<\{7,}\( \|$\)]], 'W') end, { desc = 'Next conflict' })
vim.keymap.set('n', '[x', function() vim.fn.search([[^<\{7,}\( \|$\)]], 'bW') end, { desc = 'Previous conflict' })
