# OutpostOS

A small Arch-based **offline survival** Linux live ISO — dark desktop, patterned
wallpaper, custom wallpaper support — built the same way as
[solstice-linux](https://github.com/liambush376-max/solstice-linux): shell scripts
+ [archiso](https://wiki.archlinux.org/title/Archiso) + GitHub Actions.

## What's in it

- Lean XFCE desktop with a dark theme and a geometric Outpost wallpaper
- Custom wallpapers: open **Set Wallpaper** or drop images into
  `~/Pictures/Wallpapers` and run `outpost-set-wallpaper`
- Live user: `liam` / password `620121` (passwordless sudo)
- Tuned for offline use: docs PDF reader, notes, office suite, maps (Marble),
  crypto volumes, backups, disk tools, password vault, codecs, NTFS/exFAT
- NetworkManager when you do have connectivity (no cloud lock-in)
- zstd live image + zram for a responsive session from USB/VM
- VirtualBox / QEMU / VMware guest tools preinstalled

### Survival / offline toolkit (selection)

Thunar, Mousepad, Firefox, LibreOffice, Marble, KeePassXC, GParted,
Timeshift, Cryptsetup, VLC, MPV, Atril (PDF), Ristretto, UFW firewall,
rsync, Syncthing, ClamAV, Neovim, btop, fastfetch.

## Getting the ISO

Every push to `main` builds the ISO on GitHub Actions. Open the **Actions**
tab → latest **Build OutpostOS ISO** run → download the `outpostos-iso`
artifact. You can also trigger a build with **Run workflow**.

Flash with [Rufus](https://rufus.ie) or `dd`, or boot in a VM (4+ GB RAM,
64-bit).

## Building locally

Requires Arch Linux (or an Arch container) with root:

```bash
sudo ./build.sh
```

ISO lands in `out/`.

## Layout

| Path | Purpose |
| --- | --- |
| `build.sh` | Overlay our profile on archiso `releng`, run `mkarchiso` |
| `packages.x86_64` | Extra packages on top of the base list |
| `airootfs/` | Files copied into the live root filesystem |
| `scripts/generate-wallpaper.sh` | Builds the dark geometric wallpaper PNG |
| `.github/workflows/build-iso.yml` | CI that publishes the ISO artifact |

## Customizing

- Packages → `packages.x86_64`
- Filesystem / branding → `airootfs/`
- Wallpaper artwork → `airootfs/usr/share/backgrounds/outpostos/`
