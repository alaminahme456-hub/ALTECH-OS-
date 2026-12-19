#!/usr/bin/env bash
set -euo pipefail

# Keep the first image close to upstream while the project foundation is validated.
# Add ALTECH OS packages here in small, tested changes.
#
# Do not install a second desktop environment yet: Bazzite already supplies
# the gaming-oriented desktop stack. We will decide desktop variants after
# testing the target laptop hardware.
#
# Future work:
# - Add ALTECH branding assets and release metadata.
# - Add only packages required by the selected laptop image variant.
# - Add ALTECH applications as separately maintained projects.
#
# Print build metadata for the GitHub Actions log.
echo "Building ALTECH OS base image"
echo "Upstream: ghcr.io/ublue-os/bazzite:stable"
