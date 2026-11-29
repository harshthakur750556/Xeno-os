# ~/.profile: executed by the command interpreter for login shells.
if [ -n "$BASH_VERSION" ]; then
    if [ -f "$HOME/.bashrc" ]; then
        . "$HOME/.bashrc"
    fi
fi

if [ -d "$HOME/bin" ]; then
    PATH="$HOME/bin:$PATH"
fi
if [ -d "$HOME/.local/bin" ]; then
    PATH="$HOME/.local/bin:$PATH"
fi
if [ -d "$HOME/.bun/bin" ]; then
    PATH="$HOME/.bun/bin:$PATH"
fi
export PATH="/usr/local/bin:/usr/bin:/bin:$PATH"

# Auto-start Hyprland on tty1 with graceful fallback shell
if [ -z "$DISPLAY" ] && [ -z "$WAYLAND_DISPLAY" ]; then
    CUR_TTY="$(tty 2>/dev/null || true)"
    if [ "$CUR_TTY" = "/dev/tty1" ] || [ "$CUR_TTY" = "tty1" ]; then
        echo "Starting Xeno OS graphical session..."
        /usr/bin/xeno-start-hyprland || {
            EXIT_CODE=$?
            echo ""
            echo "═══════════════════════════════════════════════════════════════════════"
            echo "  ⚠ Hyprland session exited (Exit Code: $EXIT_CODE)."
            echo "  Fallback active: TTY1 interactive recovery console."
            echo "  Check logs: cat ~/.cache/hyprland/hyprland.log"
            echo "  To retry:   /usr/bin/xeno-start-hyprland"
            echo "═══════════════════════════════════════════════════════════════════════"
            echo ""
        }
    fi
fi
