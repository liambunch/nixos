# Installation Guide
## `desktop` Installation

This guide is for setting up with a blank disk with a live NixOS system.

### Some info about the system (once all is configured)

This flake with the `desktop` hosts installs a 1GB boot partition and a BTRFS partition (under LUKS) with the following subvolumes:
- `@root` (mounted at `/`)
- `@home` (mounted at `/home`)
- `@nix` (mounted at `/nix`)
- `@persist` (mounted at `/persist`)
- `@log` (mounted at `/var/log`)

Impermanence is used so `@root` and `@home` are recreated empty on every boot. Old copies go to `old_roots/` and are deleted after 7 days. Only what impermanence.nix lists survives.

Lanzaboote is used for boot, it has Secure Boot signed UKIs configured with keys in `/var/lib/sbctl`, enrolled automatically on first boot.

Unlocking LUKS is done either by TPM (via PCR 7) or with a passphrase if TPM doesn't work.

Secrets are handled by sops-nix. The host age key lives at `/persist/var/lib/sops-nix/key.txt`.

`mutableUsers = false` is set, root is locked. My password hash comes from the sops secret `liam-password`.

> The root password is locked and users are immutable. If `liam-password` is missing or wrong, I can't log in except by booting the installer.

---

## Part 0. Backing up the Old System

Store these elsewhere:

- Host ssh key: `/etc/ssh/ssh_host_mldsa44_ed25519_key` and `/etc/ssh/ssh_host_mldsa44_ed25519_key.pub`
- Host age key: `/var/lib/sops-nix/key.txt`
- Personal ssh key: just take the whole `~/.ssh` directory
- Personal age key: `~/.config/sops/age/keys.txt`
- Anything important in `/home/liam`

## Part 1. BIOS Configuration

- Enable and clear TPM
- Set Secure Boot to Custom and clear/delete all Secure Boot keys. However, leave Secure Boot itself disabled for now.
- Boot mode must be UEFI only (CSM off).

## Part 2. Boot the Live System

Boot the latest NixOS unstable ISO. Then run these commands:

```sh
sudo -i
nmcli device wifi connect LN1 password '...' # or connect via ethernet
export NIX_CONFIG="experimental-features = nix-command flakes"

git clone https://github.com/liambunch/nixos.git /tmp/nixos
```

## Part 3. The Disk Stuff

```sh
nix run github:nix-community/disko/latest -- \
  --mode destroy,format,mount \
  --flake /tmp/nixos#desktop
```

disko asks to confirm the wipe and prompts for the **LUKS passphrase**. That passphrase stays as fallback once TPM unlock is set up.

Everything is now mounted under `/mnt`. To check: `findmnt -R /mnt`

## Part 4. Populate `/persist`

**sops host key:**

```sh
install -D -m 600 /path/to/backup/key.txt /mnt/persist/var/lib/sops-nix/key.txt
```

**ssh host key (optional for now, can be installed later):**

```sh
install -D -m 600 /path/to/ssh_host_mldsa44_ed25519_key /mnt/persist/etc/ssh/ssh_host_mldsa44_ed25519_key
install -D -m 644 /path/to/ssh_host_mldsa44_ed25519_key.pub /mnt/persist/etc/ssh/ssh_host_mldsa44_ed25519_key.pub
```

**Secure Boot keys:**

```sh
nix shell nixpkgs#sbctl -c sbctl create-keys
ls /var/lib/sbctl # expect GUID and keys/
mkdir -p /mnt/persist/var/lib /mnt/var/lib
cp -a /var/lib/sbctl /mnt/persist/var/lib/
cp -a /var/lib/sbctl /mnt/var/lib/
```

**The repo**:

```sh
mkdir -p /mnt/persist/etc
cp -a /tmp/nixos /mnt/persist/etc/nixos
chown -R 1000:100 /mnt/persist/etc/nixos
```

## Part 5. Install

```sh
nixos-install --flake /tmp/nixos#desktop --no-root-passwd
umount -R /mnt
cryptsetup close root
reboot
```

## Part 6. First boot: Secure Boot enrollment

- Enter the LUKS passphrase since no TPM is enrolled yet.
- Lanzaboote enrolls its keys and reboots automatically. Enter the passphrase again.
- Log in as `liam` and check:
   ```sh
   sudo sbctl status # Installed: True, Setup Mode: Disabled
   sudo sbctl verify # files on /boot should be signed
   ```
- Reboot into the firmware and enable Secure Boot. Boot again and confirm `bootctl status` reports `Secure Boot: enabled (user)`.

## Part 7. Enroll the TPM for unlock

Only do this after Secure Boot is on.

```sh
sudo systemd-cryptenroll /dev/disk/by-partlabel/disk-main-luks \
  --tpm2-device=auto --tpm2-pcrs=7
```

Reboot. The disk should now unlock without a prompt.

If Secure Boot keys are changed, re-enroll:

```sh
sudo systemd-cryptenroll /dev/disk/by-partlabel/disk-main-luks --wipe-slot=tpm2
sudo systemd-cryptenroll /dev/disk/by-partlabel/disk-main-luks --tpm2-device=auto --tpm2-pcrs=7
```

## Part 8. Setting git to use SSH instead of HTTPS for this repo

```sh
cd /etc/nixos
git remote set-url origin git@github.com:/liambunch/nixos.git
```

---

## Day-to-day

**General Nix maintenance**

```sh
rebuild # is an alias of: sudo nixos-rebuild switch --flake path:/etc/nixos
nix flake update && rebuild # update inputs
sops secrets/secrets.yaml # edit secrets
```

**Find something that got wiped** For 7 days, previous boots' root and home are kept:

```sh
sudo mkdir -p /mnt/btrfs
sudo mount -o subvol=/ /dev/mapper/root /mnt/btrfs
ls /mnt/btrfs/old_roots/{root,home}/
```

**See what isn't persisted**

```sh
sudo find / -xdev \( -path /nix -o -path /persist -o -path /boot \) -prune -o -type f -newer /etc/os-release -print
```
