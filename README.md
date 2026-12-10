# tabsplash

Colours and labels Apple Terminal tabs by git repo. No app, no network, one zsh file.

## Install

```sh
git clone https://github.com/mayurrawte/tabsplash ~/tabsplash && ~/tabsplash/install.sh
```

Open a new Terminal tab. The first time, macOS asks to let Terminal control Terminal: click Allow.

## Use

- Each repo gets a colour: from `~/.tabsplash`, then the shared `colors` file, otherwise one picked
  from the repo name. Run `tabsplash` to list the colours.
- One line per repo in `~/.tabsplash`: `my-api=red`, or with your own emoji, `my-api=red 🚢`.
- The tab title becomes `🍎 repo · branch`. Each colour has a fruit: 🍎 🍊 🍋 🥝 🧊 🫐 🍇.
- `tabsplash blue` recolours the current tab; `tabsplash off` resets it.
- `tabsplash name API fix` renames the tab to `🍎 API fix`; `tabsplash name` goes back to repo · branch.

## Groups

Keep one window per project, then Window > Save Windows as Group. Reopen the whole set with
Window > Open Window Group, or pick it under Settings > General > On startup, open.

## Claude Code

Claude Code sets its own tab title while it runs; the tabsplash label returns at the next prompt.
To keep the label instead, add `export CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1` to `~/.zshrc`.

## Remove

Delete the `source .../tabsplash.zsh` line from `~/.zshrc`.
