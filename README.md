# dotfiles

One flake configures 4 hosts:

| Host      | System                       |
| --------- | ---------------------------- |
| `loq`     | NixOS on a Lenovo LOQ laptop |
| `remote`  | NixOS on a headless server   |
| `wsl`     | NixOS on WSL                 |
| `macbook` | nix-darwin on a MacBook      |

Home Manager configures the user environment on all four hosts. A single system rebuild activates both the host and its user configuration.

## Layout

```
lib/        shared settings, nixpkgs, overlays
features/   one directory for each feature
hosts/      nixosConfigurations and darwinConfigurations
hardware/   NixOS modules for hardware components
```

import-tree loads each `.nix` file in `lib/`, `features/`, `hosts/` and `hardware/` as a flake-parts module. import-tree skips each path that contains `/_`.

## Features

Each `<program>.nix` defines a `flake.modules.homeManager.<program>` module. A feature's `default.nix` imports its programs and adds integrations such as shell aliases and key bindings. For example, `shell` imports Fish, tmux and eza, and `editor` adds Neovim bindings to Fish and tmux.

All hosts import `homeManager.base` and `homeManager.env`. The Linux laptop adds `homeManager.desktop`, and the MacBook adds `homeManager.mac-desktop`. Import each program once. Other features can extend its options directly.

## Adding a program

1. Prefer Home Manager's `programs.*` and `services.*` options. Use `home.packages` for user tools without configuration.
2. Use `xdg.configFile` for configuration files the program reads directly. Home Manager normally links these to the Nix store. Neovim uses a writable checkout link so `vim.pack` can update its lockfile.
3. Keep system integration such as login shells, PAM and desktop session registration in NixOS or nix-darwin.
4. Define shared values in `lib/settings.nix` and read them through `osConfig.settings` in Home Manager. Put machine-specific overrides in the host module.

Run `git add` on each new file before rebuilding so the flake can see it.

## Rebuilding

Each host has a `rebuild` alias that runs [nh](https://github.com/nix-community/nh) on `~/dotfiles`:

```sh
nh os switch -H loq
nh os switch -H remote
nh os switch -H wsl
nh darwin switch -H macbook
```

To evaluate all hosts and dev shells, run `nix flake check --no-build --all-systems`.

## Tailscale SSH and Rex

In Rex on iPhone, sign in under **Settings → Tailscale**. Add the hosts below and choose **Connect without a key** if prompted. The [tailnet policy](https://login.tailscale.com/admin/acls) must permit TCP port 22 and SSH to each account. Check who can access each machine, including any rules granting root.

| Host | Rex server address |
| --- | --- |
| LOQ | `ssh://zi@loq` |
| Headless server | `ssh://zi@remote` |
| MacBook | `ssh://zihanjin@macbook` |

On an existing LOQ, run `sudo tailscale set --ssh` **at the local console** before rebuilding. This interrupts SSH sessions. Test a new connection from Rex first. If access fails, run `sudo tailscale set --ssh=false` locally to return to OpenSSH before troubleshooting. Once access works, rebuild with `nh os switch -H loq` to remove the old listener. On a fresh install, join once with `sudo tailscale up --ssh --accept-routes --operator=zi`.

On the MacBook, build first with `nix build --no-link '.#darwinConfigurations.macbook.system'`. If switching from the standalone app, disconnect it, [remove Tailscale.app and its system extension](https://tailscale.com/docs/features/client/uninstall) in Finder, then restart the Mac. Run these commands locally, skipping the switch if the Nix daemon is already installed:

```sh
nh darwin switch -H macbook
/run/current-system/sw/bin/tailscale --socket=/var/run/tailscaled.socket version --daemon
sudo /run/current-system/sw/bin/tailscale --socket=/var/run/tailscaled.socket up --ssh --hostname=macbook --accept-routes
/run/current-system/sw/bin/tailscale --socket=/var/run/tailscaled.socket status
```

The full path selects the Nix CLI. Explicitly passing `--socket` selects the Nix daemon even if the CLI still detects the GUI extension. Check that both versions match before signing in. Follow the sign-in link and check the new device's MagicDNS name and approval status before retiring the old entry. macOS Remote Login can stay off.

## Installing NixOS on loq

Partition the target disk. Mount the target disk at `/mnt`. Then run these commands in the installer:

```sh
nix-shell -p git
nixos-generate-config --root /mnt
git clone <this repository> /mnt/home/zi/dotfiles
cp /mnt/etc/nixos/hardware-configuration.nix /mnt/home/zi/dotfiles/hosts/loq/_hardware-configuration.nix
git -C /mnt/home/zi/dotfiles add hosts/loq/_hardware-configuration.nix
nixos-install --flake '/mnt/home/zi/dotfiles#loq'
```

Before you run `nixos-install`, set `system.stateVersion` in `hosts/loq/default.nix` to the value in `/mnt/etc/nixos/configuration.nix`. After the first boot, set a password with `passwd zi` and make `zi` the owner of `~/dotfiles`.

## Installing NixOS on remote

`remote` accepts SSH through the tailnet with Tailscale SSH, which needs no key, and at `remote.jin.mx` through a Cloudflare Tunnel behind Cloudflare Access.

The Access application, the tunnel and its DNS record already exist on Cloudflare. The credentials of the tunnel are `REMOTE_TUNNEL_CREDENTIALS` in `secrets/secrets.yaml`.

In the firmware of the new machine, turn off Secure Boot and set the SATA mode to AHCI. In RAID mode, the installer does not see an NVMe disk. Then start the NixOS installer from a USB drive in UEFI mode. Set a password with `passwd`, and find the address with `ip a`. On a machine that can decrypt the secrets, copy the credentials to the installer, and connect to it:

```sh
sops -d --extract '["REMOTE_TUNNEL_CREDENTIALS"]' secrets/secrets.yaml | ssh nixos@<address> 'umask 077; cat > remote.json'
ssh nixos@<address>
```

Run the remaining commands in the installer. **These commands erase the disk.** Find its name with `lsblk`:

```sh
sudo -i
disk=/dev/<disk>
wipefs -a "$disk"
sgdisk --zap-all -n1:0:+1G -t1:ef00 -c1:boot -n2:0:0 -c2:nixos "$disk"
udevadm settle
mkfs.fat -F32 -n BOOT /dev/disk/by-partlabel/boot
mkfs.ext4 -L nixos /dev/disk/by-partlabel/nixos
udevadm settle
mount -t ext4 /dev/disk/by-partlabel/nixos /mnt
mount --mkdir -t vfat -o umask=0077 /dev/disk/by-partlabel/boot /mnt/boot

nix-shell -p git
nixos-generate-config --root /mnt
git clone <this repository> /mnt/home/zi/dotfiles
cp /mnt/etc/nixos/hardware-configuration.nix /mnt/home/zi/dotfiles/hosts/remote/_hardware-configuration.nix
install -Dm600 /home/nixos/remote.json /mnt/var/lib/cloudflared/remote.json
nixos-install --no-root-passwd --flake '/mnt/home/zi/dotfiles#remote'
nixos-enter --root /mnt -c 'passwd zi && chown -R zi:users /home/zi'
```

Before you run `nixos-install`, set `system.stateVersion` in `hosts/remote/default.nix` to the value in `/mnt/etc/nixos/configuration.nix`.

After the reboot, log in on the console. If the machine uses Wi-Fi, connect with `nmtui`. Then, on a host of this flake, run `ssh remote.jin.mx`. To join the tailnet, run `sudo tailscale up --ssh` there, and disable the key expiry of the machine in the admin console. Commit the new `_hardware-configuration.nix`.

## Bootstrapping macOS

Run these commands one time, from the root of the repository:

```sh
nix build '.#darwinConfigurations.macbook.system'
sudo ./result/sw/bin/darwin-rebuild switch --flake '.#macbook'
```

`sudo` on macOS removes `nix` from `PATH`. Thus, the second command runs `darwin-rebuild` from the build result.

## Development shell

Run `nix develop` in this checkout for Nix, Lua and TOML tooling. Fish starts automatically when you enter the shell from Fish. To load the same environment automatically with direnv, run `direnv allow` once.

Each project defines its own default dev shell. Neovim finds language servers on the active shell's `PATH`.
