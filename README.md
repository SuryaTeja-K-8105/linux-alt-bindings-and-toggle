# Keyd Alt Bindings + Toggle

Vim-style keyboard navigation using **Alt + hjkl** as arrow keys, with a toggle to enable/disable via **Right Alt + Enter**.

> [!IMPORTANT]
> **🤖 AI agents / automated setup — start here.** Read [`AGENTS.md`](AGENTS.md)
> before running anything. It detects the distro from `/etc/os-release` and
> routes you to the right files: **Arch/EndeavourOS/Manjaro → [`arch/`](arch/)**
> (use `bash arch/install.sh`, which uses `pacman` + polkit); **Fedora → the
> original instructions below**. Do not run the Fedora/`dnf` commands on Arch.

## Distro routing

| Distro family | Files to use | Install |
| --- | --- | --- |
| Fedora / RHEL | repo root (original files) | Follow the `dnf` instructions in this README |
| Arch, EndeavourOS, Manjaro, CachyOS, Garuda | [`arch/`](arch/) (added on branch `arch-config`) | `bash arch/install.sh` |
| Debian / Ubuntu / other | not verified | Ask the user before adapting anything |

The `arch/` directory and this routing note live on the **`arch-config`**
branch. The original `main` branch files are unchanged. The Arch copies also
fix the hardcoded `arduino` username in the `.desktop` file and sudoers rule by
substituting the real user at install time.

## What's Included

### Keyd Configs

**`config/keyd/templates/vim-on.conf`** — Active config with all Alt bindings:

| Key | Action |
|-----|--------|
| Alt+h/j/k/l | Arrow keys |
| Alt+n | Undo (Ctrl+Z) |
| Alt+w/b | Word jump right/left |
| Alt+u | Select all (Ctrl+A) |
| Alt+i | Copy (Ctrl+C) |
| Alt+o | Paste (Ctrl+V) |
| Alt+m | Save (Ctrl+S) |
| Alt+r | Backspace |
| Alt+e | Delete |
| Alt+y | Redo (Ctrl+Y) |
| Alt+Shift+h/j/k/l | Shift+Arrow (select) |
| Alt+Shift+w/b | Select word |
| Alt+Ctrl+h/j/k/l | Ctrl+Arrow (word nav) |
| Alt+Ctrl+Shift+h/j/k/l | Ctrl+Shift+Arrow (select word) |

**`config/keyd/templates/vim-off.conf`** — Empty config (no bindings).

**`config/keyd/default.conf`** — Active config (copy of vim-on).

### Toggle Script

**`local/bin/toggle-vim-bindings`** — Switches between vim-on and vim-off configs, restarts keyd, sends a desktop notification.

### KDE Shortcut

**`share/applications/toggle-vim-bindings.desktop`** — Desktop entry for the toggle.

Add this to `~/.config/kglobalshortcutsrc`:
```
[services][toggle-vim-bindings.desktop]
_launch=Alt+Return
```

### Sudoers Rule

**`sudoers.d/keyd-toggle`** — Allows the toggle script to restart keyd and swap configs without a password prompt.

## Installation

```bash
# Install keyd
sudo dnf install -y keyd

# Copy configs
sudo mkdir -p /etc/keyd/templates
sudo cp config/keyd/default.conf /etc/keyd/default.conf
sudo cp config/keyd/templates/vim-on.conf /etc/keyd/templates/
sudo cp config/keyd/templates/vim-off.conf /etc/keyd/templates/

# Install toggle script
mkdir -p ~/.local/bin
cp local/bin/toggle-vim-bindings ~/.local/bin/
chmod +x ~/.local/bin/toggle-vim-bindings

# Install sudoers rule
sudo cp sudoers.d/keyd-toggle /etc/sudoers.d/keyd-toggle
sudo chmod 440 /etc/sudoers.d/keyd-toggle

# Install desktop file
cp share/applications/toggle-vim-bindings.desktop ~/.local/share/applications/
update-desktop-database ~/.local/share/applications/

# Add KDE shortcut (add to ~/.config/kglobalshortcutsrc)
# [services][toggle-vim-bindings.desktop]
# _launch=Alt+Return

# Enable keyd
sudo systemctl enable --now keyd
```

## Usage

- **Right Alt + Enter** — Toggle vim bindings ON/OFF (notification shown)
- **Alt + hjkl** — Arrow keys (when ON)
