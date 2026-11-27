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
      end)(),
    },
    keys = {
      { "<leader>git", "<cmd>Neogit<cr>", desc = "Show Neogit UI" },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      on_attach = function(bufnr)
        local gs = require("gitsigns")

        vim.keymap.set("n", "]h", gs.next_hunk, {
          buffer = bufnr,
          desc = "Next Hunk",
        })
        vim.keymap.set("n", "[h", gs.prev_hunk, {
          buffer = bufnr,
          desc = "Previous Hunk",
        })

        vim.keymap.set("n", "<leader>diff", function()
          local popup = require("gitsigns.popup")

          if popup.is_open("hunk") then
            popup.close("hunk")
          else
            require("gitsigns").preview_hunk()
          end
        end, {
          buffer = bufnr,
          desc = "Toggle Hunk Preview",
        })

        vim.keymap.set("n", "<esc>", function()
          require("gitsigns.popup").close("hunk")
        end, {
          buffer = bufnr,
          desc = "Close Hunk Preview",
        })
      end,
    },
  },
}
