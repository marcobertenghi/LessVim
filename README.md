# Neovim config

Minimal setup for Markdown notes, Python, and configuration reviews, using
Neovim 0.12's built-in plugin manager (`vim.pack`) — no vim-plug, no lazy.nvim, no Mason.
Prioritize fast startup and responsive editing: add plugins for concrete needs
and enable only the features used in this setup.

## Layout

```
init.lua                  entry point: options → plugins (vim.pack) → config modules
lua/
  options.lua             editor options
  keymaps.lua             general custom keymaps
  plugins/
    tree.lua              nvim-tree (file explorer)
    lualine.lua           statusline
    treesitter.lua        syntax highlighting, native folding + parser list
    markdown.lua          render-markdown + autolist
    completion.lua        Blink completion behaviour and completion keymaps
    lsp.lua               diagnostics, sort-imports + format-on-save, vim.lsp.enable
lsp/
  basedpyright.lua        basedpyright settings (types, hover, completion)
  ruff.lua                ruff settings (linting, formatting)
nvim-pack-lock.json       vim.pack lockfile (auto-generated, keep in git, don't edit)
.gitignore                local logs, sessions, swap files, and macOS metadata
LICENSE                   MIT license for this configuration
```

## Requirements

Install Neovim 0.12+, Git, ripgrep (`rg`), `curl`, `tar`, a C compiler, and
the tree-sitter CLI (0.26.1+). Add basedpyright and ruff for Python support.
All executables must be on your shell's `PATH`; this configuration preserves
that environment instead of overriding it with machine-specific directories.

On macOS with Homebrew:

```sh
brew install neovim git ripgrep tree-sitter basedpyright ruff
xcode-select --install      # C compiler, if Command Line Tools are not installed
```

On Linux, install the same tools with your preferred package manager. Check
the Neovim and tree-sitter versions; distribution packages may be older.
Use the tree-sitter CLI from its package manager or upstream release, not npm.
A Nerd Font is recommended for the file-tree and statusline icons.

### Kali Linux

The configuration targets macOS and 64-bit Kali Linux (x86_64 or ARM64).
macOS is tested; Kali compatibility has been reviewed against the pinned
plugins' requirements, but still needs a runtime check on your Kali machine.

| Requirement | Purpose |
|-------------|---------|
| Neovim 0.12+ | built-in `vim.pack`; 0.11 and older are incompatible |
| tree-sitter CLI 0.26.1+ | compile the configured parsers |
| Git, ripgrep, curl, tar, a C compiler | plugin installation, search, parser installation |
| basedpyright-langserver | Python completion, types, and navigation |
| Ruff 0.5.3+ | native Python language server, linting, and formatting |
| UTF-8 terminal with true colour | display, syntax colours, and Swiss keyboard aliases |

Install the base tools from Kali's repositories:

```sh
sudo apt update
sudo apt install neovim git ripgrep curl ca-certificates tar gzip unzip build-essential
```

Check the actual versions; Kali snapshots and rolling installations can differ:

```sh
apt-cache policy neovim tree-sitter-cli
nvim --version
```

If your Neovim is older than 0.12, use a suitable stable release from the
[official Neovim Linux downloads](https://github.com/neovim/neovim/blob/master/INSTALL.md#linux).
Choose the x86_64 or ARM64 archive for your Kali installation. Keep the entire
extracted directory, including its runtime, and put its `bin` directory before
`/usr/bin` on your shell's `PATH`. Confirm that `command -v nvim` and
`nvim --version` select the intended installation.

If `tree-sitter-cli` has an apt candidate at least 0.26.1, install it with
`sudo apt install tree-sitter-cli`. Otherwise, use an appropriate prebuilt CLI
from the [official tree-sitter releases](https://github.com/tree-sitter/tree-sitter/releases),
extract it, and install the `tree-sitter` executable in `~/.local/bin`.
Then check `tree-sitter --version`. A standalone release avoids installing a
Rust toolchain just to build this utility.

For Python tooling, use uv's isolated tool installations. If uv is not already
installed, install it once using the [official uv installer](https://docs.astral.sh/uv/getting-started/installation/):

```sh
curl -LsSf https://astral.sh/uv/install.sh | sh
export PATH="$HOME/.local/bin:$PATH"  # make uv available in this shell
```

Then install the tools and ensure their executable directory is on `PATH`:

```sh
uv tool install basedpyright
uv tool install ruff
uv tool update-shell
basedpyright --version
ruff --version
command -v basedpyright-langserver
```

If `uv tool update-shell` changes your shell configuration, open a new terminal
before checking the tool commands. Each tool has its own persistent environment;
these installations are available to Neovim across projects. Use `uv tool install`
rather than `uv pip install` for this purpose. No separate pipx installation is needed.
Both [basedpyright](https://docs.basedpyright.com/latest/installation/command-line-and-language-server/)
and [Ruff](https://docs.astral.sh/ruff/installation/) recommend uv. To update them
later, run `uv tool upgrade basedpyright` and `uv tool upgrade ruff`.

Clone only the configuration and its lockfile between macOS and Kali. Let each
machine install its own plugins and compile its own parsers; do not copy the
Neovim data directory or compiled parser libraries between operating systems.
Blink selects a platform-specific matcher and can fall back to Lua; its
[stable installation](https://cmp.saghen.dev/installation) does not require a
Rust toolchain when a compatible prebuilt binary is available.

After first launch and parser installation, run these checks in Neovim:

```vim
:checkhealth vim.pack nvim-treesitter blink.cmp telescope vim.lsp
:lua print(vim.inspect(vim.lsp.get_clients({ bufnr = 0 })))
```

For the second command, open a Python file first: basedpyright and ruff should
attach. Also test `<leader>fg`, syntax highlighting and folds in a configuration
file, and Python completion with `<C-n>` / `<C-y>`. Set your terminal font to a
Nerd Font if icons are missing; it is a display preference rather than a
requirement for navigation or editing.

Use the same committed `nvim-pack-lock.json` on both machines. For the closest
behaviour, use the same Neovim patch release and Python-tool versions too;
the plugin lockfile does not pin system executables. No Linux-specific plugin
or alternate Lua configuration is needed.

## Install on another machine

Clone this repository directly into Neovim's configuration directory.

```sh
git clone https://github.com/marcobertenghi/LessVim.git "${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
```

If that destination already exists, move your current configuration to a
backup before cloning. On Windows, use Neovim's configuration directory
(normally `%LOCALAPPDATA%\nvim`) instead. The macOS setup is the tested platform.

## First launch

1. Open `nvim` — vim.pack asks to install the plugins; press `a` to accept all.
2. Treesitter parsers compile in the background on first run.
3. Open a `.py` or `.pyi` file. Once the servers attach, you should get
   diagnostics, hover (`K`), completion, and Ruff import sorting and
   formatting on save.

`nvim` and `nvim file.conf` start without the file tree. `nvim directory/`
opens that directory in the tree; `<leader>e` toggles it whenever needed.

## Keep existing machines in sync

[LessVim on GitHub](https://github.com/marcobertenghi/LessVim) is the source
of truth. Each machine runs a checkout of `main`. Git syncs the Lua files
and plugin revisions. Each machine maintains its own executables, compiled
parsers, plugin installations and editor state.

### Pull the shared configuration

Close Neovim before pulling so an old session cannot write a stale lockfile.
Run these commands in a terminal before making changes or after pushing from
another machine.

```sh
cd "${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
git fetch origin
git status --short --branch
```

Check that `main` tracks `origin/main`. If there are local changes or commits
ahead of GitHub, review and preserve them first. With a clean checkout, run
`git pull --ff-only`. If Git reports divergent histories, inspect
`git log --oneline --left-right HEAD...origin/main` before reconciling them.

Start Neovim again. If `nvim-pack-lock.json` changed or the installed plugins
have drifted, let new plugins install, then align the existing plugins with
the committed revisions.

```vim
:lua vim.pack.update(nil, { target = 'lockfile' })
```

Neovim 0.13+ also accepts `:packupdate ++lockfile`. Review the proposed
changes, confirm with `:write` if needed, then restart Neovim. For plugins
removed upstream, check `:checkhealth vim.pack` and remove only the retired
plugins with `vim.pack.del`. Check `git status --short` afterwards.

### Publish a change or upgrade

Make intentional upgrades on one machine using the commands below.
Plain `vim.pack.update()` looks for **newer versions**. Use the lockfile
command above for routine synchronization. Test the change, review
`git diff`, stage the intended files (including any updated lockfile),
commit and run `git push origin main`. Pull on the other computers.

If an upgrade breaks editing, revert the upgrade commit with
`git revert <commit>` on a clean branch. Restart Neovim and run the
lockfile command to restore the previous revisions. Test the recovery,
push the revert and sync the other machines.

## Plugin management

| Action              | Command                                        |
|---------------------|------------------------------------------------|
| Update all plugins  | `:lua vim.pack.update()` (then `:write` to confirm) |
| Remove a plugin     | delete its line in `init.lua`, then `:lua vim.pack.del({ 'name' })` |
| Health check        | `:checkhealth vim.pack`                        |

Commit `nvim-pack-lock.json` alongside the configuration to reproduce plugin
revisions. Plugins, compiled parsers, and editor state live in Neovim's data,
cache, and state directories; they do not belong in this repository.

### Wide Markdown tables

render-markdown tracks stable v8 releases starting at 8.14.0, which adds
automatic wrapping of table cells to fit the current window. The default
`pipe_table.wrap = true` is used; no extra plugin or wrapping callback is needed.
Tables should have consistent columns and outer `|` characters on each row.
The default rendered conceal level of 3 supports this feature.

To update only render-markdown after changing its version specification:

1. Restart Neovim to load the specification in `init.lua`.
2. Run `:lua vim.pack.update({ 'render-markdown.nvim' })`.
3. Review the update buffer, then run `:write` to confirm the update.
4. Restart Neovim and reopen a Markdown file. Resize the window to check a wide table.
5. Commit the generated `nvim-pack-lock.json` change with the configuration.

Wrapped tables require more rendering work than unwrapped tables. If a large
table feels slow, `pipe_table = { wrap = false }` in `lua/plugins/markdown.lua`
restores the previous rendering behaviour.

## Keymaps

Leader is `<Space>`.
The `ö` / `ä` aliases are conveniences for a Swiss German keyboard. The native
`[` / `]` bindings remain available on every layout.

| Keys          | Action                          |
|---------------|---------------------------------|
| `<leader>e`   | toggle file tree                |
| `<leader>ff`  | find files (telescope)          |
| `<leader>fg`  | live grep (telescope)           |
| `<leader>fb`  | buffers (telescope)             |
| `<leader>fh`  | help tags (telescope)           |
| `<leader>qo`  | open quickfix review list       |
| `<leader>qc`  | close quickfix review list      |
| `<leader>qh`  | browse previous quickfix lists  |
| `äq` / `öq`   | next / previous quickfix entry  |
| `<C-b>` (ins) | insert fenced code block        |
| `gd`          | go to definition (LSP)          |
| `ö` / `ä`     | act as `[` / `]` (Swiss keyboard) |

Built-in LSP defaults (Neovim 0.11+): `K` hover, `grn` rename, `grr`
references, `gra` code action, `gri` implementation, `gO` document symbols,
`[d`/`]d` diagnostics, `]b`/`[b` next/prev buffer.

Code navigation between files: `gd` or `<C-]>` jumps to a symbol's
definition (any file), `<C-t>` / `<C-o>` jump back, `<C-i>` forward,
`<C-^>` toggles between the two most recent files.

## Configuration review workflow

Use quickfix as a queue of search matches to inspect:

1. Press `<leader>fg` and search for a directive, such as `ssl_protocols`.
2. Press `<C-q>` in Telescope to send the current results to quickfix and open it.
3. Press Enter on an entry to inspect it in its file. Use `äq` / `öq`
   (native `]q` / `[q`) to visit the next / previous match.
4. Close the list with `<leader>qc`; the results remain available. Reopen it
   with `<leader>qo`, or use `<leader>qh` to pick a previous result list.

Quickfix is a navigation list, not a persistent findings tracker. These
shortcuts use built-in Neovim features and the existing Telescope plugin.

In Markdown, Enter after ordinary text ending in `:` starts a bullet at the
same indentation as that text (e.g. `Notes:` followed by `- item`). Enter
after a list item ending in `:` starts a nested list. Tab / Shift-Tab control
list nesting, and fenced code blocks retain their normal newline behaviour.
Python's four-space indentation after a block-opening colon is independent.

Treesitter highlights TOML, INI, XML, HCL/Terraform, Dockerfiles, and Nginx
configuration, in addition to the existing Python, Bash, YAML, JSON, Lua,
JavaScript, HTML, and Markdown support. XML also installs its DTD parser dependency.
Parsers install on first launch;
reopen a file after installation completes if highlighting is not yet active.
For files with unusual names, set the filetype explicitly, e.g. `:setlocal filetype=nginx`.

Native Treesitter folding is enabled where the language supplies fold queries.
Files initially open expanded; fold choices are preserved when switching
between buffers in the same window. Use `za` to toggle the block under the
cursor, `zc` to close it, `zo` to open it, and `zR` to expand all blocks. Formats without fold
queries (currently Dockerfile among the added formats) still get highlighting.
Diff windows retain their native diff folds.

## Completion

Blink (`blink.cmp`, stable v1 releases) provides automatic completion from the
attached language server only. It refreshes as you type and backspace within
an identifier. For example, deleting the last character of `some_variabl`
still offers `some_variable` if that name is available from basedpyright.

| Keys (Insert mode) | Action |
|--------------------|--------|
| `<C-n>` / `<C-p>` | next / previous suggestion |
| `<Down>` / `<Up>` | next / previous suggestion |
| `<C-y>` | accept selected suggestion, or the first if none is selected |
| `<C-e>` | dismiss suggestions |
| `<C-Space>` | open suggestions or toggle documentation for the selected suggestion |
| `<C-d>` / `<C-u>` | scroll the documentation popup down / up |

Select a suggestion with `<C-n>`, then press `<C-Space>` to read its
documentation. Scrolling keeps the suggestion selected and leaves your
text untouched. When the documentation popup is closed, `<C-d>` decreases
indentation and `<C-u>` deletes back to the start of the insertion or line,
even when the suggestions menu is open.

For Python, `lsp/basedpyright.lua` disables `applyKindSupport` so basedpyright
sends the full context for each suggestion. Blink v1 needs this to retrieve
documentation when the server would otherwise split that context between
the completion list and individual suggestions.

Browsing suggestions does not insert text; acceptance is explicit. Tab keeps
its indentation behaviour, Enter keeps its newline behaviour, and Markdown's
list mappings and `<C-b>` fenced-code-block shortcut remain available.
If macOS intercepts `<C-Space>` for input-source switching, change that system
shortcut or use native manual LSP completion with `<C-x><C-o>`.

The setup uses Blink's Rust fuzzy matcher (a prebuilt binary downloaded on
first setup, with a Lua fallback if unavailable). No Rust toolchain is needed
on supported platforms. No extra completion sources, snippet collections, or
snippet-engine plugins are installed. Command-line and terminal completion
are disabled, and documentation opens on demand. Settings and completion
keys live in `lua/plugins/completion.lua`.

## Python tooling notes

### Indentation

Python uses Neovim's built-in `python#GetIndent()` with four-space indentation.
Tree-sitter provides highlighting and folds. After Tree-sitter starts,
`lua/plugins/treesitter.lua` restores the Python syntax groups that the
indenter uses to ignore brackets inside strings and comments.

To check this, put `label = "example("` above `class Example:` in a scratch
Python file. Press Enter after the colon. The class body should start at
four spaces and the body of a method inside it at eight. If indentation
looks wrong, check `:verbose setlocal syntax? indentexpr? shiftwidth?`.

### Language servers and saving

- **basedpyright** does type checking, hover, go-to-definition, completion.
  Strictness is set in `lsp/basedpyright.lua` (`standard`).
- **Ruff** lints Python. On save, `lua/plugins/lsp.lua` requests
  `source.organizeImports.ruff` and then formats the resulting `.py` or `.pyi`
  buffer. Both operations finish before the write. If Ruff is absent, saving
  proceeds normally. Request errors and timeouts produce a warning and
  the write can still proceed with any successful edits.
- Run **`:RuffSaveToggle`** in a Python buffer to pause both save actions.
  Run it again to resume. This affects only that buffer until it is wiped.
  Diagnostics and manual code actions stay available.
- The explicit organize-imports action can sort imports even when the
  `I001` lint diagnostic is disabled. To also report unsorted imports, enable
  the `I` rules in the project's `pyproject.toml` as shown below.

  ```toml
  # pyproject.toml
  [tool.ruff.lint]
  extend-select = ["I"]
  ```

- The save hook leaves `source.fixAll.ruff` to manual code actions (`gra`).
  That action can delete imports you haven't referenced yet.

## License

This configuration is available under the [MIT License](LICENSE).
Plugins retain their respective licenses.
