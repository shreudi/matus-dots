# matus-dots

Optional companion dotfiles for [Matushell](https://github.com/shreudi/matus-shell) (Hyprland, Matugen templates, terminal/shell configs, and related app themes).

## Prerequisites

Install the `matus-shell` package first (for example via an AUR helper):

```bash
paru -S matus-shell
# or
yay -S matus-shell
```

## Installation

Run `matus setup` to interactively pick and install the dotfile components you want. Existing configs are automatically backed up to `~/.config/matushell/backups/`.

```bash
matus setup
```

Non-interactive options:

```bash
matus setup --all                # Install all default components
matus setup --only hypr,matugen  # Install specific components
matus setup --dry-run            # Preview changes without modifying files
```

To pull and selectively apply future dotfile updates:

```bash
matus update
```
