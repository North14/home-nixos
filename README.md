# NixOS Configuration (`home-pc`)

Modular NixOS Flake PoC migrated from Arch Linux for **`home-pc`** (user `artifact`), running **Niri** + **Dux Shell (DMS)** + **Dux Greeter (`greetd`)** + **Ghostty**.

## Repository Structure

```text
.
├── flake.nix                         # nixos-unstable + home-manager inputs, home-pc target
├── hosts/home-pc/
│   ├── default.nix                   # Bootloader, zram, Btrfs scrub, NVIDIA GTX 1080 (legacy_580), it87
│   └── hardware-configuration.nix    # Mirrored /dev/sda EFI + Btrfs (@, @home, @log) layout
├── modules/nixos/
│   ├── base.nix                      # Nix/nh, locale (se/Europe/Stockholm), PipeWire, Tailscale, core CLI
│   ├── desktop.nix                   # Niri, Dux Shell, Dux Greeter, Keyring, Polkit, Fonts
│   ├── dev.nix                       # Docker, libvirtd/virt-manager, Kubernetes & cloud CLI tools
│   ├── gaming.nix                    # Steam, Gamemode, MangoHud, Lutris, Wine, umu-launcher, PoB, Chatterino
│   └── creative.nix                  # OBS Studio, Blender, GIMP, Inkscape, Krita, LibreOffice
└── home/
    ├── default.nix                   # Home Manager entry point
    ├── shell.nix                     # Zsh (OMZ + Powerlevel10k), Git, Tmux, Yazi
    ├── ghostty.nix                   # Ghostty terminal + Everforest theme
    ├── desktop.nix                   # Live-editable Niri/Neovim symlinks, DMS one-time seed, EasyEffects, MIME
    ├── packages.nix                  # User GUI/TUI apps (Firefox, Bitwarden, Obsidian, Discord+Vencord, Spotify, Neovim)
    └── config/                       # Dotfiles & starter configs copied from Arch
        ├── niri/config.kdl
        ├── dms/
        ├── nvim/
        └── zsh/p10k.zsh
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

## Day-to-Day Management (`nh`)

`nh` (`programs.nh.flake = "/home/artifact/Documents/nixos-home"`) wraps `nixos-rebuild` with `nix-output-monitor` progress and `nvd` package diffs:

```bash
# Rebuild and switch to the current flake configuration
nh os switch

# Update flake.lock (nixpkgs + home-manager) and rebuild
nh os switch --update

# Test a configuration change without adding a boot entry
nh os test

# Garbage-collect old generations (also scheduled automatically by nh.clean)
nh clean all
```

*(Note: Live edits to `home/config/niri/config.kdl`, `home/config/nvim/init.lua`, and `home/config/nvim/coc-settings.json` are symlinked out-of-store and take effect immediately without rebuilding.)*

---

## Post-Install Checklist

- **Verify hardware & GPU:**
  - `nvidia-smi` (GTX 1080 on `legacy_580` proprietary module)
  - `sensors` (verify `it87` motherboard sensors; if `it87` hits an ACPI conflict on a newer kernel, add `"acpi_enforce_resources=lax"` to `boot.kernelParams` in `hosts/home-pc/default.nix`)
- **Authenticate services:**
  - `gh auth login` (used by Git credential helper in `home/shell.nix`)
  - `sudo tailscale up`
  - Add your `openrouter` API key to GNOME Keyring (`secret-tool store --label="OpenRouter" service openrouter`) if using `minuet-ai.nvim` / `codecompanion.nvim`.
- **Neovim plugins:**
  - `vim-plug` is automatically placed at `~/.local/share/nvim/site/autoload/plug.vim`. Open `nvim` and run `:PlugInstall` on first launch.
  - Also copy `~/.config/nvim/lua/plugins/minuet.lua` if you have custom local overrides not included in `init.lua`.
- **Ghostty dynamic theming (optional):**
  - `home/ghostty.nix` starts with `theme = "everforest-dark-medium"` matching your Alacritty `dank-theme.toml`. Once DMS generates `~/.config/ghostty/themes/dankcolors`, you can switch `theme = "dankcolors";` for automatic wallpaper-driven colors.
- **Keep `flakeDir` accurate:**
  - `flakeDir` in `flake.nix` is set to `/home/artifact/Documents/nixos-home`. If you move this repo to another path, update `flakeDir` in `flake.nix`.

---

## Deferred Arch Packages & Future Growth

Kept out of this initial PoC to stay simple; easy to add as new modules in `modules/nixos/` or packages in `home/packages.nix`:

- **VPN, Printing & Services:** `mullvad-vpn` (`services.mullvad-vpn.enable = true;`), `cups` (`services.printing.enable = true;`), `ipscan`
- **Creative / 3D Printing:** `audacity`, `kdePackages.kdenlive`, `openscad`, `orca-slicer` (recommended native replacement for `cura-bin` AppImage), `zotero`
- **Embedded & Academic:** `kicad`, `esptool`, `picotool`, `micropython`, `mpremote`, `minicom`, `rpi-imager`, `texliveFull` / `tectonic`, `R`
- **NixOS Ecosystem Upgrades (for later):**
  - `direnv` + `nix-direnv` (per-project dev shells replacing `miniconda3` / `mise`)
  - `sops-nix` (declarative encrypted secrets using your existing `age` key)
  - `jacopone/antigravity-nix` flake (declarative Google Antigravity IDE)
  - `nixvim` / `nvf` or `lazy.nvim` (migrating Neovim away from `vim-plug` + `coc.nvim`)
