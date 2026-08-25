-- ============================================================================
-- Neovim Keymaps
-- Partly ported from the usual .vimrc config, see:
--   https://bardos.dev/gists/dotfiles/_vimrc
-- ============================================================================
local opt = vim.opt
local g = vim.g
local keymap = vim.keymap.set
local api = vim.api
local fn = vim.fn

-- ---------------------------------------------------------------------------
-- General
-- ---------------------------------------------------------------------------

-- set leader key
vim.g.mapleader = " "


-- ---------------------------------------------------------------------------
-- Visual
-- ---------------------------------------------------------------------------

-- Currently disabled. Can lead to unexpected behaviour when using term.
keymap("n", "<leader>hh", "*N", { desc = "Highligh word occurences under cursor." })


-- ---------------------------------------------------------------------------
-- Coding
-- ---------------------------------------------------------------------------

-- Quickly insert an empty new line without entering insert mode
keymap("n", "<leader>o", "o<Esc>")
keymap("n", "<leader>O", "O<Esc>")

-- toggle colorcolumn
function ToggleColorColumns()
    if vim.wo.colorcolumn == "" then
        vim.wo.colorcolumn = "81,89,121"

        -- Set different colors for different columns
        -- in NVIM, only one ColorColumn color is supported out of the box
        vim.cmd([[highlight ColorColumn guibg=#9E1E1E]])
    else
	-- reset
        vim.wo.colorcolumn = ""
        vim.cmd([[highlight ColorColumn guibg=#212121]])
        vim.opt.cursorline = true -- keep horizontal line
    end
end

vim.api.nvim_set_keymap(
    "n",
    "<leader>m",
    ":lua ToggleColorColumns()<CR>",
    { desc = "Toggle colorcolumn for 80, 88 and 120 line characters.", noremap = true, silent = true }
)

-- Make it possible to paste many times over selected text
keymap("v", "<expr> p", "'pgv\"'.v:register.'y`>'")
keymap("v", "<expr> P", "'Pgv\"'.v:register.'y`>'")

-- show vertical bar when one line in buffer is longer than 88 chars
-- toggle on/off with <leader>hl
vim.g.long_line_guide_enabled = true

local max_len = 88
local colorcol = tostring(max_len + 1)

local function buffer_has_long_line(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()

  if not vim.api.nvim_buf_is_valid(bufnr) then
    return false
  end

  local line_count = vim.api.nvim_buf_line_count(bufnr)
  for i = 1, line_count do
    local line = vim.fn.getbufline(bufnr, i)[1]
    if line and vim.fn.strdisplaywidth(line) > max_len then
      return true
    end
  end

  return false
end

local function update_colorcolumn(winid)
  winid = winid or vim.api.nvim_get_current_win()
  local bufnr = vim.api.nvim_win_get_buf(winid)

  local show = vim.g.long_line_guide_enabled and buffer_has_long_line(bufnr)
  vim.wo[winid].colorcolumn = show and colorcol or ""
end

local function update_all_windows()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_is_valid(win) then
      update_colorcolumn(win)
    end
  end
end

local group = vim.api.nvim_create_augroup("LongLineGuide", { clear = true })

vim.api.nvim_create_autocmd({
  "BufEnter",
  "BufWinEnter",
  "TextChanged",
  "TextChangedI",
  "InsertLeave",
  "WinEnter",
}, {
  group = group,
  callback = function()
    update_colorcolumn()
  end,
})

keymap("n", "<leader>hl", function()
  vim.g.long_line_guide_enabled = not vim.g.long_line_guide_enabled
  update_all_windows()
  vim.notify(
    "Show vertical line when one line longer than 88 chars: "
      .. (vim.g.long_line_guide_enabled and "enabled" or "disabled")
  )
end, { desc = "Toggle long-line guide" })

vim.schedule(update_all_windows)
-- END vertical bar

-- Copilot change accept
keymap('i', '<C-l>', 'copilot#Accept("\\<CR>")', {
    expr = true,
    replace_keycodes = false
})
g.copilot_no_tab_map = true


-- ----------------------------------------------------------------------------
-- Buffers
-- ----------------------------------------------------------------------------

keymap("n", "<leader>bn", "<cmd>bnext<CR>", { desc = "Next buffer" })
keymap("n", "<leader>bp", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
keymap("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "Delete buffer" })
keymap("n", "<leader>ls", "<cmd>ls<CR>:b ", { desc = "List buffers" })


-- ---------------------------------------------------------------------------
-- Python
-- ---------------------------------------------------------------------------
keymap(
    "n", "<F2>", "<cmd>exec winheight(0)/4.'split' | terminal python3 %<CR>",
    { desc = "Executes current file in python3." }
)
