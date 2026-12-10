-- [[ Setting options ]]
-- See `:help vim.o`
-- NOTE: You can change these options as you wish!

-- Set highlight on search
vim.opt.hlsearch = false
vim.opt.incsearch = true

-- Make line numbers default
vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

vim.opt.smartindent = true

vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = os.getenv "HOME" .. "/.vim/undodir"
vim.opt.undofile = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.opt.scrolloff = 8

vim.opt.colorcolumn = "80"
vim.opt.cursorline = true

-- Setup folds with treesitter
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldenable = false

-- Enable mouse mode
vim.opt.mouse = "a"

-- WSL clipboard: use win32yank so yanks reach the Windows system clipboard.
-- IMPORTANT: run a copy of win32yank.exe that lives on the *Windows*
-- filesystem. Launching it from the WSL (9p) filesystem adds a 3-5s
-- cold-start penalty to every yank after a short idle; a Windows-native
-- copy launches in ~0.05s. cache_enabled = 0 avoids stale reads.
if vim.fn.has "wsl" == 1 then
  local win32yank = "/mnt/c/Users/danielpclin/bin/win32yank.exe"
  if vim.fn.executable(win32yank) == 0 then
    win32yank = "win32yank.exe" -- fall back to whatever is on PATH
  end
  if vim.fn.executable(win32yank) == 1 then
    vim.g.clipboard = {
      name = "win32yank",
      copy = {
        ["+"] = { win32yank, "-i", "--crlf" },
        ["*"] = { win32yank, "-i", "--crlf" },
      },
      paste = {
        ["+"] = { win32yank, "-o", "--lf" },
        ["*"] = { win32yank, "-o", "--lf" },
      },
      cache_enabled = 0,
    }
  end
end

-- Sync clipboard between OS and Neovim.
--  Schedule the setting after `UiEnter` because it can increase startup-time.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
vim.schedule(function()
  vim.opt.clipboard = 'unnamedplus'
end)

-- Enable break indent
vim.opt.breakindent = true

-- Save undo history
vim.opt.undofile = true

-- Case-insensitive searching UNLESS \C or capital in search
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Keep signcolumn on by default
vim.opt.signcolumn = "yes"

-- Decrease update time
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300

-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Preview substitutions live, as you type!
vim.opt.inccommand = 'split'

-- Set completeopt to have a better completion experience
vim.opt.completeopt = "menuone,noselect"

-- NOTE: You should make sure your terminal supports this
vim.opt.termguicolors = true

-- Set grep max memory
vim.opt.maxmempattern = 5000

-- vim: ts=2 sts=2 sw=2 et
