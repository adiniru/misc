-- ==========================================================================
-- 1. GLOBAL SETTINGS & UI  (Neovim 0.6 compatible)
-- ==========================================================================
vim.g.mapleader = " "

vim.cmd("colorscheme slate")
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.signcolumn = "yes"
vim.opt.termguicolors = true

-- GENERAL BEHAVIOR
vim.opt.mouse = "a"
vim.opt.scrolloff = 8
vim.opt.wrap = false
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.updatetime = 300

-- SEARCH
vim.opt.incsearch = true
vim.opt.hlsearch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- DEFAULT INDENTATION
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

-- TRANSPARENT BACKGROUND
vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalNC", { bg = "none" })
vim.api.nvim_set_hl(0, "SignColumn", { bg = "none" })
vim.api.nvim_set_hl(0, "EndOfBuffer", { bg = "none" })


-- ==========================================================================
-- 2. FILETYPE-SPECIFIC AUTOCMDS
-- ==========================================================================
vim.cmd([[
  augroup init_filetypes
    autocmd!

    " Disable auto-commenting on new lines
    autocmd FileType * setlocal formatoptions-=c formatoptions-=r formatoptions-=o

    " Python
    autocmd FileType python setlocal tabstop=4 shiftwidth=4 expandtab

    " JSON
    autocmd FileType json setlocal tabstop=2 shiftwidth=2 expandtab

    " YAML
    autocmd FileType yaml setlocal tabstop=2 shiftwidth=2 expandtab

    " SystemVerilog / Verilog
    autocmd FileType verilog,systemverilog setlocal tabstop=4 shiftwidth=4

    " Netrw fixes
    autocmd FileType netrw setlocal bufhidden=wipe

  augroup END
]])

-- Netrw: restore <C-l> for window navigation (must be done in Lua for buffer-local)
vim.api.nvim_create_autocmd("FileType", {
  pattern = "netrw",
  callback = function()
    vim.keymap.set("n", "<C-l>", "<C-w>l", { buffer = true, silent = true })
  end,
})

-- TMUX: rename window to current file
vim.api.nvim_create_autocmd({ "BufEnter", "BufFilePost" }, {
  callback = function()
    if vim.env.TMUX then
      local name = vim.fn.expand("%:t")
      if name == "" then name = "[No Name]" end
      vim.fn.system({ "tmux", "rename-window", name })
    end
  end,
})


-- ==========================================================================
-- 3. KEYMAPS & SHORTCUTS
-- ==========================================================================
local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- BASIC SHORTCUTS
map("n", "<leader>w", "<cmd>w<CR>", opts)
map("n", "<leader>q", "<cmd>q<CR>", opts)
map("n", "<leader>nh", "<cmd>nohlsearch<CR>", opts)

-- SUPER SCROLL (normal mode only)
map("n", "J", "5j", opts)
map("n", "K", "5k", opts)

-- MOVE SELECTED BLOCK (Visual Mode) — Alt+j/k avoids J/K conflict
map("v", "<M-j>", ":m '>+1<CR>gv=gv", opts)
map("v", "<M-k>", ":m '<-2<CR>gv=gv", opts)

-- WINDOW NAVIGATION
map("n", "<C-h>", "<C-w>h", opts)
map("n", "<C-j>", "<C-w>j", opts)
map("n", "<C-k>", "<C-w>k", opts)
map("n", "<C-l>", "<C-w>l", opts)

-- WINDOW RESIZING
map("n", "<C-Up>",    "<C-w>+", opts)
map("n", "<C-Down>",  "<C-w>-", opts)
map("n", "<C-Left>",  "<C-w><", opts)
map("n", "<C-Right>", "<C-w>>", opts)

map("n", "<leader>rh+", "<cmd>resize +5<CR>", opts)
map("n", "<leader>rh-", "<cmd>resize -5<CR>", opts)
map("n", "<leader>rw+", "<cmd>vertical resize +5<CR>", opts)
map("n", "<leader>rw-", "<cmd>vertical resize -5<CR>", opts)
map("n", "<leader>re",  "<cmd>wincmd =<CR>", opts)

-- TAB MANAGEMENT
map("n", "<leader>tc", "<cmd>tabnew<CR>", opts)
map("n", "<leader>tx", "<cmd>tabclose<CR>", opts)
map("n", "<leader>to", "<cmd>tabonly<CR>", opts)
map("n", "<leader>tl", "<cmd>tabnext<CR>", opts)
map("n", "<leader>th", "<cmd>tabprevious<CR>", opts)
map("n", "<leader>tm", function()
  local pos = vim.fn.input("Move tab to position: ")
  if pos ~= "" then vim.cmd("tabmove " .. pos) end
end, opts)

-- BUFFER SHORTCUTS
map("n", "<leader>bn", "<cmd>bnext<CR>", opts)
map("n", "<leader>bp", "<cmd>bprevious<CR>", opts)
map("n", "<leader>bd", "<cmd>bdelete<CR>", opts)
map("n", "<leader>bl", "<cmd>ls<CR>", opts)
map("n", "<leader>bs", ":bbuffer ", { noremap = true })
map("n", "<leader>bj", function()
  local num = tonumber(vim.fn.input("Enter buffer number: "))
  if num then vim.cmd("buffer " .. num) end
end, { noremap = true })

-- TERMINAL ESCAPE
map("t", "<Esc>", [[<C-\><C-n>]], opts)


-- ==========================================================================
-- 4. EXTERNAL FORMATTERS / LINTERS
-- ==========================================================================

-- JSON Format (jq)
map("n", "<leader>fj", function()
  if vim.fn.executable("jq") == 1 then
    vim.cmd("%!jq .")
  else print("jq not found") end
end, opts)

-- Python Format (black)
map("n", "<leader>fp", function()
  if vim.fn.executable("black") == 1 then
    vim.cmd("silent %!black -")
    vim.cmd("edit!")
  else print("black not found") end
end, opts)

-- YAML Check (yamllint)
map("n", "<leader>fy", function()
  if vim.fn.executable("yamllint") == 1 then
    vim.cmd("!yamllint %")
  else print("yamllint not found") end
end, opts)


-- ==========================================================================
-- 5. NETRW (FILE EXPLORER) CONFIGURATION
-- ==========================================================================
vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 3
vim.g.netrw_winsize = 25
vim.g.netrw_browse_split = 0
vim.g.netrw_altv = 1

map("n", "<leader>e", "<cmd>Lexplore<CR>", opts)

vim.cmd([[
  command! Ex  let g:netrw_browse_split=0 | Explore
  command! Tex let g:netrw_browse_split=3 | Hexplore
]])
