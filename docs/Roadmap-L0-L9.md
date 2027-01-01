# BytwX Linux — Roadmap chi tiết L0–L9

> **Tài liệu định hướng phát triển BytwX Linux**  
> Phiên bản: 1.0  
> Ngày lập: 29-12-2026  
> Trạng thái: Roadmap đề xuất, dùng làm tài liệu quản lý phạm vi và tiêu chí hoàn thành  
>
> **Nguyên tắc:** Roadmap mô tả mục tiêu và điều kiện hoàn thành; không đồng nghĩa mọi hạng mục đã được triển khai hoặc kiểm thử trên phần cứng thật.

---

## 1. Tầm nhìn sản phẩm

BytwX hướng tới một hệ điều hành Linux desktop có thương hiệu, giao diện và trải nghiệm riêng; có thể cài đặt, cập nhật, bảo trì và sử dụng hằng ngày mà không phụ thuộc vào Desktop Environment có sẵn.

- **L1:** Nền tảng Linux và ISO cơ sở trên Ubuntu 26.04 LTS (resolute).
- **L2 trở đi:** Thế hệ BytwX Desktop tiếp tục trên Ubuntu 26.04 LTS, phát triển Desktop và lớp tích hợp riêng.
- **Desktop UI:** Qt 6 / QML.
- **Native integration:** C++.
- **System Core / dịch vụ:** Rust.
- **IPC:** D-Bus.
- **Display stack:** Wayland; compositor ưu tiên labwc theo quyết định kiến trúc hiện tại, với giới hạn kiểm thử được ghi nhận.
- **System services:** systemd, Polkit, NetworkManager, PipeWire, UDisks2 và các thành phần Linux/XDG phù hợp.
- **Phạm vi mục tiêu:** Hệ điều hành desktop đầy đủ, Desktop Shell và bộ ứng dụng mặc định đồng bộ.

L1 và L2 là hai thế hệ/nền tảng riêng. L2 không phụ thuộc L1 để boot hoặc hoạt động; tiếp tục giữ L1 ổn định trong khi phát triển L2.

---

## 2. Quy ước trạng thái

| Trạng thái | Ý nghĩa |
|---|---|
| `DONE` | Đã triển khai và có bằng chứng kiểm thử phù hợp |
| `PARTIAL` | Có một phần chức năng hoặc validation, chưa đạt toàn bộ tiêu chí |
| `IN PROGRESS` | Đang phát triển |
| `PLANNED` | Đã lên kế hoạch, chưa triển khai |
| `BLOCKED` | Bị chặn bởi phụ thuộc hoặc vấn đề cần giải quyết |

Trạng thái được ghi tại roadmap là snapshot định hướng; cập nhật khi có thay đổi repo/CI và bằng chứng mới.

---

## 3. L0 — Product Definition & Engineering Foundation

**Mục tiêu:** Xác định BytwX là sản phẩm gì, kiến trúc nào được chọn, phạm vi phát triển ra sao và quy trình kỹ thuật nào bảo đảm dự án có thể mở rộng lâu dài.

**Đầu vào:** Ý tưởng sản phẩm, nghiên cứu Linux base, yêu cầu Desktop, khả năng build/test và quyết định công nghệ.

### Hạng mục công việc

#### L0.1 — Product scope

- Xác định mục tiêu BytwX Linux và nhóm người dùng mục tiêu.
- Chốt phạm vi: custom Desktop, hệ thống, ứng dụng mặc định, installer, cập nhật và bảo trì.
- Phân biệt bản nền tảng, bản Desktop và bản phát hành.
- Xác định những gì không nằm trong phạm vi phiên bản đầu.

#### L0.2 — Linux base & release strategy

- Đánh giá Debian/Ubuntu và các lựa chọn nền tảng.
- Chốt L1 Ubuntu 26.04 LTS (resolute) và L2 tiếp tục trên Ubuntu 26.04 LTS.
- Tách build, package, CI và release của L1/L2.
- Xác định cách theo dõi security update và vòng đời base.

#### L0.3 — System architecture

- Thiết kế Desktop Shell, ứng dụng, Platform Core và system services.
- Xác định Qt/QML, C++, Rust và trách nhiệm của từng lớp.
- Thiết kế D-Bus API, quyền truy cập và ranh giới tiến trình.
- Xác định Wayland/compositor, window management và XDG integration.
- Lập ADR cho các quyết định lớn; ghi rõ lựa chọn, phương án thay thế, trade-off và tiêu chí đánh giá lại.

#### L0.4 — Repository & module ownership

- Xác định repo chính và repo thành phần.
- Chốt ownership của từng module và API contract.
- Tránh nhiều repo cùng giữ bản sao nguồn của một module.
- Xác định versioning, dependency direction và quy trình tích hợp.

#### L0.5 — Engineering workflow

- Chuẩn hóa CMake/Ninja, Cargo, QML tests và shell scripts.
- Thiết lập CI cho lint, build, unit/integration test và security.
- Định nghĩa cách quản lý issue, milestone, branch, release và tài liệu.
- Thiết lập quy tắc không đánh dấu hoàn thành nếu chỉ có mockup hoặc prototype.

### Deliverables

- Product scope và requirements.
- Kiến trúc tổng quan và sơ đồ module.
- ADR và quyết định công nghệ.
- Repository/module ownership map.
- CI baseline và coding/build conventions.
- Roadmap L0–L9 và Definition of Done.

### Acceptance criteria

- Phạm vi sản phẩm, base và kiến trúc được ghi rõ.
- Mỗi module có owner, dependency và API boundary.
- Quy trình build/test có thể chạy tự động.
- Các quyết định quan trọng có ADR hoặc tài liệu tương đương.

**Trạng thái tham chiếu:** `PARTIAL / DONE theo từng tài liệu`. Nền tảng thiết kế và roadmap đã được xây dựng; cần tiếp tục giữ tài liệu, code và CI đồng bộ.

---

## 4. L1 — Linux Foundation & Base ISO

**Mục tiêu:** Có nền tảng Linux bootable, tối thiểu, có thể kiểm tra và làm cơ sở độc lập cho thế hệ đầu.

**Base:** Ubuntu 26.04 LTS (resolute).

### Hạng mục công việc

#### L1.1 — Build system

- Thiết lập live-build và cấu hình build ISO.
- Quản lý package list, mirror, keyring và build environment.
- Tạo build scripts có thể tái lập.
- Lưu artifact, log, checksum và metadata build.

#### L1.2 — Boot & live environment

- Tích hợp kernel, initramfs, live-boot và bootloader.
- Kiểm tra BIOS Legacy và UEFI.
- Boot vào live environment.
- Xác minh root filesystem, systemd và dịch vụ thiết yếu.

#### L1.3 — Basic system services

- Tích hợp systemd, D-Bus, sudo, locales và networking cơ bản.
- Kiểm tra dịch vụ nền và log.
- Giữ package list gọn, có lý do cho từng package.

#### L1.4 — ISO validation

- Kiểm tra cấu trúc ISO và checksum.
- Thực hiện boot smoke tests.
- Xác minh artifact chỉ được upload/phát hành khi validation đạt.
- Lưu bằng chứng CI và hướng dẫn test thủ công.

### Deliverables

- Ubuntu 26.04 LTS base ISO.
- Live-build config và package manifest.
- Build/validation scripts.
- CI workflow, checksum và artifact.
- Hướng dẫn boot/test.

### Acceptance criteria

- ISO build thành công từ CI.
- Boot smoke test BIOS và UEFI đạt.
- Kernel/initramfs/live root và systemd khởi động.
- Checksum và artifact được tạo đúng.
- L1 có thể phát triển độc lập với L2.

**Trạng thái tham chiếu:** `DONE` cho pipeline L1 đã được CI xác nhận; tiếp tục kiểm thử thực tế trên thiết bị đa dạng.

---

## 5. L2 — BytwX Live Desktop

**Mục tiêu:** Xây dựng Desktop Shell tùy biến hoàn toàn và tích hợp nó vào Live ISO Ubuntu 26.04 LTS.

**Base:** Ubuntu 26.04 LTS.  
**Stack:** Qt 6/QML, C++, Rust, D-Bus, Wayland.  
**Compositor:** labwc được ưu tiên sau prototype; cần tiếp tục xác minh giới hạn hardware/display.

### L2 Phase 0 — Architecture & feasibility validation

- Xác minh Ubuntu archive, package/toolchain và dependency.
- Build các repo thành phần trên Ubuntu 26.04.
- Prototype shell làm Wayland client.
- Prototype app xdg_toplevel và layer-shell.
- Kiểm tra giao tiếp shell/compositor và độ ổn định.
- Cập nhật ADR, readiness, traceability và risk register theo bằng chứng.

### L2 Phase 1 — Design System

- Thiết lập design tokens: màu, typography, spacing, radius, elevation, motion.
- Tạo component QML dùng chung.
- Xây dựng iconography, theme và trạng thái tương tác.
- Xác định accessibility, scaling và layout rules.
- Tạo visual regression hoặc component tests phù hợp.

### L2 Phase 2 — Desktop Foundation

- Tạo shell process và app lifecycle.
- Xây dựng panel/taskbar, dock hoặc launcher foundation.
- Window management, focus, workspace và app switching.
- Tích hợp compositor và Wayland protocols.
- Xử lý crash/restart và logging.

### L2 Phase 3 — Core Desktop Experience

- Desktop surface và wallpaper.
- Application launcher và search.
- Taskbar/dock, system tray và workspace.
- Notification center.
- Quick settings.
- Lock screen và session UX.
- Keyboard shortcuts và basic accessibility.

### L2 Phase 4 — Settings & System Integration

- Settings shell và module settings.
- Network, audio, display, keyboard, mouse/touchpad, theme và user settings.
- Tích hợp NetworkManager, PipeWire, UDisks2, Polkit và D-Bus.
- Loading, empty, permission-denied và error states.
- Không dùng quyền root rộng cho UI; tác vụ đặc quyền phải qua helper/API có kiểm soát.

### L2 Phase 5 — Security, Privacy & Reliability

- Kiểm soát quyền truy cập dịch vụ.
- Xác minh D-Bus interfaces và typed errors.
- Hardening systemd service.
- Fail-closed cho helper/Polkit.
- Tránh secrets trong log và IPC.
- Crash handling, restart và lỗi dependency.

### L2 Phase 6 — Desktop App Integration

- Tích hợp app launcher, file manager và ứng dụng nền tảng.
- Desktop entry, MIME association và XDG portals.
- App install/uninstall và cập nhật theo kiến trúc package.
- Kiểm tra ứng dụng chạy trong session Wayland.

### L2 Phase 7 — Performance & Compatibility

- Benchmark startup, idle RAM, CPU, rendering và input latency.
- Kiểm tra HiDPI, multi-monitor, resolution change và hotplug.
- Kiểm tra keyboard, mouse, touchpad và thiết bị ngoại vi.
- Tối ưu QML scene, process startup và service dependencies.
- Giữ benchmark ban đầu informational trước khi đặt regression thresholds.

### L2 Phase 8 — ISO Integration & Desktop E2E

- Tích hợp shell/compositor/theme/packages vào Ubuntu Live ISO.
- Kiểm tra boot vào session Desktop.
- Kiểm tra launcher, panel, settings, app launch và logout.
- Xác minh BIOS/UEFI và artifact/checksum.
- Kiểm thử trong VM; lập kế hoạch hardware validation.

### Deliverables

- BytwX Desktop Shell.
- Design System.
- Compositor/session integration.
- Settings integration.
- Desktop test suite.
- Ubuntu 26.04 Live Desktop ISO hoặc prototype ISO theo milestone.

### Acceptance criteria

- Shell khởi động ổn định trong Wayland session.
- Các chức năng Desktop cốt lõi hoạt động thật, không chỉ mockup.
- Settings thay đổi được trạng thái hệ thống qua API phù hợp.
- Có kiểm thử CI và E2E cho các luồng chính.
- ISO boot vào Desktop và có giới hạn/rủi ro được ghi nhận.

**Trạng thái tham chiếu:** `PARTIAL`. Phase 0 report đã ghi nhận prototype compositor và CI thành phần trên Ubuntu 26.04 đạt; full Desktop/ISO và hardware validation vẫn là công việc riêng.

---

## 6. L3 — BytwX Installer

**Mục tiêu:** Cho phép cài BytwX vào ổ cứng từ Live ISO.

### Hạng mục công việc

- Tích hợp Calamares làm nền Installer.
- Tùy biến branding, theme, trang và flow.
- Chọn ngôn ngữ, timezone, keyboard layout.
- Tạo user, hostname và tùy chọn login.
- Automatic partitioning và manual partitioning.
- Kiểm tra EFI/BIOS và bootloader.
- Xử lý disk selection, filesystem, encryption nếu được hỗ trợ.
- Hiển thị tiến trình, log và lỗi rõ ràng.
- Kiểm tra hủy cài đặt, thiếu dung lượng và lỗi ghi đĩa.
- Cài package/configuration cần thiết cho hệ thống sau cài.

### Deliverables

- Installer config/theme/modules.
- Cài đặt tự động và thủ công.
- Installation logs và diagnostic flow.
- Test plan cho VM và ổ đĩa thử nghiệm.

### Acceptance criteria

- Cài đặt thành công từ Live ISO vào disk/VM.
- Máy cài đặt boot lại vào BytwX.
- User, locale, bootloader và package state chính xác.
- Lỗi cài đặt được báo rõ, không để hệ thống ở trạng thái không xác định mà không có thông tin.

**Dependencies:** L1 boot/base; L2 session/ISO integration; package and boot configuration.

---

## 7. L4 — BytwX First Boot Experience

**Mục tiêu:** Hoàn thiện trải nghiệm thiết lập lần đầu sau khi cài đặt.

### Hạng mục công việc

- Welcome/First Boot Wizard.
- Chọn ngôn ngữ, vùng, timezone và keyboard.
- Xác nhận hoặc tạo tài khoản.
- Thiết lập mạng và trạng thái kết nối.
- Chọn theme, accent color và accessibility preferences.
- Cấu hình privacy/telemetry rõ ràng; mặc định minh bạch.
- Kiểm tra update đầu tiên.
- Hướng dẫn ngắn các chức năng Desktop.
- Lưu trạng thái hoàn thành để không chạy lại mỗi lần boot.
- Cho phép mở lại wizard hoặc các phần thiết lập từ Settings.

### Deliverables

- First Boot app/service.
- Preference storage và API.
- Onboarding screens, validation và error handling.
- Test suite cho clean install và rerun.

### Acceptance criteria

- User mới hoàn thành setup mà không cần Terminal.
- Setup không khóa người dùng khi mạng/update lỗi.
- Các tùy chọn được lưu đúng và phản ánh trong Desktop.
- Wizard không tự chạy lại ngoài ý muốn.

**Dependencies:** L3 Installer, L2 Desktop, L5 Platform Core APIs (có thể bắt đầu với API tối thiểu).

---

## 8. L5 — BytwX System Core & Management

**Mục tiêu:** Xây dựng lớp dịch vụ và API riêng để Desktop/app quản lý hệ thống có kiểm soát.

### Hạng mục công việc

#### L5.1 — Platform Core architecture

- Rust workspace và service boundaries.
- D-Bus interfaces/versioning.
- Typed errors, timeout, cancellation và lifecycle.
- User-level daemon ưu tiên; tách system-level privileged helper khi cần.
- API contract và compatibility tests.

#### L5.2 — System management

- Quản lý settings và system state.
- Quản lý service/process thông qua API có giới hạn.
- Tích hợp NetworkManager, PipeWire, UDisks2 và systemd.
- Quản lý storage/device state.
- Thu thập log/diagnostics và health status.

#### L5.3 — Update & package management

- Thiết kế update service và UI integration.
- Theo dõi package state, update availability và lỗi.
- Xác minh nguồn, metadata và chữ ký package khi áp dụng.
- Download, stage, apply và report update.
- Xử lý interrupted update và dependency failure.
- Phân biệt update hệ thống, ứng dụng và metadata.

#### L5.4 — Recovery & maintenance

- System health checks.
- Repair/maintenance operations.
- Backup/restore cấu hình hệ thống phù hợp.
- Recovery workflow khi update hoặc service thất bại.
- Diagnostic bundle có lọc secrets và dữ liệu riêng tư.

### Deliverables

- Rust Platform Core workspace.
- D-Bus XML/interface specs.
- Service daemons và privileged helper.
- Update/maintenance API.
- Integration/fault-injection tests.

### Acceptance criteria

- Desktop/apps dùng API ổn định thay vì thao tác hệ thống không kiểm soát.
- Dịch vụ chạy với quyền tối thiểu.
- Lỗi daemon được phát hiện và trả typed error.
- Không lộ secrets trong logs/IPC.
- Update/recovery có trạng thái, log và đường xử lý lỗi rõ.

**Dependencies:** L0 architecture, L2 integration, L3/L4 product flows.

---

## 9. L6 — BytwX Applications

**Mục tiêu:** Cung cấp bộ ứng dụng mặc định hữu dụng, đồng bộ giao diện và tích hợp với hệ thống.

### Ứng dụng dự kiến

| Ứng dụng | Phạm vi tối thiểu |
|---|---|
| BytwX Files | Duyệt file, copy/move, rename, delete, mounts, bookmarks, permissions |
| BytwX Settings | System, display, network, audio, input, appearance, users, privacy |
| BytwX Terminal | Terminal emulator, profiles, keyboard shortcuts, font settings |
| BytwX Software | Browse/search/install/remove/update apps, source info, error handling |
| BytwX Monitor | CPU/RAM/disk/network/processes, safe process actions |
| BytwX Editor | Text editing, syntax highlighting cơ bản, file open/save, settings |
| BytwX Archive | List/extract/create archives và xử lý lỗi |
| BytwX Calculator | Basic/scientific mode, keyboard input |
| BytwX Screenshot | Capture screen/window/region, save/copy, Wayland portal support |
| BytwX System Update | Update status, progress, history, restart notice và error details |

### Hạng mục nền tảng

- Shared Design System và component library.
- App lifecycle, Desktop Entry, MIME handling và file associations.
- D-Bus/Platform Core integration.
- Localization và accessibility.
- Permission/error/loading/empty states.
- Package, update và app version policy.
- Unit, integration và UI tests.

### Deliverables

- Bộ ứng dụng BytwX mặc định.
- Packaging manifests.
- Shared UI components.
- App API contracts và tests.

### Acceptance criteria

- Ứng dụng thực hiện được chức năng cốt lõi, không phải UI placeholder.
- Cài đặt, launch, file association và update hoạt động.
- Các ứng dụng có giao diện nhất quán.
- Lỗi hệ thống/package được hiển thị có ích cho người dùng.

**Dependencies:** L2 Desktop, L5 Platform Core, package/update design.

---

## 10. L7 — Security, Privacy & Reliability

**Mục tiêu:** Giảm bề mặt tấn công, bảo vệ dữ liệu và nâng độ tin cậy của hệ điều hành.

### Hạng mục công việc

- Threat model cho Desktop, Core, update, installer và app integration.
- Least privilege cho services, helper và application processes.
- Polkit rules và D-Bus authorization.
- Secrets handling và log redaction.
- Package signature/provenance và update validation.
- Dependency vulnerability scanning và SBOM.
- Gỡ bỏ package/service không cần thiết.
- Crash recovery và service restart policy.
- Backup/restore và recovery validation.
- Privacy controls rõ ràng, không bật telemetry ẩn.
- Security regression tests, fuzzing hoặc fault injection cho interface phù hợp.
- Security disclosure và response process.

### Deliverables

- Threat model và security requirements.
- Hardened service configs.
- Security test suite.
- SBOM, dependency audit và vulnerability handling.
- Privacy documentation và recovery runbook.

### Acceptance criteria

- Không có quyền root rộng cho ứng dụng Desktop thông thường.
- Các tác vụ đặc quyền có authorization path rõ.
- Update/package có xác minh phù hợp.
- CI security checks hoạt động và lỗi nghiêm trọng có quy trình xử lý.
- Có bằng chứng test cho các ranh giới bảo mật quan trọng.

**Dependencies:** L5 Core, L3 Installer, L6 Apps, L9 release pipeline.

---

## 11. L8 — Performance & Hardware Compatibility

**Mục tiêu:** Tối ưu hiệu năng và xác minh BytwX trên các cấu hình, thiết bị và display setup khác nhau.

### Hạng mục công việc

- Đặt benchmark baseline: boot, login, idle RAM, CPU, GPU, shell startup, app launch.
- Đo input latency, frame pacing và animation smoothness.
- Kiểm tra memory leaks, QML allocations và process footprint.
- Kiểm tra Intel/AMD/NVIDIA graphics theo phạm vi thiết bị hỗ trợ.
- Kiểm tra Wi-Fi, Ethernet, Bluetooth, audio, microphone và camera.
- Kiểm tra suspend/resume, laptop power và battery usage.
- Kiểm tra HiDPI, fractional scaling nếu stack hỗ trợ, multi-monitor và hotplug.
- Kiểm tra keyboard, mouse, touchpad, touchscreen nếu mục tiêu hỗ trợ.
- Kiểm tra VM và hardware; phân biệt kết quả hai môi trường.
- Thiết lập regression threshold sau khi thu thập baseline ổn định.
- Tối ưu startup services và package footprint có đo lường.

### Deliverables

- Hardware compatibility matrix.
- Performance benchmark suite và baseline.
- Known issues/limitations.
- Optimization reports.
- Regression tests cho các metric ổn định.

### Acceptance criteria

- Có dữ liệu đo lặp lại và phương pháp benchmark được ghi rõ.
- Các cấu hình mục tiêu boot, login và chạy Desktop thành công.
- Không có regression nghiêm trọng về RAM/CPU/startup so với baseline mà không có lý do.
- Những phần chưa hỗ trợ được ghi rõ thay vì tuyên bố tương thích toàn diện.

**Dependencies:** L2 Desktop, L5 Core, L6 Apps, L9 test/release environment.

---

## 12. L9 — ISO Integration, Release Engineering & Product Release

**Mục tiêu:** Đóng gói toàn bộ BytwX thành sản phẩm có thể tải, boot, cài đặt, cập nhật và phát hành có kiểm soát.

### Hạng mục công việc

#### L9.1 — Release build

- Tạo workflow build ISO riêng cho L2/BytwX; không thay thế workflow L1 Debian 13.
- Pin package/dependency và ghi build metadata.
- Tích hợp Desktop, Core, Installer, First Boot và Apps.
- Tạo reproducible/traceable build ở mức khả thi.
- Build artifacts, checksum, SBOM và provenance.

#### L9.2 — End-to-end validation

- ISO boot BIOS/UEFI.
- Live Desktop startup.
- Login/logout, lock/unlock và session handling.
- Launcher, panel, notifications, settings và app launch.
- Network/audio/display và storage smoke tests.
- Installer automatic/manual flows.
- Reboot vào installed system.
- First Boot completion.
- Update, failure handling và recovery.
- Test VM trước; hardware test theo matrix.

#### L9.3 — Release process

- Versioning và release channel.
- Release notes, known issues và hardware support statement.
- Checksum/signature publication.
- Artifact retention và rollback/rebuild procedure.
- Issue triage và security update policy.
- Quy trình release candidate và stable release.

### Deliverables

- BytwX L2 release ISO.
- CI/CD build + validation workflows.
- Release checklist.
- Checksums, SBOM, provenance và release notes.
- Installation/update/recovery documentation.
- Support matrix và known issues.

### Acceptance criteria

- ISO được build từ workflow có thể truy vết.
- Boot, Desktop, Installer, installed boot và First Boot E2E đạt trên môi trường kiểm thử đã định.
- Các lỗi release blocker được xử lý hoặc công bố rõ.
- Artifact có checksum và metadata.
- Có quy trình cập nhật và xử lý lỗi sau phát hành.

**Dependencies:** L2–L8; release gate không được đánh dấu đạt chỉ vì ISO build thành công.

---

## 13. Quan hệ phụ thuộc và thứ tự triển khai

```mermaid
flowchart TD
    L0[L0 Product & Engineering Foundation] --> L1[L1 Debian 13 Base ISO]
    L0 --> L2[L2 Ubuntu 26.04 BytwX Desktop]
    L2 --> L3[L3 Installer]
    L2 --> L5[L5 Platform Core]
    L2 --> L6[L6 Applications]
    L3 --> L4[L4 First Boot]
    L5 --> L4
    L5 --> L6
    L3 --> L7[L7 Security, Privacy & Reliability]
    L5 --> L7
    L6 --> L7
    L2 --> L8[L8 Performance & Hardware]
    L5 --> L8
    L6 --> L8
    L3 --> L9[L9 ISO Integration & Release]
    L4 --> L9
    L5 --> L9
    L6 --> L9
    L7 --> L9
    L8 --> L9
```

### Gợi ý cách làm thực tế

1. Giữ L1 build/boot ổn định, không trộn cấu hình Debian vào Ubuntu L2.
2. Hoàn tất L2 Desktop Foundation và core UX trước khi mở rộng ứng dụng.
3. Phát triển L5 Core song song với L2 Settings, dựa trên API contract.
4. Bắt đầu L3 Installer khi base ISO và package layout đủ ổn định.
5. L4 First Boot phụ thuộc Installer và Core API tối thiểu.
6. L6 Apps triển khai theo từng app, không chờ toàn bộ Core mới bắt đầu.
7. L7 Security và L8 Performance phải chạy xuyên suốt, không chỉ ở cuối.
8. L9 Release Engineering được chuẩn bị sớm; release gate chỉ mở khi các luồng E2E có bằng chứng.

---

## 14. Definition of Done chung

Một phase/module chỉ được đánh dấu `DONE` khi đáp ứng các điều kiện phù hợp:

- [ ] Code/implementation đã tồn tại trong repo đúng ownership.
- [ ] Không còn placeholder/mockup thay cho chức năng được yêu cầu.
- [ ] Build sạch trong môi trường CI được hỗ trợ.
- [ ] Unit/integration tests phù hợp đã chạy.
- [ ] Error, loading, empty, permission-denied và recovery states được xử lý.
- [ ] API, dependency và quyền hạn được tài liệu hóa.
- [ ] Security review phù hợp với mức rủi ro.
- [ ] Accessibility và localization được xem xét.
- [ ] Performance được đo nếu có yêu cầu hiệu năng.
- [ ] Tích hợp vào sản phẩm/ISO và kiểm thử luồng thực tế.
- [ ] Tài liệu, roadmap, readiness và traceability được cập nhật.
- [ ] Có bằng chứng CI, test log hoặc báo cáo validation.

---

## 15. Các rủi ro cần theo dõi

| Rủi ro | Tác động | Biện pháp |
|---|---|---|
| Ubuntu base/package thay đổi | Build hoặc runtime không ổn định | Pin, kiểm tra archive, theo dõi update và rebuild CI |
| Compositor/display compatibility | Desktop không hoạt động trên một số GPU/display | VM + hardware matrix; giữ known limitations |
| Scope Desktop quá rộng | Trễ roadmap, nhiều module dang dở | Ưu tiên MVP, chia module và acceptance criteria |
| Core API thay đổi liên tục | App/UI integration bị vỡ | Versioned D-Bus API, contract tests, ADR |
| Tự viết quá nhiều ứng dụng | Chi phí bảo trì cao | Ưu tiên app cốt lõi; dùng nền tảng Linux hiện có khi phù hợp |
| Security helper quá quyền | Tăng attack surface | Least privilege, Polkit, typed API, fault injection |
| CI xanh nhưng runtime lỗi | False confidence | E2E, VM test và hardware validation |
| Tối ưu quá sớm | Tốn thời gian, thiếu baseline | Đo trước, đặt threshold sau |
| L1/L2 bị trộn cấu hình | Hỏng build hoặc release cũ | Workflow, package manifest và artifact tách riêng |

---

## 16. Milestone sản phẩm

| Milestone | Ý nghĩa |
|---|---|
| M0 — Architecture Ready | Scope, architecture, repos, CI và ADR được xác lập |
| M1 — Foundation ISO | L1 Debian 13 base ISO bootable |
| M2 — Desktop Prototype | L2 Wayland shell/compositor prototype đã validation |
| M3 — Live Desktop Alpha | Desktop cốt lõi hoạt động trong Ubuntu Live ISO |
| M4 — Installer Alpha | Cài đặt vào VM/disk thử nghiệm thành công |
| M5 — First Boot & Core | Setup flow và API quản lý hệ thống cơ bản |
| M6 — App Suite Alpha | Bộ ứng dụng thiết yếu dùng được |
| M7 — Security/Compatibility Beta | Security review, benchmark và hardware matrix |
| M8 — Release Candidate | E2E, installer, update/recovery và release artifacts đạt |
| M9 — BytwX Linux Release | ISO phát hành có tài liệu, checksum, support matrix và quy trình cập nhật |

---

## 17. Phân biệt roadmap với trạng thái hiện tại

Roadmap này là **kế hoạch mục tiêu L0–L9**. Khi cập nhật trạng thái thực tế, phải dùng code, tài liệu, CI và test evidence trong repository.

Snapshot định hướng hiện có (cập nhật 29-12-2026, theo CI evidence):

- **L0** `DONE theo từng tài liệu` — scope, kiến trúc, ADR, ownership, CI tier system đã xác lập.
- **L1** `DONE` cho pipeline — Debian 13 ISO build + boot smoke BIOS/UEFI/direct đạt trong CI; hardware test thật vẫn còn.
- **L2 Phase 0** `DONE` — Phase 0 validation report: toolchain Ubuntu 26.04, build/test 6 repo, compositor prototype (labwc headless).
- **L2 Phase 1** `DONE` — DS v0.2.0 tagged: Qt 6.10 verified, WCAG + Vietnamese tests green.
- **L2 Phase 2–4** `PARTIAL` — Shell/panel/launcher/QS/notifications/tray/layer-shell + Home Center/Smart Capsule/Clipboard + Settings full page set: code có, CI green; **live-labwc session validation chưa** (cần VM/hardware).
- **L2 Phase 5–6** `PARTIAL` — Privacy Center, hardened units, 10 apps CI green trên Ubuntu 26.04; a11y audit + app E2E còn.
- **L2 Phase 7** `PLANNED` — budgets định nghĩa (doc 18); cần KVM runner, TCG excluded.
- **L2 Phase 8** `PARTIAL` — desktop layer config (session entry, shell unit, portal) + Ubuntu ISO build **PASS với boot smoke direct/BIOS/UEFI** (v0.2.0-alpha, tag + merged main); ISO hiện boot console getty — **desktop packages chưa inject vào ISO**, boot-into-desktop E2E chưa.
- **L3–L9** `PLANNED` — chưa triển khai; L9 release gate không mở chỉ vì ISO build thành công.
- Readiness/traceability docs cần đồng bộ theo snapshot này.

---

## 18. Tài liệu liên quan trong repository

- `README.md` — tổng quan dự án và L1.
- `docs/l2/00-overview.md` — định hướng L2.
- `docs/l2/14-ubuntu-integration-and-migration.md` — Ubuntu base và migration.
- `docs/l2/phase0-validation-report.md` — kết quả Phase 0.
- `docs/l2/25-readiness-assessment.md` — readiness assessment; cần đồng bộ nếu trạng thái Phase 0 đã thay đổi.
- `docs/l2/23-architecture-decision-records.md` — các quyết định kiến trúc.
- `docs/l2/24-requirements-traceability.md` — liên kết requirements với implementation/tests.

**Nguyên tắc cuối:** Roadmap là công cụ quản lý phạm vi và bằng chứng hoàn thành. Không dùng số phase, số repo, prototype hoặc CI pass đơn lẻ để suy ra toàn bộ hệ điều hành đã hoàn thiện.
