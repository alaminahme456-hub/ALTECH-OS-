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

# Ensure dracut includes Plymouth and rebuild the image's initramfs.
# bootc images must carry this change in the image itself; runtime
# rpm-ostree initramfs customization is intentionally not used.
install -D -m 0644 /dev/null /usr/lib/dracut/dracut.conf.d/10-altech-plymouth.conf
cat > /usr/lib/dracut/dracut.conf.d/10-altech-plymouth.conf <<'EOF'
add_dracutmodules+=" plymouth "
EOF

rpm -q plymouth-plugin-script
test -s /usr/lib64/plymouth/script.so -o -s /usr/lib/plymouth/script.so
test -s /usr/share/plymouth/themes/altgaming/altgaming.plymouth
test -s /usr/share/plymouth/themes/altgaming/altgaming.script
test -x /usr/bin/dracut

kver="$(find /usr/lib/modules -mindepth 1 -maxdepth 1 -type d -printf '%f\\n' | sort -V | tail -n 1)"
if [[ -z "$kver" || ! -d "/usr/lib/modules/$kver" ]]; then
  echo "Could not identify the kernel version for initramfs generation" >&2
  exit 1
fi
DRACUT_NO_XATTR=1 dracut --force "/usr/lib/modules/$kver/initramfs.img" "$kver"
test -s "/usr/lib/modules/$kver/initramfs.img"

echo "ALTECH OS branding installed"
echo "Upstream: ghcr.io/ublue-os/bazzite:stable"
