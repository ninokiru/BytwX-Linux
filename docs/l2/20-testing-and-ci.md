# 20 — Testing & CI/CD Architecture (L2)

## 1. Test matrix (levels × where they run)

| Level | Contents | CI? | Existing assets |
|---|---|---|---|
| Build tests | CMake/Ninja/Cargo compile, warnings-as-errors | ✅ per repo (existing) | 5 repos green |
| Static analysis | clippy, clang-format/tidy (add), qmllint (baseline→strict), gitleaks, shellcheck | ✅ (existing + additions) | L1 CI |
| Unit tests | Rust (cargo test), C++ (Qt Test), QML runtime (QtQuickTest) | ✅ | calculator/systemmonitor/toplevel/overview/design-system suites |
| D-Bus integration | real session bus (dbus-run-session), daemon lifecycle + fault injection | ✅ (existing, Platform-Core) | settings daemon tests |
| Wayland integration | headless labwc/weston + shell: toplevel lifecycle, layer-shell presence | ✅ **new in L2 Phase 0** (weston headless first; labwc image) | foreign-toplevel tests exist (state logic) |
| Service integration | Ubuntu services on 26.04 (NM/PipeWire/UDisks2 real systems or mocks at daemon boundary) | Partial — mocks in CI, real on test VM | daemons exist |
| ISO E2E | Build → structure validation → **QEMU boot → live session → autologin shell → core interaction** (existing direct-kernel gate extended: after `bytwx@bytwx`, run scripted commands via serial: `whoami` → expect `bytwx`, `systemctl --user is-active` daemons) | ✅ extend existing | L1 boot smoke |
| Desktop E2E | Compositor-driven UI interaction (Wayland virtual pointer) | Phase 1+ (needs labwc headless validation) | planned |
| Multi-monitor | QEMU with 2 outputs (virtio-gpu multihead) | Phase 1+ | planned |
| Performance | doc 18 budgets — **never on TCG**; dedicated KVM machine or hardware | nightly runner (self-hosted KVM) | planned |
| Security | gitleaks, shellcheck, polkit coverage, ASAN/LSAN on daemons | ✅/add | security.yml exists |
| Hardware | real machines: UEFI/BIOS USB boot, Wi-Fi, BT, battery, suspend | manual + scripted capture | validation program docs (existing) |

## 2. ISO E2E extension (existing L1 gate → L2 gate)

Existing: build → 16/16 structure → direct-kernel boot → autologin prompt.
L2 adds after autologin shell:

1. Serial-inject `whoami` → expect `bytwx`.
2. `busctl --user list | grep org.bytwx.Power` → daemons live.
3. `labwc --version` → compositor present.
4. Shell process alive after 60 s (`pgrep bytwx-shell`).
PASS = desktop session verified headless. Still not a substitute for
VisualBox/hardware display testing.

## 3. CI/CD pipeline (GitHub Actions)

| Workflow | Trigger | Content |
|---|---|---|
| Per-repo CI (5×) | push/PR | existing levels |
| Cross-repo integration | weekly + dispatch | build all pinned tags + ISO + ISO E2E (existing, extended) |
| Nightly perf | cron (KVM runner) | perf budgets (doc 18) |
| Release (tag v*) | tag | full gates → GitHub Release with raw ISO (existing release.yml pattern) |
| Security | daily cron | existing |

Artifacts: ISO + SHA256SUMS + validation report + package manifest +
serial logs + test-result XMLs. Failure handling: fail-closed gates
(existing pattern — validation/boot failures block artifact publish),
logs always uploaded (existing).

## 4. Environment matrix

| Environment | Runs |
|---|---|
| ubuntu-26.04 + debian:trixie container | build + unit/integration/ISO E2E (existing pattern) |
| ubuntu-26.04 + labwc headless | Wayland integration |
| KVM self-hosted (ubuntu-26.04 metal) | perf |
| VirtualBox manual | bootloader menu, display, hardware-adjacent |
| Real hardware (Intel/AMD, NVIDIA separate) | L1 checklist carried over + desktop checklist |
