# Arch / EndeavourOS setup

This directory is the Arch-family counterpart to the Fedora instructions in the
root [`README.md`](../README.md). It was added on the `arch-config` branch so the
original files on `main` stay untouched.

## Supported distros

Arch Linux, EndeavourOS, Manjaro, CachyOS, Garuda — anything whose
`/etc/os-release` has `ID_LIKE` containing `arch`.

## One-command install

```bash
git clone -b arch-config https://github.com/SuryaTeja-K-8105/linux-alt-bindings-and-toggle.git
cd linux-alt-bindings-and-toggle
bash arch/install.sh
```

The script:

1. detects the distro and refuses to run on non-Arch systems,
2. installs `~/.local/bin/toggle-vim-bindings`, the `.desktop` entry (with the
   real username substituted), and the `Alt+Return` KDE shortcut,
3. asks for **polkit** approval (graphical prompt) for the root steps,
4. installs `keyd` with `pacman`, copies the configs into `/etc/keyd`, installs
   the `NOPASSWD` sudoers rule for **your** username, validates it with
   `visudo -cq`, and enables `keyd.service`.

## Files

| Path | Purpose |
| --- | --- |
| `install.sh` | Distro-aware installer (user files + polkit root steps) |
| `config/keyd/default.conf` | Active keyd config (bindings ON) |
| `config/keyd/templates/vim-on.conf` | Bindings ON template |
| `config/keyd/templates/vim-off.conf` | Bindings OFF template |
| `local/bin/toggle-vim-bindings` | Toggle script |
| `share/applications/toggle-vim-bindings.desktop` | Desktop entry (`__USER__` placeholder) |
| `sudoers.d/keyd-toggle` | Passwordless rule (`__USER__` placeholder) |

The root-level originals hardcode the username `arduino`. The Arch copies use
`__USER__`, which `install.sh` replaces with the actual user at install time.

## Usage

- **Alt+Return** — toggle bindings on/off (KDE global shortcut; log out and back
  in once after installing so Plasma registers it)
- **Alt+h/j/k/l** — arrow keys when enabled

## Troubleshooting

- Keyboard stuck after a config edit? Press **Backspace + Escape + Enter** —
  keyd's built-in panic sequence terminates the daemon.
- Check service: `systemctl status keyd`
- Check config diffs: `diff /etc/keyd/default.conf /etc/keyd/templates/vim-on.conf`
- Validate sudoers: `sudo visudo -cq`
- Notifications come from `notify-send` (part of KDE's normal stack).
