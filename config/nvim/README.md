# Neovim configuration

The `neovim` module in Snowfleet's `core` profile installs Neovim and links
`~/.config/nvim` to `~/Projects/Personal/snowfleet/config/nvim`. This writable
checkout is the source of the configuration, so edits and plugin lockfile
updates appear in the Snowfleet Git diff. Keep the checkout at this path;
the existing persistence of `~/Projects` preserves it across boots.

Before the first activation, close Neovim and release the current impermanence
bind mount so Home Manager can create its symlink:

```bash
sudo umount /home/iago/.config/nvim
mv /home/iago/.config/nvim /home/iago/.config/nvim.before-snowfleet
```

The original configuration remains in `/persist/home/iago/.config/nvim`;
the moved directory is the directory underneath the old mount and may be empty.
Keep both until the new configuration has been activated and checked. Building
Snowfleet does not unmount, move, or activate anything. Existing undo history in
`~/.vim/undodir` is left untouched; new undo history uses
`~/.local/state/nvim/undo`. To retain old undo history, copy the contents of
`~/.vim/undodir` into `~/.local/state/nvim/undo` before activation.

The module persists `~/.local/share/nvim` (plugins, parsers, and Mason),
`~/.local/state/nvim` (including undo history), and `~/.cache/nvim`.

Requires Neovim 0.12 or later with `vim.pack` and Git. Plugins load at startup
from the explicit list in `lua/iagosrodrigues/init_pack.lua`; their setup and
keymaps live in `lua/iagosrodrigues/plugins/`.

Keep `nvim-pack-lock.json` with this configuration to reproduce plugin revisions.
Neovim prompts to install missing plugins on first startup. Blink tracks stable
v1 releases and downloads its native Rust matcher on first startup. The matcher
requires network access for that first download; Lua fallback is disabled.
Treesitter's hook runs `TSUpdate` after installation and updates. The Snowfleet
module supplies Git, Clang, tree-sitter CLI, curl, tar, ripgrep, fd,
Stylua, Ruff, Biome, Prettier, and xmlformatter; no separate development shell
is needed after activation.
Run `:TSInstallConfigured` once to install the parsers listed in
`lua/iagosrodrigues/plugins/treesitter.lua`. Run it again after adding languages.
Parser installation is explicit; opening Neovim does not download parsers.

Completion uses Blink, Neovim's native snippet engine, and friendly-snippets.
Use `<C-Space>` to open completion, `<C-n>`/`<C-p>` to select, and `<C-y>` to
accept. `<C-s>e` opens snippets; `<C-s>;` and `<C-s>,` move between snippet
fields. `<C-e>` closes completion. Signature help is enabled.

Search uses `mini.pick` and `mini.extra`. `<leader>pf` finds files, `<C-p>` finds
tracked Git files, `<leader>pws`/`<leader>pWs` search the word/WORD under the
cursor literally, `<leader>ps` searches live, and `<leader>vh` finds help tags.
Inside the picker, `<Tab>` toggles the preview and `<Esc>` closes it.
Search case sensitivity follows Neovim's `ignorecase` and `smartcase` options.

Formatting through
`gq` and `<leader>cf` uses Conform. JavaScript/TypeScript, JSON, and CSS use
`biome-check`, including safe lint fixes and import organization. Python uses
Ruff; Lua uses Stylua; HTML/YAML use Prettier; XML uses xmlformatter. Project-local
Biome and Prettier installations can also provide those executables.

Language servers are installed by Mason (Lua, Rust, TypeScript, and Tailwind).
The visual `<leader>ex` command additionally requires the `claude` CLI to be
installed and authenticated.

Update plugins with `:lua vim.pack.update()`. Review the update buffer and follow
its instructions to apply the changes, then restart Neovim. To update just one
plugin, use its repository name, for example
`:lua vim.pack.update({ "blink.cmp" })`.

To remove a plugin, remove its entry and setup from the configuration, restart
Neovim, then run `:lua vim.pack.del({ "plugin-name" })`.
