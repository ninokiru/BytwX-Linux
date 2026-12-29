# 05 — Feature Catalog (L2)

Module map for the BytwX Desktop on Ubuntu 26.04. Each module lists its
feature set, source repository, implementation status (carried from the
program audit) and the requirements it serves (IDs from `01-requirements.md`).

## M1 — Desktop Shell (`BytwX-Desktop`, Qt6/QML + C++)

| Feature | Status at L1 | L2 delta | Requirements |
|---|---|---|---|
| Session composition (shell in Wayland session, layer-shell panel/overlays) | Missing (regular windows) | **New**: layer-shell integration via labwc session | SHELL-001 |
| Panel (launcher, pins, running apps, tray, QS, notifications, clock) | Implemented (regular window) | Port to layer-shell layer; per-output instances | SHELL-002 |
| Desktop icons + wallpaper | Implemented | Carry over | SHELL-003 |
| Context menus | Implemented | Carry over | SHELL-004 |
| Widgets area | Missing | **New** | SHELL-005, HOME-001 |

## M2 — Window Management (`BytwX-Desktop` + compositor)

| Feature | Status at L1 | L2 delta | Requirements |
|---|---|---|---|
| Foreign-toplevel state client | Implemented (wlr v3, Qt Wayland) | Re-verify on labwc 0.9.3/Ubuntu build | WM-001 |
| Taskbar running apps | Implemented | Carry over | WM-002 |
| Alt+Tab switcher | Implemented (D-Bus triggered) | Carry over; keep commit-on-release | WM-003 |
| Overview | Implemented (filter/activate/close) | Carry over | WM-004 |
| Workspaces | Missing (no data source) | **New** — labwc IPC or ext protocol | WM-005 |
| Tiling/snap | labwc config only (keyboard) | **New** — drag + templates UI | WM-006 |
| Multi-monitor | Partial (panel per settings; no per-output truth) | **New** — output events from compositor | WM-007 |

## M3 — Launcher & Search (`BytwX-Desktop`)

Launcher (grid/tabs/favorites/recents/keyboard) — **Implemented**, carry over.
Unified search (apps/settings/files) — **Implemented**; L2 adds search
indexing decision (Tracker vs shallow walk — P2) and command runner.
→ LNCH-001/002/003.

## M4 — Home Center (`BytwX-Desktop`) — **New in L2**

Dashboard, smart capsule (compact system pill), widgets (clock/calendar/
weather opt-in/system), quick actions, activity overview. → HOME-001,
SHELL-005. All data from platform daemons; weather requires explicit user
opt-in (privacy doc).

## M5 — Notification Center (`BytwX-Desktop` C++ FDO server)

Daemon/history/grouping/actions — **Implemented**. L2 adds DND+focus
scheduler (P1), per-app notification permissions (portal-integrated).
→ NOTIF-001/002.

## M6 — Quick Settings (`BytwX-Desktop` + Platform-Core)

Wi-Fi/BT/audio/brightness/battery/power — **Implemented** (daemon-wired).
L2 adds microphone, VPN, airplane, night light via new daemon capabilities

+ compositor night-light. → QS-001.

## M7 — System Settings app (`BytwX-Applications`)

Settings shell with daemon-wired pages — **Implemented (subset)**. L2
completes the full page set (network full editing, BT pairing UI, display
modes via compositor, users via AccountsService, updates via PackageKit).
→ SET-001.

## M8 — File Manager (`BytwX-Applications`)

Browsing/operations/trash — **Implemented**. L2 adds split view, preview,
network locations (GVfs), mount UI via UDisks2 daemon. → FILES-001.

## M9 — Display & Input (compositor + CORE + Settings)

Multi-monitor, HiDPI, fractional scaling, color management, input methods —
**New in L2**, split across compositor (modes/scaling) and CORE (persisted
config). → DISP-001.

## M10 — Session & Login (DM + Desktop + CORE)

Display manager integration, login screen, lock screen, session actions —
**New in L2** (L1 has session actions via logind only). → SESS-001/002.

## M11 — Privacy & Security (`Platform-Core` + Desktop)

Polkit flows, secrets (Secret Service/keyring), permissions model,
telemetry = none by default. → SEC-001..004.

## M12 — Power (`Platform-Core` power daemon — implemented)

Battery/profiles/lid — **Implemented (daemon)**. L2 adds notifications UI +
suspend/hibernate flows with Polkit. → POWER-001, SESS-001.

## M13 — Personalization (Design-System — implemented)

Theme engine, accents, density, scaling — **Implemented**. L2 adds dynamic
accent extraction (optional), transparency/blur tokens (compositor
capability-gated), desktop layout customization. → PERS-001/002.

## M14 — Application Integration

MIME defaults, portal integration — partial (PackageKit client exists).
L2 completes default-apps UI + portal policy wiring. → APP-001/002.

## Module → repo mapping

| Module | Repository |
|---|---|
| M1, M2, M3, M5, M6 | BytwX-Desktop |
| M4, M9 (UI parts) | BytwX-Desktop (+ BytwX-Design-System components) |
| M7, M8, M14 | BytwX-Applications |
| M10, M11, M12, M13, M9 (backend) | BytwX-Platform-Core / BytwX-Design-System / BytwX-Linux |
