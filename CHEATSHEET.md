# pure-vim — Cheat Sheet

Quick reference for every feature in pure-vim. For details, see [`GUIDE.md`](./GUIDE.md).

---

## General

| Mapping | Action |
|---|---|
| `<Space>` | Leader key |
| `<Space>w` | Save file |
| `<Space>q` | Quit |
| `:W` | Alias `:w` |
| `:Q` | Alias `:q` |
| `:w!!` | Save with sudo |

---

## Search

| Mapping | Action |
|---|---|
| `/` / `?` | Search forward/backward |
| `n` / `N` | Next/previous match |
| `*` / `#` | Search word under cursor (fwd/bwd) |
| `g*` / `g#` | Partial word search (fwd/bwd) |
| `<Esc><Esc>` | Clear search highlights |

---

## Theme

| Mapping | Action |
|---|---|
| `<Space>t` | Toggle Catppuccin Mocha ↔ Latte |

---

## Text Wrapping

| Mapping | Action |
|---|---|
| `<Space>z` | Toggle soft wrap |
| `j` / `k` | Screen-line movement (when wrap is on, no count) |
| `0` / `$` | Screen-line start/end (when wrap is on) |

---

## Windows & Buffers

| Mapping | Action |
|---|---|
| `<Space>\\` | Vertical split |
| `<Space>-` | Horizontal split |
| `<Space>h/j/k/l` | Focus window left/down/up/right |
| `<Space>b` | List buffers → switch |
| `<Space>f` | Find file (`:find *`) |

---

## Commenting

### Line Comments

| Mapping | Action |
|---|---|
| `gcc` | Toggle line comment |
| `5gcc` | Toggle 5 lines |
| `gc{motion}` | Toggle over motion (`gcap`, `gcip`, `gc5j`) |
| `gc` | Toggle visual selection |

### Block Comments

| Mapping | Action |
|---|---|
| `gbc` | Toggle block comment on line(s) |
| `3gbc` | Wrap 3 lines in one block |
| `gb{motion}` | Toggle block over motion (`gbap`, `gb}`) |
| `gb` | Toggle block on visual selection |

**Block markers:** `/* */` (nix, tf, hcl, c, go, rust, js, ts, css, php, sql, groovy, puppet), `<!-- -->` (html, xml, md), `--[[ ]]` (lua), `{# #}` (jinja), `{- -}` (haskell). Falls back to line comments if none defined.

---

## Visual Mode

| Mapping | Action |
|---|---|
| `J` / `K` | Move selected lines down/up |
| `<` / `>` | Indent/outdent and reselect |
| `gc` | Line-comment selection |
| `gb` | Block-comment selection |

---

## File Explorer (Netrw)

| Mapping | Action |
|---|---|
| `<Space>e` | Open left sidebar tree |

**Inside netrw:**
| Key | Action |
|---|---|
| `Enter` | Open file/dir |
| `t` | Open in tab |
| `v` | Open in vertical split |
| `i` | Cycle list style |
| `s` | Cycle sort |
| `d` | New directory |
| `%` | New file |
| `D` | Delete |
| `R` | Rename |
| `q` | Close |

---

## Statusline Colors

The statusline changes color by mode:

| Mode | Color |
|---|---|
| Normal | Blue |
| Insert | Green |
| Visual | Purple |
| Replace | Red |
| Command | Peach |
| Terminal | Green |

---

## Supported Filetypes

Auto-detected infrastructure filetypes:

- `nix`, `json` (flake.lock)
- `terraform` / `hcl`, `nomad`
- `dockerfile`, `Containerfile`
- `groovy` (Jenkinsfile), `ruby` (Vagrantfile), `puppet`
- `systemd` (units, network, quadlets)
- `yaml.ansible` (playbooks, roles, vars)
- `nginx`, `sudoers`
- `sshconfig`, `sshdconfig`
- `nftables`
- `sh` (.env files)
- `jinja` (`.j2` with underlying detection)

---

## Indentation by Filetype

| Filetypes | Tabs |
|---|---|
| nix, yaml, json, hcl, tf, jinja, html, css, js, lua | 2 spaces |
| make, go | Real tabs |
| Everything else | 4 spaces |

---

## Fuzzy Finding (requires `fzf`)

| Mapping | Action |
|---|---|
| `<Space>F` | Fuzzy find files (with bat preview) |
| `<Space>s` | Live grep (with bat line preview) |
| `<Space>S` | Grep word under cursor |
| `<Space>b` | Fuzzy buffer switcher |
| `<Space>c` | Fuzzy command palette |
| `<Space>H` | Fuzzy help tags |

---

## Language Module Actions (buffer-local)

| Mapping | Action |
|---|---|
| `<Space>m` | Lint → quickfix |
| `<Space>=` | Format buffer (safe: a failing formatter leaves the text untouched) |
| `<Space>gs` / `gd` / `gb` / `gl` | Git status / diff vs HEAD / blame line / file log |
| `<Space>r` | Run in bottom terminal |
| `<Space>i` | Organize imports (Go) |
| `<Space>T` | Run tests (Go, Rust) |
| `<Space>db` | Launch Termdebug (C, C++) |

---

## Language Module Tooling

| Language | Lint | Format | Run | Debug |
|---|---|---|---|---|
| bash | shellcheck | shfmt | — | — |
| nix | statix | alejandra/nixfmt | — | — |
| yaml | yamllint | yamlfmt | — | — |
| ansible | ansible-lint | yamlfmt | ansible-playbook | — |
| toml | taplo | taplo | — | — |
| python | ruff/flake8 | black | python3 | — |
| go | staticcheck | gofmt | go run/test | — |
| rust | cargo clippy | rustfmt | cargo run/test | — |
| c | gcc/clang | clang-format | `./%:r` | Termdebug |
| cpp | g++/clang++ | clang-format | `./%:r` | Termdebug |
| javascript | eslint | prettier | node | — |
| typescript | tsc | prettier | ts-node | — |
| lua | luac | stylua | lua | — |
| json | jq | jq | — | — |
| markdown | — | prettier | browser | — |

---

*This cheat sheet is maintained alongside the `vimrc`. When features are added, this document is updated to reflect them.*
