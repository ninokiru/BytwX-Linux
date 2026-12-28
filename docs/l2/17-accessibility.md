# 17 — Accessibility Architecture (L2)

A11y is a foundation requirement (A11Y-001..004), not a late add-on. The
Design-System already enforces: keyboard operability, focus visibility,
contrast (WCAG AA tested in CI), text scaling 0.9–1.5, reduced motion,
hit-area floors. L2 extends this to the full desktop on Ubuntu's
accessibility stack.

## 1. Stack on Ubuntu 26.04

| Piece | Role | BytwX integration |
|---|---|---|
| AT-SPI2 | Linux accessibility bus | Qt accessibility bridge exposes QML items automatically (QAccessible) |
| Orca (screen reader) | Reads AT-SPI | BytwX must expose complete name/role/state trees — no custom reader |
| systemd user session | AT-SPI bus activation | at-spi bus config in session (standard) |

## 2. Requirements → implementation mapping

| Requirement | Implementation | Verification |
|---|---|---|
| A11Y-001 keyboard | Focus chains in all QML surfaces; arrow/Enter/Escape contracts (implemented in Controls); no mouse-only paths | Keyboard-only walkthrough per surface (test script) |
| A11Y-002 screen reader | `Accessible.name/role/description` on every interactive item — **audit needed for custom-painted controls** (Canvas checkbox in early versions was replaced; verify final controls) | Gallery a11y inspector page + AT-SPI dump test (pyatspi in CI) |
| A11Y-003 contrast/scaling | Token-level tests (implemented); extend to new L2 components | CI contrast suite on Qt 6.10 |
| A11Y-004 reduced motion | Theme.reducedMotion (implemented) | Runtime test (implemented) |
| Live regions | Toast/Banner/OSD announce via QAccessible events | Manual + AT-SPI event test |

## 3. L2-specific a11y surfaces

- **Overview/switcher**: window cards expose "Activate <app> window"
  actions; focus order = visual order.
- **Panel applets**: each applet is one tab stop with an accessible name
  ("Quick settings", "Notifications, 3 unread", …).
- **Login/lock screens** (DM): GDM provides its own a11y menu (Orca,
  on-screen keyboard) — BytwX theme must not break it (checklist item).
- **Text scaling in panel**: 1.5× must not break panel layout (test at
  gallery breakpoints).

## 4. Known risks

- Custom Canvas-drawn elements must not be used for information-bearing
  graphics without accessible alternatives (design-system rule).
- labwc does not provide accessibility features itself — everything rides on
  client-side AT-SPI (fine for Qt apps; XWayland apps depend on the X11
  stack).
