# Building BytwX Linux (L1)

## Host requirements

- **Debian 13 (trixie) host** — live-build from Debian 13; Ubuntu's live-build
  (3.0~a57) rejects trixie-era options and must not be used.
- ~15 GB free disk, internet access to deb.debian.org
- CI builds inside a privileged `debian:trixie` container — reproduce
  locally with any OCI runtime:
  `docker run --privileged -v "$PWD":/src -w /src debian:trixie ./build.sh`

## Steps

```sh
sudo apt-get install -y live-build debootstrap
sudo ./build.sh
```

Outputs:

- `bytwx-linux-amd64.hybrid.iso` — hybrid image, boots UEFI (GRUB 2) and
  Legacy BIOS (syslinux)
- `SHA256SUMS.txt`

## Releases

Pushing a `v*` tag triggers `.github/workflows/release.yml`: full pipeline
(preflight → build → structure validation → direct-kernel boot gate), then a
GitHub Release with the **raw ISO** (release assets are not zipped),
SHA256SUMS, validation report, package manifest and tool versions.
ISO artifact zips from the CI workflow remain available for every push.

## CI

`.github/workflows/build-iso.yml` builds the ISO on every push to `main` and
uploads it plus checksums as an artifact (14-day retention). The artifact is
the input for the L1 boot checklist (`docs/LAYER-PLAN.md`).

## Boot checklist (manual, real hardware — L1 gate)

See `docs/LAYER-PLAN.md` §L1 acceptance. Record results there, not in
commit messages.

## BytwX Desktop layer (L2)

live-build installs LOCAL .deb packages from `config/packages.chroot/`
automatically (APT from file://). The base ISO ships no BytwX packages —
adding package names to a *.list.chroot without an archive fails the
build (verified: "Unable to locate package bytwx-desktop").

To include the BytwX Desktop in the ISO:

1. Build component .debs (from BytwX-Desktop-Packaging CI or manually)
2. Copy them to `config/packages.chroot/` before `lb build`
3. live-build installs them into the chroot automatically

## Bootloader patch

`scripts/patch-bootloaders.sh` (run by CI before build) copies live-build's
stock bootloader configs and enables unattended boot: isolinux serial +
5 s timeout, GRUB serial terminal + 5 s timeout. Verified failure mode:
without this, isolinux/GRUB menus block forever in headless QEMU.

## Notes

- `live-build` requires root (debootstrap mounts pseudo-filesystems).
- The image is a console system in L1 by design: the desktop layer (L2) adds
  the BytwX repositories from pinned tags.
- Do not edit generated files (`config/binary`, `config/bootstrap`, ...) —
  they are products of `lb config`; edit `auto/config` instead.
