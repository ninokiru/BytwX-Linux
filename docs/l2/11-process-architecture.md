# 11 — Process & Service Architecture (L2)

## 1. Process inventory (per session)

| Process | Type | Lifecycle | Runs as | Purpose |
|---|---|---|---|---|
| labwc | Wayland compositor | Session lifetime | user | Compositing, workspaces, tiling |
| bytwx-shell | Qt6/QML desktop shell | Session lifetime, auto-restart on crash (systemd unit) | user | All UI surfaces |
| bytwx-settingsd … bytwx-audiod (9 daemons) | Rust + zbus | systemd user units, Restart=on-failure | user | Platform services (existing) |
| pipewire / wireplumber / pipewire-pulse | Ubuntu services | socket-activated | user | Audio (used via audio daemon) |
| xdg-desktop-portal + backends | Ubuntu services | D-Bus activated | user | Sandboxed app access |
| gnome-keyring (or kwallet — ADR-013) | Secret service | session | user | Secrets |
| Xwayland | spawned by compositor | on demand | user | X11 apps |
| Apps (10 BytwX + third-party) | per-use | — | user | — |

No process runs as root inside the session (SEC-001). System-level: gdm3,
Polkit, NetworkManager, UDisks2, logind — standard Ubuntu services, never
replaced (rule: use, wrap, or replace only with documented reason).

## 2. Startup ordering (graphical-session.target)

```text
gdm3 → session (labwc via wayland-session entry)
     → graphical-session.target
        → bytwx-* daemons (9 units, existing, hardening applied)
        → bytwx-shell.service (After=daemons; Restart=on-failure)
        → xdg-desktop-portal (After=graphical-session)
```

Changes from L1: shell becomes a **systemd user unit** (crash recovery,
journal integration) instead of a raw process; daemons order
`Before=bytwx-shell` so first paint has data.

## 3. Crash & fault policy (REL-001, NFR-003)

| Fault | Response |
|---|---|
| Shell crash | systemd restarts (Restart=on-failure, StartLimitBurst); daemons unaffected; UI state re-read on start |
| Daemon crash | Restart=on-failure (existing); clients reconnect (proven L1 fault test) |
| Compositor crash | Session ends; gdm3 respawns login (documented labwc-first limitation) |
| D-Bus name loss | Clients' NameOwnerChanged handling (existing) |

## 4. Service additions vs L1

| Service | Reason |
|---|---|
| bytwx-shell.service (user unit) | Session-integrated lifecycle |
| bytwx-workspaced (optional, Phase depends on prototype) | Workspace source if labwc IPC needs a bridge |
| portal backend config (bytwx portal) | Settings/screenshot permission UX |

Everything else carries over unchanged — deliberate reuse.
