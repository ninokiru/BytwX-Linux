# 10 — Wayland Protocol Requirements (L2)

Protocols the BytwX shell consumes or requires from the compositor
(labwc/KWin per ADR-007). Status markers: [V] verified in our L1 CI /
[O] official protocol spec / [A] analysis / [U] unverified on target.

## 1. Required core

| Protocol | Purpose | Status |
|---|---|---|
| wl_compositor / wl_surface | Surfaces | [V] (L1 CI) |
| xdg_shell (xdg_wm_base) | App windows | [V] standard |
| wl_output + xdg_output | Outputs, geometry, names | [V] wl_output; xdg_output [O] |
| wp_viewporter + wp_fractional_scale_v1 | Fractional scaling | [O] spec; **[U] on labwc 0.9.3 — prototype** |
| xdg_decoration | Server-side decorations policy | [O]; labwc supports [A] |

## 2. Required for the BytwX shell

| Protocol | Purpose | Status |
|---|---|---|
| **wlr_layer_shell_v1** | Panel/overlays/OSD as exclusive-zone layers | [O]; **[V] designed, [U] runtime on labwc 0.9.3 — prototype item 1** |
| **wlr_foreign_toplevel_management_v1** | Window list/state/activate/close | [V] (L1 CI against wlroots-based compositor) |
| ext_foreign_toplevel_list_v1 | Future-proof toplevel identity | [O]; optional |

## 3. Required for WM features

| Protocol | Purpose | Status |
|---|---|---|
| ext-workspace-v1 (or labwc IPC) | Workspace enumeration + membership | [O] spec exists; **[U] labwc support — prototype item 3** |
| wlr_virtual_pointer/keyboard | Test automation input | [O]; optional |
| wp_pointer_constraints | App needs (games/design) | [O]; optional v1 |
| wp_presentation-time | Frame timing metrics for PERF-003 | [O]; optional |

## 4. XWayland

- Required for X11 applications: labwc/KWin both run XWayland [V by project
  docs/O]. BytwX requirement: XWayland windows MUST appear in
  foreign-toplevel data (app_id fallback to title — verified pattern).
- XWayland apps do not get fractional scaling — mitigations: scale via
  XSETTINGS-dpi propagation; documented limitation.

## 5. Strategy

1. Shell clients use Qt Wayland + generated protocol classes (proven in L1
   for foreign-toplevel).
2. No reliance on wlr-internal protocols beyond the two wlr-* listed (both
   widely implemented).
3. Any protocol missing on the chosen compositor = feature deferred
   honestly (documented in feature catalog), never faked.
4. Capability discovery at runtime: bind globals; features degrade with
   explicit `available` flags in the shell (pattern proven in L1).
