# 15 — Application Ecosystem Architecture (L2)

## 1. Baseline (implemented — carried into L2)

Ten BytwX applications exist and are CI-green (audit doc 02): Calculator,
Text Editor, Terminal, System Monitor, Files, Settings, Screenshot,
Archive Manager, Software Center, Media Controls. Architecture rules hold:
one executable per app, QML UI on Design-System only, platform access via
`org.bytwx.*` clients, no resident daemons.

## 2. L2 application work

| Work | Detail | Requirements |
|---|---|---|
| Qt 6.10 migration | Rebuild all apps on Ubuntu 26.04 toolchain; fix deprecations | APP-001 |
| Daemon parity | Apps' platform features re-verified against Ubuntu services (NetworkManager/PipeWire/UDisks2 real systems) | APP-001 |
| Settings completion | Full page set (SET-001): network editing, BT pairing UI, display modes/scaling (compositor bridge), users (AccountsService), updates (PackageKit) | SET-001 |
| Files completion | Split view, preview, network locations (GVfs), mount UI | FILES-001 |
| Default apps | MIME defaults UI + portal honoring | APP-002 |
| A11y pass | Accessible names/roles audit per app (A11Y-002) | A11Y-002 |
| i18n scaffolding | Extract strings (qsTr), translation infrastructure (L10N runtime later) | MAINT |

## 3. Third-party applications

BytwX ships its suite + integrates the Ubuntu archive for everything else
(Firefox, LibreOffice via installer/Software Center). No app store
replacement in L2 (PackageKit client is the installer). Sandboxed apps
(Flatpak/Snap) — Snap is Ubuntu default; **decision**: support .deb via
PackageKit in L2; Flatpak/Snap integration = P2 with portal wiring
(needs product decision — recorded as open item, not assumed).

## 4. Application platform services (provided to apps)

| Service | Mechanism |
|---|---|
| Notifications | org.freedesktop.Notifications (shell server) |
| Settings state | org.bytwx.Settings.v1 |
| File dialogs | xdg-desktop-portal |
| Screenshots | portal (Wayland-correct) replacing L1 QScreen grab |
| Secrets | org.freedesktop.secrets |
| Background/autostart | XDG autostart (systemd user units pattern) |

## 5. Non-goals for L2 apps

- No app store/curated marketplace UI.
- No proprietary codecs enablement logic (legal — user enables Ubuntu
  restricted extras).
- No per-app sandbox policy engine beyond portals (documented; L5+).
