# 09 — Compositor Research & Decision (L2)

Supersedes context from the L1-era decision (labwc-first, documented in the
BytwX program) and re-evaluates **on the Ubuntu 26.04 target** with verified
package availability.

## 1. Candidates (all present in Ubuntu 26.04 archive [V])

| Candidate | Package | Version | Type |
|---|---|---|---|
| **labwc** | labwc (universe) | 0.9.3 (0.20.x in 26.10) | wlroots stacking compositor, wlroots-raster IPC/config |
| **KWin (KDE)** | kwin (universe) | 6.6.4 | Full-featured Wayland compositor, Plasma libraries |
| **Mutter (GNOME)** | mutter (main) | GNOME 50 stack | GNOME compositor |
| **Qt Wayland Compositor** | qt6-wayland (module) | 6.10.2 | Framework to build own compositor in Qt |
| **Smithay** | (Rust crates) | n/a | Rust compositor library — build own |
| **Hyprland** | (not in Ubuntu main; third-party) | — | wlroots-based dynamic tiling |

## 2. Requirements from BytwX

Must provide: wlr-foreign-toplevel (windows), layer-shell (panel/overlays),
workspaces, fractional scaling, outputs management; integrate with Qt6/QML
shell; XWayland; Intel/AMD (+NVIDIA) GPUs.

## 3. Weighted comparison (1–5 per criterion; weights sum 100)

Weights: Qt integration 15 · Wayland protocols 15 · WM features 12 ·
Architecture control 10 · Animation 8 · Multi-monitor 8 · HiDPI 7 ·
XWayland 5 · GPU 5 · Security 5 · Stability 5 · Performance 3 ·
Maintenance 2 · Dev effort 0 (tracked separately as cost).

| Criterion (weight) | labwc | KWin | Mutter | QtWayland own | Smithay own |
|---|---|---|---|---|---|
| Qt integration (15) | 4 (shell=client) | 4 (Qt-based, but Plasma API pull) | 2 (C, GLib) | 5 | 3 |
| Wayland protocols (15) | 4 (wlr set + ext) | 5 ( richest) | 4 (upstream-only) | 3 (self-implement) | 3 |
| WM features (12) | 3 (stacking+config; no built-in overview) | 5 | 4 | 2 | 2 |
| Architecture control (10) | 4 (config + IPC) | 3 (scripting, plugin C++) | 2 | 5 | 5 |
| Animation (8) | 2 | 5 | 4 | 3 | 2 |
| Multi-monitor (8) | 4 | 5 | 5 | 3 | 3 |
| HiDPI (7) | 3 (fractional via wlroots) | 5 | 5 | 3 | 3 |
| XWayland (5) | 5 (wlroots) | 5 | 5 | 3 | 3 |
| GPU (5) | 4 | 5 | 5 | 4 | 3 |
| Security (5) | 4 (small surface) | 3 (large) | 4 | 4 | 4 |
| Stability (5) | 4 | 5 | 5 | 2 | 2 |
| Performance (3) | 5 | 4 | 4 | 4 | 4 |
| Maintenance (2) | 4 | 3 | 2 | 1 | 2 |
| **Weighted total (max 500)** | **373** | **448** | **381** | **342** | **301** |

Scores are **[A] technical analysis** by the author (not benchmarks).

**Reading the totals honestly:** KWin scores highest on raw weighted
features/stability; labwc is selected anyway because the decision optimizes
for program goals beyond the score: independence from desktop-stack
gravity (a KWin session drags Plasma-adjacent machinery), continuity with
the already-proven wlr-foreign-toplevel investment, and a small auditable
surface — trade-offs explicitly accepted and reversible via the backend
boundary (fallback documented below). [A]

## 4. Trade-off analysis

- **KWin wins on features/stability** but pulls Plasma dependency gravity:
  BytwX shell would run beside KDE session machinery; licensing/API churn of
  Plasma 6 versions; heavier base [A].
- **labwc wins on independence + small surface + wlroots protocol set** the
  program already implemented against (foreign-toplevel client is proven in
  CI); gives up built-in overview/animations (BytwX builds those as QML
  surfaces — already prototyped) and relies on wlroots fractional-scale.
- **Mutter**: GNOME-coupled; worst Qt integration; rejected [A].
- **Own compositor (Qt/Smithay)**: maximum control, highest effort/risk;
  deferred behind replaceable-backend boundary [A].

## 5. Decision (ADR-007, status: **Accepted — prototype confirmed**)

**Primary: labwc** (Ubuntu package, universe) — consistent with the
program's earlier signed-off direction, now anchored to a shipped Ubuntu
package. **Fallback: KWin** if the prototype gate fails (see §7).
**Long-term: own compositor** behind the backend boundary remains the
strategic direction.

What BytwX builds OUTSIDE the compositor: shell UI, overview, switcher,
quick settings, notifications, launcher (all QML layer-shell clients) —
proven by the L1 direct-kernel + foreign-toplevel work.
What REQUIRES compositor support: workspaces data, snap/tiling engine,
output mode/scaling changes, fractional scaling, animations server-side.

## 6. Protocol set required (see doc 10)

core (xdg-shell, wl_output), wlr-layer-shell, wlr-foreign-toplevel,
fractional-scale, viewporter, xdg-decoration, pointer-constraints (opt),
ext-workspace OR labwc IPC (workspaces — prototype decides).

## 7. Mandatory prototype gate before lock-in (L2 Phase 0)

1. labwc 0.9.3 (Ubuntu build) + bytwx-shell session: panel via layer-shell.
2. Foreign-toplevel: enumerate + activate real windows.
3. Workspaces: prove a data source (labwc IPC / ext-workspace) OR document
   the gap and defer WM-005.
4. Fractional scaling on 1.25× — text legibility + input mapping.
5. XWayland app (e.g., older Qt5 app) renders and tiles.
6. NVIDIA: document status; not a gate for Intel/AMD path.
Pass = ADR-007 → Accepted. Fail on items 1–2 → switch to KWin (fallback),
re-run the same gate.

## 8. Switching risk (labwc → KWin fallback)

Backend boundary (doc 08 §4) confines changes to: session entry, window
state client, workspace source, snap engine. Shell QML unaffected by design.
Estimated rework: 2–3 weeks [A].
