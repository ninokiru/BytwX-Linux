# 21 — Development Roadmap (L2)

Dependency-ordered. Every phase ends with its exit criteria — no phase
starts before its dependencies' criteria are met. Compositor-dependent work
is explicitly gated on the ADR-007 prototype.

## Phase 0 — Architecture & Technical Validation

**Objective:** de-risk the three unknowns before feature work.
**Scope:** Ubuntu bring-up (migration doc 14 items M1–M5); compositor
prototype gate (ADR-007 §7: labwc session, layer-shell panel,
foreign-toplevel on Ubuntu build, workspace data source probe, fractional
scaling, XWayland); Qt 6.10 + Rust 1.93 CI migration of all 5 repos.
**Deliverables:** green ISO on Ubuntu 26.04 (existing CI reused); prototype
report; ADR-007 → Accepted/Rejected; ADR-001 → Accepted.
**Dependencies:** none. **Exit:** ISO boots to live console on Ubuntu base;
prototype items 1–2 pass; docs updated.
**Tests:** existing suite + Wayland integration (new).
**Risks:** live-build/Ubuntu quirks (mitigated by preflight pattern).

## Phase 1 — Design System on L2 stack

**Objective:** Design-System green on Qt 6.10 + gallery parity.
**Scope:** doc 07 §3 checklist; new tokens (compositor capabilities, media,
onboarding, ~20 icons); gallery pages for new components.
**Exit:** all Design-System tests green on 26.04; gallery screenshots
parity-approved. **Depends:** Phase 0.

## Phase 2 — Desktop Foundation

**Objective:** shell as a real session component on labwc.
**Scope:** layer-shell panel/overlays (SHELL-001); shell systemd unit;
session entry + DM integration groundwork; outputs model (WM-007 part).
**Deliverables:** login → panel visible via GDM autologin test session.
**Exit:** SHELL-001 acceptance; no regressions in existing shell features.
**Depends:** Phase 0 (prototype), Phase 1.

## Phase 3 — Core Desktop Experience

**Objective:** complete the WM + launcher/search/notification features on
the new base.
**Scope:** WM-002..004 carry-over verification + WM-005 (workspaces —
gated on prototype item 3), WM-006 (snap UI), NOTIF-001/002 carry-over +
focus modes, LNCH-001..003, QS-001 (existing) + new tiles as daemons allow.
**Exit:** all P0 WM/launcher acceptance criteria; Alt+Tab/Overview with
real windows on labwc. **Depends:** Phase 2.

## Phase 4 — Settings & System Integration

**Objective:** full Settings + daemon completeness on Ubuntu.
**Scope:** SET-001 pages; VPN/Mic/Session IPC additions (doc 12 §2);
Files completion (FILES-001); AccountsService; PackageKit updates page.
**Exit:** every Settings page functional with real backends.
**Depends:** Phase 3.

## Phase 5 — Security, Privacy & Reliability

**Objective:** security hardening + reliability engineering pass.
**Scope:** SEC-001..003 audits + Polkit catalogue completion; portal
screenshot migration (replaces QScreen grab); privacy center; perf budgets
instrumentation (doc 18); ASAN/LSAN CI; 24 h soak rig.
**Exit:** SEC tests green; perf baselines recorded on reference HW.
**Depends:** Phase 4.

## Phase 6 — BytwX Applications

**Objective:** 10 apps verified/upgraded + default-apps + i18n scaffolding.
**Scope:** APP-001/002; per-app a11y audit. **Exit:** APP-001/002 criteria.
**Depends:** Phase 4 (daemon parity), Phase 1.

## Phase 7 — Performance & Compatibility

**Objective:** budgets met; GPU/driver matrix run.
**Scope:** PERF-001..005 on reference + minimum profiles; NVIDIA
documentation; compat matrix (COMPAT-001/002). **Exit:** budgets met or
documented deviations. **Depends:** Phase 5, 6.

## Phase 8 — ISO Integration & L2 Release

**Objective:** installable/branded L2 release.
**Scope:** release.yml on Ubuntu base (existing pipeline); Pre-Alpha →
Alpha per criteria (feature-complete P0 + boot tests + smoke); Beta (bug
fix + hardware matrix); RC (perf + a11y pass); Stable.
**Exit:** Alpha gate (program criteria) + L2-specific: installer-ready
handoff to L3. **Depends:** Phase 7.

## Milestones

| Milestone | Gate |
|---|---|
| Pre-Alpha | Phase 0–2 exit; boot to desktop on labwc (QEMU + one real machine) |
| Alpha | Phase 3–4 exit + P0 features + no critical bugs (program Alpha criteria) |
| Beta | Phase 5–6 exit; hardware matrix round 1 |
| RC | Phase 7 exit; perf + a11y + zero crashers |
| Stable | RC soak 2 weeks + update path verified |
