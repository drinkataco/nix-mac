# nvim

* [General docs](#general-docs)
* [General usage](#general-usage)
* [Git diffs and conflicts](#git-diffs-and-conflicts)
* [Core plugins](#core-plugins)
  * [Editing](#editing)
  * [Git and workflow](#git-and-workflow)
  * [Statusline](#statusline)
  * [Search and navigation](#search-and-navigation)
  * [Diagnostics](#diagnostics)
  * [Debugging](#debugging)
* [Editor keymaps](#editor-keymaps)
  * [Core](#core)
  * [Files and tabs](#files-and-tabs)
  * [LSP](#lsp)
  * [Diagnostics](#diagnostics-1)
  * [Debugging](#debugging-1)
* [Config files in this setup](#config-files-in-this-setup)

## General docs

- [neovim.io](https://neovim.io/)
- [neovim.io/doc](https://neovim.io/doc/)
- [neovim.io/doc/user/quickref.html](https://neovim.io/doc/user/quickref.html)
- [vimhelp.org](https://vimhelp.org/)

## General usage

- Search commands:
  - `:Commands`
  - or type `:` then press `Tab`
- View help:
  - `:help`
  - `:help <topic>`
  - `:Helptags`
- Open this repo's Neovim notes in a float:
  - `:NvimDocs`
  - or `<leader>h`
  - toggles `docs/nvim.md` in a centered read-only floating window
  - search with `/` or `?`
  - jump through matches with `n` / `N`
  - press `<CR>` on a table-of-contents link like `(#diagnostics)` to jump to that section
  - the float uses the real Markdown file buffer, so syntax, folds, marks, and search behave normally
  - close with `:q`
  - useful for checking keymaps, plugin links, or commands without leaving the current editing context
- In any Markdown buffer:
  - press `<CR>` on a local link like `(#diagnostics)` to jump to the matching heading
  - if the cursor is not on a local anchor link, `<CR>` keeps its normal behavior
- View keymaps:
  - `:map`
  - `:nmap`
  - `:imap`
  - `:verbose map <lhs>`
  - example: `:verbose map <leader>ff`
- Registers:
  - `:registers` shows the current registers
  - `:registers a d 0 +` shows a smaller set when you only want a few
  - this config sets `clipboard=unnamedplus`, so the default yank/paste path uses the macOS clipboard
  - normal deletes and changes like `d`, `c`, `x`, `s` write into the unnamed register, so they can replace what you last yanked
  - if you want to delete without clobbering your last yank, use the black-hole register:
    - `"_d`
    - `"_c`
    - `"_x`
  - if a delete replaced your unnamed register, the last yank is usually still in register `0`:
    - `"0p` pastes the last yanked text
  - use named registers when you want something stable:
    - `"ay` yanks into register `a`
    - `"ap` pastes from register `a`
    - `"add` deletes a line into register `a`
    - `"Ayy` appends a yank to register `a` instead of replacing it
    - `:let @a` shows the contents of register `a`
  - practical rule:
    - use normal `y` / `p` for copy and paste with the macOS clipboard
    - use `"_d` / `"_c` when you are trimming text and want to preserve your last yank
    - use `"0p` when you want the last thing you explicitly yanked
    - use named registers when you want to keep more than one thing around on purpose
  - explicit macOS clipboard forms:
    - `"+y`
    - `"+p`
  - if you are in tmux copy mode, use the tmux-yank bindings to send text into the same macOS clipboard
  - optional remap if you want deletes to go into named register `d` by default:
    - this is possible, but it is usually a bad default because every delete will overwrite register `d`
    - example:

```lua
vim.keymap.set({ "n", "x" }, "d", '"dd')
vim.keymap.set("n", "dd", '"ddd')
vim.keymap.set({ "n", "x" }, "c", '"dc')
vim.keymap.set({ "n", "x" }, "x", '"dx')
```

  - the safer pattern is:
    - keep normal delete behavior
    - use `"ddd`, `"ddw`, or `"dx` when you explicitly want register `d`
    - use uppercase to append, for example `"Ddd` appends a deleted line to register `d`

## Git diffs and conflicts

- Git is configured to use `nvimdiff` for both `git difftool` and `git mergetool`
- Diff a file from the shell:
  - `git difftool path/to/file`
- Diff all changed files from the shell:
  - `git difftool`
- Resolve merge conflicts from the shell:
  - `git mergetool`
- In `nvimdiff`:
  - 2-way diffs are for normal before/after comparisons
  - 3-way diffs are for merge conflicts, usually `LOCAL`, `BASE`, `REMOTE`, plus the merged result
  - use `]c` / `[c` to move between diff hunks
  - use `<leader>g2` for `:diffget //2`, usually `ours`
  - use `<leader>g3` for `:diffget //3`, usually `theirs`
  - use `<leader>gp` for `:diffput`
  - use `<leader>ga` for `:Git add %` once the file is resolved
- Review a whole branch inside Neovim (file list plus diffs):
  - `<leader>gV` or `:CodeDiff master...`; see [`codediff.nvim`](#git-and-workflow)
- Useful fallback inside Neovim:
  - `:Gvdiffsplit` or `<leader>gd`

## Core plugins

### Editing

- `Comment.nvim`
  - docs: [github.com/numToStr/Comment.nvim](https://github.com/numToStr/Comment.nvim)
  - Use this as the lightweight replacement for NerdCommenter.
  - Common motions:
    - `gcc` toggles the current line
    - `gbc` toggles the current line with block comments
    - `gc` plus a motion toggles a text object, for example `gcj` or `gc}`
    - in visual mode, `gc` toggles the current selection
- `nvim-cmp`
  - docs: [github.com/hrsh7th/nvim-cmp](https://github.com/hrsh7th/nvim-cmp)
  - Completion is wired through LSP, buffer words, paths, and LuaSnip snippets.
  - LSP-backed completion is configured for Bash, YAML, TypeScript, JavaScript, JSON, Rust, and Python.
  - Common insert-mode keys:
    - `<C-Space>` opens the completion menu
    - `<C-n>` and `<C-p>` move through completion items
    - `<Tab>` and `<S-Tab>` move through completion items or snippet placeholders
    - `<CR>` confirms the selected item
    - `<C-e>` closes the menu
- `LuaSnip`
  - docs: [github.com/L3MON4D3/LuaSnip](https://github.com/L3MON4D3/LuaSnip)
  - `friendly-snippets` is loaded for common languages, including TypeScript, JavaScript, JSON, Rust, and Python.
- `neogen`
  - docs: [github.com/danymat/neogen](https://github.com/danymat/neogen)
  - Generates docblock comments for functions, classes, and types using Tree-sitter.
  - TypeScript and TSX use TSDoc format.
  - Common keys:
    - `<leader>jd` generates a docblock for the symbol under the cursor
- `CodeCompanion.nvim`
  - docs: [codecompanion.olimorris.dev](https://codecompanion.olimorris.dev/)
  - AI chat, action palette, and inline editing live inside Neovim.
  - Chat uses the Codex ACP adapter via `codex-acp`, with ChatGPT auth and `gpt-5-codex`.
  - Inline prompts and command generation use the OpenAI Responses adapter with `gpt-5-codex`.
  - If ChatGPT auth has expired, run `codex` in a terminal and sign in again.
  - Inline prompts require `OPENAI_API_KEY` in Neovim's environment.
  - Useful commands: `:CodeCompanion`, `:CodeCompanionChat`, `:CodeCompanionCLI`, `:CodeCompanionActions`.
  - Run `:checkhealth codecompanion` if an adapter or credential is not working.
  - Common keys:
    - `<leader>aa` opens CodeCompanion actions
    - `<leader>ac` toggles CodeCompanion chat
    - `<leader>ai` starts an inline prompt, or applies one to a visual selection

### Git and workflow

- `snacks.gitbrowse`
  - docs: [github.com/folke/snacks.nvim/blob/main/docs/gitbrowse.md](https://github.com/folke/snacks.nvim/blob/main/docs/gitbrowse.md)
  - Opens the current file (or visual selection) on GitHub in the browser.
  - Common keys:
    - `<leader>go` opens the current file at the current line on GitHub
- `vim-fugitive`
  - docs: [github.com/tpope/vim-fugitive](https://github.com/tpope/vim-fugitive)
  - Example Commands:
    - [`:Git`](https://github.com/tpope/vim-fugitive?tab=readme-ov-file#:Git)
    - [`:Git blame`](https://github.com/tpope/vim-fugitive?tab=readme-ov-file#:Git_blame)
    - [`:Gvdiffsplit`](https://github.com/tpope/vim-fugitive?tab=readme-ov-file#:Gdiffsplit)
    - [`:Git add %`](https://github.com/tpope/vim-fugitive?tab=readme-ov-file#:Git)
  - Custom Keymaps:
    - `<leader>gg`: runs `:Git` and opens Fugitive status
    - `<leader>gs`: runs `:Git` and opens Fugitive status
    - `<leader>gb`: runs `:Git blame` and opens blame for the current buffer
    - `<leader>gd`: runs `:Gvdiffsplit` and opens a vertical Git diff split inside Neovim
    - `<leader>g2`: runs `:diffget //2` and takes the left side during a conflict
    - `<leader>g3`: runs `:diffget //3` and takes the right side during a conflict
    - `<leader>gp`: runs `:diffput` and pushes the current diff changes to the other pane
    - `<leader>ga`: runs `:Git add %` and stages the current file
- `codediff.nvim`
  - docs: [github.com/esmuellert/codediff.nvim](https://github.com/esmuellert/codediff.nvim)
  - VS Code-style review workspace: a changed-file explorer plus inline (default) or side-by-side diffs with character-level highlighting.
  - The explorer auto-refreshes, so it can stay open in a tab while Claude Code edits files.
  - The explorer opens as a directory tree; `i` toggles between tree and flat list.
  - Example Commands:
    - `:CodeDiff` reviews uncommitted changes
    - `:CodeDiff master...` reviews the branch: merge base with `master` vs the working tree
    - `:CodeDiff main HEAD` compares two revisions
    - `:CodeDiff pr 512` reviews a pull request
  - Custom Keymaps:
    - `<leader>gv`: runs `:CodeDiff` and reviews uncommitted changes
    - `<leader>gV`: runs `:CodeDiff <default>...` and reviews the current branch against the default branch from `origin/HEAD`, including uncommitted edits
  - Inside the diff view:
    - `]f` / `[f` move between files, `]c` / `[c` between hunks
    - `t` toggles between the default inline (delta-style unified) layout and side-by-side
    - `<leader>b` hides or shows the file explorer, `<leader>e` focuses it
    - `-` stages or unstages the current file
    - `<leader>hs` / `<leader>hu` / `<leader>hr` stage, unstage, or discard the hunk under the cursor
    - `g?` shows all keymaps, `q` closes the view
- `gitsigns.nvim`
  - docs: [github.com/lewis6991/gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim)
  - Shows added, changed, deleted, and untracked lines in the sign column for tracked files.

### Statusline

- `lualine.nvim`
  - docs: [github.com/nvim-lualine/lualine.nvim](https://github.com/nvim-lualine/lualine.nvim)
  - Layout is based on [github.com/hieulw/nvimrc](https://github.com/hieulw/nvimrc/blob/HEAD/lua/plugins/ui/statusline.lua).
  - Shows mode, filename, LSP status, Git diff, diagnostics, and filetype icon.

### Search and navigation

- `fzf`
  - docs: [github.com/junegunn/fzf](https://github.com/junegunn/fzf)
- `fzf.vim`
  - docs: [github.com/junegunn/fzf.vim](https://github.com/junegunn/fzf.vim)
  - Example Commands:
    - [`:Files`](https://github.com/junegunn/fzf.vim?tab=readme-ov-file#files)
    - [`:GitFiles`](https://github.com/junegunn/fzf.vim?tab=readme-ov-file#gitfiles)
    - [`:Buffers`](https://github.com/junegunn/fzf.vim?tab=readme-ov-file#buffers)
    - [`:BLines`](https://github.com/junegunn/fzf.vim?tab=readme-ov-file#lines)
    - [`:History`](https://github.com/junegunn/fzf.vim?tab=readme-ov-file#history)
    - [`:Commands`](https://github.com/junegunn/fzf.vim?tab=readme-ov-file#commands)
    - [`:Helptags`](https://github.com/junegunn/fzf.vim?tab=readme-ov-file#helptags)
    - [`:Ag`](https://github.com/junegunn/fzf.vim?tab=readme-ov-file#ag-rg)
  - Custom Keymaps:
    - `<leader><space>`: prefers `:GitFiles`, falls back to `:Files`, and finds files in the current repo or directory
    - `<leader>ff`: prefers `:GitFiles`, falls back to `:Files`, and finds files in the current repo or directory
    - `<leader>fa`: runs `:Files` and finds all files
    - `<leader>fb`: runs `:Buffers` and searches open buffers
    - `<leader>fh`: runs `:Helptags` and searches Neovim help tags
    - `<leader>fl`: runs `:BLines` and searches lines in the current buffer
    - `<leader>fr`: runs `:History` and searches recent files
    - `<leader>fi`: runs `:Ag` and searches project contents
    - `<leader>/`: runs `:Ag` and searches project contents
    - `<leader>fc`: runs `:Commands` and searches available commands
    - `<leader>gc`: runs `:BCommits` and searches commits for the current buffer
- `marks.nvim`
  - docs: [github.com/chentoast/marks.nvim](https://github.com/chentoast/marks.nvim)
  - Use this for lightweight line bookmarks and mark navigation without leaving the buffer.
  - Common keys:
    - `m;` toggles a mark on the current line
    - `m,` sets the next available lowercase mark
    - `m]` jumps to the next mark in the current buffer
    - `m[` jumps to the previous mark in the current buffer
    - `m0` to `m9` set bookmark groups for cross-buffer jumping
    - `m}` and `m{` jump between bookmarks of the same group across buffers
    - `dm-` clears marks on the current line
    - `dm=` deletes the bookmark under the cursor
    - `` `a `` jumps to mark `a` exactly
    - `'a` jumps to the line for mark `a`
    - `:marks` lists active marks
  - Marks persist via Neovim `shada`, not via the session file itself.
### Diagnostics

- Diagnostic messages open automatically when the cursor rests on an errored span.
  - delay is controlled by `updatetime` in the Neovim options
- `trouble.nvim`
  - docs: [github.com/folke/trouble.nvim](https://github.com/folke/trouble.nvim)
  - Use this for browsing LSP diagnostics without manually creating location or quickfix lists.
  - Example Commands:
    - `:Trouble diagnostics toggle`
    - `:Trouble diagnostics toggle filter.buf=0`
    - `:Trouble diagnostics toggle filter.buf=0 filter.severity=vim.diagnostic.severity.ERROR`
    - `:Trouble qflist toggle`
    - `:Trouble loclist toggle`
  - Custom Keymaps:
    - `<leader>xx`: opens workspace diagnostics
    - `<leader>xb`: opens diagnostics for the current buffer
    - `<leader>xs`: opens symbols for the current file
    - `<leader>xq`: opens the quickfix list in Trouble
    - `<leader>xl`: opens the location list in Trouble
- `:InspectTree`
  - opens Neovim's Tree-sitter parse tree inspector for the current buffer
- `neotest`
  - docs: [github.com/nvim-neotest/neotest](https://github.com/nvim-neotest/neotest)
  - Go adapter: [github.com/fredrikaverpil/neotest-golang](https://github.com/fredrikaverpil/neotest-golang)
  - Vitest adapter: [github.com/marilari88/neotest-vitest](https://github.com/marilari88/neotest-vitest)
  - Jest adapter: [github.com/nvim-neotest/neotest-jest](https://github.com/nvim-neotest/neotest-jest)
  - Python adapter: [github.com/nvim-neotest/neotest-python](https://github.com/nvim-neotest/neotest-python)
  - Rust adapter: [github.com/rouge8/neotest-rust](https://github.com/rouge8/neotest-rust)
  - Custom Keymaps:
    - `<leader>nr`: runs the nearest test
    - `<leader>nf`: runs tests in the current file
    - `<leader>ns`: toggles the test summary
    - `<leader>no`: opens output for the selected test
    - `<leader>np`: toggles the output panel
    - `<leader>nx`: stops the current test run

### Debugging

- `nvim-dap`
  - docs: [github.com/mfussenegger/nvim-dap](https://github.com/mfussenegger/nvim-dap)
  - core debug adapter client for Neovim
- `nvim-dap-ui`
  - docs: [github.com/rcarriga/nvim-dap-ui](https://github.com/rcarriga/nvim-dap-ui)
  - opens scopes, breakpoints, stacks, watches, REPL, and console panes around an active session
- `nvim-dap-virtual-text`
  - docs: [github.com/theHamsta/nvim-dap-virtual-text](https://github.com/theHamsta/nvim-dap-virtual-text)
  - shows variable values inline while stopped in the debugger
- `nvim-dap-python`
  - docs: [github.com/mfussenegger/nvim-dap-python](https://github.com/mfussenegger/nvim-dap-python)
  - Python debugging is wired through `debugpy`
  - available launch modes:
    - current file
    - pytest on current file
- Go debugging uses `dlv` directly through DAP
  - available launch modes:
    - current file
    - current package
    - current test file
- JavaScript and TypeScript debugging uses `vscode-js-debug`
  - supports `pwa-node` and VS Code `launch.json` configs such as `node-terminal`
  - available launch modes:
    - current file
    - attach to process
- The DAP UI opens automatically when a session starts and closes when it exits

## Editor keymaps

### Core

- `<leader>jd`
  - generate a docblock for the symbol under the cursor (neogen)
- `<leader>go`
  - open the current file at the current line on GitHub (snacks.gitbrowse)
- `]w` / `[w`
  - jump to next / previous LSP reference of the word under the cursor (snacks.words)
- `<leader>p`
  - format current buffer
- `<leader>h`
  - toggle `docs/nvim.md` in a read-only floating window
  - search inside it with `/`
  - press `<CR>` on table-of-contents links to jump to the section
  - close it with `:q`
- `<CR>` in Markdown
  - when the cursor is on a local anchor link like `(#diagnostics)`, jump to that heading
  - when the cursor is on a normal link, open that URL or file target
  - otherwise behaves like normal Enter

### Files and tabs

- `<leader>e`
  - explore files
- `<leader>er`
  - explore the current project's root directory
- `<leader>ev`
  - explore files in vsplit
- `<leader>eh`
  - explore files in split
- `<leader>et`
  - explore files in new tab
- `<leader>tn`
  - new tab
- `<leader>to`
  - close other tabs
- `<leader>tq`
  - close current tab
- `<leader>th`
  - previous tab
- `<leader>tl`
  - next tab
- `<leader>gx`
  - open lazygit in a new tab
- `<leader>gl`
  - open lazygit in a new tab

### LSP

- `gd`
  - go to definition
- `gr`
  - list references
- `K`
  - hover docs
- `<leader>rn`
  - rename symbol
- `<leader>ca`
  - code action
- `[d`
  - previous diagnostic
- `]d`
  - next diagnostic

### Diagnostics

- `[d`
  - previous diagnostic
- `]d`
  - next diagnostic
- `<leader>xx`
  - workspace diagnostics
- `<leader>xb`
  - current buffer diagnostics
- `<leader>xs`
  - current file symbols
- `<leader>xq`
  - quickfix list
- `<leader>xl`
  - location list

### Debugging

- `<leader>dc`
  - continue / start debugging
- `<leader>db`
  - toggle breakpoint
- `<leader>di`
  - step into
- `<leader>do`
  - step over
- `<leader>dO`
  - step out
- `<leader>dr`
  - toggle debug REPL
- `<leader>du`
  - toggle DAP UI
- `<leader>dt`
  - terminate debug session

### Tests

- `<leader>nr`
  - run nearest test
- `<leader>nf`
  - run current file tests
- `<leader>ns`
  - toggle test summary
- `<leader>no`
  - open test output
- `<leader>np`
  - toggle test output panel
- `<leader>nx`
  - stop current test run

## Config files in this setup

- config directory: [`dotfiles/.config/nvim`](../dotfiles/.config/nvim)
- plugin list: [`dotfiles/.config/nvim/lua/plugins/list.lua`](../dotfiles/.config/nvim/lua/plugins/list.lua)
- plugin config index: [`dotfiles/.config/nvim/lua/plugins/config.lua`](../dotfiles/.config/nvim/lua/plugins/config.lua)
- per-plugin configs: [`dotfiles/.config/nvim/lua/plugins/config/`](../dotfiles/.config/nvim/lua/plugins/config)
  - files in this directory are loaded as `config.<filename>`, for example `lualine.lua` becomes `config.lualine`
- DAP config: [`dotfiles/.config/nvim/lua/plugins/config/dap.lua`](../dotfiles/.config/nvim/lua/plugins/config/dap.lua)
- docs helper: [`dotfiles/.config/nvim/lua/commands/nvim_docs.lua`](../dotfiles/.config/nvim/lua/commands/nvim_docs.lua)
  - toggles `docs/nvim.md` in a read-only float and handles `<CR>` jumps on local Markdown TOC links
