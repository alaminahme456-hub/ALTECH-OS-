#!/usr/bin/env bash
set -euo pipefail

echo "Applying ALTECH OS identity"

# Preserve Fedora/Bazzite compatibility identifiers and version fields,
# while giving the distribution its own human-readable product identity.
if [[ -r /usr/lib/os-release ]]; then
  cp -L /usr/lib/os-release /tmp/altech-os-release
  sed -i -E '/^(NAME|PRETTY_NAME|VARIANT|VARIANT_ID)=/d' /tmp/altech-os-release
  cat >> /tmp/altech-os-release <<'EOF'
NAME="ALTECH OS"
PRETTY_NAME="ALTECH OS - Laptop Gaming Edition"
VARIANT="ALTECH OS"
VARIANT_ID=altech-os
EOF
  rm -f /etc/os-release
  install -D -m 0644 /tmp/altech-os-release /etc/os-release
  rm -f /tmp/altech-os-release
fi

# Friendly text identity for terminals and text consoles.
cat > /etc/issue <<'EOF'
ALTECH OS
Laptop-first Linux gaming platform
\l
EOF

cat > /etc/motd <<'EOF'
Welcome to ALTECH OS.
Bring your imagination to life.
EOF

# Machine-readable branding metadata for future ALTECH tools.
install -D -m 0644 /dev/null /usr/share/altech-os/branding.json
cat > /usr/share/altech-os/branding.json <<'EOF'
{
  "name": "ALTECH OS",
  "edition": "Laptop Gaming Edition",
  "tagline": "Bring your imagination to life",
  "upstream": "Bazzite",
  "wallpaper": "/usr/share/backgrounds/altech-os/altech-os-wallpaper.svg"
}
EOF

test -s /usr/share/backgrounds/altech-os/altech-os-wallpaper.svg
# Configure ALTGAMING as the early-boot Plymouth theme.
install -D -m 0644 /dev/null /etc/plymouth/plymouthd.conf
cat > /etc/plymouth/plymouthd.conf <<'EOF'
[Daemon]
Theme=altgaming
ShowDelay=0
EOF

# Ensure dracut includes Plymouth and rebuild the bootc initramfs.
# Bazzite's own build tooling discovers the target kernel through
# kernel-install rather than assuming /usr/lib/modules contains a directory.
install -D -m 0644 /dev/null /usr/lib/dracut/dracut.conf.d/10-altech-plymouth.conf
cat > /usr/lib/dracut/dracut.conf.d/10-altech-plymouth.conf <<'EOF'
add_dracutmodules+=" plymouth "
EOF

rpm -q plymouth-plugin-script
test -s /usr/lib64/plymouth/script.so -o -s /usr/lib/plymouth/script.so
test -s /usr/share/plymouth/themes/altgaming/altgaming.plymouth
test -s /usr/share/plymouth/themes/altgaming/altgaming.script
test -x /usr/bin/dracut
test -x /usr/bin/kernel-install

# kernel-install is the discovery mechanism used by upstream Bazzite's
# installer. Only accept entries that actually have a kernel image.
kver="$(kernel-install list --json pretty | jq -r '[.[] | select(.has_kernel == true) | .version] | sort | last // empty')"

# Keep a filesystem fallback for images where kernel-install's JSON listing
# is unavailable, but never silently build an initramfs for an unknown kernel.
if [[ -z "$kver" ]]; then
  for candidate in /usr/lib/modules/*; do
    [[ -d "$candidate" ]] || continue
    if [[ -s "$candidate/vmlinuz" ]]; then
      kver="${candidate##*/}"
    fi
  done
fi

if [[ -z "$kver" || ! -d "/usr/lib/modules/$kver" ]]; then
  echo "Unable to locate an installed kernel for bootc initramfs generation." >&2
  echo "kernel-install inventory:" >&2
  kernel-install list --json pretty >&2 || true
  echo "Contents of /usr/lib/modules:" >&2
  ls -la /usr/lib/modules >&2 || true
  exit 1
fi

echo "Regenerating ALTECH OS initramfs for kernel: $kver"
DRACUT_NO_XATTR=1 dracut --force --reproducible --no-hostonly \
  "/usr/lib/modules/$kver/initramfs.img" "$kver"
test -s "/usr/lib/modules/$kver/initramfs.img"

echo "ALTECH OS branding installed"
echo "Upstream: ghcr.io/ublue-os/bazzite:stable"
