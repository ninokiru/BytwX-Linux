# 13 — Linux System Integration (L2)

How BytwX integrates each standard Linux service on Ubuntu 26.04.
Rule: **use → wrap → replace** (in that order). "Wrap" = BytwX daemon in
front of the service's D-Bus/native API for UX-facing aggregation.

| Service | Integration mode | BytwX wrapper | Notes |
|---|---|---|---|
| systemd | direct (user units, targets) | — | Units exist; add bytwx-shell unit |
| D-Bus (dbus-broker on Ubuntu) | direct | — | Session + system buses |
| NetworkManager | wrap (`org.bytwx.Network.v1`) | existing daemon | UI never talks to NM directly |
| PipeWire/WirePlumber | wrap interim via pactl; native API planned (`org.bytwx.Audio.v1`) | existing | Native = M4.7 follow-up |
| Polkit | direct (daemon calls CheckAuthorization with caller subject) | bytwx-polkit helper | fail-closed pattern implemented |
| UDisks2 | wrap (`org.bytwx.Storage.v1`) | existing | Polkit inside UDisks + bytwx check |
| UPower / power-profiles-daemon | wrap (`org.bytwx.Power.v1`) | existing | sysfs battery + profiles bridge |
| systemd-logind | wrap (session actions, inhibit, lock) | power/session daemon | SESS-001 |
| AccountsService | use via D-Bus (Users page) | thin wrapper in Settings app | read/write user info (Polkit) |
| XDG portals | direct from apps | portal config file | file chooser, screenshot, settings |
| XDG Desktop Entry / MIME | use (GLib/AppInfo) | — | launcher + default apps |
| XDG Base Directory | use | — | config/state locations (implemented) |
| libinput | via compositor | — | never direct |
| AT-SPI | via Qt accessibility bridge | — | a11y (doc 17) |
| Secret Service | via libsecret from apps; keyring in session | — | ADR-013 (keyring choice) |
| Display Manager | gdm3 (ADR-009) | session entry + BytwX greeter theme (later) | — |
| Package management | apt + PackageKit | Software Center (existing client) | updates via PackageKit |

## Ubuntu 26.04 specifics [V unless noted]

- dbus-broker is default implementation — zbus clients compatible [A].
- Wayland-only session default; Xwayland available for X11 apps [O].
- Portals: xdg-desktop-portal + xdg-desktop-portal-gtk present; a BytwX
  portal backend is optional (use GTK backend first) [A].
- `graphical-session.target` semantics identical to Debian [A — same
  systemd major lineage; verify in Phase 0 on 26.04].

## Integration acceptance per service

Each wrapped service needs an integration test on Ubuntu 26.04 (CI or
documented manual) proving: service reachable → wrapper method → real
effect → typed error on failure. Existing L1 tests carry over; new tests
for VPN/Mic/Session additions (doc 12 §2).
