# 07 — Design System Architecture (L2)

The BytwX Design System is **already implemented** in BytwX-Design-System
v0.1.1 (audit: tokens, 5 QML modules, 54 icons, theme engine, gallery, CI
with runtime tests). L2 work is: verify on Ubuntu 26.04 / Qt 6.10, extend
with L2-specific tokens/components, and integrate with the compositor for
environment-driven effects.

## 1. Carry-over (implemented, CI-verified)

| Area | Contents |
|---|---|
| Tokens (`BytwX.Core`) | ~40 semantic color tokens (light/dark/high-contrast), spacing 4px scale, radius scale, type scale (Inter/JetBrains Mono bundled, Vietnamese-verified), motion durations |
| Theme engine | light/dark/system, 12 accent presets + custom hex with contrast gate, density, textScale 0.9–1.5, reducedMotion, highContrast |
| Primitives | Text, Icon (54 icons, currentColor), Divider, Surface (e0–e3) |
| Controls | Button(4 kinds), Switch, Checkbox, Radio, TextField, SearchField, Slider, Dropdown, Tab, Card, Group, Dialog, Menu, Popover, Toast, Banner, Progress, Loading, OSD |
| Layout | Sidebar, NavigationBar |
| Quality gates | WCAG contrast tests, Vietnamese diacritics test set, qmllint baseline, gallery (9 pages) |

## 2. L2 extensions (new)

| Extension | Spec | Trigger |
|---|---|---|
| Layer-shell layout tokens | Panel/overlay margins relative to exclusive zones | SHELL-001 |
| Compositor-capability tokens | `Theme.compositor: {blur: bool, roundedCorners: bool, shadows: bool}` — effects render only when compositor reports support | PERS-002, honest scope |
| Weather card tokens/imagery | Card + icon set for conditions | HOME-001 (opt-in) |
| Media widget tokens | Album art frame, progress styling | Media integration |
| Onboarding/first-boot styles | Wizard page pattern, progress steps | L3 preview (design now) |
| Additional icons | ~20 planned: vpn, mic, mic-off, night-light, airplane, weather set, workspace, snap-template | M6/M9 |

## 3. Qt 6.10 compatibility verification (Phase 0 gate)

- [ ] All QML modules compile under Qt 6.10.2 (deprecation warnings triaged).
- [ ] Gallery renders identically on 6.7 (reference) vs 6.10 screenshots.
- [ ] Font rendering (Inter variable) verified with Qt 6.10 font stack.
- [ ] Runtime tests (contrast/theme/motion) pass on 6.10.

## 4. Versioning

Design System ships `v0.2.0` for L2: MAJOR 0 (pre-1.0), MINOR bump for the
new tokens/components. Components consumed by Desktop/Applications via
pinned tags — unchanged policy.
