-- [[ Configure Treesitter ]]
-- See `:help nvim-treesitter` (main branch). Highlighting and folds come from
-- Neovim itself; nvim-treesitter provides parsers, queries and indentexpr.

-- Parsers to keep installed. Requires `tree-sitter` CLI and a C compiler.
local ensure_installed = {
  "c",
  "cpp",
  "go",
  "lua",
  "python",
  "rust",
  "tsx",
  "javascript",
  "typescript",
  "vimdoc",
  "vim",
  "bash",
}

local ts = require "nvim-treesitter"
local missing = vim.tbl_filter(function(lang)
  return not vim.tbl_contains(ts.get_installed(), lang)
end, ensure_installed)
if #missing > 0 then
  ts.install(missing)
end

require("nvim-treesitter-textobjects").setup {
  select = {
    lookahead = true, -- Automatically jump forward to textobj, similar to targets.vim
  },
  move = {
    set_jumps = true, -- whether to set jumps in the jumplist
  },
}

local select = require "nvim-treesitter-textobjects.select"
local move = require "nvim-treesitter-textobjects.move"

-- { lhs, capture, desc }
local select_maps = {
  { "a=", "@assignment.outer", "Select outer part of an assignment" },
  { "i=", "@assignment.inner", "Select inner part of an assignment" },
  { "l=", "@assignment.lhs", "Select left hand side of an assignment" },
  { "r=", "@assignment.rhs", "Select right hand side of an assignment" },
  { "aa", "@parameter.outer", "Select outer part of a parameter/argument" },
  { "ia", "@parameter.inner", "Select inner part of a parameter/argument" },
  { "ai", "@conditional.outer", "Select outer part of a conditional" },
  { "ii", "@conditional.inner", "Select inner part of a conditional" },
  { "al", "@loop.outer", "Select outer part of a loop" },
  { "il", "@loop.inner", "Select inner part of a loop" },
  { "af", "@call.outer", "Select outer part of a function call" },
  { "if", "@call.inner", "Select inner part of a function call" },
  { "am", "@function.outer", "Select outer part of a method/function definition" },
  { "im", "@function.inner", "Select inner part of a method/function definition" },
  { "ac", "@class.outer", "Select outer part of a class" },
  { "ic", "@class.inner", "Select inner part of a class" },
}

-- { lhs, move function, capture, query group, desc }
local move_maps = {
  { "]f", "goto_next_start", "@call.outer", "textobjects", "Next function call start" },
  { "]m", "goto_next_start", "@function.outer", "textobjects", "Next method/function def start" },
  { "]c", "goto_next_start", "@class.outer", "textobjects", "Next class start" },
  { "]i", "goto_next_start", "@conditional.outer", "textobjects", "Next conditional start" },
  { "]l", "goto_next_start", "@loop.outer", "textobjects", "Next loop start" },
  { "]s", "goto_next_start", "@local.scope", "locals", "Next scope" },
  { "]z", "goto_next_start", "@fold", "folds", "Next fold" },

  { "]F", "goto_next_end", "@call.outer", "textobjects", "Next function call end" },
  { "]M", "goto_next_end", "@function.outer", "textobjects", "Next method/function def end" },
  { "]C", "goto_next_end", "@class.outer", "textobjects", "Next class end" },
  { "]I", "goto_next_end", "@conditional.outer", "textobjects", "Next conditional end" },
  { "]L", "goto_next_end", "@loop.outer", "textobjects", "Next loop end" },

  { "[f", "goto_previous_start", "@call.outer", "textobjects", "Prev function call start" },
  { "[m", "goto_previous_start", "@function.outer", "textobjects", "Prev method/function def start" },
  { "[c", "goto_previous_start", "@class.outer", "textobjects", "Prev class start" },
  { "[i", "goto_previous_start", "@conditional.outer", "textobjects", "Prev conditional start" },
  { "[l", "goto_previous_start", "@loop.outer", "textobjects", "Prev loop start" },

  { "[F", "goto_previous_end", "@call.outer", "textobjects", "Prev function call end" },
  { "[M", "goto_previous_end", "@function.outer", "textobjects", "Prev method/function def end" },
  { "[C", "goto_previous_end", "@class.outer", "textobjects", "Prev class end" },
  { "[I", "goto_previous_end", "@conditional.outer", "textobjects", "Prev conditional end" },
  { "[L", "goto_previous_end", "@loop.outer", "textobjects", "Prev loop end" },
}

-- Buffer-local maps, set only where a parser is active. Being buffer-local
-- they also take precedence over global maps, like the old master-branch
-- attach behaviour.
local function set_buffer_maps(buf)
  for _, m in ipairs(select_maps) do
    vim.keymap.set({ "x", "o" }, m[1], function()
      select.select_textobject(m[2], "textobjects")
    end, { buffer = buf, desc = m[3] })
  end
  for _, m in ipairs(move_maps) do
    vim.keymap.set({ "n", "x", "o" }, m[1], function()
      move[m[2]](m[3], m[4])
    end, { buffer = buf, desc = m[5] })
  end

  -- Incremental selection, using Neovim's built-in `an` / `in` (:h v_an).
  vim.keymap.set("n", "<CR>", "van", { buffer = buf, remap = true, desc = "Start node selection" })
  vim.keymap.set("x", "<CR>", "an", { buffer = buf, remap = true, desc = "Expand to parent node" })
  vim.keymap.set("x", "<BS>", "in", { buffer = buf, remap = true, desc = "Shrink to child node" })
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("danielpclin-treesitter", { clear = true }),
  desc = "Start treesitter highlight, indent and textobjects",
  callback = function(args)
    local buf = args.buf
    -- Fails (and we skip) when no parser is installed for this filetype.
    if not pcall(vim.treesitter.start, buf) then
      return
    end
    local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
    if lang and vim.treesitter.query.get(lang, "indents") then
      vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
    set_buffer_maps(buf)
  end,
})

local ts_repeat_move = require "nvim-treesitter-textobjects.repeatable_move"

-- vim way: ; goes to the direction you were moving.
vim.keymap.set({ "n", "x", "o" }, ";", ts_repeat_move.repeat_last_move)
vim.keymap.set({ "n", "x", "o" }, ",", ts_repeat_move.repeat_last_move_opposite)

-- Optionally, make builtin f, F, t, T also repeatable with ; and ,
vim.keymap.set({ "n", "x", "o" }, "f", ts_repeat_move.builtin_f_expr, { expr = true })
vim.keymap.set({ "n", "x", "o" }, "F", ts_repeat_move.builtin_F_expr, { expr = true })
vim.keymap.set({ "n", "x", "o" }, "t", ts_repeat_move.builtin_t_expr, { expr = true })
vim.keymap.set({ "n", "x", "o" }, "T", ts_repeat_move.builtin_T_expr, { expr = true })

-- vim: ts=2 sts=2 sw=2 et