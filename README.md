# tabsplash

Colours and labels Apple Terminal tabs by git repo. No app, no network, one zsh file.

## Install

With Homebrew:

```sh
brew install mayurrawte/tap/tabsplash
echo 'source "$(brew --prefix)/opt/tabsplash/share/tabsplash/tabsplash.zsh"' >> ~/.zshrc
```

Or with git:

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

## Claude Code and other agents

`tabsplash` is also a command, so an agent can label and colour the tab it is running in, even
though its commands have no terminal of their own. It finds the tab through its parent processes.
With a git install, the command is `~/tabsplash/tabsplash.zsh`.

```sh
tabsplash name "🐛 fix login bug"
tabsplash red
```

Claude Code sets its own tab title, which replaces the agent's label. To keep the label, add
`export CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1` to `~/.zshrc`. The colour is not affected.

To have Claude Code do this on its own, add to `~/.claude/CLAUDE.md` (or your agent's `AGENTS.md`):

```markdown
## Terminal tab
At the start of a task, run `tabsplash name "<emoji> <task in 3-4 words>"`.
If the task touches production, also run `tabsplash red`.
```

The labels go back to `repo · branch` at the next shell prompt after the agent exits.

## Remove

Delete the `source .../tabsplash.zsh` line from `~/.zshrc`, or `brew uninstall tabsplash`.
