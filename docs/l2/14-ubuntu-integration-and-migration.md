# 14 — Ubuntu 26.04 Integration & Migration Plan

## 1. Why the base changes

User decision (recorded): L2 targets **Ubuntu 26.04 LTS** — 5-year support
window, Qt 6.10 / Rust 1.93 / systemd 259 toolchains, labwc + KWin in the
archive, largest desktop user base for driver/venue testing.

## 2. What carries over from L1 (Debian 13) unchanged

| Asset | Carry-over |
|---|---|
| live-build structure (auto/config, hooks, package lists format) | same tool, different mirrors/keys |
| Validation + smoke + patch-bootloaders scripts | unchanged logic |
| All BytwX component repos (Qt/Rust) | rebuilt against Ubuntu toolchains |
| systemd user units | identical (systemd 259 ⊇ 257 directives) |
| D-Bus interfaces | identical |

## 3. Migration work items (L2 Phase 0 — "Ubuntu bring-up")

| # | Item | Detail | Risk |
|---|---|---|---|
| M1 | Replace Debian mirrors with Ubuntu resolute (+ universe for labwc/qt6) | `auto/config` --mirror-*; archive keys | Low |
| M2 | Package list audit for Ubuntu names | `firmware-linux-free` (Debian) → `linux-firmware` (Ubuntu) [V needed in container]; add `ubuntu-standard`-lite seed decision | Medium |
| M3 | Kernel flavor | `linux-generic` (7.0.0) [V] | Low |
| M4 | Bootloader mix | grub-efi + syslinux availability on Ubuntu [V needed]; fallback grub-pc | Low |
| M5 | Rebuild + full validation + boot smoke on new base | existing CI (no logic change) | Low |
| M6 | ISO branding | os-release identity for BytwX (careful: do not fake Ubuntu identity; derivative naming policy) | Low |
| M7 | APT/PackageKit source for BytwX component .debs | own repo (L6 layer) — L2 uses CI-built .debs embedded | Medium |
| M8 | Qt/Rust toolchain pinning | Qt 6.10.2 (universe), Rust 1.93 (main) [V] | Low |

**Estimated effort:** 1–2 weeks for bring-up to green ISO + boot smoke [A].

## 4. Package strategy for BytwX components on Ubuntu

- Build .deb packages per component from pinned tags (debhelper; existing
  Packaging repo patterns).
- Install into `/usr/lib/bytwx/…` with binaries on `/usr/bin` (namespaced),
  QML modules under the standard multiarch Qt import path or app-private
  path (decision at implementation; prefer private path + explicit import
  to avoid clashing with distro Qt).
- System units → `/usr/lib/systemd/user/`; session entry →
  `/usr/share/wayland-sessions/bytwx.desktop`.

## 5. Update & rollback behavior (installed systems, L2 scope: design)

- BytwX components update from the BytwX APT repo; base from Ubuntu.
- Rollback: package manager history + config schema versioning (existing).
- Live ISO updates: whole-ISO releases (no partial live patching in L2).

## 6. Removal / cleanup

`uninstall-bytwx.sh` exists for L1 script-mode; Ubuntu package installs
make removal package-manager-native (apt remove bytwx-*). Session restore
verification logic carries over.

## 7. Open items (must resolve in Phase 0, marked [U])

- Exact Ubuntu 26.04 package names/versions for: firmware, isolinux (Ubuntu
  splits), ovmf, portals — verify inside the Ubuntu-based build container
  with `apt-cache policy` (same preflight pattern as L1 CI).
- Ubuntu live-build vs Debian live-build flag differences — preflight
  `lb config --help` gate (pattern exists).
- BytwX derivative naming rules w.r.t. Ubuntu trademark policy — legal
  review item, not technical.
