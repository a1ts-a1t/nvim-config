vim.opt.number = true
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.termguicolors = true

vim.g.mapleader = ";"

vim.diagnostic.config({
    virtual_text = false,
    signs = true,
    underline = true,
})

vim.opt.completeopt:append({ "menuone", "noselect", "popup" })
vim.o.winborder = "single"

