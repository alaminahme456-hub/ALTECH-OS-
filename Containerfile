# ALTECH OS initial custom image.
# Upstream base is Bazzite; ALTECH customizations are added in build_files/.
FROM ghcr.io/ublue-os/bazzite:stable

COPY build_files/build.sh /tmp/altech-build.sh
RUN chmod +x /tmp/altech-build.sh && /tmp/altech-build.sh && rm -f /tmp/altech-build.sh

# Validate bootc image structure during the build.
RUN bootc container lint
