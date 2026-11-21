local closers = { ")", "]", "}", '"', "'", "`" }

local function hop_over_closer(forward)
  local mode = vim.api.nvim_get_mode().mode
  if mode ~= "i" and mode ~= "s" then
    return nil
  end

  local line, col = vim.fn.getline("."), vim.fn.col(".")
  local char = forward and line:sub(col, col) or line:sub(col - 1, col - 1)

  if vim.tbl_contains(closers, char) then
    local key = forward and "<Right>" or "<Left>"
    return vim.api.nvim_replace_termcodes(key, true, true, true)
  end
end

local function marks_picker(opts)
  opts = opts or {}
  local pickers = require("telescope.pickers")
  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local actions = require("telescope.actions")
  local action_state = require("telescope.actions.state")

  local candidates = {}
  local seen = {}

  local git_dir = vim.fn.finddir(".git", vim.fn.getcwd() .. ";")
  local root = git_dir ~= "" and vim.fn.fnamemodify(git_dir, ":h") or vim.fn.getcwd()
  root = vim.fn.fnamemodify(root, ":p"):gsub("/+$", "") .. "/"

  local function add(char, buf, file, lnum, col)
    if seen[char] then
      return
    end
    -- skip marks outside the project (and unnamed buffers)
    if file == "" or vim.fn.fnamemodify(file, ":p"):sub(1, #root) ~= root then
      return
    end
    seen[char] = true
    table.insert(candidates, { mark = char, buf = buf, file = file, lnum = lnum, col = col })
  end

  -- lowercase marks are buffer-local; only the current buffer's are reachable
  for _, m in ipairs(vim.fn.getmarklist(vim.api.nvim_get_current_buf())) do
    local char = m.mark:sub(2, 2)
    if char:match("%l") then
      add(char, m.pos[1], vim.api.nvim_buf_get_name(m.pos[1]), m.pos[2], m.pos[3])
    end
  end

  -- uppercase and numbered marks are global and jump across files
  for _, m in ipairs(vim.fn.getmarklist()) do
    local char = m.mark:sub(2, 2)
    if char:match("%w") then
      add(char, m.pos[1] ~= 0 and m.pos[1] or vim.fn.bufnr(m.file), m.file, m.pos[2], m.pos[3])
    end
  end

  local entry_maker = function(item)
    local text = ""
    if item.buf > 0 and vim.fn.bufloaded(item.buf) == 1 then
      local line = vim.fn.getbufline(item.buf, item.lnum)[1]
      if line then
        text = line:match("^%s*(.-)%s*$")
      end
    end

    return {
      value = item,
      display = string.format("[%s] %s:%d  %s", item.mark, vim.fn.fnamemodify(item.file, ":~:."), item.lnum, text),
      ordinal = item.mark .. " " .. vim.fn.fnamemodify(item.file, ":t") .. " " .. text,
      filename = item.file,
      lnum = item.lnum,
    }
  end

  local function jump(item)
    if item.buf > 0 then
      vim.cmd.buffer(item.buf)
    else
      vim.cmd.edit(vim.fn.fnameescape(item.file))
    end
    vim.api.nvim_win_set_cursor(0, { item.lnum, math.max(item.col - 1, 0) })
  end

  pickers
    .new(opts, {
      prompt_title = "Marks",
      finder = finders.new_table({
        results = candidates,
        entry_maker = entry_maker,
      }),
      sorter = conf.generic_sorter(opts),
      previewer = conf.qflist_previewer(opts),
      attach_mappings = function(prompt_bufnr)
        actions.select_default:replace(function()
          local entry = action_state.get_selected_entry()
          actions.close(prompt_bufnr)
          if entry then
            jump(entry.value)
          end
        end)
        return true
      end,
    })
    :find()
end

return {
  {
    "nvim-tree/nvim-tree.lua",
    lazy = false,
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    config = function()
      vim.g.loaded_netrw = 1
      vim.g.loaded_netrwPlugin = 1
      require("nvim-tree").setup({
        sort = {
          sorter = "case_sensitive",
        },
        view = {
          width = 30,
        },
        renderer = {
          group_empty = false,
        },
        filters = {
          dotfiles = false,
        },
        update_focused_file = {
          enable = true,
          update_root = false,
        },
        on_attach = function(bufnr)
          local api = require("nvim-tree.api")
          api.map.on_attach.default(bufnr)

          -- disable nvim tree cd
          vim.keymap.set("n", "<C-]>", "<Nop>", { buffer = bufnr })
        end,
      })
    end,
    keys = {
      {
        "<leader>touch",
        function()
          require("nvim-tree.api").fs.create()
        end,
        mode = { "n" },
        desc = "Create File or Directory",
      },
    },
  },
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "nvim-telescope/telescope-symbols.nvim",
      "nvim-lua/plenary.nvim",
    },
    keys = {
      {
        "<leader>grep",
        function()
          require("telescope.builtin").live_grep({ search = "" })
        end,
        mode = { "n" },
        desc = "Grep All Files",
      },
      {
        "<leader>grep",
        -- grep_string picks up the visual selection on its own
        function()
          require("telescope.builtin").grep_string()
        end,
        mode = { "v" },
        desc = "Grep Selected Text",
      },
      {
        "<leader>find",
        function()
          local git_dir = vim.fn.finddir(".git", vim.fn.getcwd() .. ";")

          if git_dir ~= "" then
            require("telescope.builtin").git_files({
              show_untracked = true,
            })

            return
          end

          require("telescope.builtin").find_files()
        end,
        mode = { "n" },
        desc = "Find File by Name",
      },
      {
        "<leader>ls",
        function()
          require("telescope.builtin").buffers()
        end,
        mode = { "n" },
        desc = "Search Open Buffers",
      },
      {
        "<leader>marks",
        function()
          marks_picker()
        end,
        mode = { "n" },
        desc = "Search Marks",
      },
    },
  },
  {
    "kana/vim-arpeggio",
    config = function()
      -- i'm being told that this is called "The Slam"
      vim.cmd([[
                Arpeggio inoremap jk <Esc>
                Arpeggio inoremap kj <Esc>
                Arpeggio vnoremap jk <Esc>
                Arpeggio vnoremap kj <Esc>
            ]])
    end,
  },
  {
    "saghen/blink.cmp",
    dependencies = "rafamadriz/friendly-snippets",
    version = "1.*",
    opts = {
      enabled = function()
        local disabled = { "markdown", "jinja" }
        if vim.tbl_contains(disabled, vim.bo.filetype) then
          return false
        end

        return vim.bo.buftype ~= "prompt" and vim.b.completion ~= false
      end,
      keymap = {
        preset = "enter",
        ["<C-y>"] = { "accept", "fallback" },
        ["<Tab>"] = {
          "snippet_forward",
          function()
            return hop_over_closer(true)
          end,
          "fallback",
        },
        ["<S-Tab>"] = {
          "snippet_backward",
          function()
            return hop_over_closer(false)
          end,
          "fallback",
        },
      },
      appearance = {
        highlight_ns = vim.api.nvim_create_namespace("blink_cmp"),
        use_nvim_cmp_as_default = false,
        nerd_font_variant = "mono",
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },
      cmdline = {
        keymap = {
          preset = "inherit",
          ["<Tab>"] = { "show", "select_next" },
          ["<S-Tab>"] = { "select_prev" },
        },
        completion = { menu = { auto_show = false } },
      },
      completion = {
        list = {
          selection = {
            preselect = false,
            auto_insert = false,
          },
        },
        documentation = {
          treesitter_highlighting = true,
          window = {
            border = "single",
          },
        },
        menu = {
          border = "single",
          draw = {
            treesitter = { "lsp" },
            components = {
              kind_icon = {
                text = function(ctx)
                  local icon = ctx.kind_icon

                  local dev_icon, _ = require("nvim-web-devicons").get_icon(ctx.label)
                  if vim.tbl_contains({ "Path" }, ctx.source_name) and dev_icon then
                    icon = dev_icon
                  end

                  return icon .. ctx.icon_gap
                end,
                highlight = function(ctx)
                  local hl = ctx.kind_hl

                  local dev_icon, dev_hl = require("nvim-web-devicons").get_icon(ctx.label)
                  if vim.tbl_contains({ "Path" }, ctx.source_name) and dev_icon then
                    hl = dev_hl
                  end

                  return hl
                end,
              },
            },
          },
        },
      },
    },
    opts_extend = { "sources.default" },
  },
}
