# 04 — Reference Projects & Research

What BytwX studies from existing desktops — for interaction patterns and
integration techniques only. No code reuse, no design cloning (per program
rules). Each entry states what to study and what BytwX deliberately does
differently.

| Project | Study | BytwX difference |
|---|---|---|
| GNOME 50 (Ubuntu default) | Portal integration patterns, Mutter output management, accessibility via AT-SPI | BytwX replaces the shell entirely; keeps portals/stack |
| KDE Plasma 6.6 (KWin 6.6 in archive) | Layer-shell usage by Plasma panel; Qt6/QML shell architecture at scale | BytwX avoids Plasma libraries; shell is own QML on labwc |
| wlroots ecosystem (labwc, waybar, swayfx) | layer-shell surface roles, foreign-toplevel usage, IPC patterns (sway IPC for workspaces) | BytwX uses labwc as compositor (ADR-007); adopts wlr protocols, not wlroots-internal code |
| Windows 11 | Interaction reference set (Phase-1 docs M1.x) | No visual/code cloning; own design language |
| elementary OS | Pantheon "build a DE from GTK" lessons: scope discipline, service split | BytwX splits by language (Qt/Rust) not by GTK libs |
| regolith / preinstalled-switch patterns | Session entry + DM integration mechanics | — |

Key technical lessons already applied in the program (evidence): foreign-
toplevel client (from waybar/sway patterns), layer-shell necessity (Plasma
panel pattern), D-Bus interface versioning (freedesktop conventions).

Open research items for L2 Phase 0 (needs prototype):

1. labwc 0.9.3 (Ubuntu) vs 0.20.x (upstream) API/IPC differences.
2. Workspace data source on labwc (IPC socket vs ext-workspace protocol).
3. Fractional scaling behavior on labwc (wlroots fractional-scale protocol).
4. Qt 6.10 on labwc: subsurface/layer-shell client behavior.
