<h1>nixos-config</h1>

The NixOS config that I use. 

## 🖥️ Hosts

- `desktop` - My main desktop (GNOME, NVIDIA, gaming, VMs)
- `thinkpad` - My laptop (GNOME, LUKS disk encryption, fingerprint reader)
- `wsl` - NixOS running inside WSL on Windows

## 🔧 Installation

I don't recommend rebuilding using my exact configuration due to the fact that it's very specific to me, but in case you wanted to here are the steps.

1. Clone the repository
2. Run ```cd nixos-config```
3. Replace `hosts/<host>/hardware-configuration.nix` with your own by running `nixos-generate-config --show-hardware-config > hosts/<host>/hardware-configuration.nix`. The ones in this repo have my disk IDs in them, so they won't boot on your machine.
4. If you're using the `desktop` or `thinkpad` host, set up Secure Boot first (see [Secure Boot](#secure-boot-lanzaboote) below), or swap the bootloader with GRUB
5. [Rebuild your NixOS image using the desired host](https://nixos.wiki/wiki/flakes#Using_nix_flakes_with_NixOS) with `sudo nixos-rebuild switch --flake .#<host>`

After the first rebuild, [nh](https://github.com/nix-community/nh) is installed, so you can rebuild with `nh os switch . -H <host>` instead. nh also cleans out old generations automatically.

## 🔐 Secure Boot (Lanzaboote)

>[!IMPORTANT]
>This is a **very** basic guide for setting up secure boot with Lanzaboote. I highly recommend reading the [Lanzaboote docs](https://wiki.nixos.org/wiki/Lanzaboote) before doing this step.

The `desktop` and `thinkpad` hosts use [Lanzaboote](https://github.com/nix-community/lanzaboote) instead of the normal systemd-boot so that they can boot with Secure Boot turned on. Your machine needs to boot in UEFI mode for this to work.

If you don't want Secure Boot, change the `bootloader` line in `hosts/<host>/default.nix` to point to `../../modules/bootloaders/grub2.nix` instead and skip this section.

### First time setup

1. Create your Secure Boot keys. This has to be done **before** rebuilding, otherwise Lanzaboote has nothing to sign the boot files with:
   ```
   sudo sbctl create-keys
   ```
   The keys are saved to `/var/lib/sbctl`. Back these up somewhere safe. If you lose them you'll have to redo this whole process.
   
   If `sbctl` isn't installed yet, you can run it temporarily with `nix-shell -p sbctl`.
2. Rebuild the system using the desired host
3. Check that the boot files got signed:
   ```
   sudo sbctl verify
   ```
   Everything should show as signed except the `*-bzImage.efi` kernel files. Those are expected to be unsigned because they're already inside a signed file.
4. Reboot into your UEFI/BIOS settings and put Secure Boot into **Setup Mode**. This is usually an option called "Reset to Setup Mode" or "Erase Platform Key" in the Secure Boot settings. Don't use "Clear All Secure Boot Keys" if there's a separate option, since that also wipes the list of blocked bootloaders.
5. Boot back into NixOS and enroll your keys:
   ```
   sudo sbctl enroll-keys --microsoft
   ```
   The `--microsoft` part keeps Microsoft's keys enrolled alongside yours. Don't skip it, because some hardware (like GPUs) has firmware signed by Microsoft and won't work without it. It's also needed if you dual-boot Windows.
6. Reboot, turn Secure Boot back on in the UEFI/BIOS settings if it isn't already, and check that it's working:
   ```
   sudo bootctl status
   ```
   You should see `Secure Boot: enabled (user)`.

### Things to know

- **Only the last 20 generations are kept in the boot menu**, since signed boot files take up a lot of space on the boot partition.
- Windows will still show up in the boot menu if it's on the same boot partition.
- The hardening config blocks hibernation (`security.protectKernelImage`). A host can turn it back on by setting that to `false`.

## 🪨 Security hardening

Both the `desktop` and `thinkpad` hosts import `modules/security/hardening.nix`, which changes a few things you might run into:

- `sudo` is replaced with [sudo-rs](https://github.com/trifectatechfoundation/sudo-rs), and only users in the `wheel` group can use it.
- Only users in the `wheel` group can use Nix (e.g. `nix build`, `nix shell`).
- `/tmp` is wiped on every boot.
- AppArmor is enabled.
- A bunch of uncommon kernel modules are blocked, including some filesystems (`f2fs`, `hfs`, `jfs`, etc.) and FireWire. If you need one of them, remove it from the list in `hardening.nix`.

Some systemd services are also sandboxed or turned off completely:

- **Tailscale** is sandboxed, which isn't compatible with Tailscale SSH (`tailscale up --ssh`). If you want to use it, see the comment in `modules/networking/tailscale.nix`.
- **Printing** still works, but printers on the network are no longer added automatically (`cups-browsed` is off). Add printers manually from your DE settings instead.
- **Podman** only runs rootless. The root Podman API socket is off, but you can start it when you need it with `sudo systemctl start podman.socket`.
- On the `desktop` host, ModemManager and acpid are turned off since there's no modem, lid, or battery.

## 🌐 Tailscale

After the first rebuild, run `sudo tailscale up` to log in. Tailscale's logging and telemetry are turned off, and my user is set as the operator so the systray app works without `sudo`. You'll want to change `--operator=armorynode` in `modules/networking/tailscale.nix` to your own username.

## 💡 Additional Info
Everything that gets pushed to the **should** build properly (stuff still slips through the cracks occasionally), and there is really no rhyme or reason for new packages or configuration changes. I'm not an expert in Nix or even Linux for that matter, but I've been using this configuration as my daily driver for a while now. I don't forsee this project ever opening up to contributions, but I do appreciate any constructive feedback.