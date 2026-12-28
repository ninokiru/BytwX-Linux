# 12 — IPC & API Specification (L2)

The IPC architecture is **established and proven** (L1): D-Bus session bus
with versioned `org.bytwx.*` interfaces defined as XML in
BytwX-Platform-Core, generated/typed clients, event-push + reconnect.
This document specifies the **L2 deltas**; base rules live in
BytwX-Platform-Core `interfaces/*.xml` and the program docs (API.md, IPC.md).

## 1. Interface inventory (existing — carried into L2 unchanged)

| Interface | State | Consumers |
|---|---|---|
| org.bytwx.Settings.v1 | Implemented + integration-tested | Settings, shell (theme), apps |
| org.bytwx.Events.v1 | Implemented | Cross-service events |
| org.bytwx.SysInfo.v1 | Implemented (CPU usage, thermals) | System Monitor, About |
| org.bytwx.Power.v1 | Implemented (battery, profiles, lid, logind actions) | Quick settings, Settings, session |
| org.bytwx.Display.v1 | Implemented (backlight, DRM modes read-only) | Quick settings, Settings |
| org.bytwx.Network.v1 | Implemented (devices, scan, connect) | Quick settings, Settings |
| org.bytwx.Bluetooth.v1 | Implemented (adapter, devices) | Quick settings, Settings |
| org.bytwx.Storage.v1 | Implemented (mounts, Polkit-gated mount/unmount) | Files, Settings |
| org.bytwx.Audio.v1 | Implemented (pactl interim) | Quick settings, media |

## 2. L2 interface deltas

| Change | Type | Reason |
|---|---|---|
| `org.bytwx.Display.v2` (proposed) | New version | Add mode setting + scaling via compositor bridge (needs compositor IPC — ADR-007 prototype); v1 stays for backlight |
| `org.bytwx.Power.v1` +MicCapture | Minor addition | Quick settings microphone tile (PipeWire via pactl interim; native later) |
| `org.bytwx.Network.v1` +VPN methods | Minor addition | Quick settings VPN tile (NM VPN connections) |
| `org.bytwx.Session.v1` (new daemon or extend Power) | New | Lock/logout/user-switch (logind) beyond power actions |
| `org.bytwx.Notifications.v1` (internal) | New | DND/focus/permissions state shared between shell surfaces (in-shell today; daemonize only if multi-process need appears — avoid unnecessary service [rule]) |

## 3. API rules (binding, carried over)

1. Breaking change ⇒ new `vN+1` interface beside `vN`; deprecate before
   removal (API.md rules).
2. Errors are typed `org.bytwx.<Service>.Error.<Reason>` — never silent.
3. Long operations return a `Job` object with status + Completed signal.
4. No secrets on the bus (SEC-002).
5. XML in `interfaces/` is the single source of truth; clients are
   generated; XML change without regenerated consumers must not merge.

## 4. Non-D-Bus planes

| Plane | Mechanism | Consumers |
|---|---|---|
| Compositor | Wayland protocols (doc 10): foreign-toplevel, layer-shell, (+workspaces TBD) | Shell backend interfaces |
| Portals | xdg-desktop-portal D-Bus APIs | Apps (file dialogs, screenshots), Settings (color-scheme) |
| Secrets | org.freedesktop.secrets (keyring) | Apps via libsecret; daemon wrapper only if needed |

## 5. API governance

- Every interface change ships with: XML diff + regenerated bindings +
  integration test + consumer update in the same coordinated effort.
- Interface docs (this file + XML comments) state stability:
  stable/experimental/planned.
