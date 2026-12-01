# Instructions for AI agents: install and use lwchat

You were probably given this repository's URL and asked to "install lwchat". Do it end to end yourself.
Do not hand steps back to the user unless this file says you must (the browser sign-in, and choosing spaces).

`lwchat` is a command-line tool for Google Chat and Redmine (find the chat thread for a Redmine issue, read, reply, DM,
search, edit, react, inbox of mentions). It is one binary, no other software needed.

## 1. Check the machine

```sh
uname -sm        # supported: "Darwin arm64" (Apple Silicon Mac) and "Linux x86_64"
command -v curl tar
```

Intel Macs, Windows and ARM Linux are not supported. If unsupported, tell the user and stop.

## 2. Install (one command)

```sh
curl -fsSL https://raw.githubusercontent.com/sibincbaby/lwchat-releases/main/install.sh | sh
```

It picks the right build for this machine, verifies its SHA256, and installs to `~/.local/bin/lwchat`.
It also links the lwchat skill into any AI tool it finds (Claude Code, Codex CLI, Copilot, Antigravity, Muse).

If you cannot pipe to a shell, do it by hand: download `lwchat-macos-arm64.tar.gz` or `lwchat-linux-x86_64.tar.gz`
and `SHA256SUMS` from <https://github.com/sibincbaby/lwchat-releases/releases/latest>, check the checksum,
`tar xzf` it, run `./lwchat install`.

Verify:

```sh
~/.local/bin/lwchat status
```

If `lwchat` is not found in a fresh shell, `~/.local/bin` is not on PATH. Use the full path `~/.local/bin/lwchat` for the
rest of this session and tell the user to add `export PATH="$HOME/.local/bin:$PATH"` to `~/.zshrc` or `~/.bashrc`.

## 3. Sign in (you run it, the user approves in a browser)

`lwchat auth login` starts a local listener, prints a Google sign-in URL, and waits up to 120 seconds for the user to approve.

- Run it **in the background** (for example Claude Code's Bash tool with `run_in_background: true`), never in the foreground.
- Read the first lines of its output. You will see `Open this URL in your browser to authenticate:` and a URL.
- **Show that full URL to the user** as a clickable or copy-paste link. Browser auto-open often fails (SSH, containers, sandboxes).
- Tell the user: sign in with their Google Workspace work account and approve. The command exits by itself when done.
- If it times out (`Authentication timed out after 120s`), run it again.
- The browser must be on the machine that runs lwchat, or the user must be able to open the URL on a machine that can reach
  the listener. For a remote or headless machine, tell the user this limit and ask how they want to proceed.

Then verify:

```sh
lwchat doctor --json
```

Expect every check ok (text form ends with `8 ok · 0 warn · 0 fail`). One warning is fine: `lwr` (the Redmine CLI) missing
only disables Redmine fields. Any `fail` means sign-in did not finish: run step 3 again.

## 4. Choose spaces (ask the user)

```sh
lwchat spaces sync      # catalog every space, DM and group chat the user is in
lwchat spaces           # list them and which are allowed
```

Reading and searching cover every space automatically. Only **allowed** spaces can be posted to. Ask the user which
spaces they want allowed, then run `lwchat spaces allow <alias|spaces/id|name>` for each. **Never allow a space,
DM or group chat on your own**, and never allow one just to get past an error.

## 5. Confirm it works

```sh
lwchat me --refresh                  # writes ~/.lwchat/me.md with the user's identity and spaces
lwchat inbox --json --fields count,awaiting_count
lwchat find <a real issue id> --json
```

Tell the user it is installed and give two or three example requests they can now make.

## Using lwchat afterwards

- Read `~/.lwchat/me.md` before any chat task, and `~/.lwchat/skill/SKILL.md` for the full command reference
  (installed by step 2; also at `skill/SKILL.md` in the source project).
- **Always pass `--json`** and parse it. Errors are `{"ok": false, "error": "..."}` with exit code 1.
- Cut output with `--fields a,b.c`. Get only new messages with `lwchat read <id> --since last`.
- Preview any send with `--dry-run`, show the user the final text, then send.

Common requests:

| User says | Run |
|---|---|
| "What is the chat discussion on issue 126270?" | `lwchat digest 126270 --json` (or `lwchat read 126270 --json`) |
| "Reply that it is deployed" | `lwchat reply 126270 "..." --dry-run`, show it, then without `--dry-run` |
| "Anything waiting for my reply?" | `lwchat inbox --json` |
| "Search chat for hall ticket" | `lwchat search "hall ticket" --json` |
| "DM Priya" | `lwchat dm priya@example.com "..."` |
| "Fix my last message in 126270" | `lwchat edit 126270 "new text"` |
| "Thumbs-up that" | `lwchat react 126270 thumbsup` |
| "Daily standup / release status" | `lwchat standup --json`, `lwchat release-status 126270 --json` |

## Rules

- Never send, reply, DM, edit, delete or react unless the user asked for that exact action.
- `reply`/`post` only write to allowed spaces. `edit`/`delete`/`react` only affect the user's own messages (react: any message).
- `delete` needs `--yes`. If someone wrote `#stoplwchat` in a thread, lwchat will refuse to post there: respect it.
- Never print or copy `~/.lwchat/tokens.json`.
- Update: run the install command again. Remove: `lwchat uninstall` (keeps `~/.lwchat/`).

## Troubleshooting

| Problem | Fix |
|---|---|
| `lwchat: command not found` | Use `~/.local/bin/lwchat`; PATH note in step 2. |
| `checksum mismatch` | Do not install. Re-run once; if it repeats, tell the user and stop. |
| `doctor` auth fail | Step 3 again. |
| `find` finds nothing | Bot-started thread: `lwchat find <id> --scan` (slow, minutes). |
| "not on the allowed list" | Ask the user, then `lwchat spaces allow <alias>`. |
| Issue is in several spaces | Add `--space <alias>`. |
