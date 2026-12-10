# tabsplash

Labels Apple Terminal tabs by git repo, and shows what each AI agent is doing:

```
🍎 my-api · main                  a shell in a repo
⏳ my-api · 🐛 fix login errors    Claude is working
🙋 web · ✨ add billing page       Claude needs your input or permission
✅ infra · 🚀 deploy staging       Claude has finished
```

No app, no network, one zsh file.

## Install

```sh
brew install mayurrawte/tap/tabsplash
echo 'source "$(brew --prefix)/opt/tabsplash/share/tabsplash/tabsplash.zsh"' >> ~/.zshrc
```

Or with git: `git clone https://github.com/mayurrawte/tabsplash ~/tabsplash && ~/tabsplash/install.sh`

Open a new Terminal tab. The first time you change a colour, macOS asks to let Terminal control
Terminal: click Allow.

## Use

- In a repo the tab shows `<fruit> repo · branch`. Each repo gets a fruit: 🍎 🍊 🍋 🥝 🧊 🫐 🍇.
- Choose your own in `~/.tabsplash`, one line per repo: `my-api=red` or `my-api=red 🚢`.
- `tabsplash name fix login` names the tab; `tabsplash name --auto fix login` adds an emoji from
  the words (🐛 fix, 🧪 test, 🚀 deploy, 📝 docs, 🔒 auth, ✨ add, ...). `tabsplash name` clears it.
- `tabsplash blue` tints the whole tab background; `tabsplash off` resets it.

## Claude Code

Install the plugin, from inside Claude Code:

```
/plugin install tabsplash --marketplace mayurrawte/tabsplash
```

The plugin's hooks set ⏳ when you send a prompt, 🙋 when Claude asks for permission or input, and
✅ when it finishes. At the start of each session it also tells Claude to name the tab after the task.

Two settings in `~/.claude/settings.json` make it work well:

```json
{
  "env": { "CLAUDE_CODE_DISABLE_TERMINAL_TITLE": "1" },
  "permissions": { "allow": ["Bash(tabsplash name:*)"] }
}
```

The first stops Claude Code replacing the tab title with its own. The second lets Claude name the
tab without asking you each time (it needs the Homebrew install, so `tabsplash` is on your PATH).

## Other agents

Any agent can run the same commands; they find the tab they run in through their parent processes.
Add this to your `AGENTS.md`:

```markdown
## Terminal tab
At the start of each task, run `tabsplash name --auto "<task in 3-4 words>"` and `tabsplash working`.
When you finish, run `tabsplash done`. Before asking the user something, run `tabsplash waiting`.
```

## Groups

Keep one window per project, then Window > Save Windows as Group. Reopen the whole set with
Window > Open Window Group, or pick it under Settings > General > On startup, open.

## Remove

Delete the `source .../tabsplash.zsh` line from `~/.zshrc`, `brew uninstall tabsplash`, and
`/plugin uninstall tabsplash` in Claude Code.
