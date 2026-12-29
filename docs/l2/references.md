# References & Classification Legend

## Classification legend (used across docs/l2)

- **[V] Verified** — confirmed against the Ubuntu 26.04 package archive or a
  recorded CI run.
- **[O] Official** — from official documentation (Ubuntu docs, Qt docs,
  Wayland specs, freedesktop specs, project docs).
- **[A] Analysis** — the author's technical reasoning/proposal.
- **[U] Unverified** — plausible but not confirmed; must be pinned/verified
  in L2 Phase 0.
- **Needs Prototype** — decision deferred until a working test exists.

## Sources (accessed 2026-12-28)

1. Ubuntu 26.04 LTS release notes — <https://documentation.ubuntu.com/release-notes/26.04/>
2. Canonical: Ubuntu 26.04 LTS "Resolute Raccoon" announcement — <https://canonical.com/blog/canonical-releases-ubuntu-26-04-lts-resolute-raccoon>
3. Ubuntu 26.04 changes since 25.10 (GNOME 50, desktop features) — <https://documentation.ubuntu.com/release-notes/26.04/changes-since-previous-interim/>
4. Launchpad package pages (versions, verified): qt6-base 6.10.2 (resolute/+source/qt6-base), pipewire 1.6.2, rustc-1.93, kwin 4:6.6.4, labwc 0.9.3 (resolute/+source/labwc)
5. Ubuntu Rust availability policy — <https://ubuntu.com/developers/docs/reference/availability/rust/>
6. Ubuntu toolchain evolution blog (Rust 1.93 default in 26.04) — <https://ubuntu.com/blog/from-jammy-to-resolute-how-ubuntus-toolchains-have-evolved>
7. linux-os.net Ubuntu 26.04 package versions summary (kernel 7.0.0, systemd 259.9) — third-party aggregator, cross-checked with items 1–4 where possible
8. Debian live-build lb_config(1) trixie manpage (protocol/option verification used during L1; same live-build family) — <https://manpages.debian.org/>
9. wlr-protocols: wlr-foreign-toplevel-management-unstable-v1 (protocol XML vendored in BytwX-Desktop src/wayland/)
10. freedesktop specs: XDG portals, Desktop Entry, Base Directory, MIME, Notifications — <https://specifications.freedesktop.org/>
11. Program-internal evidence: BytwX CI runs (5 repos, GitHub Actions), BytwX-Linux runs 52124556080 / 52289213362 (L1 build + boot validation), repository trees at tags v0.1.x
12. Qt 6 documentation — <https://doc.qt.io/qt-6/> (Qt Wayland Compositor, QWaylandClientExtension, QML modules)

## Statement on unverified items

Package versions marked [U] in doc 03 (NetworkManager, Polkit, UDisks2,
WirePlumber, OVMF, gdm3, bluez, portals exact versions) were confirmed to
exist in the resolute archive but not version-captured. They are pinned via
`apt-cache policy` inside the L2 Phase 0 build container before any
implementation decision depends on them. No benchmark or compatibility
claim in this documentation set is fabricated: performance targets are
labeled as design targets [A], never as measurements.
