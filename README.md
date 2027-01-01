# BytwX Linux

An Ubuntu-based Linux distribution shipping the BytwX Desktop Environment.

- Base: Ubuntu 26.04 (resolute LTS), amd64
- Live ISO: `live-build`, hybrid boot — GRUB 2 (UEFI) + syslinux (BIOS)
- Init: systemd
- Desktop: BytwX Desktop Environment (from the BytwX component repositories —
  integrated in a later layer, see `docs/LAYER-PLAN.md`)

## Current layer: L1 — Distribution Foundation

This repository is in **L1**. Scope is deliberately narrow:

- A buildable, bootable **Ubuntu 26.04 (resolute LTS)** live ISO (console system — no desktop yet)
- Built inside a **Debian 13 (trixie)** container (live-build is target-agnostic; container provides pinned tooling)
- Hybrid UEFI/BIOS boot via GRUB 2 + syslinux
- systemd as init
- CI that builds the ISO on every push and publishes it as an artifact

Not in L1: graphical installer, first-boot setup, recovery system, the BytwX
desktop itself. Those are L2+; do not start them before L1 is validated
(ISO boots on real hardware, both firmware modes).

## Releases

Tagged releases (`v*`) publish the raw ISO + SHA256SUMS + reports as GitHub
Release assets: <https://github.com/ninokiru/BytwX-Linux/releases>

## Build

```sh
./build.sh            # clean + lb config + lb build (needs root)
# result: bytwx-linux-amd64.hybrid.iso
```

Requirements: Debian-based host with `live-build`, `debootstrap`. CI does this
on every push — see `.github/workflows/build-iso.yml`.

## Governance

- Authorized as a new project line by user directive (extends the BytwX
  program; consumes the BytwX Desktop Environment repositories).
- Working rules: root `../agent.md` applies — CI-first, pinned versions,
  honest status labels, no fake functionality.
- Repositories consumed (later layers, pinned tags): BytwX-Design-System,
  BytwX-Platform-Core, BytwX-Desktop, BytwX-Applications, BytwX-Desktop-Packaging.
