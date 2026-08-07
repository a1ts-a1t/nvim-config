return {
    {
        "NeogitOrg/neogit",
        lazy = true,
        dependencies = {
            "esmuellert/codediff.nvim",
            "nvim-telescope/telescope.nvim",
            "m00qek/baleia.nvim",
        },
        cmd = "Neogit",
        opts = {
            graph_style = (function()
                local term = os.getenv("TERM")
                if term == "xterm-kitty" then
                    return "kitty"
                end

                return "ascii"
            end)()
        },
        keys = {
            { "<leader>git", "<cmd>Neogit<cr>", desc = "Show Neogit UI" }
        }
    },
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        opts = {
            -- buffer-local so the mapping only exists in tracked files
            on_attach = function(bufnr)
                vim.keymap.set("n", "<leader>blame", require("gitsigns").blame_line, {
                    buffer = bufnr,
                    desc = "Blame Line",
                })
            end,
        },
    },
}
