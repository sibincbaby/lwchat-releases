# lwchat

**Google Chat and Redmine from your terminal.** Give `lwchat` a Redmine issue number and it finds the Chat thread, reads it, and replies. It also posts, DMs, searches, edits, reacts, and lists the mentions waiting for your reply. Every command has a `--json` mode, so AI agents (Claude Code, Codex, Copilot and others) can use it too.

This repository holds the **ready-to-run downloads** for macOS and Linux. You do not need Rust or any other tool.

> **Using an AI agent?** Give it this repository's URL and say **"install lwchat"**.
> It reads [`AGENTS.md`](AGENTS.md), installs, signs you in (you only click "approve" in your browser) and asks which spaces to use.

## Install (one command)

```sh
curl -fsSL https://raw.githubusercontent.com/sibincbaby/lwchat-releases/main/install.sh | sh
```

It detects your system (macOS Apple Silicon or Linux x86_64), downloads the matching build, checks its checksum, and installs it to `~/.local/bin/lwchat`. It also registers the lwchat skill with the AI tools it finds on your machine.

If the installer says `~/.local/bin` is not on your `PATH`, add it and open a new terminal:

```sh
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc    # use ~/.bashrc on bash
```

Check it worked:

```sh
lwchat status
```

Prefer to do it by hand? Download `lwchat-macos-arm64.tar.gz` or `lwchat-linux-x86_64.tar.gz` from the [latest release](../../releases/latest), then:

```sh
tar xzf lwchat-*.tar.gz
./lwchat install
```

To install a specific version: `curl -fsSL .../install.sh | LWCHAT_VERSION=v0.6.0 sh`.
To update, run `lwchat self-update` (or the install command again). To remove: `lwchat uninstall` (your data in `~/.lwchat/` is kept).

## Upgrading from the old Node version

The old lwchat was an npm package. Remove it first, so it cannot shadow the new one. Your settings and sign-in in `~/.lwchat/` are kept.

```sh
curl -fsSL https://raw.githubusercontent.com/sibincbaby/lwchat-releases/main/check-old-install.sh | sh   # read-only report
npm unlink -g lwchat      # or: npm uninstall -g lwchat   (repeat per Node version if you use nvm/mise)
hash -r
```

Then run the install command above. Skill links are re-created automatically. If you had a scheduled standup or release-audit
job (`crontab -l | grep lwchat`), re-create it with `lwchat standup cron install` / `lwchat release-audit cron install`.
An AI agent does all of this for you: see [`AGENTS.md`](AGENTS.md), step 0.

## Set up (once, about two minutes)

```sh
lwchat auth login        # opens your browser: sign in with your Google Workspace account and approve
lwchat doctor            # should end with: 8 ok · 0 warn · 0 fail
lwchat spaces sync       # list every space, DM and group chat you are in
lwchat spaces            # see them, with which ones lwchat may post to
lwchat spaces allow <name>   # allow a space for posting
```

If your browser does not open (SSH, container), copy the URL that `auth login` prints into any browser.
Only spaces you **allow** can be posted to. Reading and searching cover every space you are in.

## Use it

```sh
lwchat find 126270                     # which Chat thread(s) discuss this Redmine issue
lwchat read 126270                     # read the thread
lwchat read 126270 --since last        # only what is new since you last looked
lwchat digest 126270                   # Redmine status + chat summary in one view
lwchat inbox                           # threads that mention you, flagged "awaiting your reply"
lwchat search "hall ticket"            # search all your spaces
lwchat reply 126270 "Deployed to staging"
lwchat reply 126270 "Looks good @Priya" --dry-run    # preview only, nothing is sent
lwchat edit 126270 "Deployed to staging (v2)"        # fix your latest message in that thread
lwchat react 126270 thumbsup                         # react to the latest message
lwchat dm priya@example.com "Quick question"
lwchat read 126270 --analyze           # also returns the text of PDF/text attachments (PDFs need pdftotext)
make test 2>&1 | tail -20 | lwchat post myspace -   # "-" = read the message from stdin
lwchat --help                          # every command
```

Useful flags on any command: `--json` (machine-readable), `--fields a,b.c` (keep only some JSON keys), `--dry-run` (preview a send), and `--yes` (needed to `delete`).

### Safety

- `reply` and `post` only write to spaces you allowed.
- `edit`, `delete` and `react` only touch your own messages. `delete` refuses without `--yes`.
- If someone replies `#stoplwchat` in a thread, lwchat stops posting there.
- Your sign-in token stays in `~/.lwchat/tokens.json` on your machine (private file) and is never printed.

## Using it with an AI agent

After install, your AI tool already knows lwchat: the installer links a skill into Claude Code, Codex CLI, Copilot, Antigravity and Muse. Just ask in plain words, for example "what is the chat discussion on issue 126270?" or "reply to 126270 saying it is deployed".

If you are an AI agent installing it for a user, read [`AGENTS.md`](AGENTS.md) (it has the full steps). In short:

1. Run the install command above.
2. Run `lwchat auth login` **in the background** (it waits up to 120 s), read the URL it prints, and **show that URL to the user** so they can sign in. Then run `lwchat doctor --json` and check every item is ok.
3. Run `lwchat spaces sync`, then ask which spaces to allow. Never allow DMs or group chats on your own.
4. Read `~/.lwchat/me.md` for the user's identity and spaces, and `~/.lwchat/skill/SKILL.md` for the full command reference.
5. Always use `--json`. Preview with `--dry-run`, and only send, edit, delete or react when the user asked for that exact action.

## Troubleshooting

| Problem | Fix |
|---|---|
| `lwchat: command not found` | Add `~/.local/bin` to your `PATH` (see Install), then open a new terminal. |
| `doctor` shows an auth failure | Run `lwchat auth login` again. |
| `Authentication timed out` | Run `lwchat auth login` again and finish signing in within two minutes. |
| `find` finds nothing | The thread may have been started by a bot: try `lwchat find <id> --scan` (slow). |
| "not on the allowed list" | `lwchat spaces allow <name>`, if that is really where it should post. |
| Redmine fields are empty | The `lwr` Redmine CLI is not installed; the chat features still work. |
| Intel Mac | Not supported yet (Apple Silicon and Linux x86_64 only). |

Still stuck? Run `lwchat doctor` and share its output.

## What is in this repository

| File | Purpose |
|---|---|
| `install.sh` | The one-command installer. Read it before you run it; it is short. |
| `check-old-install.sh` | Read-only check for an old Node-based lwchat (changes nothing). |
| `AGENTS.md` | Step-by-step instructions for AI agents. |
| Releases | `lwchat-macos-arm64.tar.gz`, `lwchat-linux-x86_64.tar.gz`, and `SHA256SUMS`. |

The installer verifies the download against `SHA256SUMS` before it installs anything.

To verify a manual download yourself: `shasum -a 256 lwchat-*.tar.gz` and compare with `SHA256SUMS`.

## License

[MIT](LICENSE). It covers the scripts, docs and the released binaries in this repository. The lwchat source code is not published here.
