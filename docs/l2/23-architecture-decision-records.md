# 23 — Architecture Decision Records (index)

Format per ADR: Context / Problem / Options / Decision / Rationale /
Advantages / Disadvantages / Risks / Consequences / Evidence / Status.
Statuses: Proposed · Accepted · Rejected · Superseded · Needs Validation.

| ADR | Title | Status | Doc |
|---|---|---|---|
| 001 | Ubuntu 26.04 LTS as base OS | **Accepted** (user decision) | 14 |
| 002 | Qt 6/QML as UI framework | **Accepted** (program decision; L2 evidence: 6.10.2 in archive [V]) | 03/07 |
| 003 | C++ native integration | **Accepted** (implemented pattern in Desktop/Applications) | 08 |
| 004 | Rust platform core | **Accepted** (implemented; 10 daemons, CI green) | 11 |
| 005 | Process architecture (3 service classes, systemd user units) | **Accepted** (implemented in L1) | 11 |
| 006 | IPC architecture (D-Bus session + versioned XML) | **Accepted** (implemented + tested) | 12 |
| 007 | Compositor selection (labwc primary, KWin fallback, own later) | **Accepted** (prototype confirmed — Phase 0 validation report) | 09 |
| 008 | Wayland protocol strategy (wlr set + ext; no private forks) | Proposed → pending ADR-007 | 10 |
| 009 | Display manager (GDM3) | **Needs Validation** (GDM+SDDM present [V]; prototype greeter/session integration) | 13 |
| 010 | Configuration management (org.bytwx.Settings v1 + XDG dirs) | **Accepted** (implemented) | 12 |
| 011 | Package & update management (APT repo + PackageKit client) | Proposed | 14/15 |
| 012 | Repository ownership (6 repos, single-owner boundaries) | **Accepted** (existing structure) | 19 |
| 013 | Secrets via gnome-keyring / Secret Service | **Needs Validation** (present on Ubuntu [V]; integration design pending) | 16 |
| 014 | Application integration (portals + FDO notifications + MIME) | Proposed | 15 |
| 015 | Testing architecture (5-level matrix + ISO E2E extension) | Proposed | 20 |

### ADR-007 (summary — full analysis in doc 09)

- **Context:** desktop requires a Wayland compositor; Ubuntu 26.04 offers
  labwc 0.9.3 / KWin 6.6.4 / Mutter (GNOME 50); own-compositor options
  exist but cost-heavy.
- **Decision:** labwc primary (consistent with program sign-off + Ubuntu
  package availability [V]); KWin fallback; own compositor long-term behind
  the backend boundary.
- **Status:** **Accepted** — prototype gate passed (Phase 0 validation
  report): labwc 0.9.3 on Ubuntu 26.04 hosts shell + app clients, protocols
  verified, stability window passed. Items 3 (multi-monitor/HiDPI) and
  input handling deferred to Phase 2/3 real-session tests.
- **Evidence:** labwc/KWin/Qt/Rust versions verified from the Ubuntu 26.04
  archive (doc 03); wlroots protocol behavior proven by L1 CI (foreign-
  toplevel + boot smoke); menu-blocking failure mode proven and mitigated
  (patch-bootloaders).

### ADR-001 (summary)

- **Context:** L1 built on Debian 13 (proven). User decision moves L2 to
  Ubuntu 26.04 LTS (support to 2031, toolchain freshness [V]).
- **Decision:** rebase the distribution layer on Ubuntu 26.04; components
  stay distro-agnostic.
- **Consequences:** migration plan doc 14 (M1–M8, 1–2 weeks [A]); Debian L1
  remains as historical tag v0.1.x; no Debian-only code carries forward.
