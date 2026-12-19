# ALTECH OS

**A laptop-first Linux gaming operating system by ALTECH.**

ALTECH OS is a planned, custom Linux distribution focused on gaming laptops, with support for ordinary laptop productivity and a future handheld-friendly interface.

## Project status

Early foundation. This repository currently defines a first custom image based on the Bazzite Universal Blue image. It is not yet a finished installer or a validated release.

## Design goals

- Laptop-first experience, with desktop and handheld support as longer-term targets.
- Windows game compatibility through supported projects such as Proton and Wine.
- A lightweight, accessible desktop experience.
- A dedicated ALTECH gaming interface and game library.
- Safe, verifiable image builds and update/recovery workflows.
- Hardware support across AMD, Intel and NVIDIA, subject to testing.

## Initial technical foundation

- Base image: `ghcr.io/ublue-os/bazzite:stable`
- Image format: bootable OCI/bootc image
- Build automation: GitHub Actions
- Registry: GitHub Container Registry (GHCR)

Bazzite is used as an upstream foundation; ALTECH OS is an independent customization project and is not an official Bazzite or Valve product.

## Repository layout

```text
.
├── .github/workflows/   # Automated image build
├── build_files/         # Build-time customization scripts
├── Containerfile        # Custom image definition
├── image-template.env   # Image metadata
└── README.md
```

## Development principles

1. Build and validate the base image before adding custom desktop applications.
2. Keep the base system reproducible and updateable.
3. Never commit private signing keys, passwords, tokens or other secrets.
4. Test images in a virtual machine before installing on physical hardware.
5. Treat 4 GB RAM as a low-memory compatibility target, not a promise that demanding games will run well.

## Current limitations

- No ALTECH desktop shell or installer has been implemented yet.
- Hardware support and game compatibility are not yet certified.
- A 4 GB RAM laptop may be suitable for basic desktop use, but modern games commonly require more memory and stronger graphics hardware.

## Build

The GitHub Actions workflow builds the OCI image and publishes it to GHCR when configured. Image signing and bootable ISO generation will be added as separate, verified milestones.

## License

Licensing will be selected after the initial dependency and distribution review. Third-party components retain their respective licences and trademarks.
