# hoxi's NixOS config

Flake-based NixOS config (niri, Dux, Home Manager).

## Layout

Files are grouped by what they're for, not by whether they use NixOS or Home Manager options.
One file can set both; the Home Manager part goes under `home-manager.users.hoxi`.

- `hosts/hoxi-nixos/` — this machine: hardware, kernel, GPU, drives
- `modules/core/` — Nix, boot, user, locale, audio, network, command-line tools
- `modules/desktop/` — niri, Dux, login screen, GTK and KDE apps' looks, fonts, default apps
- `modules/apps/` — browser, terminal, Discord, OBS, ...
- `modules/dev/` — shell, git, editors, toolchains, containers and VMs
- `modules/gaming/` — Steam, launchers, emulators, LiveSplit
- `pkgs/` — packages that aren't in nixpkgs

A new file has to be added to the `imports` of the `default.nix` next to it.

## Setting up on a fresh NixOS install

1. Install NixOS normally and boot into it.

2. Clone this repo (git isn't installed by default, so grab it temporarily):

   ```bash
   nix-shell -p git --run "git clone https://github.com/hoXyy/nix.git ~/nixos-config"
   ```

3. Replace the hardware config with the one generated for this machine:

   ```bash
   cp /etc/nixos/hardware-configuration.nix ~/nixos-config/hosts/hoxi-nixos/
   ```

4. Check the machine-specific bits and adjust or remove them if needed:
   - `hosts/hoxi-nixos/storage.nix` — assumes `/`, `/home` and `/nix` are btrfs subvolumes, and mounts a second drive by UUID
   - `hosts/hoxi-nixos/asus.nix`, `nvidia.nix`, `kernel.nix` — hardware-specific
   - `modules/desktop/niri` and `modules/desktop/greeter.nix` — monitor names and resolutions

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
