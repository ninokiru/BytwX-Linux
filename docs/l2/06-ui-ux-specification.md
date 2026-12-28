# 06 — UI/UX Specification (L2)

The interaction specification is inherited from the program's Phase-1 UX
research (`../Phase-1/M1.1–M1.5`) and the implemented BytwX Design System
(`../Phase-2/M2.1–M2.11`). This document defines L2-specific UX deltas and
the surfaces that change with the compositor integration. Everything not
listed here carries over unchanged.

## 1. New/changed surfaces in L2

| Surface | UX spec |
|---|---|
| **Login screen** (DM) | Branded, minimal: avatar, password field, session selector (BytwX default), power actions. Keyboard-first. No ads/news — privacy rule. |
| **Lock screen** | Wallpaper blur + clock; password; Esc→password focus. Failed-attempt delay after 5 tries. |
| **Layer-shell panel** | Same content as L1 panel; now docked by compositor (exclusive zone). Per-monitor: primary full, others minimal (setting). |
| **Overview** | Carries over; adds workspace strip **only when workspace data source exists** (honest scope rule). |
| **Home Center** | Dashboard cards (system, calendar, clock); smart capsule = compact pill in panel showing live status; expand → dashboard. Weather card hidden until user enables a provider (privacy). |
| **Quick Settings** | Adds Microphone, VPN, Night Light, Airplane tiles — each present only when the backing daemon/capability exists (no fake tiles). |
| **Settings** | Full page set per requirement SET-001; every page deep-linkable (`bytwx-settings://<page>`). |
| **Window snapping UI** | Drag-to-edge zone highlights (compositor-driven) + template picker on maximize-button hover. |
| **First-boot wizard** (L3 preview) | Locale/keyboard/timezone/user — designed now, built in L3. |

## 2. Interaction standards carried over (binding)

- Esc closes topmost layer; focus-loss dismisses floaters (`M1.5 §1`).
- Keyboard: Meta=launcher, Meta+arrows=snap, Alt+Tab=switcher,
  Meta+Ctrl+arrows=workspaces, Print=screenshot, Meta+L=lock (`M1.5 §5`).
- Motion: 100–250 ms, one easing family, reduced-motion honored (`M2.8`).
- Copy tone: terse, factual, no marketing language (user requirement —
  enforced in review).

## 3. Density, scaling, multi-monitor

- Compact 32 px default; comfortable 40 px (`M2.4`).
- Fractional scaling: compositor protocol-driven (fractional-scale-v1);
  per-monitor setting in Display page; text scaling separate (0.9–1.5).
- Reference: 1080p@1× and 1440p@1.25× must both pass layout tests
  (gallery breakpoints).

## 4. UX acceptance gates

1. Every new surface ships in the gallery (M2.11 rule) before shell
   integration.
2. Keyboard-only walkthrough per surface recorded in test notes.
3. Copy review: no placeholder text, no marketing tone, English v1.
