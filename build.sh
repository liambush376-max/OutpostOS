#!/usr/bin/env bash
# Builds the OutpostOS live ISO. Must run as root inside an Arch Linux
# environment (the GitHub Actions workflow runs it in an archlinux container).
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE_DIR=/tmp/outpost-profile
WORK_DIR=/tmp/outpost-work
OUT_DIR="${REPO_DIR}/out"

pacman -Syu --noconfirm archiso imagemagick inkscape

# Start from the official releng profile so boot configs stay correct.
rm -rf "$PROFILE_DIR"
cp -r /usr/share/archiso/configs/releng "$PROFILE_DIR"

# Merge our extra packages into the base package list.
cat "$REPO_DIR/packages.x86_64" >> "$PROFILE_DIR/packages.x86_64"
grep -v '^\s*#' "$PROFILE_DIR/packages.x86_64" | grep -v '^\s*$' | sort -u \
  > "$PROFILE_DIR/packages.x86_64.tmp"
mv "$PROFILE_DIR/packages.x86_64.tmp" "$PROFILE_DIR/packages.x86_64"

# Drop console-only VBox tools and iwd (we use NetworkManager + wpa_supplicant).
sed -i \
  -e '/^virtualbox-guest-utils-nox$/d' \
  -e '/^iwd$/d' \
  "$PROFILE_DIR/packages.x86_64"

# Generate the dark geometric wallpaper before overlaying airootfs.
chmod +x "$REPO_DIR/scripts/generate-wallpaper.sh"
bash "$REPO_DIR/scripts/generate-wallpaper.sh" \
  "$REPO_DIR/airootfs/usr/share/backgrounds/outpostos"

# Overlay our airootfs on top of releng's.
cp -rT "$REPO_DIR/airootfs" "$PROFILE_DIR/airootfs"
chmod 755 \
  "$PROFILE_DIR/airootfs/usr/local/bin/outpost-set-wallpaper" \
  "$PROFILE_DIR/airootfs/usr/local/bin/outpost-connect-wifi"

# Hash the live user password (liam / 620121).
HASH="$(openssl passwd -6 620121)"
sed -i "s|^liam::|liam:${HASH}:|" "$PROFILE_DIR/airootfs/etc/shadow"

# Larger live overlay so installs/backups work during a live session.
grep -rl 'archisobasedir=' "$PROFILE_DIR/grub" "$PROFILE_DIR/syslinux" "$PROFILE_DIR/efiboot" 2>/dev/null \
  | xargs -r sed -i 's/archisobasedir=/cow_spacesize=50% archisobasedir=/g'

# Enable desktop + networking services.
units="$PROFILE_DIR/airootfs/etc/systemd/system"
mkdir -p \
  "$units/multi-user.target.wants" \
  "$units/network-online.target.wants" \
  "$units/sockets.target.wants"
ln -sf /usr/lib/systemd/system/lightdm.service "$units/display-manager.service"
ln -sf /usr/lib/systemd/system/NetworkManager.service "$units/multi-user.target.wants/NetworkManager.service"
ln -sf /usr/lib/systemd/system/NetworkManager-wait-online.service "$units/network-online.target.wants/NetworkManager-wait-online.service"
ln -sf /usr/lib/systemd/system/systemd-resolved.service "$units/multi-user.target.wants/systemd-resolved.service"

# VM guest tools — each only activates under its hypervisor.
ln -sf /usr/lib/systemd/system/vboxservice.service "$units/multi-user.target.wants/vboxservice.service"
ln -sf /usr/lib/systemd/system/qemu-guest-agent.service "$units/multi-user.target.wants/qemu-guest-agent.service"
ln -sf /usr/lib/systemd/system/vmtoolsd.service "$units/multi-user.target.wants/vmtoolsd.service"

ln -sf /usr/lib/systemd/system/bluetooth.service "$units/multi-user.target.wants/bluetooth.service"

# NetworkManager owns Wi-Fi; mask competing stacks.
rm -f "$units/multi-user.target.wants/iwd.service" \
      "$units/multi-user.target.wants/systemd-networkd.service" \
      "$units/network-online.target.wants/systemd-networkd-wait-online.service" \
      "$units/sockets.target.wants/systemd-networkd.socket"
ln -sf /dev/null "$units/iwd.service"
ln -sf /dev/null "$units/systemd-networkd.service"
ln -sf /dev/null "$units/systemd-networkd.socket"

# Fast-to-read zstd rootfs for snappier live app launches.
sed -i \
  -e "s/^airootfs_image_tool_options=.*/airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '19' '-b' '1M')/" \
  "$PROFILE_DIR/profiledef.sh"

# Rebrand ISO metadata and lock down permissions.
sed -i \
  -e 's/^iso_name=.*/iso_name="outpostos"/' \
  -e 's/ARCH_/OUTPOST_/' \
  -e 's/^iso_publisher=.*/iso_publisher="OutpostOS"/' \
  -e 's/^iso_application=.*/iso_application="OutpostOS Live ISO"/' \
  -e '/^file_permissions=(/a \  ["/etc/sudoers.d/10-outpost"]="0:0:440"\n  ["/home/liam"]="1000:1000:750"\n  ["/home/liam/.bashrc"]="1000:1000:644"\n  ["/usr/local/bin/outpost-set-wallpaper"]="0:0:755"\n  ["/usr/local/bin/outpost-connect-wifi"]="0:0:755"' \
  "$PROFILE_DIR/profiledef.sh"

rm -rf "$WORK_DIR"
mkdir -p "$OUT_DIR"
mkarchiso -v -w "$WORK_DIR" -o "$OUT_DIR" "$PROFILE_DIR"

echo "Done. ISO written to:"
ls -lh "$OUT_DIR"
