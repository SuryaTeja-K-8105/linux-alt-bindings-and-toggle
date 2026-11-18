#!/usr/bin/env bash
# Arch-family installer for linux-alt-bindings-and-toggle
# Supports: Arch, EndeavourOS, Manjaro, CachyOS, Garuda (anything ID_LIKE=arch)
#
# Usage:  bash arch/install.sh
#
# User-level files are installed as the current user. System-level steps
# (pacman, /etc/keyd, sudoers, systemd) are delegated to pkexec so the user
# approves them with a graphical polkit prompt. No passwords are read by this
# script.

set -euo pipefail

SCRIPT_PATH="$(readlink -f -- "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(dirname -- "$SCRIPT_PATH")"

MODE="${1:-}"
ROOT_USER="${2:-}"

die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

check_user() {
    [[ "$1" =~ ^[a-z_][a-z0-9_-]*$ ]] || die "Invalid username for templates: '$1'"
}

check_arch() {
    [[ -r /etc/os-release ]] || die "Cannot read /etc/os-release"
    # shellcheck disable=SC1091
    source /etc/os-release
    case "${ID:-} ${ID_LIKE:-}" in
        *arch*) : ;;
        *) die "This installer is for Arch-based distros only (detected: ${PRETTY_NAME:-unknown}). See AGENTS.md for routing." ;;
    esac
}

install_user_files() {
    local user="$1"
    mkdir -p "$HOME/.local/bin" "$HOME/.local/share/applications"

    install -m 755 "$SCRIPT_DIR/local/bin/toggle-vim-bindings" \
                  "$HOME/.local/bin/toggle-vim-bindings"

    sed "s|__USER__|${user}|g" \
        "$SCRIPT_DIR/share/applications/toggle-vim-bindings.desktop" \
        > "$HOME/.local/share/applications/toggle-vim-bindings.desktop"
    chmod 644 "$HOME/.local/share/applications/toggle-vim-bindings.desktop"

    if command -v update-desktop-database >/dev/null 2>&1; then
        update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true
    fi

    if ! grep -qF '[services][toggle-vim-bindings.desktop]' \
              "$HOME/.config/kglobalshortcutsrc" 2>/dev/null; then
        printf '\n[services][toggle-vim-bindings.desktop]\n_launch=Alt+Return\n' \
            >> "$HOME/.config/kglobalshortcutsrc"
    fi

    printf '  user files installed for %s\n' "$user"
}

install_root_files() {
    local user="$1"
    [[ $EUID -eq 0 ]] || die "--root must run as root"

    pacman -S --needed --noconfirm --noprogressbar keyd

    install -d -m 755 /etc/keyd/templates
    install -m 644 "$SCRIPT_DIR/config/keyd/default.conf" \
                   /etc/keyd/default.conf
    install -m 644 "$SCRIPT_DIR/config/keyd/templates/vim-on.conf" \
                   /etc/keyd/templates/vim-on.conf
    install -m 644 "$SCRIPT_DIR/config/keyd/templates/vim-off.conf" \
                   /etc/keyd/templates/vim-off.conf

    sed "s|__USER__|${user}|g" "$SCRIPT_DIR/sudoers.d/keyd-toggle" \
        > /etc/sudoers.d/keyd-toggle
    chmod 440 /etc/sudoers.d/keyd-toggle
    visudo -cq

    systemctl enable --now keyd
    printf '  keyd installed, enabled and running\n'
}

case "$MODE" in
    --root)
        check_user "$ROOT_USER"
        install_root_files "$ROOT_USER"
        ;;
    "")
        check_arch
        this_user="$(id -un)"
        check_user "$this_user"

        printf 'Installing user-level files...\n'
        install_user_files "$this_user"

        printf 'Requesting polkit approval for system-level setup...\n'
        if command -v pkexec >/dev/null 2>&1; then
            pkexec bash "$SCRIPT_PATH" --root "$this_user"
        else
            sudo -v
            sudo bash "$SCRIPT_PATH" --root "$this_user"
        fi

        printf '\nDone.\n'
        printf '  Toggle:      Alt+Return (KDE) or ~/.local/bin/toggle-vim-bindings\n'
        printf '  Recovery:    Backspace+Escape+Enter terminates keyd if keys break\n'
        printf '  KDE note:    log out and back in once so Plasma registers the new shortcut\n'
        printf '  Verify:      systemctl is-enabled keyd && systemctl is-active keyd\n'
        ;;
    *)
        printf 'Usage: bash %s\n' "$SCRIPT_PATH" >&2
        exit 1
        ;;
esac
