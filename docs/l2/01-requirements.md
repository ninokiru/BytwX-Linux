# 01 — BytwX Desktop Product Requirements (L2)

Requirement ID format: `BYTWX-<AREA>-<NNN>`. Priorities: **P0** (release
blocking), **P1** (core experience), **P2** (later). Every requirement has a
test mapping in `24-requirement-traceability.md`. Modules reference
`05-feature-catalog.md`.

## Functional — Shell & Desktop

| ID | Name | Description | Purpose | Pri | Depends | Acceptance criteria | Module |
|---|---|---|---|---|---|---|---|
| BYTWX-SHELL-001 | Desktop session composition | Shell starts as part of a Wayland session (labwc + layer-shell surfaces) after DM login | Desktop is usable without manual window setup | P0 | ADR-007, 11-process | Login → desktop visible ≤ 10 s on reference HW; panel anchored via layer-shell; no visible WM chrome on shell surfaces | Desktop/shell |
| BYTWX-SHELL-002 | Panel with applets | Panel hosts launcher, pinned+running apps, tray, quick settings, notifications, clock | Single control surface | P0 | SHELL-001, WM-001 | All applets functional; panel position/height configurable; 60 Hz updates without frame drops | Desktop/panel |
| BYTWX-SHELL-003 | Desktop icons & wallpaper | Desktop shows icons from user Desktop dir; wallpaper per settings | Baseline desktop metaphor | P1 | SHELL-001 | Icons open on double-click; wallpaper persists across sessions | Desktop/workspace |
| BYTWX-SHELL-004 | Context menus | Desktop + icon context menus follow design-system Menu | Consistent interaction | P1 | DS-002 | Keyboard navigable; actions execute | Desktop/workspace |
| BYTWX-SHELL-005 | Widgets area | Pluggable card area (clock, calendar, system) in overview | Glanceable info | P2 | SHELL-001 | Widgets render live data from daemons; no telemetry | Desktop/widgets |

## Functional — Window Management

| ID | Name | Description | Purpose | Pri | Depends | Acceptance criteria | Module |
|---|---|---|---|---|---|---|---|
| BYTWX-WM-001 | Foreign-toplevel window state | All windows enumerated with title/app-id/state via wlr protocols | Single source of truth for taskbar/switcher/overview | P0 | ADR-007 | States update ≤ 100 ms after change (event-driven, no polling) | Desktop/wayland |
| BYTWX-WM-002 | Taskbar running apps | Running windows on taskbar with activate + state dots | Window control from panel | P0 | WM-001, SHELL-002 | Click activates; multiple windows per app supported | Desktop/taskbar |
| BYTWX-WM-003 | Alt+Tab switcher | Overlay with real windows, icons, commit-on-release | Fast switching | P0 | WM-001 | Commit ≤ 1.5 s after release; Esc cancels | Desktop/switcher |
| BYTWX-WM-004 | Overview | Grid of windows with filter (title/app-id), activate + close | Orientation & organization | P0 | WM-001 | Filter results ≤ 50 ms for 50 windows; proxy→source mapping correct | Desktop/overview |
| BYTWX-WM-005 | Workspaces | Virtual desktops with per-window membership, navigation | Spatial organization | P1 | ADR-007 capability | Switch ≤ 150 ms; membership survives app restart | Compositor + Desktop |
| BYTWX-WM-006 | Tiling & snap | Snap templates (halves/quarters), keyboard + drag | Layout without mouse precision | P1 | ADR-007 capability | Snap places window exactly; templates user-configurable | Compositor + Desktop |
| BYTWX-WM-007 | Multi-monitor | Per-output workspaces/panels, window placement memory | Multi-screen support | P1 | WM-001 | Hotplug keeps shell alive; geometry restores per output | Compositor + Desktop |

## Functional — Launcher & Search

| ID | Name | Description | Purpose | Pri | Depends | Acceptance criteria | Module |
|---|---|---|---|---|---|---|---|
| BYTWX-LNCH-001 | Launcher grid | Pinned + all apps from XDG index | Primary app entry | P0 | — | Apps launch; index refreshes on .desktop change | Desktop/launcher |
| BYTWX-LNCH-002 | Unified search | Apps > settings pages > files (local), progressive results | One search box | P0 | LNCH-001 | Results ≤ 100 ms for local providers; strictly local | Desktop/search |
| BYTWX-LNCH-003 | Favorites & recents | User pins, launch history persisted | Personalization | P1 | LNCH-001 | Persists across sessions; reorderable | Desktop/launcher |

## Functional — Home Center, Notifications, Quick Settings, Settings

| ID | Name | Description | Purpose | Pri | Depends | Acceptance criteria | Module |
|---|---|---|---|---|---|---|---|
| BYTWX-HOME-001 | Dashboard | Overview surface with system cards + widgets | Glanceable hub | P2 | SHELL-005, CORE-* | Cards show live daemon data; zero telemetry | Desktop/home |
| BYTWX-NOTIF-001 | FDO notification daemon | org.freedesktop.Notifications server with banners, history, actions | App notifications | P0 | SHELL-001 | notify-send round-trip; actions invoke; history persists | Desktop/notifications |
| BYTWX-NOTIF-002 | DND & focus modes | Do-not-disturb + focus scheduling | User control | P1 | NOTIF-001 | DND suppresses banners, keeps history | Desktop/notifications |
| BYTWX-QS-001 | Quick settings | Toggle grid + sliders bound to platform daemons | Fast control | P0 | CORE-NET/AUDIO/DISPLAY/POWER | Toggles perform real system actions; reconnect-safe | Desktop/quicksettings |
| BYTWX-SET-001 | Settings app | Pages for every daemon area + appearance + about | System configuration | P0 | CORE-*, DS-* | Every page deep-linkable; changes persist | Applications/settings |

## Functional — Files, Display & Input, Session, Power, Personalization

| ID | Name | Description | Purpose | Pri | Depends | Acceptance criteria | Module |
|---|---|---|---|---|---|---|---|
| BYTWX-FILES-001 | File manager | Browse/copy/move/rename/trash + mounts via UDisks2 | Core app | P0 | CORE-STORAGE | Operations real; trash works; mounts listed | Applications/files |
| BYTWX-DISP-001 | Display configuration | Modes, scaling (fractional), per-output | Correct rendering | P1 | ADR-007, CORE-DISPLAY | Modes apply via compositor; scaling per-monitor | Compositor + CORE |
| BYTWX-SESS-001 | Session lifecycle | Lock, logout, restart, shutdown via logind+Polkit | End-of-session control | P0 | CORE-POWER | Each action performs real logind call; confirm on unsaved state | Desktop/session |
| BYTWX-SESS-002 | Lock screen | Secure lock with auth | Privacy | P1 | SESS-001, ADR-009 | Blocks input; unlock restores session | Desktop/session |
| BYTWX-POWER-001 | Battery & profiles | Battery status/notifications + power profiles | Laptop support | P1 | CORE-POWER | Notifications at thresholds; profile switch real | CORE + Desktop |
| BYTWX-PERS-001 | Theme engine | Light/dark/system, accent presets, density, scaling | Branded look | P0 | DS-001 | Live-switch without restart; persists | DS/Core |
| BYTWX-PERS-002 | Dynamic accent & wallpaper integration | Accent extraction optional | Depth | P2 | PERS-001 | Fails gracefully when extraction unsupported | DS/Core |

## Functional — Applications

| ID | Name | Description | Purpose | Pri | Depends | Acceptance criteria | Module |
|---|---|---|---|---|---|---|---|
| BYTWX-APP-001 | App suite ships | 10 L1 apps packaged + updated to L2 stack | Ecosystem baseline | P0 | QT-001 | All launch on 6.10; daemon-wired features work | Applications/* |
| BYTWX-APP-002 | MIME/default apps | Default application management | Integration | P1 | APP-001 | Defaults persist; honored by portal | Applications + Desktop |

## Non-functional

| ID | Name | Requirement | Pri | Acceptance criteria | Module |
|---|---|---|---|---|---|
| BYTWX-NFR-001 | No root UI | GUI never runs as root; all privileged ops via Polkit | P0 | Static + runtime audit (SEC-001 test) | All |
| BYTWX-NFR-002 | Event-driven | No polling where events exist; idle CPU ≈ 0% | P0 | 10-min idle CPU < 1% on reference HW | Platform-Core |
| BYTWX-NFR-003 | Recovery | Daemon restart is transparent to UI | P0 | Kill any daemon → UI reconnects ≤ 5 s | Platform-Core + clients |
| BYTWX-NFR-004 | Reproducible build | ISO build from pinned tags, versions recorded | P1 | Rebuild within same tag produces same package set | BytwX-Linux |
| BYTWX-NFR-005 | Honesty | Feature status labels truthful (Implemented/…) | P0 | Docs match reality at every release | All docs |

## Performance

| ID | Target | Measurement | Pass criteria |
|---|---|---|---|
| BYTWX-PERF-001 | Session start (DM → desktop ready) | Timestamped journal from login | ≤ 10 s reference HW (QEMU TCG excluded) |
| BYTWX-PERF-002 | Shell RAM idle | smem RSS of shell processes after 5 min idle | ≤ 400 MB |
| BYTWX-PERF-003 | Animation frame budget | Frame timing under load | p95 < 8 ms at 60 Hz |
| BYTWX-PERF-004 | App launch (P0 apps) | Cold start wall time | ≤ 500 ms |
| BYTWX-PERF-005 | Input latency | Click → visual feedback | ≤ 50 ms |

Reference hardware profile: 8 GB RAM, 4-core, integrated GPU (design
constraint; not the official minimum). Full profiles in doc 18.

## Security (summary — full set in doc 16)

| ID | Requirement | Pri | Acceptance |
|---|---|---|---|
| BYTWX-SEC-001 | Privilege separation | P0 | No root GUI processes; Polkit for every privileged op; audit lines present |
| BYTWX-SEC-002 | Secret handling | P0 | No secrets on bus/logs/repos; keyring integration for user secrets |
| BYTWX-SEC-003 | Input validation at boundaries | P0 | Fuzz/validate daemon inputs; typed errors |
| BYTWX-SEC-004 | Update integrity | P1 | Signed APT repo; checksums verified |

## Accessibility (summary — full set in doc 17)

| ID | Requirement | Pri | Acceptance |
|---|---|---|---|
| BYTWX-A11Y-001 | Keyboard operability | P0 | All P0 surfaces fully keyboard-navigable |
| BYTWX-A11Y-002 | Screen reader | P0 | AT-SPI tree complete for P0 surfaces; Orca reads names/roles |
| BYTWX-A11Y-003 | Contrast & scaling | P0 | WCAG AA tokens; text scale 0.9–1.5 without clipping |
| BYTWX-A11Y-004 | Reduced motion | P1 | Honors setting globally |

## Compatibility & Reliability & Maintainability

| ID | Requirement | Pri | Acceptance |
|---|---|---|---|
| BYTWX-COMPAT-001 | Ubuntu 26.04 target | P0 | All tests green on 26.04 base |
| BYTWX-COMPAT-002 | GPU matrix | P1 | Intel/AMD required; NVIDIA documented per release |
| BYTWX-REL-001 | Crash isolation | P0 | Shell restart does not lose daemons; app crash does not kill session |
| BYTWX-REL-002 | Long-run stability | P1 | 24 h idle+use soak without memory growth > 10% |
| BYTWX-MAINT-001 | Doc/code parity | P0 | Status labels verified each release |
