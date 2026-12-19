# tnaur

A minimal single-file Dart AUR helper and `pacman` wrapper for Arch Linux. It uses `git` to clone/pull AUR packages and `makepkg` to build and install them—no HTTP libraries required.

## Features

- **Repo + AUR routing (`-S`)**: Checks official repositories via `pacman -Si` first; falls back to `[https://aur.archlinux.org/](https://aur.archlinux.org/)<pkg>.git` + `makepkg -si` for AUR packages (including mixed lists).
- **Search (`-Ss`)**: Runs `pacman -Ss` without `sudo`.
- **Updates (`-Syu`)**: Runs `sudo pacman -Syu`, then checks cached AUR repos in `~/.cache/tnaur` (or `$XDG_CACHE_HOME/tnaur`) for updates.
- **Removal (`-R`)**: Removes packages via `sudo pacman -Rns`.
- **Passthrough**: Any other flags are forwarded to `sudo pacman`.

## Requirements

- `dart` (build-time dependency, e.g. `sudo pacman -S dart`)
- `git`
- `pacman`
- `base-devel`

## Project Files

- `tnaur.dart` — CLI entrypoint and `git`/`makepkg`/`pacman` orchestration
- `PKGBUILD` — Arch package definition (`options=('!strip' '!debug')` prevents `makepkg` from breaking the compiled Dart binary)
- `.SRCINFO` — Package metadata for AUR publishing

## Installation (From Clone to `makepkg -si`)

1. Install build/runtime prerequisites if you don't already have them:

   ```bash
   sudo pacman -S --needed base-devel git dart
   ```

2. Clone the repository and enter the directory:

   ```bash
   git clone https://github.com/dev-saifan/tnaur.git
   cd tnaur
   ```

3. If you previously installed a broken `tnaur-debug` package from an earlier build, remove it first:

   ```bash
   sudo pacman -Rns tnaur-debug
   ```

4. Build and install `tnaur`:

   ```bash
   makepkg -si
   ```

   *(If you're rebuilding over an existing build/work tree, use `makepkg -sfc --install`.)*

5. Verify the installation:

   ```bash
   tnaur -h
   ```

## Usage

```bash
# Install packages (auto-detects official repos vs. AUR; supports mixing both)
tnaur -S neovim yay-bin

# Search official repositories
tnaur -Ss ripgrep

# Upgrade official repos and check/rebuild cached AUR packages
tnaur -Syu


# Remove packages and unused dependencies
tnaur -R yay-bin

# Forward any other pacman flags straight to sudo pacman
tnaur -Qi tnaur
tnaur -Sc

# Show help
tnaur -h
```

## License

Apache-2.0
