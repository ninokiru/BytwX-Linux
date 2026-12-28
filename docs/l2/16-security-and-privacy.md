# 16 — Security & Privacy Architecture (L2)

Inherits the program security standard (SECURITY.md + `SECURITY.md` rules in
agent.md) and the implemented Platform-Core patterns. This document maps
them onto Ubuntu 26.04 and the L2 desktop, and defines what is new.

## 1. Threat model (top-level)

| Asset | Threat | Boundary | Control |
|---|---|---|---|
| User data | Compromise via malicious app | App ↔ system services | Portals + permissions + least privilege |
| Session integrity | Unauthorized privilege escalation | GUI ↔ root | Polkit; no root GUI (NFR-001) |
| Credentials | Theft from storage/logs | keyring ↔ everything | Secret Service; never on bus/logs |
| System services | Malformed IPC | callers ↔ daemons | Input validation, typed errors, Polkit identity |
| Updates | Tampered packages | repo ↔ system | Signed APT repo (SEC-004), checksums |
| compositor/session | Keylogging/screen capture by apps | Wayland security | Wayland isolation; capture via portal permission only |

## 2. Trust boundaries & mechanisms

1. **GUI ↔ system**: QML cannot shell out or touch D-Bus system services;
   only typed wrappers (enforced by architecture + review).
2. **Callers ↔ daemons**: daemons resolve caller identity from the D-Bus
   message header (implemented) and check Polkit before privileged actions
   (implemented in Storage; extended to all privileged ops in L2).
3. **Users ↔ root**: daemons run as the session user; system services
   (NM/UDisks2/Polkit) do the privileged part; GUI never elevates itself.
4. **Compositor plane**: Wayland protocol isolation — apps cannot read other
   windows' input/content; screen capture only via portal with user consent
   (screenshot portal replaces L1 QScreen grab in L2 — SEC improvement).

## 3. Privileged operation catalogue (Polkit actions)

`org.bytwx.Storage.Mount/Unmount` (implemented) ·
`org.bytwx.Session.PowerManagement` (implemented via logind) ·
`org.bytwx.Users.Administer` (AccountsService, L2) ·
`org.bytwx.Network.System` (system-wide connections, L2) ·
package install/remove via PackageKit's own Polkit actions.
Every action: caller-subject check, typed denial, audit journal line.

## 4. Secrets

- User secrets via **Secret Service** (gnome-keyring default on Ubuntu;
  ADR-013: keep gnome-keyring, integrate via libsecret) — no custom store.
- BytwX does not put credentials in `org.bytwx.Settings` (enforced).
- Wi-Fi/VPN passwords stay in NetworkManager agent storage.

## 5. Privacy architecture

| Control | Design |
|---|---|
| Telemetry | **None.** No network telemetry endpoints exist in BytwX code (policy; CI grep gate added in L2) |
| App permissions | L2 v1: location/camera/mic handled by portals for sandboxed apps; native apps request via portal or explicit user settings entries (per-app toggles stored in org.bytwx.Settings) |
| Local data | All user data under XDG dirs; documented per component |
| Retention | Notification history capped (implemented); logs via journald with rotation |
| Consent | Network access for weather/widgets is explicit opt-in per feature |
| Privacy center | Settings page listing per-app permissions + data locations (P1) |

## 6. Secure configuration & verification (L2 additions)

- APT repo for BytwX components: GPG-signed (Release file), pinned priority;
  update integrity = apt signature + SHA256 (SEC-004).
- CI gates carried over: gitleaks, shellcheck, validation fail-closed.
- New L2 CI gates: Qt/Rust build with warnings-as-errors on 26.04; polkit
  action coverage test (every privileged code path names its action).

## 7. Crash isolation & auditing

- journald structured logs from daemons (existing tracing); security events
  tagged `bytwx::security` (implemented `bytwx-log::security_event`).
- Crash-only design: services restart via systemd; no privileged state
  cached in UI.
