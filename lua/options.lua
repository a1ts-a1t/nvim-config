vim.opt.number = true
vim.opt.signcolumn = "yes"
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevelstart = 99
vim.opt.autoread = true
vim.opt.updatetime = 250

vim.g.mapleader = ";"

vim.diagnostic.config({
  virtual_text = false,
  signs = true,
  underline = true,
})

vim.opt.completeopt:append({ "menuone", "noselect", "popup" })
vim.o.winborder = "single"
