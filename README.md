# Dotfiles

Personal CachyOS configuration for two machines. The repository keeps the
configuration files under `.config/`; link the directories you use into
`~/.config` (for example, `~/.config/hypr -> ~/Dots/.config/hypr`).

## Machines

| Hostname | Window manager | Bar | Host-specific behavior |
| --- | --- | --- | --- |
| `aukvary-pc` | Hyprland | Quickshell | Three-monitor layout; starts Yandex Music and desktop wallpaper config. |
| `aukvary-laptop` | Hyprland | Quickshell | Laptop display plus optional HDMI display; starts Brave and default wallpaper config. |

Hyprland configuration is in `.config/hypr/`. `hyprland.lua` loads the files
in `configs/` for environment variables, monitors, startup, appearance, input,
key bindings, and window rules. Host-specific settings are selected from
`/etc/hostname`.

## Desktop components

- **Window manager:** Hyprland, using the scrolling layout.
- **Panel and widgets:** Quickshell (`.config/quickshell/`), with workspaces,
  tray, audio, battery, language, network, media, clock, and power menu modules.
- **File manager:** Luciole (`.config/luciole/`); `Super+E` opens it.
- **Application launcher:** Fuzzel; `Super+D` opens it.
- **Terminal:** foot (`foot --server` with `footclient`); `Super+Enter` opens it.
- **Wallpaper:** hyprpaper, with separate configs for the desktop and laptop.
- **Lock screen:** hyprlock.
- **Portals:** Hyprland portal configuration is in `.config/xdg-desktop-portal/`.

Quickshell starts with Hyprland via `qs`. The package groups in
`.config/metapac/` describe the shared and host-specific packages. The desktop
group is for `aukvary-pc`; the laptop group is for `aukvary-laptop`.

## Shared tools

- Shell: fish
- Editors: Neovim and Helix
- Multiplexer: Zellij
- File browsing in the terminal: yazi
- Wallpapers: `wallpapers/`
- Theme: Catppuccin Mocha across GTK, Qt, and the Hyprland border

Waybar configuration is also present in `.config/waybar/`, but the current
Hyprland startup uses Quickshell as the panel.
