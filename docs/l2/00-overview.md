# BytwX L2 — Overview

Status: **Design complete — implementation not started.**
Audience: engineers starting L2 implementation. Every claim in this
documentation set is classified (Verified / Official / Analysis / Proposal /
Assumption / Unverified / Needs Prototype) — see `references.md` for the
classification legend and source bibliography.

## What L2 is

L2 turns the validated L1 live-ISO foundation into a **branded, bootable,
installable desktop distribution**: the BytwX Desktop Environment runs on top
of the base, the live session lands on the desktop, and the installer writes
a working installed system.

## Target platform — base change from L1

| Aspect | L1 (current) | L2 (target) |
|---|---|---|
| Base OS | Debian 13 (trixie) | **Ubuntu 26.04 LTS "Resolute Raccoon"** (released 2026-04-23, LTS to 2031) |
| Kernel | Linux 6.12 (trixie) | Linux 7.0.0 (generic 7.0.0-56.56) |
| systemd | 257.x | 259.9 |
| Qt | not present | 6.10.2 (universe) |
| Rust | n/a | 1.93 (default; 1.91–1.93 available) |
| Compositor | n/a (console) | labwc 0.9.3 (universe) — per ADR-007, see `09-compositor-decision.md` |

The base switch is a deliberate user decision recorded in ADR-001. The
migration impact is analyzed in `14-ubuntu-integration-and-migration.md`.

## Current state (evidence-based summary)

The BytwX program already ships **real, CI-validated assets** beyond this
repository (see `02-current-state-audit.md` for the full audit):

| Asset | Repo | State |
|---|---|---|
| Design System (tokens, 15+ QML components, theme engine, 54 icons, runtime UI tests) | BytwX-Design-System v0.1.1 | CI green |
| Desktop Shell (panel, launcher, overview, quick settings, notifications, SNI tray, foreign-toplevel client) | BytwX-Desktop | CI green; live-labwc checklist pending |
| Platform Core (10 Rust daemons + D-Bus interfaces + systemd units) | BytwX-Platform-Core v0.1.0 | CI green incl. integration tests |
| Applications (10 apps) | BytwX-Applications | CI green |
| Packaging (smoke test, installer, uninstall/restore, release automation) | BytwX-Desktop-Packaging | CI green |

L2 therefore **integrates and migrates existing assets** — it does not start
from zero. What L1 proves: a Debian live ISO builds, validates and boots
(QEMU BIOS+UEFI reached getty). What L1 does not prove: desktop boot, real
hardware, installer — those are exactly L2 scope.

## Document map

| Area | Documents |
|---|---|
| Foundation | `01-requirements.md`, `02-current-state-audit.md`, `03-ubuntu-26.04-research.md`, `04-research-and-references.md` |
| Product | `05-feature-catalog.md`, `06-ui-ux-specification.md`, `07-design-system.md` |
| Architecture | `08-system-architecture.md`, `09-compositor-decision.md`, `10-wayland-protocols.md`, `11-process-architecture.md`, `12-ipc-api-specification.md` |
| Integration | `13-linux-integration.md`, `14-ubuntu-integration-and-migration.md`, `15-application-architecture.md` |
| Quality | `16-security-and-privacy.md`, `17-accessibility.md`, `18-performance-and-reliability.md` |
| Execution | `19-repository-architecture.md`, `20-testing-and-ci.md`, `21-development-roadmap.md` |
| Governance | `22-risk-register.md`, `23-architecture-decision-records.md`, `24-requirement-traceability.md`, `25-readiness-assessment.md`, `references.md` |

## Hard rules for L2 implementation

1. No component runs as root; privileged operations go through Polkit.
2. Feature freeze discipline carries over: nothing ships without the
   validation gate that precedes it.
3. Compositor decision (ADR-007) requires a prototype gate before lock-in.
4. All BytwX component consumption is by pinned tags, never `main`.
5. The 8 GB reference machine is a design constraint, not a minimum spec.
