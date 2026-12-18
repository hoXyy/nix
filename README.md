# hoxi's NixOS config

Flake-based NixOS config (Hyprland + Noctalia, Home Manager).

## Setting up on a fresh NixOS install

1. Install NixOS normally and boot into it.

2. Clone this repo (git isn't installed by default, so grab it temporarily):

   ```bash
   nix-shell -p git --run "git clone https://github.com/hoXyy/nix.git ~/nixos-config"
   ```

3. Replace the hardware config with the one generated for this machine:

   ```bash
   cp /etc/nixos/hardware-configuration.nix ~/nixos-config/
   ```

4. Check the machine-specific bits and adjust or remove them if needed:
   - `system/data-drive-mount.nix` — mounts a second drive by UUID
   - `system/btrfs-options.nix` — assumes `/`, `/home` and `/nix` are btrfs subvolumes
   - `system/asus.nix`, `system/graphics.nix` — hardware-specific

5. Build and switch (flakes aren't enabled yet on a fresh install, so enable them for this one command):

   ```bash
   sudo nixos-rebuild switch --flake ~/nixos-config#hoxi-nixos --extra-experimental-features "nix-command flakes"
   ```

6. Reboot.

## Updating

```bash
nix flake update --flake ~/nixos-config
sudo nixos-rebuild switch --flake ~/nixos-config#hoxi-nixos
```
