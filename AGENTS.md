# AI agent note — distro routing

> Read this before configuring this repository on a user's machine.

This repository contains **distro-specific keyboard setup** for
[keyd](https://github.com/rvaiya/keyd). The root-level files and the root
`README.md` were written for **Fedora** (`dnf`). Do not blindly run those
commands on other distributions.

## Step 1 — detect the distro

```bash
cat /etc/os-release
```

Read `ID` and `ID_LIKE`.

## Step 2 — route

| Detected distro | Use these files | Install command |
| --- | --- | --- |
| `ID=fedora`, or `ID_LIKE` containing `fedora`/`rhel`/`centos` | repo root files (original) | follow root `README.md` (`sudo dnf install -y keyd`) |
| `ID_LIKE` containing `arch`, or `ID` in `arch`, `endeavouros`, `manjaro`, `cachyos`, `garuda` | [`arch/`](arch/) on branch `arch-config` | `bash arch/install.sh` (uses `pacman` + polkit) |
| Debian / Ubuntu / anything else | neither verified path | **stop and ask the user**; do not run installers or `apt` commands guessed from the README |

If the user says "configure the whole repo" / "all of them", install **only the
path that matches their distro**. Installing both sets would fight over
`/etc/keyd` and `/etc/sudoers.d`.

## Step 3 — safety rules

1. **Never ask the user to paste a password into chat.** If root access is
   needed, prefer `pkexec` so their desktop's polkit agent shows a graphical
   prompt. Fall back to an interactive `sudo` only if the user is at a terminal.
2. **Fix the hardcoded username.** The original `.desktop` file and sudoers rule
   use `arduino`. Substitute the real user (`id -un`) — the Arch copies use a
   `__USER__` placeholder that `arch/install.sh` fills in.
3. **Warn before enabling a keyboard remapper.** Tell the user the recovery
   combo first: **Backspace + Escape + Enter** terminates keyd if a bad config
   makes the keyboard unusable.
4. **Verify after installing:**
   ```bash
   systemctl is-enabled keyd && systemctl is-active keyd
   visudo -cq
   diff /etc/keyd/default.conf /etc/keyd/templates/vim-on.conf
   ```
   Toggle twice to confirm both directions work and the service survives.
5. **KDE shortcut caveat:** editing `~/.config/kglobalshortcutsrc` while Plasma
   is running does not always register the shortcut immediately. Tell the user
   to log out and back in (or offer to restart KWin, which briefly restarts the
   desktop) rather than silently restarting their session.
6. **Preserve the user's layout.** The `arch-config` branch is a separate branch
   on purpose: the original `main` files are not overwritten. Do not force-push,
   do not merge without asking, and do not open a PR unless requested.

## What the Arch branch adds

- `arch/` — full Arch/EndeavourOS installer and config copies
- `AGENTS.md` — this routing note
- an added "AI note / distro routing" section in `README.md`

Nothing else from `main` was modified.
