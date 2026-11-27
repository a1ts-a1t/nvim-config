# nvim config

## dependencies

tbh i'm totally unsure about the version numbers, except that `neovim` needs to be recent enough to include native lsp support

- `neovim >= 0.11`
- `typescript-language-server >= 0.1`
- `cargo >= 0.7` with `rust-analyzer`
- `treesitter-cli` in some way shape or form

## gotchas

- only a few languages are configured for the lsp. add more if you want more
- in nvim-tree, opening a file inside a collapsed directory takes two `<CR>`s: the
  first expands the directory, the second opens the file. not a bug, that's just how
  the tree works. use `;find` to jump straight to a file in one go

## commands

most of these are defaults. i'm just forgetful

- `jk` (at the same time) to escape
- `gcc` to toggle comment on a line
- `gra` to get code actions
- `grr` to get references
- `grn` to rename
- `<C-]>` to jump to definition
- `<C-Space>` to manually start code completion
- `<C-N>`/`<C-P>` to go to next/previous in code completion
- `?` to show diagnostics
- `za` to toggle folds
- `m[a-zA-Z]` to create a mark (remember global marks must be `[A-Z]`)
- `'[a-zA-Z]` to jump to a mark
- `dm[a-zA-Z]` to delete a mark
- `]d`/`[d` to jump to next/previous diagnostic
- `]h`/`[h` to jump to next/previous diff hunk

and a couple silly ones

- `;touch` to create a new file
- `;find` to find file by name
- `;grep` to grep all files (or the selection, from visual mode)
- `;git` to open the neogit ui
- `;blame` to blame the current line
- `;diff` to see the git diff of the current hunk
- `;marks` to see all marks
