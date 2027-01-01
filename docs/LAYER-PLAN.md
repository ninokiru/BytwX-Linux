# BytwX Linux — Layer Plan

Each layer is a shippable milestone. A layer starts only after the previous
one is validated on real hardware. Status: Planned unless marked otherwise.

| Layer | Name | Scope | Status |
|---|---|---|---|
| **L1** | Distribution Foundation | Ubuntu 26.04 (resolute LTS) amd64 live ISO via live-build; GRUB 2 (UEFI) + syslinux (BIOS) hybrid; systemd; CI builds, validates and boot-tests the ISO | 🟡 **CI FULL PASS** — ISO ~866 MB; structure 16/16; **QEMU boot: direct-kernel ✓ BIOS ✓ UEFI ✓ (all reached getty)**; manifest embedded+verified (run 52289213362). Remaining: real-hardware boot, interactive login check, shutdown/reboot cleanliness |
| L2 | BytwX Desktop integration | Package the five BytwX repositories (tagged releases) into the live image; desktop session autostart; Wayland session (labwc) | Planned |
| L3 | Graphical installer | Calamares against BytwX profiles (partitioning, users, bootloader); installed-system parity with live | Planned |
| L4 | First-boot setup | Locale/timezone/user wizard, initial BytwX settings seeding | Planned |
| L5 | Recovery & maintenance | Recovery boot entry, snapshot/rollback story, offline repair tools | Planned |
| L6 | Update & release channel | APT repository, signed releases, upgrade path from installed systems | Planned |

## Rules across layers

1. Versioned consumption: every BytwX component enters through a pinned tag
   (never `main`) — mirrors `BytwX-Desktop-Packaging` policy.
2. Distribution-specific behavior lives in this repository only; BytwX
   components stay distro-agnostic (`agent.md` §6).
3. Every layer ends with a CI-built artifact plus a boot checklist executed on
   real hardware (UEFI and BIOS), results recorded before the next layer.
4. Feature labels are honest: Implemented / Experimental / Planned.

## L1 acceptance checklist

- [x] CI produces `bytwx-linux-amd64.hybrid.iso` on every push (~866 MB; artifact includes ISO + SHA256SUMS + validation report + package manifest)
- [x] ISO structure: 16/16 checks (El Torito BIOS+UEFI, kernel/initrd/squashfs, GRUB+isolinux configs, no credentials in grub.cfg)
- [x] QEMU BIOS boot reached getty (SeaBIOS → isolinux → live system)
- [x] QEMU UEFI boot reached getty (OVMF → GRUB → live system)
- [x] ISO boots under UEFI (QEMU/OVMF → live console, run 52289213362)
- [x] ISO boots under Legacy BIOS (QEMU/SeaBIOS+isolinux → live console, run 52289213362)
- [~] Live system reached systemd multi-user + getty (QEMU); `ps -p 1` interactive check pending manual login
- [ ] Shutdown/reboot clean; no failed units at boot — pending interactive session
- [x] ISO checksums published (SHA256SUMS) with the artifact, verified in CI
