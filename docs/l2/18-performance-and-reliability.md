# 18 — Performance & Reliability Engineering (L2)

## 1. Hardware profiles

| Profile | Spec | Role |
|---|---|---|
| Minimum (design constraint) | 2-core, 4 GB RAM, Intel HD, 1366×768, HDD | must boot + run P0 apps (degraded anims allowed) |
| **Reference** | 4-core, **8 GB RAM**, Intel Iris / AMD iGPU, 1080p SSD | all targets measured here |
| Recommended | 6-core, 16 GB, dedicated GPU, 1440p | comfort targets |
| CI profile | QEMU TCG (no KVM) | boot tests only — never used for perf numbers |

## 2. Performance budget (reference profile)

| Metric | Target | Method | Duration | Pass |
|---|---|---|---|---|
| RAM idle (session: shell+daemons) | ≤ 400 MB | smem -t RSS, after 5 min idle, 3 runs median | 10 min | median ≤ target |
| CPU idle | ≤ 1% | /proc/stat delta over 10 min | 10 min | no sustained > 5% spikes |
| Session start (DM→desktop ready) | ≤ 10 s | journal timestamps login→panel drawn | 5 runs | median ≤ 10 s |
| Shell first frame | ≤ 1.5 s from process start | QSG_INFO timestamps | 5 runs | median |
| Animation p95 frame time | < 8 ms @60 Hz | wp_presentation-time or QSG_RENDERER_STATS during scripted interaction | 2 min | p95 |
| Input latency | ≤ 50 ms | high-speed camera or evemu→frame correlation | sample 20 | p95 |
| App cold launch (P0 apps) | ≤ 500 ms | desktop entry launch → first paint (journal) | 5 runs/app | median |
| Memory growth (24 h soak) | ≤ 10% RSS growth | scripted interaction loop | 24 h | pass/fail |
| Multi-monitor | no frame drops on output change | presentation-time during hotplug | — | qualitative + p95 |

All numbers are **design targets [A]** calibrated against the implemented
L1 codebase (direct-kernel boot ~30 s TCG vs expected ≤10 s on KVM/hardware
— CI numbers are never used as perf evidence).

## 3. Engineering rules (enforced)

1. Event-driven only: daemons push (PropertiesChanged/Events); no UI
   polling loops (existing pattern — audited: only sysinfo 2s sampler,
   justified).
2. No work on the UI thread beyond frame production: file/network/IO in
   workers (QProcess/threads/async).
3. IPC: batched signals; no read-back after change signals.
4. Animations: BytwX.Motion budgets; skip-on-load guard (implemented
   pattern).
5. Memory: no leaks tolerated — ASAN/LSAN runs on daemons in CI (add in
   L2 test phase); Qt object ownership review.

## 4. Reliability engineering

| Mechanism | State |
|---|---|
| Daemon crash → systemd restart → client reconnect | Implemented + fault-injection tested (L1) |
| Shell crash → systemd user unit restart | **New** unit in L2 |
| Compositor crash → session end (DM respawn) | Documented labwc-first limitation |
| Write-path fault | Typed errors surface to UI (no silent success) — pattern implemented; extended audit in L2 |
| Watchdog | systemd WatchdogSec on daemons with event loops (optional, evaluate) |
| Soak | 24 h test profile in doc 20 (M7.4) |
