-- ============================================================================
-- Basic Neovim options
-- Ported from the usual .vimrc config, see:
--   https://bardos.dev/gists/dotfiles/_vimrc
-- ============================================================================
local opt = vim.opt
local g = vim.g
local keymap = vim.keymap.set
local api = vim.api
local fn = vim.fn


-- ----------------------------------------------------------------------------
-- GENERAL
-- ----------------------------------------------------------------------------
opt.shell = "/bin/bash"
opt.termguicolors = true
opt.cursorline = true
opt.mouse = ""  -- disable per default
opt.clipboard = "unnamedplus"


-- ----------------------------------------------------------------------------
-- Editing behavior
-- ----------------------------------------------------------------------------

opt.backspace = { "indent", "eol", "start" }
opt.hidden = true
opt.confirm = true
opt.autoread = true


-- ----------------------------------------------------------------------------
-- Display
-- ----------------------------------------------------------------------------

opt.number = false
opt.relativenumber = false

opt.scrolloff = 5
opt.sidescrolloff = 5

-- No gray sign column / vertical bar.
opt.signcolumn = "no"

-- wrapping enabled
opt.wrap = true
opt.linebreak = true
opt.breakindent = true

-- Invisible characters are off by default.
-- Toggle with <leader>l.
opt.list = false
opt.listchars = {
  tab = "»·",
  trail = "·",
  extends = ">",
  precedes = "<",
  nbsp = "+",
}

keymap("n", "<leader>l", function()
  opt.list = not vim.o.list
end, {
  desc = "Toggle invisible characters",
})


-- ----------------------------------------------------------------------------
-- Indentation
-- ----------------------------------------------------------------------------

opt.autoindent = true
opt.smartindent = false

opt.expandtab = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4

opt.copyindent = true
opt.preserveindent = true


-- ----------------------------------------------------------------------------
-- Splits
-- ----------------------------------------------------------------------------

opt.splitbelow = true
opt.splitright = true


-- ----------------------------------------------------------------------------
-- Editing
-- ----------------------------------------------------------------------------

--  On newline, using c (insert comment leader automatically), r (after hitting
--  enter), o (after hitting o or O)
--  Source: https://superuser.com/questions/271023/can-i-disable-continuation-of-comments-to-the-next-line-in-vim
opt.formatoptions = "cro"

-- Do not conceil backticks `, and other symbols in markdown
-- Source: https://vi.stackexchange.com/a/24396
vim.g["vim_json_syntax_conceal"] = 0
vim.g["vim_markdown_conceal"] = 0
vim.g["vim_markdown_conceal_code_blocks"] = 0

-- highlight extra whitespace
vim.api.nvim_set_hl(0, 'ExtraWhitespace', { bg = "#84151a" })
vim.cmd.match({ 'ExtraWhitespace', '/\\s\\+$/' })


-- ----------------------------------------------------------------------------
-- Others
-- ----------------------------------------------------------------------------

-- set python provider to system-wide python with the installed pynvim package
vim.g.python3_host_prog = '/opt/venv/bin/python'

-- set diagnostics
vim.diagnostic.config({
    underline = true,
    virtual_text = true,
    signs = false,
    update_in_insert = false,
    severity_sort = true,
})
