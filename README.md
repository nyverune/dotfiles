<h1 align="center">Nyverune Dotfiles</h1>

<p align="center">
  <strong>Minimalist, dynamic Wayland desktop environment powered by Arch Linux, Hyprland, Quickshell, and Pywal</strong>
</p>

<p align="center">
  <a href="https://archlinux.org/"><img src="https://img.shields.io/badge/OS-Arch%20Linux-72B7FF?style=for-the-badge&logo=arch-linux&logoColor=100D16&labelColor=181224" alt="Arch Linux" height="28" /></a>
  <a href="https://hypr.land"><img src="https://img.shields.io/badge/Compositor-Hyprland-C084FC?style=for-the-badge&logo=hyprland&logoColor=100D16&labelColor=181224" alt="Hyprland" height="28" /></a>
  <a href="https://www.gnu.org/software/stow/"><img src="https://img.shields.io/badge/Manager-GNU%20Stow-75D6A3?style=for-the-badge&logo=gnu&logoColor=100D16&labelColor=181224" alt="GNU Stow" height="28" /></a>
  <a href="https://github.com/nyverune/brand"><img src="https://raw.githubusercontent.com/nyverune/brand/main/assets/badges/styled-with-nyverune.svg" alt="Styled with Nyverune" height="28" /></a>
  <a href="https://github.com/nyverune/brand"><img src="https://raw.githubusercontent.com/nyverune/brand/main/assets/badges/ecosystem-nyverune.svg" alt="Ecosystem: Nyverune" height="28" /></a>
</p>

---

## Table of Contents

- [Highlights](#highlights)
- [System Components](#system-components)
- [Repository Structure](#repository-structure)
- [Installation & Automated Setup](#installation--automated-setup)
- [Package Lists](#package-lists)
- [Keybindings](#keybindings)
- [Nyverune Theme Engine](#nyverune-theme-engine)
- [Custom Utilities & Scripts](#custom-utilities--scripts)
- [Nyverune Ecosystem](#nyverune-ecosystem)

---

## Highlights

- **Declarative Symlink Farm via GNU Stow:** Every desktop module is isolated cleanly and deployed into `$HOME` with conflict backups.
- **Automated Installer & Verifier (`setup.sh`):** Audits required and optional packages, installs missing dependencies via `yay`/`paru`/`pacman`, deploys Stow modules, and clones/links [**`nyverune/nyvim`**](https://github.com/nyverune/nyvim) into `~/.config/nvim`.
- **Dynamic Theming Engine (`nyverune-theme`):** Synchronizes Nyverune / Pywal palettes live across Kitty, Nyvim, Rofi, Mako, Quickshell, Zen Browser, and Spicetify.
- **Native Wayland Status Bar & Widgets:** Built with QML via Quickshell (volume/brightness/mic OSD, interactive PowerMenu, system monitors, audio visualizer, and calendar).
- **Keyboard-Driven Workflow:** Ergonomic bindings for window tiling, workspace navigation, clipboard history, Wi-Fi/Bluetooth menus, and screenshots.

---

## System Components

| Component | Software / Tool | Role / Purpose |
| :--- | :--- | :--- |
| **Compositor** | [Hyprland](https://hypr.land/) | Smooth, animated dynamic tiling Wayland compositor |
| **Terminal** | [Kitty](https://sw.kovidgoyal.net/kitty/) | GPU-accelerated terminal emulator |
| **Shell** | [Zsh](https://www.zsh.org/) + Oh-My-Zsh | Interactive shell with the official `nyverune` prompt theme |
| **Bar & Widgets** | [Quickshell](https://quickshell.outfoxxed.me/) | Native QML status bar, system monitors, OSD, and PowerMenu |
| **Launcher / Menus** | [Rofi (Wayland)](https://github.com/lbonn/rofi) | App launcher, clipboard history, Wi-Fi, and Bluetooth dialogs |
| **Notifications** | [Mako](https://github.com/emersion/mako) | Lightweight, customizable Wayland notification daemon |
| **Editor** | [**Nyvim**](https://github.com/nyverune/nyvim) ([Neovim](https://neovim.io/)) | Standalone AI-native Neovim distribution (`agy`, `nyscope`, `nysh`, LazyGit, LSP & Treesitter) |
| **Wallpapers** | [Hyprpaper](https://github.com/hyprwm/hyprpaper) | Fast wallpaper daemon with persistent state restoration |
| **Screen Lock** | [Hyprlock](https://github.com/hyprwm/hyprlock) | Secure, hardware-accelerated Wayland screen locker |
| **Clipboard** | `cliphist` + `wl-clipboard` | Persistent clipboard history with interactive Rofi picker |
| **Audio Server** | PipeWire + WirePlumber (`wpctl`) | Audio routing, volume management, and visual OSD |
| **Audio Visualizer** | [Cava](https://github.com/karlstav/cava) | Terminal-based audio visualizer |
| **System Info** | [Fastfetch](https://github.com/fastfetch-cli/fastfetch) | Modern system fetch tool with custom ASCII branding |
| **Browser** | [Zen Browser](https://zen-browser.app/) | Privacy-focused modern browser with custom `userChrome.css` |
| **Music** | Spotify + [Spicetify](https://spicetify.app/) | Spotify desktop client styled with the Nyverune theme |

---

## Repository Structure

This repository follows the standard **GNU Stow** directory layout, where each top-level directory mirrors the target path relative to `$HOME`:

```text
dotfiles/
├── bin/                          # Executable scripts (symlinked to ~/.local/bin/)
│   ├── hyprpaper-start           # Restores last wallpaper on login
│   ├── nyverune-theme            # Pywal-driven brand & image theming engine
│   ├── osd                       # OSD trigger for audio, mic, and brightness
│   └── powermenu                 # IPC trigger for Quickshell PowerMenu
├── cava/                         # Audio visualizer config (~/.config/cava)
├── fastfetch/                    # System fetch config (~/.config/fastfetch)
├── hypr/                         # Hyprland, hyprlock, and hyprpaper configs
├── kitty/                        # Kitty terminal emulator config (~/.config/kitty)
├── mako/                         # Mako notification daemon config (~/.config/mako)
├── quickshell/                   # QML status bar, widgets & OSD (~/.config/quickshell)
├── rofi/                         # Rofi launcher themes and menus (~/.config/rofi)
├── spicetify/                    # Nyverune theme for Spicetify
├── startpage/                    # Customizable web browser startpage
├── themes/                       # Master Pywal color palettes
├── zen/                          # Custom styles for Zen Browser (userChrome.css)
├── zsh/                          # .zshrc, .zshenv and modular ~/.config/zshrc/
├── packages-required.txt         # Required core packages & dependencies
├── packages-optional.txt         # Optional & recommended packages
├── setup.sh                      # Automated installer & verification script
└── install.sh                    # Symlink alias to setup.sh
```

> **Neovim (`nyvim`)**: The Neovim distribution is maintained in its own standalone repository — [**`nyverune/nyvim`**](https://github.com/nyverune/nyvim) — and is automatically cloned or linked into `~/.config/nvim` by `setup.sh`.

---

## Installation & Automated Setup

The interactive Bash installer ([`setup.sh`](setup.sh) / [`install.sh`](install.sh)):

1. Verifies that **GNU Stow** is installed (or prompts to install it).
2. Reads [`packages-required.txt`](packages-required.txt), checks missing core tools, and installs them via `yay`, `paru`, or `pacman`.
3. Reads [`packages-optional.txt`](packages-optional.txt) and offers batch, selective, or skipped installation.
4. Deploys symlinks using `stow` for all modules, automatically backing up conflicting files.
5. Clones or links [**`nyverune/nyvim`**](https://github.com/nyverune/nyvim) into `~/.config/nvim`.
6. Links custom scripts in `bin/` to `~/.local/bin/` and sets executable permissions.

### Quick Start

```bash
git clone https://github.com/nyverune/dotfiles.git ~/nyverune/dotfiles
cd ~/nyverune/dotfiles
./setup.sh
```

### CLI Flags & Options

```bash
./setup.sh --check       # Check package status only (read-only)
./setup.sh --stow-only   # Refresh GNU Stow symlinks & Nyvim link only
./setup.sh --no-stow     # Verify & install packages without running Stow
./setup.sh --yes         # Accept all interactive prompts automatically
./setup.sh --help        # Show all available flags
```

---

## Package Lists

Package lists follow a readable format (`package_name[:binary_command] [# Optional description]`):

- **[`packages-required.txt`](packages-required.txt) (Core):** `stow`, `git`, `hyprland`, `hyprpaper`, `hyprlock`, `hyprshot`, `kitty`, `zsh`, `fzf`, `fastfetch`, `neovim`, `rofi-wayland`, `mako`, `cava`, `wireplumber`, `playerctl`, `wl-clipboard`, `cliphist`, `python-pywal`, `brightnessctl`, `networkmanager`, `bluez-utils`, `dolphin`, `polkit-kde-agent`, `gnome-keyring`, `ttf-jetbrains-mono-nerd`.
- **[`packages-optional.txt`](packages-optional.txt) (Extras):** `yay`, `spotify`, `spicetify-cli`, `gopass`, `quickshell`, `zen-browser-bin`, `eza`, `bat`, `btop`, `tty-clock`.

---

## Keybindings

The main modifier key is <kbd>SUPER</kbd>:

### Applications & Menus

| Shortcut | Action |
| :--- | :--- |
| <kbd>SUPER</kbd> + <kbd>Return</kbd> | Open Kitty terminal |
| <kbd>SUPER</kbd> + <kbd>Space</kbd> | Open Rofi application launcher |
| <kbd>SUPER</kbd> + <kbd>E</kbd> | Open Dolphin file manager |
| <kbd>SUPER</kbd> + <kbd>Esc</kbd> / <kbd>Backspace</kbd> | Toggle Quickshell PowerMenu |
| <kbd>SUPER</kbd> + <kbd>L</kbd> | Lock screen with Hyprlock |
| <kbd>SUPER</kbd> + <kbd>W</kbd> | Open wallpaper selector |
| <kbd>SUPER</kbd> + <kbd>V</kbd> | Open clipboard history (Rofi + Cliphist) |
| <kbd>SUPER</kbd> + <kbd>N</kbd> | Wi-Fi network manager (Rofi + nmcli) |
| <kbd>SUPER</kbd> + <kbd>B</kbd> | Bluetooth device manager (Rofi + bluetoothctl) |

### Window Management & Workspaces

| Shortcut | Action |
| :--- | :--- |
| <kbd>SUPER</kbd> + <kbd>K</kbd> | Close active window |
| <kbd>SUPER</kbd> + <kbd>T</kbd> | Toggle floating window |
| <kbd>SUPER</kbd> + <kbd>F</kbd> | Toggle fullscreen |
| <kbd>SUPER</kbd> + <kbd>←</kbd> <kbd>↓</kbd> <kbd>↑</kbd> <kbd>→</kbd> | Move focus between windows |
| <kbd>SUPER</kbd> + <kbd>1</kbd>–<kbd>9</kbd>, <kbd>0</kbd> | Switch to workspace 1–10 |
| <kbd>SUPER</kbd> + <kbd>Shift</kbd> + <kbd>1</kbd>–<kbd>9</kbd>, <kbd>0</kbd> | Move window to workspace 1–10 |
| <kbd>SUPER</kbd> + <kbd>S</kbd> | Toggle special scratchpad workspace |
| <kbd>SUPER</kbd> + <kbd>Left Click</kbd> / <kbd>Right Click</kbd> | Drag / resize window |

### Screenshots & Multimedia

| Shortcut | Action |
| :--- | :--- |
| <kbd>Print</kbd> / <kbd>SUPER</kbd> + <kbd>Print</kbd> / <kbd>Shift</kbd> + <kbd>Print</kbd> | Capture full screen / active window / selected region |
| <kbd>XF86AudioRaiseVolume</kbd> / <kbd>LowerVolume</kbd> / <kbd>Mute</kbd> / <kbd>MicMute</kbd> | Audio & microphone controls with Quickshell OSD |
| <kbd>XF86MonBrightnessUp</kbd> / <kbd>Down</kbd> | Screen brightness controls |
| Media Keys | Control Spotify playback (`play-pause`, `next`, `previous`) |

---

## Nyverune Theme Engine

`nyverune-theme` generates dynamic color palettes powered by Pywal and reloads colors live across Hyprpaper, Kitty, Nyvim, Quickshell, Rofi, Mako, Spicetify, and Zen Browser without restarting sessions:

```bash
nyverune-theme --image /path/to/wallpaper.jpg   # Generate theme from image
nyverune-theme --toggle                         # Toggle dark / light mode
nyverune-theme --mode dark                      # Force dark mode
nyverune-theme --mode light                     # Force light mode
```

---

## Custom Utilities & Scripts

Located in `bin/` and symlinked into `~/.local/bin/`:

| Script | Responsibility |
| :--- | :--- |
| **`hyprpaper-start`** | Restores the last active wallpaper on login |
| **`nyverune-theme`** | Core brand theming engine with live Pywal reload |
| **`osd`** | Unified controller for volume, mic, and brightness OSD |
| **`powermenu`** | IPC trigger for the Quickshell shutdown/restart/sleep menu |

---

## Nyverune Ecosystem

| Repository | Role |
| :--- | :--- |
| [**`nyverune/brand`**](https://github.com/nyverune/brand) | Official visual identity, 14 TrueColor/ANSI tokens & UI guidelines |
| [**`nyverune/nyvim`**](https://github.com/nyverune/nyvim) | AI-native Neovim distribution integrating `agy`, `nyscope`, `nysh`, and LazyGit |
| [**`nyverune/nyrui`**](https://github.com/nyverune/nyrui) | Declarative Rust TUI & dual-interface CLI framework |
| [**`nyverune/nysh`**](https://github.com/nyverune/nysh) | SSH identity & Git repository manager built with Nyrui |
| [**`nyverune/nyscope`**](https://github.com/nyverune/nyscope) | Lightweight source code size & hotspot analyzer built with Nyrui |
| [**`nyverune/nyverune-corne`**](https://github.com/nyverune/nyverune-corne) | Custom 42-key Corne (crkbd) QMK firmware, combos, OLED & SVG diagrams |
