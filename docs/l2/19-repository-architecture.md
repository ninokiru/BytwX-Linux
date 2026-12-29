# 19 — Repository Architecture (L2)

## 1. Repository set (existing — no new repos for L2)

| Repository | L2 responsibility | Language |
|---|---|---|
| **BytwX-Linux** | Ubuntu 26.04 base, live-build, ISO, boot, session entry, package manifests, system integration, docs/l2 | shell/live-build |
| **BytwX-Desktop** | Shell + WM clients + overview/switcher + QS/notifications/search | Qt6/QML + C++ |
| **BytwX-Platform-Core** | Rust daemons, D-Bus interfaces (source of truth), units | Rust |
| **BytwX-Design-System** | Tokens, QML components, theme engine, icons, fonts | Qt6/QML |
| **BytwX-Applications** | 10-app suite | Qt6/QML + C++ |
| **BytwX-Desktop-Packaging** | Cross-repo integration build, installer, smoke/uninstall, release coordination | shell |

## 2. Ownership & boundaries (single-owner rule)

Each top-level directory in each repo has exactly one owning repo (no
shared source). Cross-cutting contracts live as **files**: D-Bus XML in
Platform-Core; Wayland protocol XMLs in BytwX-Desktop (`src/wayland/`);
bootloader/session assets in BytwX-Linux/Packaging.

## 3. Dependency direction (enforced)

```text
Applications ─┬─▶ Design-System (UI)
              └─▶ Platform-Core  (D-Bus clients)
Desktop ───────┴─ both + Wayland protocol clients (self-contained)
Linux ──────────▶ consumes all four via pinned tags (build/packaging only)
```

Reverse dependencies are rejected in review; the proven mechanism is pinned
tags + cross-repo integration build (existing weekly workflow).

## 4. Versioning & release coordination

- Per-repo SemVer tags; components consumed by **pinned tags only**.
- Ubuntu 26.04 adds a dimension: component releases declare
  `ubuntu-26.04` compatibility in release notes (doc 14 M8).
- Cross-repo CI: integration workflow (existing) gains an Ubuntu 26.04
  matrix job in L2 Phase 0.

## 5. Public API surfaces

| Surface | Owner | Stability rule |
|---|---|---|
| `org.bytwx.*` D-Bus XML | Platform-Core | versioned vN (API.md) |
| QML modules `BytwX.*` | Design-System | MAJOR-minor policy (implemented) |
| Wayland protocols consumed | BytwX-Desktop (private) | not public API |
| ISO artifact + manifest | BytwX-Linux | release-tagged |

## 6. Build systems

- BytwX-Linux: live-build (Debian/Ubuntu agnostic).
- Components: CMake + Ninja (C++/QML), Cargo (Rust) — unchanged.
- L2 toolchains: Qt 6.10.2 + Rust 1.93 from Ubuntu 26.04 archive [V].
