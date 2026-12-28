# 22 — Risk Register (L2)

Probability (P) and Impact (I): Low/Medium/High. Severity = P×I qualitative.
Review cadence: every phase exit.

| ID | Risk | P | I | Severity | Mitigation | Contingency | Owner |
|---|---|---|---|---|---|---|---|
| R-01 | labwc 0.9.3 (Ubuntu) lacks workspace/IPC data source | M | M | **M** | Prototype gate ADR-007 item 3 before WM-005 work | Defer WM-005 honestly; use single-workspace UX; track ext-workspace protocol | Desktop |
| R-02 | labwc 0.9.3→0.20.x upstream API churn | M | M | **M** | Pin Ubuntu package; backend boundary isolates changes | Carry own labwc build from upstream release if needed | Linux |
| R-03 | Fractional scaling broken on labwc/wlroots | M | M | **M** | Prototype item 4; integer scaling fallback documented | Ship 1×/2× only; text-scale compensates | Desktop |
| R-04 | Qt 6.10 regressions vs 6.7 baseline (QML behavior) | L | M | L→M | Phase 1 parity gate (gallery screenshots + tests) | Pin compile flags; targeted fixes | Design-System |
| R-05 | NVIDIA Wayland instability | M | H | **H** | Document per release; prototype NVIDIA test as non-gate | KWin fallback experiment (ADR-007); X11 app path via XWayland only | Linux |
| R-06 | Rust/zbus on Ubuntu 26.04 archive drift | L | L | L | Crates vendored via Cargo.lock; CI on 1.93 | Pin older toolchain (1.91 available) | Platform-Core |
| R-07 | D-Bus interface breaking needs (v1→v2) | M | M | **M** | Versioned interfaces (API.md); consumers updated in same PR | Dual-interface period | Platform-Core |
| R-08 | Ubuntu package unavailability for small deps | L | M | L→M | Preflight package checks (pattern exists) | Vendor static builds; adjust package list | Linux |
| R-09 | Cross-repo integration breaks (5 repos × pins) | M | M | **M** | Weekly integration build (existing); pinned tags policy | Bisect via integration artifacts | All |
| R-10 | Session crash (shell/compositor) | M | H | **H** | systemd restart (shell); compositor crash ends session — documented labwc limitation | KWin fallback evaluation; auto-relogin | Desktop |
| R-11 | Performance on 4 GB minimum profile | M | M | **M** | Budget instrumentation from Phase 5 (not post-hoc); event-driven architecture (existing) | Reduce effects; document minimums honestly | Desktop |
| R-12 | Security regression in new Polkit paths | L | H | **M** | Catalogue + coverage test (SEC); fail-closed helper (implemented) | Disable feature flag per action | Platform-Core |
| R-13 | Wayland protocol gaps (e.g., no capture protocol for screenshots) | M | M | **M** | Portal-based capture (xdg-desktop-portal) instead of compositor-specific | Keep portal-first design | Desktop |
| R-14 | Migration Debian→Ubuntu breaks live-build subtly | M | M | **M** | Phase 0 bring-up with full existing validation + boot smoke (pattern proven) | Keep Debian branch buildable during migration | Linux |
| R-15 | Long-term maintenance burden (own DE) | H | M | **H** | Scope discipline (feature freeze culture); single-owner repos; honest status labels | Reduce P2 scope per release | All |

Top 3 by severity: R-05 (NVIDIA), R-10 (session crash), R-15 (maintenance).
