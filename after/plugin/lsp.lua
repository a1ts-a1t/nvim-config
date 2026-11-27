vim.lsp.config("rust_analyzer", {
  settings = {
    ["rust-analyzer"] = {
      cargo = {
        features = "all",
      },
      diagnostics = {
        enable = true,
      },
    },
  },
})

vim.lsp.config("ts_ls", {
  before_init = function(init_params, config)
    local root = config.root_dir
    if not root then
      return
    end

    -- guards against workspaces on TypeScript 7/ones using the tsgo compiler
    local old_tsserver = root .. "/node_modules/typescript/lib/tsserver.js"
    if vim.uv.fs_stat(old_tsserver) then
      init_params.initializationOptions = init_params.initializationOptions or {}
      init_params.initializationOptions.tsserver = { path = old_tsserver }
    end
  end,
})

vim.lsp.config("astro", {
  before_init = function(_, config)
    local root = config.root_dir
    local tsdk = root .. "/node_modules/typescript/lib"
    local tsserver = root .. "/node_modules/typescript/typescript.js"

    config.init_options = config.init_options or {}
    config.init_options.typescript = config.init_options.typescript or {}

    if root and vim.uv.fs_stat(tsserver) then
      config.init_options.typescript.tsdk = tsdk
      return
    end

    local npm_root = vim.fn.systemlist("npm root -g")
    if vim.v.shell_error == 0 and npm_root[1] then
      local global_tsdk = npm_root[1] .. "/typescript/lib"
      config.init_options.typescript.tsdk = global_tsdk
    end
  end,
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim" },
      },
      workspace = {
        library = vim.api.nvim_get_runtime_file("", true),
        checkThirdParty = false,
      },
      telemetry = {
        enable = false,
      },
    },
  },
})

vim.lsp.enable("pyright")
vim.lsp.enable("ts_ls")
vim.lsp.enable("lua_ls")
vim.lsp.enable("eslint")
vim.lsp.enable("rust_analyzer")
vim.lsp.enable("astro")

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))

    vim.keymap.set("n", "grr", function()
      require("telescope.builtin").lsp_references()
    end, {
      buffer = args.buf,
      noremap = true,
      silent = true,
      nowait = true,
      desc = "Show References",
    })

    if client:supports_method("textDocument/formatting") then
      vim.api.nvim_create_autocmd("BufWritePre", {
        buffer = args.buf,
        callback = function()
          vim.lsp.buf.format({ bufnr = args.buf, async = false })
        end,
      })
    end

    -- use LSP for folds (as opposed to treesitter)
    if client:supports_method("textDocument/foldingRange") then
      vim.wo[0][0].foldexpr = "v:lua.vim.lsp.foldexpr()"
      vim.wo[0][0].foldtext = "v:lua.vim.lsp.foldtext()"
    end
  end,
})

vim.keymap.set("n", "?", vim.diagnostic.open_float, {
  noremap = true,
  silent = true,
  desc = "Show Diagnostics",
})
