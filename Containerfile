# ALTECH OS initial custom image.
# Upstream base is Bazzite; ALTECH customizations are added in build_files/.
FROM ghcr.io/ublue-os/bazzite:stable

# Install the Plymouth scripting plugin used by the ALTGAMING boot theme.
RUN dnf install -y plymouth-plugin-script && dnf clean all

# Install ALTECH visual assets and the early-boot Plymouth theme.
# The theme uses explicit sprite layers for consistent rendering across displays.
COPY branding/altech-os-wallpaper.svg /usr/share/backgrounds/altech-os/altech-os-wallpaper.svg
COPY branding/plymouth/altgaming/ /usr/share/plymouth/themes/altgaming/

# Give image-builder an explicit disk layout. The final root partition is
# intentionally unbounded so it can use the full remaining virtual disk.
COPY branding/disk.yaml /usr/lib/image-builder/bootc/disk.yaml

COPY build_files/build.sh /tmp/altech-build.sh
RUN chmod +x /tmp/altech-build.sh && /tmp/altech-build.sh && rm -f /tmp/altech-build.sh

# Validate bootc image structure during the build.
RUN bootc container lint

# Rebuild to validate the extended, faster QEMU boot smoke test against a fresh disk.
