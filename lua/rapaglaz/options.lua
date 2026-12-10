-- Login shell is fish; force zsh so that :!, system() and :terminal get POSIX syntax
local zsh = vim.fn.exepath("zsh")
if zsh ~= "" then
  vim.opt.shell = zsh
end

-- Highlight current line
vim.opt.cursorline = true
vim.opt.cursorlineopt = "number"

vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.breakindent = true -- wrapped lines maintain indent

-- Shows the effects of substitute etc. as you type
vim.opt.inccommand = "split"

-- Smart case-insensitive search
vim.opt.ignorecase = true
vim.opt.smartcase = true -- case-sensitive if uppercase is used

vim.opt.termguicolors = true

-- Since nvim 0.13 virtual_lines.current_line is applied on CursorHold, so
-- 'updatetime' is the delay before the diagnostic of the current line appears.
vim.opt.updatetime = 200
vim.opt.timeoutlen = 300 -- for which-key

vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undofile = true
vim.opt.undodir = vim.fn.stdpath("state") .. "/undo"

vim.opt.hlsearch = true
vim.opt.incsearch = true

vim.opt.scrolloff = 7
vim.opt.sidescrolloff = 8 -- horizontal scroll offset
vim.opt.signcolumn = "yes" -- always show sign column
vim.opt.conceallevel = 2 -- for markdown and other files
vim.opt.isfname:append("@-@")

-- Disable word wrap, enable temporarily with `:set wrap` when needed
vim.opt.wrap = false

-- Set completeopt to have a better completion experience
-- https://neovim.io/doc/user/options.html
-- 'preview' removed: with nvim-cmp managing its own doc window it causes
-- spurious split flicker and is meaningless here.
vim.opt.completeopt = "menuone,noselect,noinsert"
vim.opt.pumheight = 10 -- max completion items to show

-- Split windows appear below, not above
vim.opt.splitbelow = true

-- Split windows appear to the right instead of left
vim.opt.splitright = true

-- Diagnostics configuration
vim.diagnostic.config({
  virtual_text = false,
  virtual_lines = { current_line = true }, -- nvim 0.11: show inline only for current line
  -- signs = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "●", -- or other icon, e.g. ""
      [vim.diagnostic.severity.WARN] = "●", -- or other icon, e.g. ""
      [vim.diagnostic.severity.INFO] = "●", -- or other icon, e.g. ""
      [vim.diagnostic.severity.HINT] = "●", -- or other icon, e.g. ""
    },
  },
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = {
    border = "rounded",
    source = "if_many",
    header = "",
    prefix = "",
    focusable = false,
    style = "minimal",
  },
})

-- Manual diagnostics only (use <leader>e to show)
-- Auto-show disabled for cleaner experience

-- Disable log because it's slowing down Neovim
vim.lsp.log.set_level(vim.log.levels.OFF)

-- Disable legacy remote providers — not needed with a pure Lua config.
-- Mason and LSP servers use system Node/Python directly, not these bridges.
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

-- Disable vertical and horizontal scrolling in editor
vim.opt.mousescroll = "hor:0"
