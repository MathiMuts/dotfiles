# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

Hyprland dotfiles for a single user (`mathi`). No build step — changes take effect when reloaded. The central hub is `hypr/`, which controls theming and wallpapers for the entire desktop.

## Applying changes

| What changed | How to reload |
|---|---|
| Hyprland config (keybinds, settings, rules) | `hyprctl reload` |
| Waybar config or style | `~/.config/hypr/scripts/waybar-reload.sh --reload` |
| Hyprland + Waybar + Swaync together | `~/.config/hypr/scripts/Refresh.sh` |
| Theme (all apps at once) | `~/.config/hypr/scripts/theme_select.sh` |
| Kitty colors (live) | `kill -SIGUSR1 $(pidof kitty)` |

## Theming architecture

The theming system is **symlink-based**. `theme_select.sh` switches themes by pointing symlinks at versioned color files. The active symlinks are:

| Symlink | Points to |
|---|---|
| `hypr/confs/decoration.conf` | `hypr/confs/themes/<Theme>.conf` |
| `kitty/theme.conf` | `kitty/colors/<Theme>.conf` |
| `rofi/themes/rofi-colors.rasi` | `rofi/colors/<Theme>.rasi` |
| `waybar/style/theme.css` | `waybar/colors/<Theme>.css` |
| `waybar/style.css` | `waybar/style/<layout>.css` |
| `waybar/config` | `waybar/configs/<layout>` |
| `wlogout/colors.css` | `wlogout/colors/<Theme>.css` |
| `swaync/colors.css` | `swaync/colors/<Theme>.css` |

**Never edit the symlink targets directly** — edit the source files in `hypr/confs/themes/`, `kitty/colors/`, etc.

Available themes: `Catppuccin`, `Everforest`, `Gruvbox`, `Neon`, `TokyoNight`. The `Mathi` theme exists in `hypr/confs/themes/` but has no corresponding color files for other apps.

**Adding a new theme** requires creating matching color files in every `colors/` directory above, adding a Kvantum theme folder in `Kvantum/`, and adding a case entry to `theme_select.sh`.

## Hyprland config structure

`hyprland.conf` → sources `confs/configs.conf` → which sources all sub-configs:

```
confs/
  configs.conf      — gap/blur/rounding/opacity variables + includes below
  decoration.conf   — symlink to active theme (general + decoration blocks)
  settings.conf     — input, misc, dwindle layout
  keybinds.conf     — all keybinds + script variable definitions
  startup.conf      — exec-once entries
  env.conf          — environment variables (XDG, cursor, Wayland flags)
  monitor.conf      — active monitor setup
  monitor-vbox.conf — alternate VirtualBox monitor config
  animations.conf   — animation curves and rules
  windowrules.conf  — per-app rules
  tags.conf         — workspace tags
  themes/           — one .conf per theme (overrides decoration + general)
```

## Wallpaper system

- Wallpapers live in `~/Pictures/Wallpapers/` (symlinked as `hypr/Wallpapers/Mathi`)
- `hypr/.cache/.theme` stores the active theme name; wallpapers are loaded from `hypr/Wallpapers/<theme>/`
- `Wallpaper.sh` picks a random image from that folder using `awww` (falls back to `swww`) with randomised transitions
- `wallcache.sh` pre-generates `.blur`, `.quad`, and `.sqre` thumbnail variants used by the wallpaper picker
- Cache files in `hypr/.cache/` are generated at runtime — do not commit them

## Waybar layouts

Six layouts in `waybar/configs/` (`full-top`, `rounded-top`, `minimal-bottom`, etc.). Each layout has a matching CSS file in `waybar/style/`. Switching layouts via `waybar-layout.sh` also:
- Updates the `waybar/config` and `waybar/style.css` symlinks
- Adjusts Rofi menu anchor positions in `rofi/menu/menu.rasi` and `rofi/themes/rofi-clipboard.rasi` to match bar position
- Enables/disables `blurls = waybar` in `confs/env.conf`

## Key scripts

All scripts live in `hypr/scripts/`. Scripts called from active keybinds or startup:
- `startup.sh` — wallpaper daemon init, notification, wallcache, monitor detection
- `theme_select.sh` — full theme switch (wallpaper + all app symlinks + Kvantum + VS Code)
- `Refresh.sh` — kill and restart Swaync + Waybar, then `hyprctl reload`
- `Wallpaper.sh` — apply random wallpaper from current theme folder
- `WallpaperSelect.sh` — Rofi picker to choose a wallpaper manually
- `browser.sh` — opens the configured default browser
- `default_browser.sh` — reads `hypr/.cache/.browser` to set the default

## Nvim config

Plugin manager: **lazy.nvim**. Config namespace: `shell-ninja`. Entry point: `nvim/init.lua` → `nvim/lua/shell-ninja/lazy.lua`. Plugins are individual files under `nvim/lua/shell-ninja/plugins/`. `lazy-lock.json` is tracked (lockfile for reproducible installs).
