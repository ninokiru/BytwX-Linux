# 03 — Ubuntu 26.04 LTS Research (verified)

Research date: 2026-12-28. Legend per `references.md`:
**[V]** verified against Ubuntu 26.04 package archive / official docs ·
**[O]** official documentation · **[A]** technical analysis (our reasoning) ·
**[U]** unverified.

## 1. Release facts [V]

| Fact | Value | Source |
|---|---|---|
| Codename | Resolute Raccoon | Ubuntu release notes |
| Released | 2026-04-23 | Canonical announcement |
| Support | LTS until May 2031 | linux-os.net summary + release notes |
| Kernel | Linux 7.0.0 (linux-generic 7.0.0-56.56) | package archive |
| systemd | 259.9-0ubuntu0.1 | package archive |
| GNOME desktop | GNOME 50 (Ubuntu flavor) | release notes |
| Wayland | default; X.org shift completed upstream | release notes |
| Notable | TPM-backed FDE, app permission prompting improvements, Rust-based coreutils components, NVIDIA production drivers, HWE virtualization stack | release notes |

## 2. Component compatibility table (BytwX stack)

| Component | Ubuntu 26.04 package | Version | Component | Classification | Notes |
|---|---|---|---|---|---|
| Qt 6 (base) | qt6-base | 6.10.2+dfsg-7 (universe) | 6.10.2 | **[V]** | ≥ our 6.7 baseline; QML APIs we use (Controls 2, Effects, Layouts) present in 6.10 |
| Qt multimedia | qt6-multimedia | 6.10.2 (universe) | 6.10.2 | **[V]** | depends libpipewire-0.3-0t64 — Qt↔PipeWire linkage confirmed |
| Rust | rust-defaults | 1.93 (1.91/1.92/1.93 in main) | 1.93.1 | **[V]** | policy: 3 most recent toolchains retained; zbus 5 + tokio compatible |
| zbus | (crate) | 5.x via crates.io | 5.x | **[A]** | not a distro package; vendored via Cargo — no Ubuntu dependency |
| systemd | systemd | 259.9 | 259 | **[V]** | user units, graphical-session.target, logind unchanged semantics vs 257 [A] |
| NetworkManager | network-manager | present in main | version **[U]** (not captured) | **[V]** availability | D-Bus API org.freedesktop.NetworkManager stable across 1.4x/1.5x [O] |
| PipeWire | pipewire | 1.6.2-1ubuntu1 | 1.6.2 | **[V]** | pipewire-pulse compat → interim pactl backend works; native API planned |
| WirePlumber | wireplumber | present | version **[U]** | **[V]** availability | session manager default on Ubuntu |
| Polkit | polkitd / pkexec | present in main | version **[U]** | **[V]** availability | CheckAuthorization API stable [O] |
| UDisks2 | udisks2 | present in main | version **[U]** | **[V]** availability | D-Bus API stable [O] |
| labwc | labwc | **0.9.3-1 (universe)** | 0.9.3 | **[V]** | implements wlr-foreign-toplevel (verified by our L1 CI + Debian run); newer 0.20.x in 26.10 |
| KWin | kwin | 4:6.6.4-0ubuntu1 (universe) | 6.6.4 | **[V]** | alternative compositor (ADR-007 option B) |
| OVMF | ovmf | present | **[U]** | **[V]** availability | used by our UEFI boot test |
| XDG portals | xdg-desktop-portal + backends | present | versions **[U]** | **[V]** availability | file chooser, screenshot, settings/color-scheme |
| AccountsService | accountsservice | present | **[U]** | **[V]** availability | user management for Settings |
| power-profiles-daemon | power-profiles-daemon | present | **[U]** | **[V]** availability | our power daemon already speaks net.hadess.PowerProfiles |
| UDISKS | udisks2 | present | **[U]** | **[V]** availability | — |
| GDM/SDDM | gdm3 / sddm | present | **[U]** | **[V]** availability | display manager decision ADR-009 |
| Bluetooth | bluez | present | **[U]** | **[V]** availability | our daemon speaks org.bluez |

**Classification discipline:** items marked [U] are *present in the archive*
(packages.ubuntu.com/launchpad resolute pages) but exact versions were not
captured during this research pass — they must be pinned from
`apt-cache policy` inside the build container during L2 Phase 0.

## 3. Toolchain implications [A]

- **Qt 6.10 vs our 6.7 baseline**: forward-compatible for our usage;
  deprecations to watch: `Qt.rgba` fine; `MultiEffect` stable; QtQuick
  Controls styles unchanged. QML compiler (qmlsc) optional.
- **Rust 1.93**: zbus 5 + tokio build clean on 1.93 [A — same crate versions
  build on 1.85+ in CI today; 1.93 is newer, no removals affecting us].
- **systemd 259**: user-unit hardening directives we use (ProtectSystem,
  NoNewPrivileges, …) all present since 24x [O].
- **Kernel 7.0 + NVIDIA**: release notes claim production NVIDIA driver
  support on Wayland [O] — prototype still required (ADR-007 risk).

## 4. Customization surface for a branded distribution [A]

Ubuntu supports derivative customization through: live-build (works for
Ubuntu mirrors — used by Ubuntu flavors), seeds (manifest definition),
universe component (labwc, Qt6, kwin all present), HWE kernels, and OEM/
first-boot (gnome-initial-setup or custom). BytwX approach: keep live-build
(replace Debian mirrors/keys with Ubuntu), define a seed-equivalent package
list, ship our session as a Wayland session entry, avoid forking Ubuntu
packages — all BytwX-specific software comes from our own repos/repos
built by CI (policy: no patches to distro packages unless documented).

## 5. Risks captured here (details in `22-risk-register.md`)

- Qt 6.10 in **universe** (community-supported) — no Canonical commercial
  support for Qt stack [V classification of component; A for impact].
- labwc 0.9.3 in resolute vs 0.20.x upstream — version lag; API stability
  between 0.9→0.20 must be validated in the prototype gate.
- GNOME 50 not used by BytwX (custom desktop) — only its portals/stack
  dependencies matter.
