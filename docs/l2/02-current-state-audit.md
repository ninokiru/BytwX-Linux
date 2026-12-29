# 02 — Repository & Program Audit (Current State)

Audit date: 2026-12-28. Sources: local repositories (CI runs verified via
GitHub API), this repository's L1 tree. Nothing here is aspirational —
aspirational content lives in the design docs and is labeled.

## 1. BytwX-Linux (this repository)

| Area | State | Evidence |
|---|---|---|
| live-build config | Debian 13 trixie, amd64, iso-hybrid, bootloaders syslinux+grub-efi | `auto/config` (options verified against trixie lb_config(1)) |
| Package manifest | Console-only: kernel, live-boot/config, systemd, sudo, ifupdown+DHCP, dbus, locales, firmware-linux-free, nano/less/pciutils/usbutils/iputils-ping, bootloader bins | `config/package-lists/bytwx-linux.list.chroot` |
| Hooks | identity (/etc/issue, hostname), package manifest (`/etc/bytwx/package-manifest.txt`), live user `bytwx` (uid 1000, sudo NOPASSWD, password "live"), serial autologin override | `config/hooks/live/00{10,20,30,40}-*` |
| Bootloader patch | serial + unattended timeout (verified failure mode without it: menus block forever headless) | `scripts/patch-bootloaders.sh` |
| Build | `build.sh` → `live-image-amd64.hybrid.iso` normalized to `bytwx-linux-amd64.hybrid.iso` + SHA256SUMS + acceptance gates | CI run 52289213362 |
| Validation | 16/16 structure checks (El Torito BIOS+UEFI, kernel/initrd/squashfs wildcards, GRUB+isolinux, partition table, credential scan, manifest extraction) | `scripts/validate-iso.sh`, run 52289213362 |
| Boot smoke | direct-kernel (primary), BIOS path, UEFI path — **all reached getty in QEMU TCG** | run 52289213362 |
| Release pipeline | tag-triggered `release.yml`, GitHub Release with raw ISO assets | `v0.1.1` tag pipeline |

## 2. Component repositories (consumed by L2, all CI green at tags)

### BytwX-Design-System v0.1.1 (Qt6/QML)

- `BytwX.Core`: semantic tokens (~40), light/dark/system, 12 accent presets,
  density, textScale 0.9–1.5, reducedMotion, highContrast; **WCAG AA/AAA
  contrast verified by runtime tests**.
- `BytwX.Primitives` (Text, Icon, Divider, Surface), `BytwX.Controls`
  (Button, Switch, Checkbox, Radio, TextField, SearchField, Slider, Dropdown,
  Tab, Card, Group, Dialog, Menu, Popover, Toast, Banner, Progress, Loading,
  OSD), `BytwX.Layout` (Sidebar, NavigationBar).
- Fonts bundled (Inter + JetBrains Mono variable, OFL); 54 icons + naming CI
  check; `bytwx-gallery` preview app (9 pages).
- Tests: runtime QML (theme/contrast/motion/controls) green in CI.

### BytwX-Desktop (Qt6/QML + C++)

- Shell: wallpaper, desktop icons (~/Desktop), panel (position/height
  configurable), launcher (tabs/favorites/recents/keyboard + unified search),
  quick settings (daemon-wired), notification center (FDO server in C++,
  banners, history persistence), SNI tray client, clock+calendar (ICS
  source), foreign-toplevel client (wlr-protocol v3 via Qt Wayland
  generation) with taskbar running-apps and Alt+Tab switcher.
- C++: SettingsClient (org.bytwx.Settings), AppIndex (XDG), ThemeIconProvider,
  QuickSettings, NotificationServer, TrayModel, DesktopIconsModel,
  SearchProvider, CalendarSource, ShellService (D-Bus), ToplevelManager.
- Known gaps: labwc live checklist (partially done: BIOS path + direct kernel
  proven in CI; UEFI menu + real hardware pending), no workspace data source.

### BytwX-Platform-Core v0.1.0 (Rust, tokio + zbus 5)

- Daemons: settings (D-Bus + persistence + integration test on real session
  bus incl. daemon-death fault test), events (validated topics), sysinfo
  (CPU/temps/RAM), power (sysfs battery + logind actions + power profiles +
  lid), display (backlight + DRM modes read-only), network (NM: devices,
  scan, connect, saved), bluetooth (BlueZ), storage (UDisks2 +
  Polkit-checked mount/unmount), audio (pactl interim), polkit helper
  (fail-closed, caller-identity via message header).
- 9 systemd user units with hardening; interface XMLs = source of truth.

### BytwX-Applications (10 apps, CI green)

Calculator (parser+tests), Text Editor, Terminal, System Monitor
(/proc+tests), Files, Settings (daemon-wired), Screenshot (experimental),
Archive Manager, Software Center (PackageKit), Media Controls (MPRIS).

### BytwX-Desktop-Packaging

Installer + uninstall/restore, smoke test, cross-repo integration build,
release automation, security scan, compatibility matrix, validation program
docs.

## 3. Completed vs incomplete (L1/L2 boundary)

**Completed (L1 + program assets):** validated bootable console ISO; design
system; shell with real window management data source; platform daemons; 10
apps; validation/smoke/uninstall tooling.

**Incomplete / known issues:**

1. Live-labwc desktop-session checklist: partially proven (BIOS + direct
   kernel in CI; UEFI menu path, multi-monitor, real hardware pending).
2. Base is Debian 13 — **L2 target is Ubuntu 26.04** (migration needed).
3. Audio daemon is pactl-interim (PipeWire native planned).
4. Display daemon is read-only modes + backlight (no set-mode; needs
   compositor/portal).
5. No display manager, no installer, no first-boot, no recovery.
6. Shell runs as a regular window (no layer-shell docking) — needs
   compositor integration.
7. SNI tray: icons only via fallback paths; DBusMenu interaction not
   implemented.
8. Platform-Core daemons assume D-Bus session + systemd user session —
   Ubuntu integration must wire graphical-session.target ordering.

## 4. Technical debt

- `pactl` shell-out in audio daemon (documented interim; interface stable).
- Search is shallow-walk (no indexer); acceptable for L1 scale.
- Media controls/notifications persistence formats are ad-hoc JSON.
- No i18n infrastructure yet (strings are English; qsTr used throughout —
  extraction ready).
- BytwX-Desktop CI uses `--bootloaders`-era live-build? No — unrelated; the
  real debt: shell assumes single-session D-Bus (fine) but has no crash
  recovery for daemon restart mid-write (reconnect covers reads; writes fail
  silently to user).

## 5. What L2 reuses vs redesigns

**Reuse as-is:** Design-System modules; Platform-Core daemons + interface
XMLs; shell/application code (Qt 6.10 ABI-compatible; 6.10 ≥ our 6.7 baseline
— QML module APIs used are stable); validation/smoke/uninstall scripts
(bootloader config + package lists change, scripts stay).

**Redesign for L2:** base OS layer (Debian→Ubuntu live-build config, HWE
kernel, Ubuntu-specific package names), session composition (labwc + shell
as desktop client with layer-shell), installer integration, first-boot,
display manager, workspace data source (labwc IPC / ext protocols).

**Migration to Ubuntu 26.04 (summary — full plan in doc 14):** live-build
runs the same against Ubuntu mirrors; package list renames are minimal
(firmware-linux-free exists in Ubuntu multiverse as linux-firmware subset —
needs verification); systemd user-session semantics identical; the big
delta is toolchain pins (Qt 6.10, Rust 1.93) and universe component
(labwc, qt6 in universe).
