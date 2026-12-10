local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup

-- Create a single augroup for all autocmds
local rapaglaz_group = augroup("rapaglaz-group", { clear = true })

-- Setup global LSP keymaps once (with error handling)
local lsp_keymaps = require("rapaglaz.lsp.keymaps")
lsp_keymaps.setup_global_keymaps()

-- Highlight yanked and put text (e.g. yy, yap, p).
-- hl_op replaces vim.highlight.on_yank (deprecated in 0.13); defaults are
-- IncSearch and 150 ms.
autocmd({ "TextYankPost", "TextPutPost" }, {
  desc = "Highlight when yanking (copying) or putting text",
  group = rapaglaz_group,
  callback = function()
    vim.hl.hl_op()
  end,
})

-- Restore cursor position
autocmd("BufReadPost", {
  desc = "Restore cursor position when opening file",
  pattern = "*",
  group = rapaglaz_group,
  callback = function()
    local line = vim.fn.line("'\"")
    if
        line > 1
        and line <= vim.fn.line("$")
        and vim.bo.filetype ~= "commit"
        and vim.fn.index({ "xxd", "gitrebase" }, vim.bo.filetype) == -1
    then
      vim.cmd('normal! g`"')
    end
  end,
})

-- LSP attach event
autocmd("LspAttach", {
  desc = "Setup LSP keymaps when LSP attaches to buffer",
  group = rapaglaz_group,
  callback = function(event)
    -- reuse the module already required at the top of this file
    lsp_keymaps.setup_lsp_keymaps(event.buf)
  end,
})

-- Auto-resize splits when window is resized
autocmd("VimResized", {
  desc = "Resize splits when window is resized",
  group = rapaglaz_group,
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

-- Terminal settings
autocmd("TermOpen", {
  desc = "Terminal settings",
  group = rapaglaz_group,
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.scrolloff = 0

    -- Enter insert mode automatically
    vim.cmd("startinsert")
  end,
})

-- Remove trailing whitespace on save
-- Skipped for readonly/non-modifiable buffers, binary, and special filetypes
-- to avoid corrupting patches, diffs, git commits, etc.
local whitespace_excluded_ft = {
  diff = true,
  gitcommit = true,
  gitrebase = true,
  xxd = true,
  markdown = true, -- whitespace may be intentional (trailing 2-space newline)
}
autocmd("BufWritePre", {
  desc = "Remove trailing whitespace on save",
  pattern = "*",
  group = rapaglaz_group,
  callback = function()
    if not vim.bo.modifiable
        or vim.bo.readonly
        or vim.bo.binary
        or whitespace_excluded_ft[vim.bo.filetype]
    then
      return
    end
    -- Save cursor position
    local curpos = vim.api.nvim_win_get_cursor(0)
    -- Remove trailing whitespace
    vim.cmd([[%s/\s\+$//e]])
    -- Restore cursor position — guard against buffer becoming shorter after substitution
    local line_count = vim.api.nvim_buf_line_count(0)
    if curpos[1] <= line_count then
      vim.api.nvim_win_set_cursor(0, curpos)
    end
  end,
})

-- Create directory if it doesn't exist when saving
autocmd("BufWritePre", {
  desc = "Create directory if it doesn't exist",
  group = rapaglaz_group,
  callback = function(event)
    if event.match:match("^%w%w+://") then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

-- 'autoread' watches files since nvim 0.13, so FocusGained is not needed.
-- Terminal jobs (e.g. git, formatters) can finish between watcher events.
autocmd({ "TermClose", "TermLeave" }, {
  desc = "Check if file changed outside of Neovim",
  group = rapaglaz_group,
  command = "checktime",
})

-- Close NeoTree when it's the last window
autocmd("QuitPre", {
  desc = "Close NeoTree when it's the last window",
  group = rapaglaz_group,
  callback = function()
    local tree_wins = {}
    local floating_wins = {}
    local wins = vim.api.nvim_list_wins()
    for _, w in ipairs(wins) do
      local bufname = vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(w))
      if bufname:match("neo%-tree") ~= nil then
        table.insert(tree_wins, w)
      end
      if vim.api.nvim_win_get_config(w).relative ~= "" then
        table.insert(floating_wins, w)
      end
    end
    if 1 == #wins - #floating_wins - #tree_wins then
      for _, w in ipairs(tree_wins) do
        vim.api.nvim_win_close(w, true)
      end
    end
  end,
})
