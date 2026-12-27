# Building BytwX Linux (L1)

## Host requirements
- Debian-based host (Debian 12+, Ubuntu 22.04+) with `sudo`
- ~15 GB free disk, internet access to deb.debian.org

## Steps
```sh
sudo apt-get install -y live-build debootstrap
sudo ./build.sh
```

Outputs:
- `bytwx-linux-amd64.hybrid.iso` — hybrid image, boots UEFI (GRUB 2) and
  Legacy BIOS (syslinux)
- `SHA256SUMS.txt`

## CI
`.github/workflows/build-iso.yml` builds the ISO on every push to `main` and
uploads it plus checksums as an artifact (14-day retention). The artifact is
the input for the L1 boot checklist (`docs/LAYER-PLAN.md`).

## Boot checklist (manual, real hardware — L1 gate)
See `docs/LAYER-PLAN.md` §L1 acceptance. Record results there, not in
commit messages.

## Notes
- `live-build` requires root (debootstrap mounts pseudo-filesystems).
- The image is a console system in L1 by design: the desktop layer (L2) adds
  the BytwX repositories from pinned tags.
- Do not edit generated files (`config/binary`, `config/bootstrap`, ...) —
  they are products of `lb config`; edit `auto/config` instead.
