# 24 — Requirement Traceability Matrix

Requirement → Feature module → Architecture component → API/IPC → Test →
Roadmap phase. (Subset shown for P0; full matrix maintained alongside the
requirements table — every P0 row exists here.)

| Requirement | Module | Component | API/IPC | Test | Phase |
|---|---|---|---|---|---|
| SHELL-001 | M1 Desktop Shell | bytwx-shell + labwc | wlr-layer-shell | Wayland integration + ISO E2E | P2 |
| SHELL-002 | M1 Panel | panel QML | daemons (existing) | UI tests + ISO E2E | P2 |
| WM-001 | M2 WM | ToplevelManager (existing) | wlr-foreign-toplevel | toplevel unit tests + Wayland integration | P0/3 |
| WM-002 | M2 Taskbar | taskbar QML (existing) | BxToplevels model | UI test | P3 |
| WM-003 | M2 Switcher | switcher QML (existing) | D-Bus ShellService | UI test | P3 |
| WM-004 | M2 Overview | OverviewPanel (existing) | BxToplevels model | overview tests (existing) | P3 |
| WM-005 | M2 Workspaces | compositor IPC bridge | labwc IPC / ext-workspace | **prototype** then integration test | P3 (gated) |
| LNCH-001/002 | M3 Launcher | AppIndex+Search (existing) | XDG + local walk | unit + UI | P3 |
| NOTIF-001 | M5 Notifications | NotificationServer (existing) | org.freedesktop.Notifications | UI + manual notify-send | P3 |
| QS-001 | M6 Quick Settings | QuickSettings (existing) | org.bytwx.Network/Audio/Display/Power | integration (daemons) | P4 |
| SET-001 | M7 Settings | Settings app (existing) | org.bytwx.* v1 + AccountsService + PackageKit | integration | P4 |
| FILES-001 | M8 Files | FileModel (existing) | org.bytwx.Storage.v1 | unit + integration | P4 |
| DISP-001 | M9 Display | display daemon + compositor | org.bytwx.Display.v2 (proposed) + compositor IPC | integration + manual multi-monitor | P4 |
| SESS-001/002 | M10 Session | power/session daemon + DM | logind + Polkit | integration + manual | P4 |
| SEC-001 | M11 Security | bytwx-polkit (existing) | Polkit CheckAuthorization | polkit coverage test | P5 |
| POWER-001 | M12 Power | power daemon (existing) | org.bytwx.Power.v1 + power-profiles-daemon | integration | P4 |
| PERS-001 | M13 Personalization | Theme (existing) | org.bytwx.Settings theme.* | runtime tests (existing) | P1 |
| APP-001 | M14 Apps | 10 apps (existing) | org.bytwx.* + Qt 6.10 | app tests + launch budget | P6 |
| COMPAT-001 | — | BytwX-Linux | — | CI on Ubuntu 26.04 (existing pattern) | P0 |
| PERF-001..005 | — | shell+daemons | — | KVM nightly (doc 18/20) | P7 |
| NFR-003 | — | daemons+clients | D-Bus reconnect | fault-injection test (existing) | P0 |

Coverage statement: all P0 requirements map to at least one test and one
phase. P1/P2 rows are tracked in the full requirements table with the same
columns.
