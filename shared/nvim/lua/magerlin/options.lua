vim.diagnostic.config({
  virtual_lines = {
    -- Only show virtual line diagnostics for the current cursor line
    current_line = true,
  },
})

local o = vim.o
o.nu = true
o.relativenumber = true
o.clipboard = "unnamedplus"

o.spell = true
o.spelllang = "en"

o.ignorecase = true
o.smartcase = true

o.scrolloff = 8

o.foldmethod = "expr"
o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
o.foldenable = true
o.foldlevel = 99
o.foldlevelstart = 99

o.expandtab = true
o.shiftwidth = 2
o.smartindent = true
o.tabstop = 2
o.softtabstop = 2

o.smartindent = true

o.wrap = false

o.swapfile = false
o.backup = false

o.incsearch = true
o.termguicolors = true

o.completeopt = "menu,menuone,noselect,fuzzy"
o.winborder = "none"
o.pumborder = "rounded"

o.signcolumn = "yes"
vim.opt.isfname:append("@-@")

o.updatetime = 50
vim.on_key(function(char)
  if vim.fn.mode() == "n" then
    local new_hlsearch =
        vim.tbl_contains({ "<CR>", "n", "N", "z", "zz", "*", "#", "?", "/" }, vim.fn.keytrans(char))
    if vim.opt.hlsearch:get() ~= new_hlsearch then
      vim.opt.hlsearch = new_hlsearch
    end
  end
end, vim.api.nvim_create_namespace("auto_hlsearch"))

-- Copilot chat
-- vim.g.copilot_no_tab_map = true WAT
vim.g.copilot_hide_during_completion = false
vim.g.copilot_proxy_strict_ssl = false
vim.g.copilot_settings = { selectedCompletionModel = "gpt-41-copilot" }

-- Comfy line numbers, apparently default setup is required to call :(
require("comfy-line-numbers").setup()
