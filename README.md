# NixOS Configuration (`home-pc`)

Modular NixOS Flake PoC migrated from Arch Linux for **`home-pc`** (user `artifact`), running **Niri** + **Dux Shell (DMS)** + **Dux Greeter (`greetd`)** + **Ghostty**, while keeping **`chezmoi`** as your portable dotfile manager across distros.

## Repository Structure

```text
.
├── flake.nix                         # Single-input nixos-unstable flake targeting home-pc
├── hosts/home-pc/
│   ├── default.nix                   # Bootloader, zram, Btrfs scrub, NVIDIA GTX 1080 (legacy_580), it87
│   └── hardware-configuration.nix    # Mirrored /dev/sda EFI + Btrfs (@, @home, @log) layout
└── modules/nixos/
    ├── base.nix                      # Nix/nh, chezmoi, Neovim, Zsh, locale (se/Europe/Stockholm), PipeWire, Tailscale
    ├── desktop.nix                   # Niri, Dux Shell, Dux Greeter, Ghostty, EasyEffects, Keyring, Polkit, Fonts
    ├── apps.nix                      # User GUI/TUI apps (Firefox, Bitwarden, Obsidian, Discord+Vencord, Spotify, mpv, yazi)
    ├── dev.nix                       # Docker, libvirtd/virt-manager, Kubernetes, cloud CLI, antigravity-cli (agy), antigravity-hub, opencode
    ├── gaming.nix                    # Steam, Gamemode, MangoHud, Lutris, Wine, umu-launcher, PoB, Chatterino
    └── creative.nix                  # OBS Studio, Blender, GIMP, Inkscape, Krita, LibreOffice
```

---

## Bare-Metal Installation (from NixOS Live ISO)

1. **Boot a NixOS graphical/minimal ISO** and partition/format your disk (or reuse your existing Btrfs subvolumes).
   - **Important:** If you reformat or create new partitions/UUIDs, regenerate `hosts/home-pc/hardware-configuration.nix` after mounting your target filesystems at `/mnt`:
     ```bash
     nixos-generate-config --root /mnt --show-hardware-config > /mnt/home/artifact/Documents/nixos-home/hosts/home-pc/hardware-configuration.nix
     ```
   - Ensure your root (`@`), `/home` (`@home`), `/var/log` (`@log`), and `/boot` mounts match `hosts/home-pc/hardware-configuration.nix`.
2. **Place or clone this repo** (e.g., `/mnt/home/artifact/Documents/nixos-home`) and validate the flake before installing:
   ```bash
   cd /mnt/home/artifact/Documents/nixos-home
   nix flake check
   ```
   *(Make sure any modified files are staged with `git add`—flakes ignore untracked files.)*
3. **Install NixOS**:
   ```bash
   nixos-install --flake /mnt/home/artifact/Documents/nixos-home#home-pc
   ```
4. **Set the password for `artifact`** before rebooting:
   ```bash
   nixos-enter --root /mnt -c 'passwd artifact'
   ```
5. Reboot into **Dux Greeter** and log into your Niri session.

---

## Applying Your Dotfiles with `chezmoi`

Because Home Manager is intentionally excluded, `chezmoi` owns everything inside `$HOME` and can keep working identically across Arch and NixOS:

1. **Restore your `age` key** to `~/.config/sops/age/keys.txt` (needed to decrypt `private_dot_ssh/encrypted_config.age`).
2. **Apply your dotfiles**:
   ```bash
   chezmoi init --apply <your-chezmoi-repo>
   ```
3. **Recommended portable adjustments in your `chezmoi` repo** (so the same dotfiles work cleanly on both Arch and NixOS):
   - **`dot_zshrc`**: Change `export EDITOR="/usr/bin/nvim"` to `export EDITOR="nvim"` (NixOS does not place binaries in `/usr/bin`).
   - **`~/.gitconfig`**: Change `!/usr/bin/gh auth git-credential` to `!gh auth git-credential`.
   - **`private_dot_config/niri/config.kdl`**:
     - Update `TERMINAL "alacritty"` and `spawn "alacritty";` to `ghostty` (or add `alacritty` temporarily to `modules/nixos/desktop.nix` during testing).
     - Guard Arch-only startup spawns in a `chezmoi` template (`config.kdl.tmpl`) so NixOS doesn't try to run `/usr/lib/mate-polkit/...` or duplicate systemd-managed `dms run`:
       ```gotemplate
       {{- if ne .chezmoi.osRelease.id "nixos" }}
       spawn-at-startup "dms" "run"
       spawn-at-startup "/usr/lib/mate-polkit/polkit-mate-authentication-agent-1"
       {{- end }}
       ```
4. **Ghostty starter config (`~/.config/ghostty/config`)** matching your Alacritty Everforest (`dank-theme.toml`) palette and Enter keybinds:
   ```ini
   # Switch to `theme = dankcolors` once DMS generates ~/.config/ghostty/themes/dankcolors
   background = #2d353b
   foreground = #d3c6aa
   cursor-color = #a7c080
   cursor-text = #2d353b
   selection-background = #6c8446
   selection-foreground = #d3c6aa

   palette = 0=#232a2e
   palette = 1=#dc7763
   palette = 2=#67c060
   palette = 3=#f0dd6b
   palette = 4=#99b66d
   palette = 5=#6c8446
   palette = 6=#a7c080
   palette = 7=#c4c9bd
   palette = 8=#595c53
   palette = 9=#ffaf9f
   palette = 10=#9ce695
   palette = 11=#fff2a5
   palette = 12=#bbd397
   palette = 13=#e2f9bf
   palette = 14=#f0ffd8
   palette = 15=#fcfff8

   font-family = DejaVuSansM Nerd Font Mono
   window-decoration = false
   window-padding-x = 12
   window-padding-y = 12
   scrollback-limit = 10000
   cursor-style = block
   cursor-style-blink = true
   mouse-hide-while-typing = true
   app-notifications = no-clipboard-copy,no-config-reload
   keybind = shift+enter=text:\n
   keybind = ctrl+shift+enter=text:\x1b\r
   ```

---

## Day-to-Day Management (`nh`)

`nh` (`programs.nh.flake = "/home/artifact/Documents/nixos-home"`) wraps `nixos-rebuild` with `nix-output-monitor` progress and `nvd` package diffs:

```bash
# Rebuild and switch to the current flake configuration
nh os switch

# Update flake.lock (nixpkgs) and rebuild
nh os switch --update

# Test a configuration change without adding a boot entry
nh os test

# Garbage-collect old generations (also scheduled automatically by nh.clean)
nh clean all
```

---

## Post-Install Checklist

- **Verify hardware & GPU:**
  - `nvidia-smi` (GTX 1080 on `legacy_580` proprietary module)
  - `sensors` (verify `it87` motherboard sensors; if `it87` hits an ACPI conflict on a newer kernel, add `"acpi_enforce_resources=lax"` to `boot.kernelParams` in `hosts/home-pc/default.nix`)
- **Bootstrap user tools (first boot):**
  - Install `oh-my-zsh`, `powerlevel10k`, and `zsh-autosuggestions` per your `chezmoi` `README.md`.
  - Install `vim-plug` and run `:PlugInstall` inside `nvim`.
  - Authenticate CLI tools: `gh auth login`, `sudo tailscale up`, and store your OpenRouter key in GNOME Keyring (`secret-tool store --label="OpenRouter" service openrouter`) if using `minuet-ai.nvim` / `codecompanion.nvim`.
- **Keep `flakeDir` accurate:**
  - `flakeDir` in `flake.nix` is set to `/home/artifact/Documents/nixos-home`. If you move this repo to another path, update `flakeDir` in `flake.nix`.

---

## Deferred Arch Packages & Future Growth

Kept out of this initial PoC to stay simple; easy to add as new modules in `modules/nixos/`:

- **VPN, Printing & Services:** `mullvad-vpn` (`services.mullvad-vpn.enable = true;`), `cups` (`services.printing.enable = true;`), `ipscan`
- **Creative / 3D Printing:** `audacity`, `kdePackages.kdenlive`, `openscad`, `orca-slicer` (recommended native replacement for `cura-bin` AppImage), `zotero`
- **Embedded & Academic:** `kicad`, `esptool`, `picotool`, `micropython`, `mpremote`, `minicom`, `rpi-imager`, `texliveFull` / `tectonic`, `R`
- **NixOS Ecosystem Upgrades (if you commit to NixOS long-term):**
  - `direnv` + `nix-direnv` (per-project dev shells replacing `miniconda3` / `mise`)
  - `home-manager` + `sops-nix` (declarative user configs & encrypted secrets using your `age` key)
  - `nixvim` / `nvf` or `lazy.nvim` (migrating Neovim away from `vim-plug` + `coc.nvim`)
