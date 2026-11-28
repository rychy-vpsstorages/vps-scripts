# Claude Code on a VPS

Notes and small tools from running [Claude Code](https://code.claude.com/docs/en/setup) every day on our own Linux server.

| File | What it does |
|---|---|
| [fix-ctrlv-ssh.sh](fix-ctrlv-ssh.sh) | Fixes `No image found in clipboard. You're SSH'd; try scp?` when you press Ctrl+V in Claude Code over SSH from Windows |
| [CLAUDE.md.example](CLAUDE.md.example) | A rules file for your project: workflow, backups, what the assistant must never do |

## Ctrl+V over SSH: "No image found in clipboard. You're SSH'd; try scp?"

From Windows you SSH into Linux, run `claude`, press Ctrl+V and get that message instead of your text. Two settings on the server cause it:

- `~/.claude/keybindings.json` binds `"ctrl+v": "chat:imagePaste"`, so Claude Code looks for an **image** in a clipboard it cannot see over SSH.
- `~/.claude/settings.json` has `"tui": "fullscreen"`, and in that mode text paste over SSH does not go through correctly.

Reported and confirmed (label *has repro*): [anthropics/claude-code#98469](https://github.com/anthropics/claude-code/issues/98469).

Run it as the user who runs Claude Code (not root):

```sh
curl -fsSL https://raw.githubusercontent.com/rychy-vpsstorages/vps-scripts/main/claude-code/fix-ctrlv-ssh.sh -o fix-ctrlv-ssh.sh
less fix-ctrlv-ssh.sh          # read it first
bash fix-ctrlv-ssh.sh --dry-run   # shows what it would change
bash fix-ctrlv-ssh.sh             # backs up both files, fixes them, validates the JSON
```

Then quit Claude Code completely and start it again. Paste text with **Ctrl+Shift+V**, **Shift+Insert** or **right-click**.

- Undo: `bash fix-ctrlv-ssh.sh --undo` (restores the latest backups).
- If a file becomes invalid JSON, the script restores its backup by itself.
- Uses `CLAUDE_CONFIG_DIR` if you set it, otherwise `~/.claude`.
- Needs `bash`, `perl` and `python3` (present on Debian and Ubuntu).

## Installing Claude Code on a VPS (short)

Needs Ubuntu 20.04+ or Debian 10+, **at least 4 GB of RAM** and a paid Claude plan (Pro, Max, Team, Enterprise or Console).

```sh
sudo adduser claude && sudo su - claude      # a separate user, not root
curl -fsSL https://claude.ai/install.sh | bash
claude --version && claude doctor
tmux new -s claude                            # keeps running after you disconnect
claude
```

## Safety rules we learned the hard way

- No passwords or tokens in the chat. Keep secrets in `600` files and pipe them straight into the program.
- Do not let the assistant open secret files, not even "filtered": a `grep -v pass` once printed a password because that line did not contain "pass".
- Read first, change later. A backup before every change. "Done" means verified live.
- Every risky action (delete, restart, publish, pay) needs its own "yes".

## Longer write-ups (forum)

| Topic | English | Български |
|---|---|---|
| Installation in 5 minutes | [t=157](https://forum.vpsstorages.com/viewtopic.php?t=157) | [t=152](https://forum.vpsstorages.com/viewtopic.php?t=152) |
| Ctrl+V over SSH from Windows | [t=158](https://forum.vpsstorages.com/viewtopic.php?t=158) | [t=153](https://forum.vpsstorages.com/viewtopic.php?t=153) |
| CLAUDE.md: rules for your project | [t=159](https://forum.vpsstorages.com/viewtopic.php?t=159) | [t=154](https://forum.vpsstorages.com/viewtopic.php?t=154) |
| Safety rules | [t=160](https://forum.vpsstorages.com/viewtopic.php?t=160) | [t=155](https://forum.vpsstorages.com/viewtopic.php?t=155) |
| What we actually use it for | [t=161](https://forum.vpsstorages.com/viewtopic.php?t=161) | [t=156](https://forum.vpsstorages.com/viewtopic.php?t=156) |

Not affiliated with Anthropic. Use at your own risk and read a script before you run it.
