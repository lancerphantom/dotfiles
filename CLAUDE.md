# Dotfiles repo — rdiolab

Personal Arch Linux dotfiles for host `rdiolab`. Remote: github.com/lancerphantom/dotfiles.
Goal: a fully reproducible system rebuild from this repo alone.
BOOTSTRAP.md is the step-by-step rebuild guide (order matters); SETUP.md holds hardware facts.
Read both before changing install order, drivers, boot or /etc config.

## System
- Ryzen 5 5600F; NVIDIA GT 1030 (Pascal) → needs nvidia-580xx-dkms from the AUR. Repo nvidia* packages do NOT support Pascal.
- linux-lts, systemd-boot, Secure Boot via sbctl, dual-boot with Windows 11, ext4
- KDE Plasma 6 on Wayland; zsh + Oh-My-Zsh; kitty; paru/yay

## How the repo is wired
- Stow packages: zsh, git, kitty, fastfetch, scripts, konsole, pacman (user makepkg.conf). These are symlinked, so editing them in the repo edits the live config.
- NOT stowed: kde, kde-configs, overcast, githooks, sddm, systemd, etc. These are copy-based or repo-only.
- systemd/user/ holds user units, installed as copies (BOOTSTRAP step 13). Never stow or symlink a unit: `systemctl disable` deletes a unit file that is a symlink pointing outside the search path.
- KDE configs are copies because KDE writes files atomically and breaks symlinks. kde/manifest.txt lists them.
  kde-save.sh copies live → repo. kde-restore.sh copies repo → live and must run from a TTY with Plasma stopped.
- /etc files live under etc/ as copies. Installing them needs sudo.
- Package lists: packages.txt (pacman -Qqe), aur-packages.txt (pacman -Qqm), flatpak-apps.txt.
  Refresh all three in one commit, only when I ask. No commit per install/uninstall.
- capture-system-state.sh writes state/*.txt and copies an /etc allowlist, with a deny-list for secrets.

## Linked projects
- Overcast (~/projects/claudeCode/kdeCons/{dev,live}: icon theme, dock widget, Nothing-Floating Plasma style) is pinned in overcast/overcast.conf and installed by overcast-restore.sh.
  kitty.conf, .zshrc and kdeglobals/kwinrc/kwinrulesrc/kcminputrc/ksplashrc/appletsrc reference Overcast component names.
  Renaming anything in Overcast means updating these. kde-restore.sh --no-overcast is the fallback for a machine without it.
- rgb-lights (~/projects/claudeCode/rgb-lights/{dev,live}: rgb*, ramfx, mousefx, ~/.config/rgb-fx, openrgb/rgb-* user units) is an optional module,
  pinned in rgb/rgb.conf and set up by its own install.sh. .zshrc sources its shell/rgb.zsh (guarded line).
- Each linked project is fixed in its own session, in its dev/. Pin only commits already pushed to that repo's main.
- Other sessions bump pins too: `git pull` here before touching overcast.conf or rgb.conf.
- Never commit files owned by those repos. Stow with --no-folding (rgb-lights also links into ~/bin).
- The subtitle project is not part of dotfiles: keep it out of this repo.

## Rules
- The commit guard in githooks/ blocks secrets. `git config core.hooksPath` must be `githooks`.
- Always `stow --simulate` first. Never `stow --adopt`.
- `readlink -f ~/.config ~/.config/gh` must never point into this repo.
- Plasma constantly rewrites plasma-org.kde.plasma.desktop-appletsrc (icon positions, IDs). Don't commit changes to it that are only reordering.
- Commits: small, one topic, `topic: lowercase summary` (zsh, kde, etc, pins, state, packages, bootstrap, scripts, wifi…).
  Pin bumps: `pins: Overcast <hash> (what changed)` / `pins: rgb-lights <hash> (what changed)`.

## Open issues
See SETUP.md "Known problems" (single source; verify before acting).
