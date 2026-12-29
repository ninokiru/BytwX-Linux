# 08 — System Architecture (L2)

## 1. Runtime stack on Ubuntu 26.04

```text
┌──────────────────────────────────────────────────────────────┐
│ Session (Wayland, labwc compositor — ADR-007)                │
│   bytwx-shell (Qt6/QML): panel/launcher/overview/QS/notif    │
│   bytwx applications (Qt6/QML)                               │
├──────────────────────────────────────────────────────────────┤
│ Session services (systemd user units, graphical-session)     │
│   org.bytwx.{Settings,Events,SysInfo,Power,Display,Network,  │
│              Bluetooth,Storage,Audio} (Rust + zbus)          │
├──────────────────────────────────────────────────────────────┤
│ Desktop infrastructure (Ubuntu 26.04, main/universe)         │
│   NetworkManager · PipeWire+WirePlumber · Polkit · UDisks2   │
│   UPower · power-profiles-daemon · AccountsService · BlueZ   │
│   xdg-desktop-portal(+gtk/… backends) · dbus-broker          │
├──────────────────────────────────────────────────────────────┤
│ Ubuntu 26.04 LTS base (kernel 7.0, systemd 259)              │
└──────────────────────────────────────────────────────────────┘
```

## 2. Component responsibilities

| Component | Responsibility | Does NOT do |
|---|---|---|
| labwc | Compositor: surfaces, workspaces, tiling/keyboard, outputs | BytwX business logic; UI |
| bytwx-shell | All user-facing UI; clients of protocols + daemons | Compositor functions; privileged ops |
| Platform daemons | System state + actions over standard Linux services | UI; long-lived GUI state |
| Portals | Sandboxed-app access (files, screenshots, settings) | — |
| GDM/SDDM (ADR-009) | DM authentication, session spawn | — |

## 3. Key architectural decisions (details in ADRs)

| Decision | Choice | ADR |
|---|---|---|
| Base OS | Ubuntu 26.04 LTS | 001 |
| Compositor | labwc (prototype gate before lock) | 007 |
| Session | Wayland-only for BytwX surfaces; XWayland for apps | 008 |
| Display manager | GDM3 (present, Wayland-native) — validated in prototype | 009 |
| IPC | D-Bus (session) + wlr Wayland protocols (compositor plane) | 006 |
| Services | systemd user units under graphical-session.target | 005 |

## 4. Data & control flow invariants

1. UI never talks to system services directly — only via BytwX daemons
   (exception: portals, which are UI-plane by design).
2. Compositor plane (windows/workspaces/outputs) is isolated behind
   `BxToplevels`/`BxOutputs` backend interfaces — labwc replaceable.
3. All daemon state is event-pushed; UI caches + reconnects.
4. One privileged path: daemon → Polkit → system action, caller identity
   preserved.

## 5. Failure containment

- Shell crash → compositor survives → session recoverable (restart shell).
- Daemon crash → systemd restarts (Restart=on-failure); UI reconnects
  (verified pattern from L1 fault test).
- Compositor crash → session ends → DM respawn (standard behavior);
  document in user docs (honest limitation of labwc-first).
