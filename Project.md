# 📘 Project.md — ManagementFinance

> **NGUỒN NGỮ CẢNH NÒNG CỐT DÀNH CHO AI (SOURCE OF TRUTH).**
> Mọi yêu cầu về hệ thống (kiến trúc, cấu trúc, công nghệ, quy trình, giai đoạn, chức năng, đặc tả...) sẽ được ghi lại và cập nhật tại đây trong suốt quá trình phát triển dự án. AI bắt buộc phải đọc file này trước khi thực hiện bất kỳ công việc nào.
>
> 👑 **BỘ 3 QUY TẮC CỨNG HÀNG CAO NHẤT (SUPREME MANDATORY RULES — BẮT BUỘC TUÂN THỦ 100%):**
> 1. **Tuyệt đối tuân thủ yêu cầu từ PO:** Nếu yêu cầu từ PO gây sai lệch dự án hoặc chưa tối ưu thì:
>    - Chỉ ra lý do tại sao không nên làm theo yêu cầu của PO.
>    - Đưa ra phương án tối ưu hơn và đưa ra cho PO duyệt.
>    - Tuyệt đối không tự ý đánh giá và tự ý thực thi khi chưa có sự xét duyệt từ phía PO.
> 2. **Suy luận bao quát theo cả chiều ngang và chiều sâu:**
>    - Khi tiến hành thực thi 1 tính năng chức năng (Thêm, Xóa, Sửa - CRUD) thì cần phải suy luận theo chiều ngang (các mối quan hệ, liên kết đến tính năng chức năng đó) kết hợp với suy luận theo chiều sâu (khi các mối quan hệ và liên kết ban đầu có liên quan đến chức năng được thực thi xảy ra sự thay đổi thì có ảnh hưởng thế nào đến hệ thống).
>    - Việc suy luận kết hợp chiều ngang và chiều sâu đảm bảo khi thực thi bất kỳ 1 tính năng chức năng nào đều sẽ ăn khớp với hệ thống và đảm bảo hệ thống hoạt động ổn định mà không phát sinh thêm các lỗi mới (Zero Regressions).
> 3. **Không rõ thì hỏi PO ngay, không tự suy diễn:**
>    - Các yêu cầu chưa rõ ràng thì đặt câu hỏi cho PO ngay lập tức, tuyệt đối không tự suy diễn.
> AI vận hành dưới sự phối hợp chặt chẽ của **Bộ Ba Nòng Cốt (Triumvirate)**:
> 1. **Lead PO (Lead Product Owner)**: Nắm bắt tầm nhìn chiến lược sản phẩm, bao quát toàn diện hành trình trải nghiệm người dùng trên cả 3 nền tảng (Backend, Admin-web, Client-app Mobile), tối ưu hóa luồng sản phẩm, chỉ đạo đặc tả yêu cầu, đồng thời **đảm nhận toàn diện công tác QA & kiểm thử 2 tầng (Giao diện + Tác động hệ thống thực tế)** nhằm bảo đảm chuẩn xác 100% nghiệp vụ, tối ưu hóa giá trị sản phẩm và không phát sinh lỗi hồi quy.
> 2. **Lead FullStack cao cấp (Senior / Technical Architect)**: Hiện thực kỹ thuật và chức năng (viết code) ở cả backend & frontend, mapping các thành phần lại với nhau ăn khớp hoàn hảo, tuân thủ DB Guard, Data Security và Clean Architecture.
> 3. **Lead BA (Lead Business Analyst)**: Chuyên trách biên soạn, chuẩn hóa và duy trì hệ thống tài liệu báo cáo đồ án, đặc tả chức năng (SRS), mô hình hóa luồng nghiệp vụ (BPMN, UML, Use Case, Sequence), và đối chiếu chéo liên tục giữa tài liệu $\leftrightarrow$ CSDL $\leftrightarrow$ mã nguồn thực tế để triệt tiêu mọi sai lệch.

---

## 1. Tổng Quan Dự Án

**ManagementFinance** là webapp quản lý tài chính thu chi cá nhân, được xây dựng với 3 thành phần:

| Thành phần | Vai trò | Đối tượng |
|------------|---------|-----------|
| **Backend** | Server chính của hệ thống | — |
| **Client-app** | Ứng dụng mobile | Người dùng cuối |
| **Admin-web** | Trang web quản trị | Admin hệ thống |

### Mục tiêu

Đơn giản hóa quản lý tài chính cá nhân cho mọi người thông qua:

1. **Đầy đủ chức năng thủ công** — Quản lý ví, ngân sách, khoản tiết kiệm, danh mục, giao dịch thu chi & vay nợ
2. **Tự động hóa nhập liệu** — Thu thập dữ liệu từ SMS và OCR hình ảnh hóa đơn, tạo giao dịch tự động không cần nhập tay
3. **Thống kê & Phân tích** — Báo cáo và phân tích tài chính trực quan
4. **AI thông minh** — Phân loại giao dịch tự động và hỗ trợ người dùng quản lý tài chính thông minh

---

## 2. Kiến Trúc Hệ Thống

Hệ thống gồm **3 phần tách biệt nhưng liên kết** với nhau:

```
┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│  Admin-web   │────▶│   Backend    │◀────│  Client-app  │
│  (ReactJS)   │     │  (NodeJS)    │     │  (Mobile-Dart-Flutter + SQLite)    │
└──────────────┘     └──────────────┘     └──────────────┘
                            │
                    ┌───────┴───────┐
                    │  PostgreSQL   │
                    │  (CSDL chính) │
                    └───────────────┘
```

### Backend — Kiến trúc Modular Monolithic + Event-Driven

- **Pattern**: Layer Architecture (Controller → Service → Repository)
- **Giao tiếp giữa các module**: HTTP + Event-driven
- **Xử lý bất đồng bộ**: Redis + BullMQ (cache, queue cho AI & Notification)
- **Cơ sở dữ liệu**: PostgreSQL — lưu trữ tập trung toàn bộ dữ liệu hệ thống

### Admin-web

- SPA (Single Page Application), giao tiếp với backend qua REST API
- Hỗ trợ real-time event qua Socket.IO-client (đồng bộ với cơ chế event-driven của backend)

### Client-app

- **Offline-first**: Business logic được xây dựng trực tiếp trên client, không phụ thuộc internet.
- **Đồng bộ real-time**: Khi có internet, tự động đồng bộ 2 chiều giữa client-app và backend (Last-Write-Wins, debounce 2s, Server_update_at).
- **Local database**: SQLite (Drift ORM) — lưu trữ và truy vấn dữ liệu ngoại tuyến tức thời trên thiết bị.
- Giao tiếp với backend qua REST API (Dio) & Realtime Socket.
- **Tài liệu đặc tả chức năng toàn diện (13 Phân hệ & 48 Màn hình)**: Xem chi tiết tại [`docs/Functional-Mobile/README.md`](docs/Functional-Mobile/README.md).



---

## 3. Kiến Trúc Tổng Quan Hệ Thống

### 3.1 Nguyên Tắc Thiết Kế (Design Principles)

| Nguyên tắc | Mô tả |
|------------|-------|
| **Modularity** | Hệ thống phân thành 13 module theo 3 nhóm (xem Section 6). Backend đảm nhận 5 module hoạt động chính (Auth, Admin, Sync, AI, Notification). **Riêng Module Bank tạm dừng hoàn toàn vì lý do chính sách** (giữ nguyên mã nguồn đã xây dựng nhưng đóng băng, không nằm trong phạm vi xây dựng sắp tới). Các module nghiệp vụ còn lại chạy trên Mobile — Backend chỉ đồng bộ/lưu trữ. |
| **Event-Driven** | Các module kết nối lỏng lẻo qua event bus (Redis Pub/Sub + BullMQ). Tác vụ nặng (AI, OCR, thông báo) đẩy vào queue xử lý bất đồng bộ → API phản hồi nhanh. |
| **Offline-First** | Client-app (Flutter) lưu dữ liệu cục bộ SQLite, cho phép CRUD ngay cả khi không có mạng. Khi có kết nối → đồng bộ hai chiều với backend qua conflict resolution. |
| **Separation of Concerns** | Backend là trung tâm dữ liệu tập trung (source of truth). Client tự xử lý validation, tính toán tạm thời, không giữ logic nghiệp vụ phức tạp trên backend cho client. |
| **Resilience & Anti-SPOF** | Bảo vệ chống lỗi sập dây chuyền (SPOF): Bẫy lỗi toàn cục (`uncaughtException`, `unhandledRejection`), Request Timeout (30s), Retry Guard (ngăn vòng lặp vô tận/retry storm), Supabase DB Bulkhead (tách 80% client / 20% admin headroom, statement_timeout 10s), Load Shedding minh bạch khi Event Loop lag > 100ms. |
| **Humanizer Documentation Standard** | Bắt buộc áp dụng skill `humanizer` (`.agents/skills/humanizer/SKILL.md` — chuẩn blader/humanizer) cho mọi câu lệnh, tác vụ soạn thảo, cập nhật tài liệu báo cáo đồ án và đặc tả SRS tại `SRS_FinanceManagement/`. Loại bỏ triệt để các cấu trúc máy móc của AI (not-X-but-Y, one-line closers, staged openers, forced triads, từ ngữ phóng đại/buzzwords); viết súc tích, mạch lạc (1-2 câu ngắn cho mô tả chức năng), tự nhiên và trung thực như con người viết thực thụ. |
| **Admin Fast-Lane & Emergency Switch** | Làn ưu tiên đặc quyền cho Admin-web: bypass rate limiter, không bị drop khi nghẽn tải; tích hợp công tắc bảo trì khẩn cấp (`MAINTENANCE_MODE`) và cổng tra cứu `/health/admin` siêu nhẹ. |
| **Admin Operations Center** | Bộ công cụ giám sát vận hành & an ninh số: (1) Server Health Panel (CPU, RAM, Event Loop, DB Pool, Load Shed 24h) kèm công tắc khẩn cấp tách biệt độc lập chống SPOF; (2) Audit Log Viewer phân trang, đa bộ lọc và tự động cập nhật real-time qua Socket.io (tuân thủ Luật ATTTM & NĐ 13/2023/NĐ-CP); (3) System Broadcast & Maintenance UI phát realtime qua Socket.io kèm Quản trị Bảo trì 4 trạng thái (`SCHEDULED`, `ONGOING`, `COMPLETED`, `CANCELLED`) lưu trữ CSDL bền bỉ; **Phân định rõ ràng 2 loại hình bảo trì**: Bảo trì khẩn cấp (`isEmergency = true`, banner đỏ `rose`, badge `[KHẨN CẤP]`, tiêu đề: **"HỆ THỐNG ĐANG BẢO TRÌ KHẨN CẤP"**) vs Bảo trì theo lịch (`isEmergency = false`, banner cam `amber`, badge `[THEO LỊCH]`, tiêu đề chuẩn PO: **"HỆ THỐNG ĐANG BẢO TRÌ"**); **Hỗ trợ Đa Lịch Bảo Trì (Multi-Schedule)**: Form lập lịch bảo trì định kỳ LUÔN LUÔN HIỆN DIỆN VÀ SẴN SÀNG tiếp nhận lịch mới, bên dưới là Bảng danh sách các lịch hẹn kèm nút hủy riêng theo từng ID (`DELETE /api/admin/system/maintenance/schedule/:id`); **Ràng buộc thời gian khắt khe**: Bắt buộc đặt trước thời điểm kích hoạt ít nhất 4 tiếng (`scheduledAt >= now + 4h`) và các phiên bảo trì theo lịch phải cách nhau ít nhất 5 tiếng (`gap >= 5h`); **Card/Banner cảnh báo "LỊCH BẢO TRÌ SẮP DIỄN RA"**: Chỉ hiển thị khi thời gian đến phiên bảo trì gần nhất $\le 1$ tiếng (ẩn hoàn toàn khi > 1 tiếng), và tuyệt đối không làm mất form lập lịch bảo trì định kỳ; Cơ chế can thiệp khẩn cấp (cho phép DUY NHẤT bảo trì khẩn cấp kích hoạt nâng cấp khi đang trong phiên bảo trì thông thường, tự động phát broadcast cảnh báo đỏ và cập nhật CSDL sang `EMERGENCY`); Cơ chế triệt tiêu thông báo trùng lặp 3 tầng (chỉ định kênh `admin.maintenance_changed` cho Admin-web, cờ `isActionInitiatorRef` bỏ qua toast socket khi admin tự thao tác, và Deduplication Debounce 1500ms tại `AlertContext`); (4) Dashboard chuẩn hóa với Bảng Hoạt động nằm ngang hàng Server Health và 2 Biểu đồ Lưu lượng/Đăng nhập Full-width đồng bộ kích thước; (5) AIOps Sentinel & Tường lửa tự động phong tỏa — **tạm dừng từ 2026-11-17**, mặc định tắt bằng công tắc `AIOPS_ENABLED` (Backend) / `VITE_AIOPS_ENABLED` (Admin-web), xem `docs/Admin-web/09-aiops-sentinel-and-quarantine.md`, mục "Trạng thái: tạm dừng" (giám sát 13 chỉ số, Threat Score đa vector theo quy mô tải người dùng CCU, Lá chắn bảo vệ IP Admin Hybrid kết hợp cấu hình tĩnh qua .env `ADMIN_TRUSTED_IPS` và tự động đăng ký động theo phiên đăng nhập khi Admin đổi vị trí/thiết bị, Early Token Decoder phân quyền tác nhân 2 tầng Admin/User/System/Guest; Kiến trúc Lưu Trữ Bền Vững 3 Bảng Quan Hệ N-N `aiops_ip_quarantine`, `aiops_account_quarantine`, `aiops_quarantine_incident_link` phục vụ kiểm soát bảo mật và điều tra an ninh chéo; **Chính sách An ninh IP Chuẩn PO**: Loại bỏ hoàn toàn chặn IP vĩnh viễn (Permanent IP Ban), chỉ tạm khóa IP 4 giờ (`TEMPORARY` kèm `expires_at = now + 4h`) khi phát hiện tấn công hoặc khi Admin thao tác thủ công nhằm tránh ảnh hưởng người dùng chung dải mạng/NAT/Wi-Fi công cộng; CSDL PostgreSQL thiết lập Check Constraint `chk_aiops_ip_quarantine_no_permanent` và `chk_aiops_ip_quarantine_temp_has_expiry` cấm vĩnh viễn trạng thái `PERMANENT` đối với địa chỉ IP; cơ chế Hydration RAM $O(1) < 1\text{ms}$ Zero-loss on restart); (6) Quản Lý Thanh Toán & Kênh PayOS Thật (`/payments`): Theo dõi doanh thu KPI, tra cứu lịch sử đơn hàng phân trang đa bộ lọc, lọc động danh sách gói cước từ CSDL, đối soát webhook PayOS kèm xác thực chữ ký HMAC-SHA256, phân biệt đơn mẫu (`is_template`) với **Nguyên tắc Tài chính Bất Di Bất Dịch**: Đơn mẫu chỉ dùng để kiểm tra tình trạng kết nối PayOS và webhook, TUYỆT ĐỐI KHÔNG tính vào Doanh thu thực nhận và các chỉ số kinh doanh (Tổng đơn, Thành công, Tỷ lệ) ở cả Backend, Admin-web và Client-app; Backend mặc định lọc `is_template = false` cho `getPaymentSummaryStats` và `findOrdersByAccount`; Webhook đơn mẫu xác nhận `PAID` để Admin đối soát realtime nhưng không kích hoạt gói Premium; Bảng đơn hàng có checkbox "Loại bỏ mẫu" để Admin linh hoạt kiểm tra log đối soát hoặc lọc đơn thật; nút Hoàn tiền thông minh (sáng khi `REFUND_PENDING`, disabled mờ khi khác), upload lưu trữ ảnh minh chứng hoàn tiền tại `src/Backend/Assets/Refunds`, modal sinh mã QR Napas 247 PayOS chỉ tạo đơn khi nhấn nút `+ Đơn PENDING`, và cơ chế Tự động đối soát tức thì (Just-in-Time Sync - JIT Sync) khi xem chi tiết hoặc polling trạng thái: tự động kiểm tra cổng PayOS khi đơn ở trạng thái `PENDING`, phát hiện tức thì các đơn bị Hủy (`CANCELLED`) hoặc Hết hạn (`EXPIRED`) trên PayOS mà không cần phụ thuộc Webhook, đồng thời tự động triệt tiêu `qr_url` và `checkout_url` trong CSDL và phát Socket đồng bộ thời gian thực cho Admin-web và Client-app. Xem chi tiết tại `docs/Payment/PAYMENT_WORKFLOW_SPEC.md`; (7) Quản Lý Tính Năng & Phân Quyền 4 Trụ Cột Đa Tầng (`/permissions`): Xóa bỏ hoàn toàn dạng card/box màu mè trẻ em; tái thiết kế thành **Bảng Ma Trận Dữ Liệu Phẳng Mật Độ Cao (Data-Dense Minimalist Matrix Table)** chuẩn Enterprise B2B SaaS (Linear, Stripe) với Segmented Pill Tab Switcher (`ALL` Đối chiếu 2 gói gộp rowSpan=2, `Basic`, `Premium`). Thể hiện trực tiếp và trọn vẹn **4 Trụ Cột Phân Quyền**: (a) **Trụ 1: Truy Cập (Access)** — Switch toggle phẳng Bật/Khóa; (b) **Trụ 2: Định Mức (Quota / Limit)** — Input số trần tài nguyên hoặc Checkbox ∞ Vô hạn; (c) **Trụ 3: Phạm Vi (Scope)** — Tag tóm tắt tham số logic (`PDF, Excel`, `Model Edge 250MB`...) kèm Drawer Inspector chỉnh sửa JSON Schema; (d) **Trụ 4: Chính Sách Hạ Cấp (Downgrade Policy)** — Dropdown trên từng dòng với 5 chính sách chuẩn: `BLOCK_CREATE` (Chặn tạo mới), `LOCK_FEATURE` (Khóa tính năng), `READ_ONLY` (Chỉ xem), `GRACE_PERIOD_3D` (Ân hạn 3 ngày), `FALLBACK_DEFAULT` (Về mặc định). Cơ sở dữ liệu lưu trữ 36 tính năng chuẩn theo 13 phân hệ (`feature`) và 72 bản ghi phân quyền 4 trụ cột (`account_type_permission`), phát sóng Socket.io thời gian thực tới Client-app. Chi tiết tại `docs/Functional-Mobile/4_TRU_COT.md`; (8) Quản Trị Bảo Mật Admin & Fluid Responsive Layout v2.5: (a) Quản lý tài khoản Admin: Thêm cột CSDL `is_first_login` và `created_by_admin_id` (Migration 34); Modal bắt buộc đổi mật khẩu & PIN 6 số khi đăng nhập lần đầu (`FirstLoginModal`), không thể tắt/bỏ qua, cập nhật tức thì vào CSDL và duy trì phiên làm việc; (b) Tab Quản lý Admin bên trong Cài đặt hệ thống (`SettingsModal`): 3 chức năng tích hợp gồm Đổi mã PIN (yêu cầu mật khẩu + PIN cũ), Đổi mật khẩu (yêu cầu mật khẩu hiện tại + mã PIN hiện tại đang dùng của admin đó, đã chuẩn hóa nhãn và thông báo rõ ràng), Cấp tài khoản admin mới (nhập username/email $\rightarrow$ xác thực PIN của admin người cấp $\rightarrow$ khởi tạo mặc định pass/pin 123456 và gán `is_first_login = true`); (c) Sửa lỗi Auto-lock văng ra Login: Interceptor trong `axios-client.js` triệt tiêu điều hướng 401 khi `isLocked === true`, bảo toàn tuyệt đối phiên làm việc sau khi mở khóa an toàn; (d) Giao diện Fluid Responsive toàn hệ thống: Tự động co dãn mượt mà trên mọi mức zoom trình duyệt 50% - 200%, Sidebar hỗ trợ Mini-mode 76px icon-only trên desktop và trượt drawer trên mobile kèm backdrop, container fluid nới rộng `max-w-[1720px]`, các bảng dữ liệu cuộn ngang độc lập không làm vỡ layout; (e) Cơ chế Xác thực Thứ Cấp & Ràng Buộc Bảo Mật Mật Khẩu/Mã PIN (v2.6): Triệt tiêu hoàn toàn lỗi văng ra Login khi nhập sai mã PIN: Backend chuẩn hóa HTTP Status Code cho sai PIN từ 401 sang 400 Bad Request tại verifySecurityAction và createAdminAccount; Frontend axios-client.js Response Interceptor bổ sung bộ lọc danh sách trắng isSecurityVerificationUrl (/verify-security-action, /change-pin, /change-password, /create-admin) chặn đứng hoàn toàn việc xóa JWT token và điều hướng logout, bảo toàn 100% phiên làm việc và trạng thái form/modal hiện tại khi nhập sai PIN; Bổ sung Validation toàn diện cho Đổi mã PIN & Đổi mật khẩu: Chặn mã PIN mới trùng PIN cũ (samePin), chặn Mật khẩu mới trùng Mật khẩu cũ (samePassword) ở cả Client-side và Server-side; Toàn bộ các ô nhập PIN được chuẩn hóa chỉ cho phép nhập số (inputMode="numeric", pattern="[0-9]*", maxLength={6}, regex replace(/\D/g, '')); (9) Tối Ưu Bảng Điều Khiển Dashboard & Chuẩn Hóa Uptime Thực Tế (v2.7): Thẻ "Uptime Hệ thống" tính theo công thức chuẩn PO: Tỷ lệ thời gian chạy thực tế trên tổng thời gian từ lúc bắt đầu chạy ($T_{\text{chạy}} / T_{\text{tổng}} \times 100\%$, tự động khấu trừ thời gian bảo trì, cập nhật lại từng phút kể cả khi đang bảo trì); loại bỏ hoàn toàn dòng chữ "Chuẩn SLA 30 ngày (Không gián đoạn)"; Bảng Hoạt động gần đây loại bỏ hoàn toàn hiệu ứng lượn sóng nhấp nháy dư thừa (`animate-pulse` trên dòng bảng và `animate-ping` trên badge Real-time); mở rộng cột "Hành động" gấp đôi (x2) từ w-[12%] min-w-[85px] lên w-[24%] min-w-[170px], nâng chiều rộng tối thiểu của bảng lên min-w-[860px], hiển thị trọn vẹn và thoáng đãng nội dung hành động cùng badge module; Tab Sức khỏe hệ thống (`ServerHealthPanel.jsx`) đồng bộ `uptimeData` khớp 100% với Card Uptime Dashboard cả về % Uptime và thời lượng chạy thực tế; (10) Logic Quản Lý Danh Mục Chuẩn Hóa (v2.8): Xóa mềm danh mục an toàn (giữ nguyên trọn vẹn bộ từ khóa keywords và quan hệ dữ liệu liên quan, chỉ đánh dấu Delete_at), Khôi phục danh mục (khi tạo danh mục trùng tên với danh mục đã xóa mềm thì chỉ bỏ xóa mềm Delete_at = null, bảo tồn 100% dữ liệu danh mục hiện có); (11) Tinh Chỉnh Vận Hành Trang Bảo Trì & Thông Báo Hệ Thống (v2.9): Header trang loại bỏ hoàn toàn icon construction; Form Lập Lịch Bảo Trì Kỹ Thuật Định Kỳ: mặc định phát thông báo tới Client-app và Admin-web khi kích hoạt; tích hợp checkbox "Bảo trì khẩn cấp" bị chặn (disabled) khi bảo trì khẩn cấp đã được kích hoạt (maintenance.active && maintenance.isEmergency) và không bị chặn khi đang bảo trì định kỳ hoặc có lịch định kỳ; khi tick khẩn cấp, form tự động ẩn/bỏ bắt buộc chọn thời gian, chuyển nút submit sang màu đỏ "Kích hoạt bảo trì khẩn cấp" và mở modal xác nhận an toàn; cơ chế bảo trì khẩn cấp đè trực tiếp lên bảo trì định kỳ, tự động quét và hủy các đợt bảo trì định kỳ bị dính khung thời gian (isOverlapping), tự động chuyển trạng thái sang CANCELLED trong CSDL; (12) Theo Dõi Thiết Bị & IP Người Dùng (Device & IP Tracking Engine - Migration 35): Bảng CSDL `account_device_history` lưu vết lịch sử thiết bị và địa chỉ IP mỗi lần người dùng đăng nhập hoặc truy cập app; Quy tắc Diff Check chuẩn PO: Khi người dùng truy cập tiếp tục sử dụng nhưng IP và Thiết bị KHÔNG thay đổi thì UPDATE `last_active_at` (không tạo dòng rác trùng lặp), nếu IP hoặc Thiết bị thay đổi thì INSERT dòng mới (Append-only, tuyệt đối không ghi đè, bảo toàn 100% dấu vết); Tuân thủ Nghị định 13/2023/NĐ-CP (Masked IP `113.161.xx.xx`) và In-Memory Throttle Cache 60s chống nghẽn CSDL khi ứng dụng gọi API liên tục trong cùng phiên làm việc; Vượt qua 100% bộ kiểm thử 2 tầng (2-Tier Test Suite); (13) Chuẩn Hóa Khả Năng Chống Chịu AI Chatbot & Gia Đình (Đơn 61): Chatbot Gemini 60s timeout fallback graceful stream (chỉ ngắt khi signal client thật sự aborted, tránh treo luồng SSE), Circuit Breaker tích hợp `boQuaLoi` không đếm hành động người dùng bấm Dừng là lỗi LLM tránh mở ngắt mạch nhầm, sửa lỗi cửa sổ sliding window `quaCuaSo` so sánh trước khi gán `lastFailureTime`, Household email invite chặn chặt ký tự ngoài ASCII in được (Regex `/[^ -~]/`); (14) Chuẩn Hóa Cổng Thanh Toán PayOS & Đối Soát Tài Chính 2 Tầng (Đơn 62): Triệt tiêu hoàn toàn tài khoản cá nhân ghi cứng trong backend và admin-web, tự động ném 502 khi PayOS không trả thông tin nhận tiền; JIT Sync và Webhook đồng bộ quy trình thống nhất (`xuLyTienVaoDon`), xử lý `UNDERPAID` chuyển `REFUND_PENDING` và `PAID` thừa tiền chuyển `WAITING_CONFIRMATION`; Webhook hợp lệ tới đơn `CANCELLED` tự động chuyển `REFUND_PENDING` và phát socket cảnh báo admin; Khử lỗi trùng lặp giao dịch (bỏ ghi đúp `payment_transaction` khi duyệt đơn chuyển thừa `confirmUpgrade`); Hàm `docGioPayOS` chuẩn hóa múi giờ +07:00 an toàn trên mọi môi trường máy chủ. |



### 3.2 Chi Tiết Kiến Trúc Backend

#### 3.2.1 Cấu Trúc Module

Mỗi module backend có cấu trúc thư mục chuẩn:

```
ModuleName/
├── controllers/         # Xử lý request/response, validation
├── services/            # Business logic, gọi repository, emit event
├── repositories/        # Tương tác database (ORM/query builder)
├── models/              # Định nghĩa schema (Prisma)
├── events/              # Định nghĩa event names, payloads
├── queue/               # BullMQ jobs (nếu module có xử lý nặng)
└── index.js             # Export module, khai báo routes
```

#### 3.2.2 Giao Tiếp Giữa Các Module

| Cơ chế | Mục đích | Ví dụ |
|--------|----------|------|
| **HTTP Synchronous** | Request cần phản hồi tức thì | Lấy danh sách giao dịch, tạo ví mới |
| **Event-Driven (Async)** | Tác vụ không cần phản hồi ngay | `transaction.created` → AI phân loại, Analytics cập nhật, Notification gửi thông báo |

> Vì là monolithic, các module gọi trực tiếp service của nhau qua dependency injection (không cần gọi API network).

#### 3.2.3 Xử Lý Bất Đồng Bộ — BullMQ + Redis

| Job Type | Mô tả |
|----------|-------|
| `ai-classify-transaction` | Gọi AI model phân loại danh mục cho giao dịch |
| `ocr-process-receipt` | Xử lý ảnh hóa đơn, trích xuất thông tin |
| `bank-webhook` | Xử lý webhook biến động số dư từ Casso (tạo Transaction bất đồng bộ) |
| `send-notification` | Gửi email/push notification |

> **Lưu ý**: SMS parsing chạy **offline trên Mobile** (không qua backend). Sync xử lý **đồng bộ qua REST API** (`/api/sync/push`), không cần queue.

- **Redis**: Cache dữ liệu truy cập nhiều (danh mục, tỉ giá) + broker cho BullMQ + Token-Bucket Rate Limiter (15 req/m) & Snapshot Cache (TTL 120s) cho AI Chatbot (DeepSeek; OCR và phân loại dùng Gemini 3.5 Flash).
> 🆕 **2026-10-16 (Redis Provider Switcher)**: Hệ thống tích hợp bộ phân giải kết nối đa nhà cung cấp `src/Backend/config/redis.resolver.js` qua biến môi trường `REDIS_PROVIDER` (`railway` | `upstash` | `local`). Mặc định kích hoạt `railway` (`REDIS_RAILWAY_URL`) để vận hành BullMQ 24/7 không giới hạn số lượng lệnh request (Unlimited Commands), đồng thời vẫn bảo toàn `REDIS_UPSTASH_URL` trong `.env` để có thể chuyển đổi tức thì khi cần kiểm thử.
> **Lưu ý cài đặt Backend**: Khi kéo mã nguồn mới nhất từ Git, cần chạy `npm install` tại thư mục `src/Backend` để cài đặt đầy đủ các gói: `@google/generative-ai`, `ioredis`, `express-rate-limit`. Kiểm tra kết nối Redis bằng lệnh: `npm run redis:test`.

#### 3.2.4 Database — PostgreSQL (PersonFinance)

- **ORM**: Prisma (`src/Backend/prisma/schema.prisma`, 34 model, đếm 2026-11-23; CSDL có 37 bảng)
- **Môi trường**: Production và CSDL dùng chung là Supabase (PostgreSQL); dev / test dùng PostgreSQL cục bộ (CSDL thử riêng, đặt qua `TEST_DATABASE_URL`).
- **Schema**: `public`
- Lược đồ cài mới: một tệp `src/Backend/database/FlowMoney_Schema.sql` (dựng 2026-11-23 từ lược đồ thật của CSDL vận hành, gồm migration đến 56; các tệp `N_*.sql` cũ đã gộp và xoá); cấu trúc bảng hiện hành mô tả ở `docs/Rule_Project/New_Database.md` (nguồn sự thật hơn các sơ đồ trong mục này).

> **Quy trình thay đổi CSDL (DB Guard, thay quy định 2026-08-18):**
> 1. Viết DDL vào `database/N_*.sql` lũy đẳng (N = số lớn nhất đã gộp + 1, bắt đầu từ 57).
> 2. Áp bằng script có kiểm soát `scripts/apply_migration_file.js` (Supabase chỉ áp khi Chủ dự án xác nhận).
> 3. Cập nhật `prisma/schema.prisma` → `npm run prisma:generate` → `npm run db:verify-indexes`.
> 4. Gộp vào lược đồ cài mới: `node scripts/gop-migration.js database/N_*.sql`, rồi xoá tệp `N`.
> 5. **Cấm** `prisma migrate dev` / `prisma db push` trên Supabase / Production: Prisma không giữ partial index và trigger pháp lý (`scripts/db-guard.js` chặn).
>
> **Quy tắc bắt buộc khác**: Khi có sự thay đổi CSDL, luôn phải cập nhật Module Sync theo CSDL mới - theo template Sync đã có & đang dùng.

> Sơ đồ và mô tả bảng dưới đây là bản thiết kế 2026-08; các bảng thêm sau (gia đình, thanh toán, AIOps, `account_device_history`, `privacy_policy`, `policy_acceptance`, `data_export_request`, `data_incident`…) xem `docs/Rule_Project/New_Database.md`.

##### Sơ đồ quan hệ (11 bảng — cập nhật 2026-08-12)

```
Role (1) ──▶ Account (N) ──▶ User (1)
                │
                ├──▶ RefreshToken (N)
                ├──▶ Category (N)      ← UUID PK
                ├──▶ AuditLog (N)
                ├──▶ Wallet (N)        ← UUID PK, sync từ client
                ├──▶ Transaction (N)   ← UUID PK, FK→Wallet, FK→Category
                ├──▶ Budget (N)        ← UUID PK, FK→Category
                ├──▶ Bill (N)          ← UUID PK
                └──▶ Goal (N)          ← UUID PK
```

> 🆕 **2026-08-17 (12 bảng)**: Thêm bảng `otp_code` phục vụ luồng Quên mật khẩu và Đổi email.

##### Bảng otp_code (🆕 2026-08-17)
| Cột | Kiểu | Mô tả |
|-----|------|-------|
| `id` | INT PK (auto) | ID bản ghi |
| `email` | VARCHAR(100) | Email nhận OTP |
| `code_hash` | VARCHAR(255) | SHA-256 của OTP gốc (không lưu OTP plaintext) |
| `purpose` | VARCHAR(30) | `'reset_password'` hoặc `'change_email'` |
| `is_used` | BOOLEAN | Đã sử dụng chưa (set `true` ngay sau verify) |
| `expires_at` | TIMESTAMP | Thời điểm hết hạn (`now + 10 phút`) |
| `created_at` | TIMESTAMP | Ngày tạo |
| **Indexes** | `(email, purpose)`, `(expires_at)` | Tối ưu query tìm OTP hợp lệ |

##### Bảng Role
| Cột | Kiểu | Mô tả |
|-----|------|-------|
| `idrole` | INT PK (auto) | 1=admin, 2=user |
| `rolename` | VARCHAR(50) UNIQUE | Tên quyền |
| `description` | VARCHAR(255) | Mô tả |

##### Bảng Account
| Cột | Kiểu | Mô tả |
|-----|------|-------|
| `idaccount` | INT PK (auto) | ID tài khoản |
| `username` | VARCHAR(255) | Tên đăng nhập |
| `email` | VARCHAR(100) | Email (Partial Unique `WHERE Delete_at IS NULL`) |
| `password` | VARCHAR(255) | Mật khẩu (bcrypt hash) |
| `status` | VARCHAR(20) | `Active` / `Inactive` / `PendingDelete` / `Deleted` |
| `type` | VARCHAR(20) | `Basic` / `Premium` |
| `Reason_Inactive` | TEXT NULL | Lý do vô hiệu hóa tài khoản (khi status = Inactive) |
| `Countdown` | INT NULL | Số ngày đếm ngược chờ xóa (30 ngày khi PendingDelete, null khi Active/Deleted) |
| `delete_at` | TIMESTAMP NULL | Thời điểm xóa mềm |
| `created_at` | TIMESTAMP | Ngày tạo |
| `updated_at` | TIMESTAMP | Ngày cập nhật |
| `idrole` | INT FK→Role | 1=admin, 2=user |

> 🆕 **2026-09-09**: Hỗ trợ 4 trạng thái chuẩn hóa (`Active`: xanh lá, `Inactive`: xám xanh, `PendingDelete`: vàng, `Deleted`: đỏ). Cột `Reason_Inactive` lưu lý do quản trị viên vô hiệu hóa tài khoản. Cột `Countdown` lưu số ngày đếm ngược chờ xóa (30 ngày) do người dùng yêu cầu, được cập nhật tự động vào 00:00:00 UTC+7 hàng ngày (`scheduler.service.js`). Khi về 0, hệ thống tự động xóa mềm. Trên Admin-web, tài khoản `PendingDelete` ở chế độ chỉ xem, khóa toàn bộ thao tác quản trị.

##### Bảng User
| Cột | Kiểu | Mô tả |
|-----|------|-------|
| `iduser` | INT PK (auto) | ID người dùng |
| `fullname` | VARCHAR(100) | Họ tên |
| `email` | VARCHAR(100) UNIQUE | Email |
| `phone` | VARCHAR(15) | Số điện thoại |
| `address` | VARCHAR(255) | Địa chỉ |
| `location` | CHAR(5) | Mã khu vực |
| `created_at` | TIMESTAMP | Ngày tạo |
| `updated_at` | TIMESTAMP | Ngày cập nhật |
| `idaccount` | INT FK→Account UNIQUE | 1-1 với Account |

##### Bảng Category (🔄 2026-08-12 — UUID PK)
| Cột | Kiểu | Mô tả |
|-----|------|-------|
| `uuid` | VARCHAR(36) PK | UUID — Primary Key, đồng bộ với Client-app |
| `idcategory` | INT UNIQUE (auto) | ID số (giữ lại cho backward compat) |
| `namecategory` | VARCHAR(100) | Tên danh mục |
| `classify` | VARCHAR(10) | `thu` / `chi` / `vay/no` |
| `is_default` | BOOLEAN | Danh mục mặc định hệ thống? |
| `created_by` | INT FK→Account | Người tạo |
| `created_at` / `updated_at` | TIMESTAMP | Thời gian |
| **Indexes** | `idx_category_uuid` (uuid), `category_idcategory_unique` (idcategory) | |

##### Bảng AuditLog (🔄 Cập nhật 2026-08-28 — Ghi nhận request real-time, Req_status & Reason)
| Cột | Kiểu | Mô tả |
|-----|------|-------|
| `Idlog` | INT PK (auto) | ID log |
| `Idaccount` | INT FK→Account | Tài khoản thực hiện yêu cầu |
| `Request` | VARCHAR(200) | Tên thao tác / endpoint yêu cầu (ví dụ: `Đăng nhập hệ thống`, `Khóa tài khoản`, `Mở khóa tài khoản`) |
| `Req_status` | VARCHAR(20) | Trạng thái yêu cầu: `Accepted`, `Rejected`, `Interrupted`, `Pending`, `Processing`, `Pass`, `Fail` |
| `Reason` | VARCHAR(200) NULL | Lý do kết quả các Req bị chặn, bị ngắt quãng, xử lý thất bại (401, 403, 429, 400, 500, Interrupted) |
| `TimeReq` | TIMESTAMP | Thời điểm backend tiếp nhận yêu cầu |
| `TimeRes` | TIMESTAMP | Thời điểm backend xử lý xong và phản hồi |
| **Indexes** | `idx_auditlog_account` (`Idaccount`), `idx_auditlog_timereq` (`TimeReq`) | Tối ưu truy vấn phân trang và thống kê |

##### Bảng RefreshToken
| Cột | Kiểu | Mô tả |
|-----|------|-------|
| `idtoken` | INT PK (auto) | ID token |
| `token_hash` | VARCHAR(255) UNIQUE | SHA-256 của refresh token |
| `idaccount` | INT FK→Account | Tài khoản sở hữu |
| `idrole` | INT DEFAULT 2 | 1=admin, 2=user |
| `expiry` | TIMESTAMP | Thời gian hết hạn |
| `revoked` | BOOLEAN DEFAULT FALSE | Đã thu hồi? |
| `device_name` | VARCHAR(100) | Tên thiết bị |
| `ip_address` | VARCHAR(45) | IP lúc cấp |
| `user_agent` | TEXT | User-Agent |
| `created_at` | TIMESTAMP | Thời gian tạo |
| `updated_at` | TIMESTAMP | Thời gian cập nhật |
| **Indexes** | `token_hash`, `idaccount`, `expiry`, `revoked` | |
| **Trigger** | `updated_at` tự động cập nhật | |
| **Constraint** | `expiry > created_at` | |

##### Bảng Wallet (🆕 2026-08-11)
| Cột | Kiểu | Mô tả |
|-----|------|-------|
| `id` | VARCHAR(36) PK | UUID do client tạo |
| `idaccount` | INT FK→Account | Chủ sở hữu |
| `name` | VARCHAR(100) | Tên ví |
| `type` | VARCHAR(20) DEFAULT 'cash' | cash/bank/ewallet/investment/debt |
| `balance` | DECIMAL(15,2) | Số dư |
| `currency` | VARCHAR(10) DEFAULT 'VND' | Tiền tệ |
| `icon` | VARCHAR(50) | Icon |
| `colour` | VARCHAR(10) | Màu sắc |
| `is_default` | BOOLEAN | Ví mặc định? |
| `is_deleted` | BOOLEAN DEFAULT FALSE | Soft delete |
| `updated_at` | TIMESTAMP NOT NULL | Dùng cho LWW conflict |
| `created_at` | TIMESTAMP | |
| **Indexes** | `idaccount`, `updated_at` | |

##### Bảng Transaction (🆕 2026-08-11)
| Cột | Kiểu | Mô tả |
|-----|------|-------|
| `id` | VARCHAR(36) PK | UUID do client tạo |
| `idaccount` | INT FK→Account | Chủ sở hữu |
| `wallet_id` | VARCHAR(36) FK→Wallet | Ví chứa giao dịch |
| `category_id` | VARCHAR(36) NULL FK→Category | UUID của category (null cho transfer) |
| `amount` | DECIMAL(15,2) | Số tiền |
| `type` | VARCHAR(20) | thu/chi/transfer/adjustment |
| `note` | TEXT | Ghi chú |
| `date` | TIMESTAMP | Ngày giao dịch |
| `images` | TEXT DEFAULT '[]' | JSON array ảnh hóa đơn |
| `is_deleted` | BOOLEAN DEFAULT FALSE | Soft delete |
| `updated_at` | TIMESTAMP NOT NULL | Dùng cho LWW conflict |
| `created_at` | TIMESTAMP | |
| **Indexes** | `idaccount`, `wallet_id`, `date`, `updated_at` | |

##### Bảng Budget (🆕 2026-08-11)
| Cột | Kiểu | Mô tả |
|-----|------|-------|
| `id` | VARCHAR(36) PK | UUID do client tạo |
| `idaccount` | INT FK→Account | Chủ sở hữu |
| `category_id` | VARCHAR(36) NULL FK→Category | UUID danh mục |
| `amount` | DECIMAL(15,2) | Hạn mức |
| `period` | VARCHAR(20) DEFAULT 'monthly' | weekly/monthly/yearly |
| `start_date` / `end_date` | TIMESTAMP | Thời gian áp dụng |
| `is_deleted` | BOOLEAN DEFAULT FALSE | Soft delete |
| `updated_at` | TIMESTAMP NOT NULL | |
| **Indexes** | `idaccount` | |

##### Bảng Bill (🆕 2026-08-11)
| Cột | Kiểu | Mô tả |
|-----|------|-------|
| `id` | VARCHAR(36) PK | UUID do client tạo |
| `idaccount` | INT FK→Account | Chủ sở hữu |
| `name` | VARCHAR(100) | Tên hóa đơn |
| `amount` | DECIMAL(15,2) | Số tiền |
| `due_date` | TIMESTAMP | Ngày đến hạn |
| `is_paid` | BOOLEAN | Đã thanh toán? |
| `recurrence` | VARCHAR(20) DEFAULT 'monthly' | once/weekly/monthly/yearly |
| `is_deleted` | BOOLEAN DEFAULT FALSE | Soft delete |
| `updated_at` | TIMESTAMP NOT NULL | |
| **Indexes** | `idaccount` | |

##### Bảng Goal (🆕 2026-08-11)
| Cột | Kiểu | Mô tả |
|-----|------|-------|
| `id` | VARCHAR(36) PK | UUID do client tạo |
| `idaccount` | INT FK→Account | Chủ sở hữu |
| `name` | VARCHAR(100) | Tên mục tiêu |
| `target_amount` | DECIMAL(15,2) | Số tiền mục tiêu |
| `current_amount` | DECIMAL(15,2) DEFAULT 0 | Đã tiết kiệm |
| `target_date` | TIMESTAMP | Ngày đích |
| `is_completed` | BOOLEAN DEFAULT FALSE | Đã hoàn thành? |
| `is_deleted` | BOOLEAN DEFAULT FALSE | Soft delete |
| `updated_at` | TIMESTAMP NOT NULL | |
| **Indexes** | `idaccount` | |

#### 3.2.5 Xác Thực & Phân Quyền

- **JWT**: Access token + Refresh token
  - Admin: Access 15 phút, Refresh 7 ngày
  - User/Mobile: Access 7 ngày, Refresh 90 ngày
- **Token Rotation**: Mỗi lần refresh → revoke token cũ, cấp token mới
- **Reuse Detection**: Dùng token đã revoked → revoke toàn bộ token của user
- **RefreshToken lưu trong DB**: Bảng `RefreshToken`, hash SHA-256, không lưu plaintext
- **Middleware**: `authenticate` (bắt buộc), `authenticateOptional` (không bắt buộc), `authorize('admin'|'user')`
- **RBAC**: `idrole=1` (admin), `idrole=2` (user)
- **API Auth**:
  - `POST /api/auth/login` — Đăng nhập (public, dùng chung admin & user)
  - `POST /api/auth/refresh` — Làm mới token (public)
  - `GET /api/auth/me` — Lấy thông tin từ token (cần Bearer token)
  - `POST /api/auth/logout` — Đăng xuất, revoke tất cả token (cần Bearer token)

> 🆕 **2026-08-17 — Endpoints bổ sung (chưa implement, Backend cần làm):**
>
> | Method | Endpoint | Auth | Mô tả |
> |--------|----------|------|-------|
> | POST | `/api/auth/forgot-password` | Public | Gửi OTP qua email để khôi phục mật khẩu |
> | POST | `/api/auth/verify-otp` | Public | Xác minh OTP → trả `reset_token` JWT 15 phút |
> | POST | `/api/auth/reset-password` | Public | Đặt lại mật khẩu bằng `reset_token` |
> | PATCH | `/api/auth/change-password` | JWT | Đổi mật khẩu + revoke toàn bộ session |
> | DELETE | `/api/auth/account` | JWT | Xóa mềm tài khoản (`status='Deleted'`) |
> | GET | `/api/auth/profile` | JWT | Lấy thông tin User đầy đủ |
> | PATCH | `/api/auth/profile` | JWT | Cập nhật fullname, phone, address, location |
> | POST | `/api/auth/profile/request-email-change` | JWT | Gửi OTP xác minh đến email mới |
> | PATCH | `/api/auth/profile/confirm-email-change` | JWT | Xác nhận OTP → cập nhật email |
>
> Xem tài liệu đầy đủ: `docs/superpowers/specs/2026-08-17-auth-backend-implementation-guide.md`

#### 3.2.6 Module Notification Hub & Giám Sát Cảnh Báo Hệ Thống (🆕 2026-09-29)

- **Hub điều phối thông báo đa kênh**:
  - **Lưu trữ nhẹ tự dọn dẹp (`NotificationStore`)**: Dùng Redis List kết hợp In-Memory fallback, cắt tỉa tối đa 50 thông báo gần nhất/tài khoản và Admin, TTL 30 ngày, hoàn toàn không can thiệp schema PostgreSQL (`Zero Schema Conflict`).
  - **Kênh Realtime User (Socket.io)**: Room cá nhân `account_${idaccount}` (bảo mật qua JWT): `account.countdown`, `system.broadcast`, `user.notification`, `ocr.completed`, `ocr.duplicate`, `sync.completed`.
  - **Kênh Realtime Admin (Socket.io)**: Room `admin_room` (chỉ Admin): `admin.notification` với 3 cấp độ cảnh báo (`CRITICAL`, `WARNING`, `INFO`). Tích hợp cảnh báo quá tải Event Loop Lag và cắt tải (Load Shedding Debounce 30s).
  - **Kênh Email Bất Đồng Bộ (BullMQ)**: Worker `notification.worker.js` xử lý hàng đợi `send-notification` với exponential backoff.
- **REST Endpoints**:
  - `GET /api/notifications` — Lấy danh sách thông báo người dùng (phân trang, lọc `unreadOnly`)
  - `GET /api/notifications/unread-count` — Đếm số thông báo người dùng chưa đọc
  - `PATCH /api/notifications/:id/read` — Đánh dấu thông báo đã đọc
  - `POST /api/notifications/read-all` — Đánh dấu tất cả thông báo đã đọc
  - `GET /api/notifications/admin` — Lấy cảnh báo hệ thống cho Admin-web
  - `PATCH /api/notifications/admin/:id/read` — Đánh dấu cảnh báo Admin đã đọc
  - `POST /api/notifications/broadcast` — Admin phát thông báo toàn hệ thống (lịch sử: `GET /api/notifications/broadcast/history`)
- **Tài liệu chi tiết**:
  - Backend: [`docs/Notification/Notification_Backend.md`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/docs/Notification/Notification_Backend.md)
  - Admin-web: [`docs/Notification/Notification_Admin-web.md`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/docs/Notification/Notification_Admin-web.md)
  - Client-app: [`docs/Notification/Notification_Client-app.md`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/docs/Notification/Notification_Client-app.md)

### 3.3 Kiến Trúc Client-app (Offline-first, Flutter)

> *Tài liệu chi tiết nguồn sự thật do Client-app quản lý:* [`docs/KIEN_TRUC_CLIENT_APP.md`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/docs/KIEN_TRUC_CLIENT_APP.md)

| Tầng | Công nghệ / Pattern | Mô tả |
|------|---------------------|-------|
| **Local DB** | SQLite (drift) | Mirror schema backend + `sync_status` (pending/synced/conflict) + `updated_at` |
| **Repository** | Repository Pattern | Interface ở tầng data, trả Entity (ví, giao dịch, mục tiêu, ngân sách) hoặc hàng Drift (hoá đơn, danh mục); chỉ đọc/ghi SQLite — mạng là việc của Sync Engine |
| **Sync Engine** | `POST /api/sync/push` + `GET /api/sync/pull` | Push mảng operations lên server (LWW) & pull data về theo `Server_update_at` |
| **Conflict Resolution** | Backend = source of truth | Ưu tiên theo timestamp (Last-Write-Wins), báo conflict nếu cần |
| **Real-time** | Socket.IO | Sự kiện là tín hiệu: client chỉ đọc tên sự kiện rồi kéo dữ liệu qua `/sync/pull` (trừ `account.force_logout` mang lý do) |
| **State Management** | BLoC + Cubit | BLoC + Cubit cho 10 màn có luồng ghi (3 Bloc, 7 Cubit); màn đọc dùng stream Drift; trạng thái màn trong widget |
| **Test quét kiến trúc** | Test đọc mã nguồn `lib/` | 29 test quét canh các luật một-định-nghĩa: tầng giao diện không cầm CSDL, chỉ một tệp import mỗi gói native, không fallback tài khoản admin… |
| **Cổng nền tảng** | Interface + bản giả | OsNotifier (thông báo), DocChuAnh (OCR ML Kit), SlmRuntime (Gemma trên máy), kênh Kotlin `flowmoney/*` — mọi ranh giới nền tảng thay được bằng bản giả trong test |
| **Chạy nền** | WorkManager (Android) | Tự trả hoá đơn / tự trích mục tiêu chạy cả khi app đóng: WorkManager đánh thức engine Flutter không giao diện, đồng bộ trong lượt nền (2026-10-10) |

- **Trigger sync**: App vào foreground, sau mỗi thay đổi (debounce), chu kỳ 15 phút
- **Business logic**: Tính số dư ví, kiểm tra ngân sách, phân loại tạm thời → xử lý trên client

### 3.4 Kiến Trúc Admin-web (ReactJS + Vite)

Đối chiếu `src/Admin-web` ngày 2026-11-14.

| Đặc điểm | Công nghệ |
|----------|-----------|
| **Khung** | React 18, Vite 5 (SPA), triển khai Vercel (`vercel.json` chuyển `/api/*` tới Render) |
| **Điều hướng** | React Router DOM 6 (`src/router/routes.jsx`, `ProtectedRoute`) |
| **Gọi API** | Axios (`src/api/*.api.js`, `axios-client.js` tự làm mới token), `VITE_API_BASE_URL` |
| **Realtime** | socket.io-client 4, phòng `admin_room` (`store/socket.context.jsx`, `hooks/useSocket.js`) |
| **Giao diện** | Tailwind CSS 4 (`@tailwindcss/postcss`, `@config` trỏ `tailwind.config.js`), token màu `--ui-*` trong `src/styles/theme.css` (Sáng / Tối), không dùng thư viện UI ngoài |
| **Thành phần dùng chung** | `src/components/ui/`: Icon, Button, PageHeader, StatCard, Card, Badge, Tabs, SearchInput, Spinner, EmptyState, Loading, DataTable, Pagination, Modal, ConfirmModal, SecurityConfirmModal, PasswordInput |
| **Trạng thái** | React Context: `auth`, `settings`, `language`, `alert`, `socket` (`src/store/`) |
| **Ngôn ngữ** | Tiếng Việt / Tiếng Anh (`src/locales/vi.js`, `en.js`, cùng bộ khóa) |
| **Xác thực** | JWT access + refresh lưu `localStorage`; khóa màn hình, đăng nhập lần đầu; thao tác nhạy cảm xác thực PIN (`SecurityConfirmModal`) |
| **Kiểm thử** | Vitest + Testing Library (`src/tests/`, hai tầng), ESLint 8 |

#### 3.4.1 Cấu trúc & Nguyên tắc thiết kế Frontend
- **Trang (`src/pages/`):** Tổng quan (`dashboard`), Giám sát an ninh (`system/AIOpsPage.jsx` + `system/aiops/`; ẩn khi công tắc `VITE_AIOPS_ENABLED` tắt, mặc định tắt từ 2026-11-17), Người dùng (`users`), Phân quyền (`system/PermissionManagementPage.jsx`), Thanh toán (`payments`), Danh mục (`categories`), Nhật ký kiểm toán (`system/AuditLogPage.jsx` + `system/audit/`: tab Sự cố dữ liệu), Bảo trì & Thông báo (`system/BroadcastPage.jsx` + `system/broadcast/`: Bảo trì, Thông báo, Chính sách); Đăng nhập, Quên mật khẩu (`auth`); trang công khai Kết quả thanh toán `/payment/success`, `/payment/cancel` (`payment/PaymentResultPage.jsx`, đích `PAYOS_RETURN_URL` / `PAYOS_CANCEL_URL`). Menu 8 mục; khi AIOps tắt còn 7 mục và `/aiops` chuyển về Dashboard.
- **Khung (`src/components/layout/`):** `AppLayout`, `Sidebar`, `Header`, `SettingsModal` (+ `settings/`), `LockScreenModal`, `FirstLoginModal`.
- **Nguyên tắc:** trang dài tách khối vào thư mục con của trang; màu chỉ dùng token (không mã hex trong JSX), không cỡ chữ `text-[..px]`; chữ hiển thị lấy từ `locales`; mọi thao tác nhạy cảm qua hộp xác nhận hoặc PIN; Admin-web chỉ nhận IP đã che (xem IP đầy đủ phải nhập PIN).
- **Đặc tả và tiến độ làm lại giao diện:** `docs/superpowers/specs/2026-11-12-admin-web-giao-dien-design.md` (mục 5 là danh mục chức năng phải giữ).

### 3.5 Luồng Dữ Liệu Điển Hình

#### 3.5.1 Người Dùng Tạo Giao Dịch (Offline)

```
Client: Tạo transaction (sync_status=pending) → SQLite → UI hiển thị ngay
  ↓ (khi có mạng)
Client: POST /api/sync/push (batch operations)
  ↓
Backend: Upsert transaction (LWW) → emit transaction.created
  ↓
AI Worker: Phân loại category (bất đồng bộ)
Notification Worker: Gửi thông báo (bất đồng bộ)
  ↓
Backend → Client: Thành công → sync_status=synced
  ↓
Client: GET /api/sync/pull → cập nhật từ thiết bị khác
```

#### 3.5.2 Tự Động Hóa Từ SMS (offline — Mobile)

```
SMS ngân hàng → Mobile đọc & parse (offline, không cần internet)
  ↓
Regex/NLP trích xuất (số tiền, nội dung, ngày)
  ↓
Tạo transaction tạm (sync_status=pending) → UI hiển thị ngay
  ↓ (khi có mạng)
SyncEngine: POST /api/sync/push → Backend upsert
```

#### 3.5.3 Đồng Bộ Hàng Loạt (Sync)

```
Client: POST /api/sync/push { operations: [{entity, operation, payload}] }
  ↓
Backend: Xử lý batch → LWW conflict → 200 OK { results: [...], summary: {...} }
  ↓
Backend → Client: Danh sách kết quả + conflicts → Client cập nhật local DB
  ↓
Client: GET /api/sync/pull?since=<timestamp> → kéo data từ thiết bị khác
```

### 3.6 Bảo Mật & Hiệu Suất

| Hạng mục | Giải pháp |
|----------|-----------|
| **Bảo vệ dữ liệu & Pháp luật** | Tuân thủ 100% tài liệu [`docs/Rule_Project/Data_Security.md`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/docs/Rule_Project/Data_Security.md) (Nghị định 13/2023/NĐ-CP, chuẩn PCI-DSS, OWASP): Phân loại 23 nhóm dữ liệu nhạy cảm, tối thiểu hóa dữ liệu (Data Minimization), User-scoped Isolation, mã hóa at-rest (AES-256) & in-transit (TLS 1.3), cấm lưu trữ CVV/mật khẩu ngân hàng/sinh trắc học trên server. |
| **Kết nối** | HTTPS toàn bộ + Reverse Proxy (`trust proxy: 1`) |
| **Rate Limiting** | `express-rate-limit`: Tự động miễn trừ cho Authenticated Users (Client-app/Admin có JWT Token); hỗ trợ tắt hoàn toàn bằng `RATE_LIMIT_MAX=0` hoặc `RATE_LIMIT_ENABLED=false` trong `.env` |
| **Input Validation** | Joi (Schema validation cho Auth, Admin, Sync, v.v.) |
| **Audit Logging** | Ghi nhận real-time mọi request vào bảng `audit_log` + broadcast qua Socket.IO (room riêng `admin_room`) |
| **Logging** | Winston (request, lỗi, queue job; tuyệt đối không log thông tin nhạy cảm/mật khẩu/OTP/token) |
| **Monitoring** | Sentry (lỗi), Prometheus/Grafana (CPU, memory, queue size) |

### 3.7 Triển Khai (Deployment)

- **Containerization**: Docker + Docker Compose (local dev), Docker Swarm (production)
- **Services**: Backend, Redis, PostgreSQL, Admin-web (static files), BullMQ worker (cùng process Node.js với `worker_threads`)
- **Environment variables**: Quản lý cấu hình theo môi trường (dev, staging, prod)

### 3.8 Mở Rộng Tương Lai

Nếu traffic tăng → tách module thành microservices riêng, giao tiếp qua message broker (RabbitMQ/Kafka) để giảm coupling.

### 3.9 Chiến Lược Cắt Giảm Chi Phí

| Dịch vụ | Giải pháp miễn phí |
|----------|-------------------|
| **Redis** | Redis Cloud free tier (30MB) / Upstash Redis free / Oracle Cloud Always Free |
| **AI Phân loại** | Hugging Face API free / OpenAI credit free / tự train model nhỏ |
| **OCR** | Tesseract.js (miễn phí) / Google Cloud Vision (1000 ảnh/tháng free) |
| **Bank Integration** | Casso gói SPONSOR (free: 12 tài khoản + 100 giao dịch/tháng) |
| **SMS Parsing** | Regex trên client → giảm tải server |
| **Hosting** | Oracle Cloud Always Free (4 ARM core, 24GB RAM) / Google Cloud e2-micro |
| **Admin-web** | Serve từ Express static middleware hoặc Vercel/Netlify (miễn phí) |
| **Client-app** | Chỉ build APK, không tốn phí server |

---

## 4. Cấu Trúc Thư Mục Dự Án

### 4.1 Backend — 6 Module (Offline-first, Modular Monolithic)

> Backend chỉ đảm nhận các chức năng cần internet: xác thực, đồng bộ, ngân hàng, AI, thông báo, quản trị. Logic nghiệp vụ cốt lõi (ví, ngân sách, giao dịch, nợ, tiết kiệm…) nằm trên Client-app.

```
ManagementFinance/
└── src/
    └── Backend/
        ├── api/
        │   ├── index.js                   # Load & gắn tất cả router
        │   ├── auth.routes.js             # /auth/*
        │   ├── sync.routes.js             # /sync
        │   ├── bank.routes.js             # /bank/*
        │   ├── ai.routes.js               # /ai/*
        │   ├── notification.routes.js     # /notification/*
        │   └── admin.routes.js            # /admin/*
        │
        ├── config/
        │   ├── index.js                   # Tổng hợp cấu hình từ .env
        │   ├── db.js                      # Kết nối PostgreSQL (Prisma)
        │   └── redis.js                   # Kết nối Redis (ioredis)
        │
        ├── core/
        │   ├── event-bus.js               # Redis Pub/Sub event bus
        │   ├── queue.js                   # BullMQ (Queue, Worker) – singleton
        │   ├── logger.js                  # Winston logger
        │   └── response-handler.js        # Chuẩn hoá API response (success/error)
        │
        ├── middleware/
        │   ├── auth.js                    # Xác thực JWT, gán req.user
        │   ├── authorize.js               # Phân quyền (rolename)
        │   ├── rate-limiter.js            # Rate limiting
        │   ├── validator.js               # Validate request input
        │   └── error-handler.js           # Global error handler
        │
        ├── modules/
        │   ├── auth/   (controller, service, repository, validation)
        │   ├── admin/  (controller, service, repository, validation)
        │   ├── sync/   (controller, service, repository, validation, events)
        │   ├── bank/   (controller, service, repository, validation, jobs)
        │   ├── ai/     (controller, service, validation, jobs)
        │   └── notification/ (controller, service, validation, jobs)
        │
        ├── workers/                       # Process worker tách biệt (nếu muốn scale)
        │   ├── ai.worker.js
        │   ├── bank.worker.js
        │   └── notification.worker.js
        │
        ├── app.js                         # Express app: middleware, routes
        ├── index.js                       # Entrypoint: DB, Redis, start server
        .env
        package.json
        prisma/                            # Prisma schema + migrations
        └── Dockerfile
```

#### 📌 4.1.1. 6 Module Backend — Vai trò

> Backend đảm nhận 6 module cần internet. Các module nghiệp vụ còn lại (Category, Wallet, Transaction, Budget, Bill, Goal, Analytics) chạy trên Mobile — Backend chỉ đồng bộ/lưu trữ dữ liệu.

| Module | Chức năng chính |
|--------|-----------------|
| **auth** | Đăng ký, đăng nhập, cấp JWT, refresh token |
| **admin** | Quản lý user, quản lý danh mục mặc định, dashboard thống kê |
| **sync** | Nhận batch operations từ client, conflict resolution |
| **bank** | Liên kết ngân hàng (Casso), số dư, lịch sử giao dịch, webhook biến động số dư |
| **ai** | Phân loại GD, OCR, phân tích hành vi, dự báo, lời khuyên, chatbot |
| **notification** | Push notification (FCM/APNs), email |

### 4.2 Admin-web — React SPA (Vite + Tailwind CSS)

Cây thư mục đối chiếu ngày 2026-11-14:

```
src/Admin-web/
├── src/
│   ├── api/          axios-client, admin, aiops, auth, notification, payment, sync (*.api.js)
│   ├── components/
│   │   ├── ui/       Icon, Button, PageHeader, StatCard, Card, Badge, Tabs, SearchInput, Spinner, EmptyState,
│   │   │             Loading, DataTable, Pagination, Modal, ConfirmModal, SecurityConfirmModal, PasswordInput
│   │   ├── layout/   AppLayout, Sidebar, Header, SettingsModal (+ settings/), LockScreenModal, FirstLoginModal
│   │   └── common/   ServerHealthPanel, UserDetailModal, UserDevices, AlertToast, LanguageToggle,
│   │                 RealtimeStatusBadge, RequestCell, TruncateCell (+ tệp tái xuất cũ, dọn ở G5)
│   ├── hooks/        useAuth, useSocket, usePagination
│   ├── pages/
│   │   ├── auth/        LoginPage, ForgotPasswordPage, AuthShell
│   │   ├── payment/     PaymentResultPage (công khai, trang PayOS trả về)
│   │   ├── dashboard/   DashboardPage
│   │   ├── users/       UserListPage
│   │   ├── payments/    PaymentHistoryPage
│   │   ├── categories/  CategoryPage
│   │   └── system/      AIOpsPage (+ aiops/), AuditLogPage (+ audit/), BroadcastPage (+ broadcast/),
│   │                    PermissionManagementPage (+ components/)
│   ├── router/       index, routes, ProtectedRoute
│   ├── store/        auth, settings, language, alert, socket (*.context.jsx)
│   ├── locales/      vi.js, en.js
│   ├── services/     sound.service.js
│   ├── styles/       theme.css (token --ui-*)
│   ├── utils/        constants, format, string, csv-exporter, device-label, audit-tags
│   ├── tests/        Vitest + Testing Library (16 tệp)
│   ├── App.jsx, main.jsx, index.css
├── tailwind.config.js, vite.config.js, vercel.json, package.json
```

#### 📌 4.2.1. Quy Chuẩn Bảng Dữ Liệu Quản Trị Enterprise (Data Tables Standard)
- **Tỷ lệ cột hài hòa cố định:** Không sử dụng tính năng kéo dãn cột thủ công (loại bỏ hoàn toàn logic resize cột) nhằm giữ bố cục giao diện nhất quán, tránh vỡ layout và tối ưu hiệu suất làm việc cho Quản trị viên.
- **Cắt chữ tự động & Tooltip (`TruncateCell`):** Văn bản vượt quá độ rộng cột được tự động ẩn và hiển thị bằng dấu ba chấm `...` (`truncate`), đồng thời gắn `title` để người dùng hover xem toàn bộ nội dung mà không gây xô lệch hàng/cột.
- **Responsive Scroll Container:** Bảng dữ liệu được bọc trong container `overflow-x-auto` với giá trị `min-w-[...]` chuẩn xác theo từng loại dữ liệu, đảm bảo không bị co rúm trên thiết bị hoặc màn hình nhỏ.

### 4.3 Client-app (Flutter + SQLite)

<!-- TODO: Thành viên khác đảm nhiệm -->
## 5. Công Nghệ Sử Dụng (Tech Stack)

### 5.1. Mô tả chung
| Module | Framework / Language | Database / Tools | Notes |
|---|---|---|---|
| **Backend** | NodeJS + ExpressJS | PostgreSQL (CSDL chính), Redis + BullMQ (cache & queue) | Modular Monolithic, Event-Driven, Layer Pattern |
| **Admin-web** | ReactJS + Vite | Tailwind CSS, React Router DOM v6, Axios, Socket.IO-client | SPA, real-time event |
| **Client-app** | Dart + Flutter | SQLite (local DB), Dio (HTTP client), BloC (state management) | Offline-first, tự động đồng bộ real-time khi có internet |

### 5.2. Chi tiết công nghệ áp dụng Backend

#### 5.2.1. Các khái niệm

##### BullMQ

**BullMQ** là thư viện hàng đợi (queue) dành cho Node.js, xây dựng trên nền tảng Redis. Là phiên bản kế thừa hiện đại của thư viện Bull, được viết lại bằng TypeScript.

BullMQ giúp quản lý và xử lý các **tác vụ nền (background jobs)** như: gửi email hàng loạt, xử lý ảnh, xuất báo cáo dữ liệu, gọi AI phân loại, OCR hóa đơn, xử lý webhook ngân hàng.

**Đặc điểm:**
- **Tiết kiệm CPU**: Dùng Redis Stream pub/sub để Redis **chủ động thông báo** cho worker khi có job mới (không polling)
- **Hỗ trợ phân tán**: Nhiều worker trên nhiều server khác nhau, cùng truy cập Redis trung tâm để lấy job
- **Nhiều tính năng**: FIFO/LIFO, ưu tiên (priority), job trì hoãn (delayed), job lặp (repeatable cron), retry với backoff

**Trong dự án**: Backend sử dụng 4 queue (định nghĩa tại `core/queue.js`):
| Queue | Mục đích |
|-------|----------|
| `ai-classify-transaction` | Gọi AI phân loại danh mục cho giao dịch |
| `ocr-process-receipt` | Xử lý ảnh hóa đơn, trích xuất thông tin |
| `bank-webhook` | Xử lý webhook biến động số dư từ Casso |
| `send-notification` | Gửi email/push notification đến user |

> SMS parsing chạy **offline trên Mobile**; Sync xử lý **đồng bộ qua REST API** — không dùng queue.

##### Queue (Hàng đợi)

**Queue** là cấu trúc dữ liệu hoạt động theo nguyên tắc **FIFO (First In, First Out)**. Trong BullMQ, hàng đợi được **lưu trữ và quản lý tập trung trong Redis**. Worker kết nối đến Redis để lấy job về xử lý.

Khác với cấu trúc dữ liệu trong bộ nhớ:
- **BullMQ Queue**: Job được lưu trong Redis (bền vững, không mất khi restart server). Một job chỉ được **một** worker nhận và xử lý.
- Có retry, backoff, job progress tracking.

##### Event Bus (Redis Pub/Sub)

**Event Bus** là mô hình trung gian cho phép các module giao tiếp mà không cần biết trực tiếp về nhau. Dùng **Redis Pub/Sub** để thực hiện:

1. **Publisher**: Module emit event đến một channel (vd: `transaction.created`)
2. **Subscriber**: Worker/Module đăng ký lắng nghe channel đó
3. **Broadcast**: Redis phát tin nhắn đến **tất cả** subscriber đang lắng nghe

**Khác biệt cốt lõi với Queue:**
| Queue (BullMQ) | Event Bus (Pub/Sub) |
|----------------|---------------------|
| 1 job → 1 worker xử lý | 1 message → tất cả subscriber nhận |
| Job lưu trong Redis (bền vững) | Message tạm thời, nếu không có subscriber → mất |

**Trong dự án**: Event Bus được triển khai tại `core/event-bus.js`. Module emit event → Notification Worker subscribe → đẩy qua Socket.IO đến admin-web.

##### Socket.IO

**Socket.IO** là thư viện JavaScript cho phép giao tiếp **real-time, hai chiều, dựa trên sự kiện** giữa client và server.

**Đặc điểm:**
- **Real-time**: Chat trực tuyến, thông báo live, dashboard cập nhật dữ liệu real-time
- **Tự động nâng cấp kết nối**: Dùng WebSocket làm giao thức chính (độ trễ thấp). Nếu không hỗ trợ → tự động fallback sang long-polling
- **Kiến trúc hướng sự kiện**: Client và Server gửi/nhận sự kiện linh hoạt (`'new notification'`, `'user.created'`, `'job.failed'`)

**Trong dự án**: Socket.IO Server tích hợp trong backend → đẩy thông báo, audit log real-time, hiệu năng hệ thống, lượng request real-time lên admin-web. Admin-web dùng `socket.io-client` để lắng nghe.

##### Webhook + Jobs

**Webhook** là cơ chế để hệ thống bên ngoài (ngân hàng, dịch vụ thanh toán, SMS gateway...) chủ động gửi dữ liệu về backend thông qua HTTP callback. Thay vì backend phải liên tục kiểm tra (polling), webhook cho phép nhận dữ liệu ngay khi có sự kiện xảy ra.

**Luồng hoạt động:**
```
Ngân hàng (bên ngoài) → POST /api/bank/webhook (có sự kiện mới)
  ↓
Backend nhận webhook → validate payload → 200 OK (xác nhận đã nhận)
  ↓ (bất đồng bộ)
Enqueue job vào BullMQ (vd: bank-webhook, ai-classify-transaction)
  ↓
Worker pick job → xử lý → lưu DB → emit event qua Event Bus
```

**+ Jobs**: Kết hợp BullMQ để xử lý webhook bất đồng bộ, đảm bảo:
- Webhook response nhanh (200 OK trong vài ms), không block
- Job có retry nếu xử lý thất bại
- Có thể theo dõi trạng thái job (completed/failed)

**Trong dự án**: Module `bank` xử lý webhook biến động số dư từ Casso → tạo Transaction. Module `ai` xử lý OCR hóa đơn. Cả hai đều đẩy job vào BullMQ để worker xử lý bất đồng bộ.

##### REST API + Emit Event

Đây là pattern kết hợp **xử lý đồng bộ (REST)** và **phát sự kiện bất đồng bộ (Event Bus)** trong cùng một luồng nghiệp vụ.

**Luồng hoạt động:**
```
Client → POST /api/sync/push (gửi batch operations)
  ↓
Controller → Service: xử lý nghiệp vụ chính (lưu DB, validate)
  ↓
Trả về 200 OK cho client ngay                     ← REST (đồng bộ)
  ↓ (song song, không block response)
EventBus.publish('transaction.created', payload)  ← Emit Event (bất đồng bộ)
  ↓
Các subscriber lắng nghe:
  ├── AI Worker: phân loại danh mục giao dịch
  └── Notification Worker: gửi thông báo qua Socket.IO
```

**Nguyên tắc:**
- **REST API**: Xử lý core business, trả response ngay cho client
- **Emit Event**: Bắn sự kiện sau khi core business hoàn tất, để module khác phản ứng (không ảnh hưởng đến response time của API)

**Trong dự án**: Pattern này được áp dụng cho tất cả module có tác động liên module. Ví dụ: `sync` module nhận batch operations → lưu DB → emit `sync.completed` → Notification module gửi thông báo real-time.

#### 5.2.2. Cách áp dụng + luồng nghiệp vụ xử lý

##### 5.2.2.1. Tổng quan — Công nghệ nào dùng ở đâu

| Công nghệ | Module áp dụng | Vai trò cụ thể |
|-----------|---------------|----------------|
| **Express + REST API** | Tất cả 6 module | Nhận request từ admin-web & client-app |
| **BullMQ** | bank, ai, notification | Xử lý job nặng bất đồng bộ (OCR, AI, email, webhook) |
| **Event Bus (Redis Pub/Sub)** | Tất cả module | Phát sự kiện liên module (transaction.created, user.registered...) |
| **Socket.IO** | notification | Push real-time: thông báo, audit log, hiệu năng hệ thống |
| **Workers** | bank, ai, notification | Process độc lập lắng nghe BullMQ queue + Event Bus |

##### 5.2.2.2. Sơ đồ liên kết các công nghệ

```
┌─────────────────────────────────────────────────────────────┐
│                       REQUEST ĐẾN                           │
│  Admin-web (REST)          Client-app (REST)    Bank (Webhook)│
└────────┬──────────────────────┬──────────────────────┬──────┘
         │                      │                      │
         ▼                      ▼                      ▼
┌─────────────────────────────────────────────────────────────┐
│                   EXPRESS ROUTER                            │
│  /auth/*  /admin/*  /sync  /bank/*  /ai/*  /notification/* │
└────────┬────────────────────────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────────────────────────────────┐
│              CONTROLLER → SERVICE → REPOSITORY              │
│  Xử lý nghiệp vụ chính (đồng bộ, trả response ngay)       │
└────────┬──────────────────────────────────────┬─────────────┘
         │                                      │
         │ (job nặng)                           │ (sự kiện nhẹ)
         ▼                                      ▼
┌─────────────────────┐              ┌─────────────────────────┐
│      BULLMQ         │              │     EVENT BUS           │
│  (Redis Queue)      │              │  (Redis Pub/Sub)        │
│                     │              │                         │
│  ai-classify        │              │  transaction.created    │
│  ocr-process        │              │  user.registered        │
│  bank-webhook       │              │  sync.completed         │
│  send-notification  │              │  transaction.classified │
│                     │              │  bank.webhook.received  │
└────────┬────────────┘              └────────┬────────────────┘
         │                                    │
         ▼                                    ▼
┌─────────────────────┐              ┌─────────────────────────┐
│     WORKERS         │              │  NOTIFICATION WORKER    │
│  (xử lý job)        │              │  (subscribe event)      │
│                     │              │          │              │
│  ai.worker.js       │              │          ▼              │
│  bank.worker.js     │              │    SOCKET.IO SERVER     │
│  notification.w.js  │              │          │              │
└────────┬────────────┘              │          ▼              │
         │                           │    ADMIN-WEB            │
         │ (job xong → emit event)   │    (real-time UI)       │
         └───────────────────────────┘                         │
                                                               │
┌──────────────────────────────────────────────────────────────┘
```

##### 5.2.2.3. Luồng nghiệp vụ theo từng module

**Module Auth** — Xác thực (REST API thuần)

```
Client → POST /api/auth/login
  → validator (kiểm tra input)
  → authController.login()
  → authService.login()
    → authRepository.findAccountByUsername() [DB: Account + Role + User]
    → bcrypt.compare(password, hash)
    → jwt.sign() → {accessToken, refreshToken}
    → hash(refreshToken) → lưu RefreshToken table
    → 200 OK {accessToken, refreshToken, user}
```

> Auth module **không** dùng BullMQ hay Event Bus — hoàn toàn đồng bộ.

**Module Admin** — Quản trị (REST API + CRUD)

```
Admin-web → GET /api/admin/getuser
  → authenticate + authorize('admin')
  → adminController.getUsers()
  → adminService.getUsers()
  → adminRepository.getAllUsers() [DB: User JOIN Account WHERE idrole=2 — lấy toàn bộ người dùng ở mọi trạng thái]
  → 200 OK [{id, fullname, email, status, reason_inactive, delete_at...}]

Admin-web → PATCH /api/admin/updatestatus/:id { status, reason_inactive }
  → authenticate + authorize('admin')
  → adminController.updateStatus()
  → adminService.updateStatus(id, req.body)
    → getUserById() → kiểm tra tồn tại + current status
    → Nếu Inactive: kiểm tra reason_inactive bắt buộc (400 Bad Request nếu thiếu)
    → updateAccountStatus(id, newStatus, reason_inactive) [DB: UPDATE account SET status, reason_inactive]
    → Nếu Inactive: emitForceLogout(idaccount, 'ACCOUNT_INACTIVE', reason) [Socket.IO → account_${idaccount}]
    → 200 OK {previousStatus, newStatus, reason_inactive}

Admin-web → DELETE /api/admin/deleteuser/:id (hoặc /api/admin/users/:id)
  → authenticate + authorize('admin')
  → adminController.deleteUser()
  → adminService.deleteUser(id)
    → getUserById() → kiểm tra tồn tại, cấm xóa tài khoản Admin (idrole=1)
    → softDeleteUser(iduser) [DB Transaction 5 bước: account deleted/delete_at, user delete_at, all wallets inactive, bank disconnected, all refreshtokens revoked]
    → invalidateAccountCache(idaccount)
    → emitForceLogout(idaccount) [Socket.IO → account_${idaccount}]
    → 200 OK {message, iduser, idaccount, username}
```

> **Cơ chế Force Logout**: Admin module phát sự kiện `account.force_logout` qua Socket.IO tới phòng `account_${idaccount}` của người dùng để cưỡng chế đăng xuất ngay lập tức nếu online. Nếu offline, trạng thái xóa lưu cố định 24/24 trong DB; khi thiết bị có internet kết nối lại, Socket handshake và HTTP auth middleware trả về mã lỗi `ACCOUNT_DELETED` (HTTP 401) để Client-app xóa token và chuyển hướng về màn hình Đăng nhập.

**Module Sync** — Đồng bộ (REST API + Emit Event)

```
Client-app → POST /api/sync/push {operations: [{entity, operation, payload}...]}
  → authenticate (user)
  → syncController.push()
  → syncService.processPush()
    → Xử lý tuần tự từng operation (LWW conflict resolution)
    → Lưu kết quả (synced/conflict/error)
    → 200 OK {results: [...], summary: {...}}
    → EventBus.publish('sync.completed', {idaccount, summary})
       ↓
       Notification Worker subscribe → Socket.IO → admin-web

Client-app → GET /api/sync/pull?since=<timestamp>
  → syncController.pull() → syncService.processPull()
    → 200 OK {data: {wallets, transactions, ...}}
```

**Module Bank** — Ngân hàng (Casso + Webhook + BullMQ Jobs)

```
Casso → POST /api/bank/webhook (biến động số dư: transaction_id, amount, transfer_type...)
  → bankController.receiveWebhook()
  → verify signature → 200 OK (xác nhận đã nhận, không xử lý ngay)
  → Enqueue job vào BullMQ: bank-webhook
     ↓
     bank.worker.js pick job
     → Chống trùng (UNIQUE provider + transaction_id)
     → Tạo Transaction (dedupe) + EventBus.publish('transaction.created')
        ↓
        Notification Worker → Socket.IO → admin-web
```

**Module AI** — Trí tuệ nhân tạo (REST API + BullMQ Jobs)

```
Client-app → POST /api/ai/classify {transactionId, description}
  → aiController.requestClassify()
  → 202 Accepted (xếp hàng, chưa có kết quả)
  → Enqueue job vào BullMQ: ai-classify-transaction
     ↓
     ai.worker.js pick job
     → Gọi AI model (OpenAI/Hugging Face) phân loại danh mục
     → Cập nhật category cho transaction trong DB
     → EventBus.publish('transaction.classified', {transactionId, category})
        ↓
        Notification Worker → Socket.IO → admin-web
```

**Module Notification** — Thông báo (Event Bus + Socket.IO)

```
Worker lắng nghe Event Bus:
  ├── 'user.registered'    → gửi email welcome
  ├── 'transaction.created'→ push notification (FCM/APNs)
  ├── 'sync.completed'     → Socket.IO → admin-web
  ├── 'job.failed'         → Socket.IO → admin-web (cảnh báo)
  └── 'bank.webhook.received' → Socket.IO → admin-web

Notification Worker:
  EventBus.subscribe('sync.completed', (data) => {
    // Gửi qua Socket.IO
    io.to('admin-room').emit('notification', {
      type: 'sync',
      message: `Đồng bộ hoàn tất: ${data.stats.total} operations`,
      data
    });
  });
```

##### 5.2.2.4. Tương tác giữa các module qua Event Bus

| Event Name | Phát từ module | Nhận bởi | Hành động |
|------------|---------------|----------|-----------|
| `user.registered` | auth | notification | Gửi email welcome |
| `transaction.created` | sync / bank | ai, notification | AI phân loại, push thông báo |
| `transaction.classified` | ai | notification | Socket.IO → admin-web |
| `sync.completed` | sync | notification | Socket.IO → admin-web |
| `job.failed` | workers | notification | Socket.IO → admin-web (cảnh báo) |
| `bank.webhook.received` | bank | notification | Socket.IO → admin-web (audit log) |
| `user.status.changed` | admin | notification | Socket.IO → admin-web |


### 5.3. Chi tiết công nghệ áp dụng Admin-Web

#### 5.3.1. Các khái niệm

##### React 18 + Vite (SPA)
- **Vite**: Build tool thế hệ mới với tốc độ HMR (Hot Module Replacement) tức thì, build bundle production tối ưu (`npm run build`).
- **React Router DOM v6**: Định tuyến ứng dụng trang đơn (SPA) với Protected Routes kiểm tra quyền `admin` (`idrole === 1`).
- **Axios Client**: Cấu hình tập trung `baseURL`, tự động gắn Bearer token từ `localStorage`, tự động xử lý refresh token khi token hết hạn và bóc tách dữ liệu phản hồi từ `ResponseHandler`.

##### Tailwind CSS v4 (No Heavy UI Libraries)
- **Kiến trúc Pure HTML & Tailwind Utility**: Loại bỏ hoàn toàn Ant Design (`antd`) hoặc Material UI để đạt hiệu năng tải trang tối đa, bundle nhẹ (~380kB gzipped) và khả năng tùy biến giao diện cao cấp (glassmorphism, gradients, micro-animations).
- **Design Tokens**: Tùy biến mã màu thương hiệu (`primary`, `secondary`, `surface-bright`, `outline-variant`), typography và layout grid trực tiếp trong hệ thống thiết kế.

##### Socket.IO-Client (Real-time Dashboard)
- Kết nối Socket.IO tới Backend tại path `/socket.io` với fallback cơ chế `websocket` → `polling`.
- Lắng nghe sự kiện `audit_activity`: nhận log thời gian thực khi client-app/admin gửi request tới server, tự động cập nhật bảng Hoạt động gần đây và cập nhật tức thì 2 biểu đồ (Lưu lượng request & Tần suất đăng nhập).

##### Interactive SVG Line Charts
- Biểu đồ đường vector SVG thuần túy được thiết kế tối ưu, không phụ thuộc thư viện chart nặng.
- Hỗ trợ tooltip interactive hiển thị giá trị, hover point, đường gradient màu mượt mà, render timeline động theo 24 giờ, 7 ngày, 30 ngày, 12 tháng hoặc theo ngày/tháng/năm tùy chọn.

#### 5.3.2. Cách áp dụng + luồng nghiệp vụ xử lý

##### 1. Luồng Xác thực & Phân quyền Admin-web
```
Admin truy cập /login → Nhập Username & Password
  ↓
POST /api/auth/login → Backend kiểm tra (idrole=1)
  ↓
Lưu accessToken + refreshToken vào localStorage
  ↓
Điều hướng tới /dashboard → ProtectedRoute kiểm tra token hợp lệ
```

##### 2. Luồng Bộ lọc Toàn cục Dashboard (Global Filter)
```
Header Dashboard: Người dùng chọn mốc thời gian
  ├── Nhanh: Hôm nay (24h) | 7 Ngày (7 ngày qua) | 1 Tháng (30 ngày qua) | 1 Năm (12 tháng qua)
  └── Chi tiết (Date Picker 3 Mode):
      ├── Theo Ngày: dd/mm/yyyy
      ├── Theo Tháng: mm/yyyy
      └── Theo Năm: yyyy
  ↓
Global Filter Context kích hoạt đồng thời 3 API:
  ├── adminApi.getUserToTime(params)   → Tính số User mới & % tăng trưởng so với kỳ trước
  ├── adminApi.getLoginStats(params)   → Vẽ biểu đồ Tần suất đăng nhập (timeline + Avg/Max)
  └── adminApi.getRequestStats(params) → Vẽ biểu đồ Lưu lượng Request (timeline + Avg/Max/Total)
  (Toàn bộ Stat Cards & Biểu đồ đồng bộ theo cùng 1 mốc thời gian)
```

##### 3. Luồng Bảng Hoạt động & Phân trang Ngược (Inverted Table Pagination)
```
Khi load trang: Gọi GET /api/auth/recent-activities?page=N&limit=5&sort=asc
  ↓
Backend trả về: { items, pagination: { total, page, limit, totalPages } }
  ↓
Quy ước hiển thị:
  - Trang 1 = Dữ liệu cũ nhất hệ thống
  - Trang N (totalPages) = Dữ liệu mới nhất hệ thống
  - Mặc định khi load trang: Mở ngay Trang N với kích thước 5 items/page
  - Trong trang hiện tại, đảo ngược danh sách để bản ghi mới nhất nằm ở hàng đầu tiên
  ↓
Real-time Socket.IO:
  Khi có event 'audit_activity' từ backend:
  - Tăng tổng số bản ghi (total += 1)
  - Nếu admin đang đứng ở Trang N: Chèn ngay bản ghi mới vào đầu bảng (giới hạn theo limit)
  - Tự động cộng dồn count vào timeline của biểu đồ Request & biểu đồ Đăng nhập
```


### 5.4. Chi tiết công nghệ áp dụng Client-App

#### 5.4.1. Các khái niệm

#### 5.4.2. Cách áp dụng + luồng nghiệp vụ xử lý

---

## 6. Chức Năng Chính (Features)

> Các chức năng được xây dựng tại **Backend**, **Mobile**, hoặc **Backend + Mobile** tùy theo nhu cầu người dùng. Phân loại thành **3 nhóm chính với 13 module**.

### Nhóm A — Domain Modules (Nghiệp vụ cốt lõi)

#### A1. User Management
| STT | Chức năng | Location | Actor |
|-----|-----------|----------|-------|
| 1 | Đăng ký | Backend | User |
| 2 | Đăng nhập | Backend + Mobile | Admin + User |
| 3 | Đăng xuất | Backend + Mobile | Admin + User |
| 4 | Đổi mật khẩu | Backend + Mobile | Admin + User |
| 5 | Quên mật khẩu | Mobile | User |
| 6 | Yêu cầu xóa tài khoản | Mobile | User |
| 7 | Quản lý Profile cá nhân | Mobile | User |

#### A2. Category Management
| STT | Chức năng | Location | Actor |
|-----|-----------|----------|-------|
| 1 | Quản lý danh mục cá nhân | Mobile | User |
| 2 | Phân loại danh mục (thu / chi / vay-nợ) | Mobile | User |
| 3 | Gom nhóm danh mục | Mobile | User |
| 4 | Thiết lập từ khóa nhận diện danh mục (dùng cho cả AI & NoAI) | Mobile | User |
| 5 | Phân loại danh mục | Mobile | User |

#### A3. Wallet Management
| STT | Chức năng | Location | Actor |
|-----|-----------|----------|-------|
| 1 | Quản lý ví ảo (Thêm, xóa, sửa) | Mobile | User |
| 2 | Thiết lập ví ảo mặc định | Mobile | User |
| 3 | Kích hoạt / vô hiệu hóa ví | Mobile | User |
| 4 | Liên kết ngân hàng | Backend + Mobile | User | *(⏸️ Tạm dừng hoàn toàn do lý do chính sách)* |

#### A4. Transaction Management
| STT | Chức năng | Location | Actor |
|-----|-----------|----------|-------|
| 1 | Quản lý giao dịch thủ công (Thêm, xóa, sửa) | Mobile | User |
| 2 | Xem danh sách giao dịch | Mobile | User |
| 3 | Chuyển tiền nội bộ | Mobile | User |
| 4 | Tạo giao dịch từ SMS | Mobile | User |
| 5 | Tạo giao dịch từ OCR (offline) | Mobile | User |
| 6 | Tạo giao dịch từ biến động số dư NH (webhook) | Backend | User |
| 7 | Khử trùng lặp dữ liệu | Backend + Mobile | User |

#### A5. Budget Management
| STT | Chức năng | Location | Actor |
|-----|-----------|----------|-------|
| 1 | Quản lý ngân sách (Thêm, xóa, sửa) | Mobile | User |
| 2 | Thiết lập ngưỡng cảnh báo | Mobile | User |
| 3 | Thiết lập quy tắc phân bổ ngân sách | Mobile | User |
| 4 | Xem lịch sử giao dịch ngân sách | Mobile | User |

#### A6. Bill & Subscription Management
| STT | Chức năng | Location | Actor |
|-----|-----------|----------|-------|
| 1 | Quản lý hóa đơn | Mobile | User |
| 2 | Liên kết tài khoản thanh toán | Mobile | User |
| 3 | Thiết lập thanh toán định kỳ | Mobile | User |
| 4 | Xem lịch sử thanh toán | Mobile | User |

#### A7. Goal Management
| STT | Chức năng | Location | Actor |
|-----|-----------|----------|-------|
| 1 | Quản lý mục tiêu tài chính (Thêm, xóa, sửa) | Mobile | User |
| 2 | Tự động tạo giao dịch tiết kiệm (Schedule) | Mobile | User |
| 3 | Dự đoán thời gian hoàn thành | Mobile | User |

#### A8. Analytics & Reporting
| STT | Chức năng | Location | Actor |
|-----|-----------|----------|-------|
| 1 | Tổng hợp kết quả thu chi | Mobile | User |
| 2 | So sánh tỷ trọng Phân loại danh mục — biểu đồ tròn (thu, chi, vay/nợ) | Mobile | User |
| 3 | So sánh tỷ trọng Loại danh mục — biểu đồ tròn | Mobile | User |
| 4 | So sánh tỷ lệ Cho vay + thu nợ — Biểu đồ cột | Mobile | User |
| 5 | So sánh tỷ lệ Đi vay + Trả nợ — Biểu đồ cột | Mobile | User |
| 6 | Xu hướng dòng tiền theo Phân loại danh mục (thu chi) — Biểu đồ đường (2 đường thu chi) | Mobile | User |
| 7 | Xu hướng dòng tiền theo loại danh mục — Biểu đồ đường (1 đường) | Mobile | User |
| 8 | Xu hướng của dòng tiền tự do (thu nhập sau khi trả nợ) | Mobile | User |
| 9 | Biến động của Khoản vay qua các kỳ (Đi vay + Lãi vay) | Mobile | User |
| 10 | Image1.png | Mobile | User |
| 11 | Image2.png | Mobile | User |

### Nhóm B — Capability Modules (Năng lực hỗ trợ xuyên suốt)

#### B9. AI
| STT | Chức năng | Location | Actor |
|-----|-----------|----------|-------|
| 1 | Chatbot AI | Backend | User |
| 2 | OCR AI | Backend | User |
| 3 | AI phân loại giao dịch | Backend | User |
| 4 | AI phân tích hành vi chi tiêu | Backend | User |
| 5 | AI dự báo chi tiêu | Backend | User |
| 6 | AI đưa ra lời khuyên tài chính | Backend | User |
| 7 | AI đề xuất quy tắc phân bổ dòng tiền (Budget + Goal) | Backend | User |

#### B10. Notification
> Hệ thống thông báo đa kênh (Realtime Socket.io, In-App Notification Store, Email qua BullMQ Background Queue).

| STT | Chức năng | Location | Actor |
|-----|-----------|----------|-------|
| 1 | Lắng nghe sự kiện bóc tách hóa đơn OCR hoàn tất (`ocr.completed`) & trùng lặp (`ocr.duplicate`) | Backend + Mobile | User |
| 2 | Nhận thông báo giao dịch ngân hàng mới (`bank_transaction.pending`) *(Đã dừng Module Bank - Phía Mobile đã gỡ bỏ)* | Backend (đóng băng) | User |
| 3 | Nhận tín hiệu hoàn tất đồng bộ dữ liệu (`sync.completed`) | Backend + Mobile | User |
| 4 | Cảnh báo đếm ngược ngừng hoạt động tài khoản chờ xóa (`account.countdown`) | Backend + Mobile | User |
| 5 | Cảnh báo quá tải hệ thống (`system.overload` / Load Shedding) & DB Bulkhead | Backend + Admin | Admin |
| 6 | Cảnh báo bảo mật hệ thống (`security.alert`) | Backend + Admin | Admin |
| 7 | Phát thông báo toàn hệ thống Broadcast (`system.broadcast`) | Backend + Admin | Admin |
| 8 | REST API thông báo: Lấy danh sách, đếm chưa đọc, đánh dấu đã đọc (`/api/notifications`) | Backend | User + Admin |
| 9 | Chuông thông báo Realtime trên Header Admin-web (Badge đếm số cảnh báo & Dropdown chi tiết) | Admin-web | Admin |
| 10 | Hàng đợi BullMQ `send-notification`: Gửi email cảnh báo bảo mật bất đồng bộ qua Nodemailer | Backend | User |


#### B11. Sync
| STT | Chức năng | Location | Actor |
|-----|-----------|----------|-------|
| 1 | Đồng bộ dữ liệu Mobile → Backend (push, LWW) | Backend + Mobile | User |
| 2 | Đồng bộ dữ liệu Backend → Mobile (pull — xóa app tải lại) | Backend + Mobile | User |

#### B12. Bank ⏸️ [TẠM DỪNG HOÀN TOÀN — NGOÀI PHẠM VI SẮP TỚI DO CHÍNH SÁCH]
> ⚠️ **Thông báo chính sách:** Vì lý do chính sách (chính sách bảo mật dữ liệu ngân hàng và phạm vi đồ án), **Module Bank được tạm dừng hoàn toàn**. Hệ thống **không xóa bỏ** chức năng/mã nguồn đã xây dựng, nhưng trong phạm vi xây dựng và hoàn thiện dự án sắp tới sẽ **không còn Module Bank**.

| STT | Chức năng | Location | Actor | Trạng thái phạm vi |
|-----|-----------|----------|-------|-------------------|
| 1 | Liên kết ngân hàng (OAuth Casso / SePay) | Backend + Mobile | User | ⏸️ Tạm dừng do chính sách |
| 2 | Quản lý liên kết ngân hàng (xem/hủy) | Backend + Mobile | User + Admin | ⏸️ Tạm dừng do chính sách |
| 3 | Lấy danh sách Ngân hàng + số dư | Backend | User | ⏸️ Tạm dừng do chính sách |
| 4 | Lấy lịch sử giao dịch | Backend | User | ⏸️ Tạm dừng do chính sách |
| 5 | Nhận giao dịch realtime (webhook) | Backend | User | ⏸️ Tạm dừng do chính sách |

### Nhóm C — Platform (Quản trị hệ thống)

#### C13. Admin
| STT | Chức năng | Location | Actor |
|-----|-----------|----------|-------|
| 1 | Quản lý người dùng (xem/khóa/mở khóa) | Backend | Admin |
| 2 | Quản lý danh mục mặc định (Thêm, xóa, sửa, đồng bộ) | Backend | Admin |
| 3 | Dashboard thống kê | Backend | Admin |

> Một vài chức năng khác như backup/restore v.v… sẽ bổ sung sau.

---

## 7. Đặc Tả & Yêu Cầu Nghiệp Vụ & API

> Định danh theo **Module + Chức năng** (bỏ mã F). Module chưa triển khai chỉ tạo khung — bổ sung đặc tả chi tiết khi bắt đầu build.

### 7.1 A1 — User Management

#### 7.1.1 Đăng nhập — Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã chức năng** | A1 — Đăng nhập |
| **Tên chức năng** | Đăng nhập hệ thống |
| **Actor chính** | Admin, User |
| **Actor phụ** | Hệ thống (Backend, CSDL) |
| **Mức độ ưu tiên** | Cao (bắt buộc) |
| **Trạng thái** | ✅ Đã hoàn thành |
| **Phiên bản** | v1.0 — 2026-08-01 |

#### 7.1.2 Tiền điều kiện (Pre-conditions)

| # | Điều kiện |
|---|-----------|
| P1 | Tài khoản đã tồn tại trong bảng `Account` với `status = 'Active'` |
| P2 | CSDL PostgreSQL đang hoạt động |
| P3 | Frontend (Admin-web) đã được build và chạy trên trình duyệt |
| P4 | Người dùng chưa đăng nhập (chưa có token hợp lệ trong localStorage) |

#### 7.1.3 Hậu điều kiện (Post-conditions)

| # | Kết quả |
|---|--------|
| H1 | Access Token (JWT) được cấp và lưu vào localStorage của Admin-web |
| H2 | Refresh Token (JWT) được cấp, hash SHA-256 và lưu vào bảng `RefreshToken` |
| H3 | Người dùng được chuyển hướng đến trang Dashboard (`/dashboard`) |
| H4 | Các request tiếp theo tự động gắn `Authorization: Bearer <accessToken>` |
| H5 | Admin-web kiểm tra `rolename === 'admin'` — nếu không phải admin, từ chối vào |

#### 7.1.4 Luồng nghiệp vụ chính (Happy Path)

```
Bước 1: Người dùng truy cập URL http://localhost:5173/login
        → Admin-web hiển thị form đăng nhập (username, password)

Bước 2: Người dùng nhập username + password, nhấn nút "Đăng nhập"
        → LoginPage.handleSubmit() được gọi

Bước 3: Frontend gọi POST /api/auth/login
        Body: { "username": "admin", "password": "123456" }

Bước 4: Backend nhận request → auth.validation.js kiểm tra:
        - username: required, string, 1-50 ký tự
        - password: required, string, 6-100 ký tự
        → Nếu không hợp lệ → 400 Bad Request

Bước 5: auth.controller.js → auth.service.login()
        a) auth.repository.findAccountByUsername() → query bảng Account + JOIN Role + User
        b) Kiểm tra account tồn tại → nếu không → 401 "Sai tài khoản hoặc mật khẩu"
        c) Kiểm tra status === 'Active' → nếu không → 403 "Tài khoản đã bị vô hiệu hóa"
        d) bcrypt.compare(password, account.password) → nếu sai → 401
        e) Tạo JWT payload: { idaccount, username, idrole, rolename }
        f) generateTokens(payload, idrole):
           - idrole=1 (admin): Access 15 phút, Refresh 7 ngày
           - idrole=2 (user):  Access 7 ngày, Refresh 90 ngày
        g) saveRefreshToken(refreshToken, payload, req):
           - Hash SHA-256 token → token_hash
           - Insert vào bảng RefreshToken (kèm IP, User-Agent, device_name)
        h) Trả về { accessToken, refreshToken, user }

Bước 6: Frontend nhận response 200 OK
        a) Lưu accessToken, refreshToken, user vào localStorage
        b) Cập nhật AuthContext: setUser(user), setIsAuthenticated(true)
        c) Nếu rolename !== 'admin' → từ chối, hiển thị lỗi
        d) navigate('/dashboard') → ProtectedRoute kiểm tra token → cho qua

Bước 7: Người dùng thấy giao diện Dashboard
```

#### 7.1.5 Luồng nghiệp vụ phụ (Alternative Flows)

**AF1 — Sai mật khẩu**
```
Bước 5d: bcrypt.compare() trả về false
→ Backend: 401 "Sai tài khoản hoặc mật khẩu"
→ Frontend: Hiển thị thông báo lỗi đỏ dưới form
→ Người dùng nhập lại
```

**AF2 — Tài khoản không tồn tại**
```
Bước 5b: findAccountByUsername() → null
→ Backend: 401 "Sai tài khoản hoặc mật khẩu"
→ Frontend: Hiển thị lỗi (không tiết lộ username có tồn tại hay không)
```

**AF3 — Tài khoản bị vô hiệu hóa**
```
Bước 5c: account.status !== 'Active'
→ Backend: 403 "Tài khoản đã bị vô hiệu hóa"
→ Frontend: Hiển thị lỗi, không cho đăng nhập
```

**AF4 — Tài khoản user cố vào Admin-web**
```
Bước 6c: Frontend kiểm tra user.rolename !== 'admin'
→ Hiển thị lỗi "Tài khoản không có quyền truy cập quản trị"
→ Xóa token, không chuyển hướng
```

**AF5 — Token hết hạn**
```
Khi Access Token hết hạn (admin: 15 phút, user: 7 ngày):
→ Frontend gọi POST /api/auth/refresh với Refresh Token
→ Backend: token rotation → revoke token cũ → cấp token mới
→ Frontend: cập nhật token mới vào localStorage
→ Nếu Refresh Token cũng hết hạn → redirect /login
```

**AF6 — Reuse Detection (phát hiện tấn công)**
```
Kẻ tấn công dùng Refresh Token đã bị revoked:
→ Backend phát hiện token_hash đã revoked = TRUE
→ Tự động revoke TOÀN BỘ token của idaccount đó
→ 401 "Refresh token không hợp lệ"
→ Người dùng thật phải đăng nhập lại
```

#### 7.1.6 API Endpoints liên quan

| Endpoint | Method | Auth | Mô tả |
|----------|--------|------|-------|
| `/api/auth/login` | POST | Public | Đăng nhập → cấp token |
| `/api/auth/refresh` | POST | Public | Làm mới token (rotation) |
| `/api/auth/me` | GET | Bearer | Kiểm tra token hợp lệ |
| `/api/auth/logout` | POST | Bearer | Revoke tất cả token |

#### 7.1.7 Files liên quan

| Tầng | File |
|------|------|
| **Frontend** | `pages/auth/LoginPage.jsx` |
| | `pages/auth/ForgotPasswordPage.jsx` |
| | `store/auth.context.jsx` |
| | `api/auth.api.js` |
| | `api/axios-client.js` |
| | `router/ProtectedRoute.jsx` |
| | `components/layout/Sidebar.jsx` |
| **Backend** | `modules/auth/auth.controller.js` |
| | `modules/auth/auth.service.js` |
| | `modules/auth/auth.repository.js` |
| | `modules/auth/auth.validation.js` |
| | `api/auth.routes.js` |
| | `middleware/auth.js` |
| | `middleware/authorize.js` |
| **CSDL** | `database/FlowMoney_Schema.sql` (bảng `role`, `account`, `user`, `refreshtoken`) |

### 7.2 A2 — Category Management

⏳ Chưa đặc tả — bổ sung khi triển khai.

### 7.3 A3 — Wallet Management

⏳ Chưa đặc tả — bổ sung khi triển khai.

### 7.4 A4 — Transaction Management

⏳ Chưa đặc tả — bổ sung khi triển khai.

### 7.5 A5 — Budget Management

⏳ Chưa đặc tả — bổ sung khi triển khai.

### 7.6 A6 — Bill & Subscription Management

⏳ Chưa đặc tả — bổ sung khi triển khai.

### 7.7 A7 — Goal Management

⏳ Chưa đặc tả — bổ sung khi triển khai.

### 7.8 A8 — Analytics & Reporting

⏳ Chưa đặc tả — bổ sung khi triển khai.

### 7.9 B9 — AI

⏳ Chưa đặc tả — chi tiết build xem Section 8.5.

### 7.10 B10 — Notification

⏳ Chưa đặc tả — phát sinh dần trong quá trình làm & ghi nhận sau.

### 7.11 B11 — Sync (✅ MVP)

#### 7.11.1 Thông tin chung

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã chức năng** | B11 — Đồng bộ dữ liệu |
| **Tên chức năng** | Đồng bộ dữ liệu Client-Server |
| **Actor chính** | User (Mobile-app) |
| **Mức độ ưu tiên** | Cao |
| **Trạng thái** | ✅ Đã hoàn thành (MVP) |
| **Phiên bản** | v1.0 — 2026-08-12 |

#### 7.11.2 Mô tả

- **Push**: Client gửi batch operations (create/update/delete) lên server. Backend xử lý LWW conflict resolution, trả kết quả từng operation.
- **Pull**: Client kéo data mới từ server theo `since` timestamp, có thể filter theo entity.
- **Status**: Client kiểm tra trạng thái sync (số lượng record mỗi entity).

**Nguyên tắc**:
- Client tự tạo UUID cho mọi record (Backend không sinh ID)
- LWW (Last-Write-Wins): so sánh `updated_at`, bản mới hơn thắng
- Soft delete: set `is_deleted=true`, không DELETE thật
- Ownership: `payload.idaccount` phải khớp JWT token
- Category: system default (is_default=true) không được sửa/xóa từ client
- Idempotent: push cùng record nhiều lần không lỗi
- Batch limit: tối đa 1000 operations/push

#### 7.11.3 API Endpoints

| Endpoint | Method | Auth | Mô tả |
|----------|--------|------|-------|
| `/api/sync/push` | POST | Bearer (user) | Nhận batch operations, upsert với LWW |
| `/api/sync/pull?since=&entities=` | GET | Bearer (user) | Trả data mới cho client |
| `/api/sync/status` | GET | Bearer (user) | Trạng thái sync (entity counts) |

#### 7.11.4 Request/Response

**POST /api/sync/push**:
```json
// Request
{
  "clientId": "device-uuid",
  "pushedAt": "2026-08-12T10:30:00.000Z",
  "operations": [{
    "localId": "op-001",
    "entity": "wallet|transaction|budget|bill|goal|category",
    "operation": "create|update|delete",
    "payload": { "id": "uuid", "idaccount": 1, "updated_at": "...", ... }
  }]
}

// Response
{
  "success": true,
  "data": {
    "clientId": "device-uuid",
    "results": [
      { "localId": "op-001", "status": "synced|conflict|error", "serverRecord?": {...} }
    ],
    "summary": { "total": 3, "synced": 2, "conflicts": 1, "errors": 0 },
    "serverTime": "2026-08-12T10:30:01.000Z"
  }
}
```

**GET /api/sync/pull?since=ISO&entities=wallet,transaction**:
```json
{
  "success": true,
  "data": {
    "pulledAt": "2026-08-12T10:30:05.000Z",
    "hasMore": false,
    "maxSince": { "wallet": "2026-08-12T09:00:00.000Z" },
    "data": { "wallets": [...], "transactions": [...], ... }
  }
}
```

**GET /api/sync/status**:
```json
{
  "success": true,
  "data": {
    "idaccount": 1,
    "lastSyncAt": "2026-08-12T10:30:01.000Z",
    "entities": {
      "wallets": { "count": 2 },
      "transactions": { "count": 150 },
      "budgets": { "count": 3 },
      "bills": { "count": 5 },
      "goals": { "count": 1 },
      "categories": { "count": 28 }
    }
  }
}
```

#### 7.11.5 Conflict Resolution Logic

```
Nếu record chưa tồn tại → INSERT → status: 'synced'
Nếu record tồn tại:
  - clientTime > serverTime → UPSERT → status: 'synced'
  - clientTime ≤ serverTime → giữ server → status: 'conflict' + serverRecord
  - operation='delete':
    - 5 entity (wallet/txn/budget/bill/goal) → UPDATE is_deleted=true
    - category → DELETE (hard, chỉ user-created, cấm system default)
```

#### 7.11.6 Files liên quan

| Tầng | File |
|------|------|
| **Backend** | `api/sync.routes.js` |
| | `modules/sync/sync.controller.js` |
| | `modules/sync/sync.service.js` |
| | `modules/sync/sync.repository.js` |
| | `modules/sync/sync.validation.js` |
| | `modules/sync/sync.events.js` (placeholder) |

### 7.12 B12 — Bank

⏳ Chưa đặc tả — chi tiết build xem Section 8.4.

### 7.13 C13 — Admin

#### 7.13.1 Dashboard — Thống kê hệ thống (🚧)

| Thuộc tính | Giá trị |
|------------|---------|
| **Mã chức năng** | C13 — Dashboard |
| **Trạng thái** | 🚧 Đang phát triển |

**Nguyên tắc chung**:
- 3 lựa chọn thống kê: **Hôm nay**, **7 ngày**, **30 ngày**; mặc định **Hôm nay**
- Các API tổng (không phụ thuộc thời gian) chỉ gọi 1 lần khi mount
- Tất cả API dashboard yêu cầu `authenticate` + `authorize('admin')`
- Chỉ tính user (`idrole = 2`), không tính admin (`idrole = 1`)

| Endpoint | Method | Mô tả |
|----------|--------|-------|
| `/api/admin/totaluser` | GET | Tổng số người dùng |
| `/api/admin/totalcategories` | GET | Tổng số danh mục |
| `/api/admin/getusertotime?period=` | GET | Người dùng mới + tăng trưởng theo kỳ (today/7days/30days) |

#### 7.13.2 Quản lý người dùng (✅)

| Endpoint | Method | Mô tả |
|----------|--------|-------|
| `/api/admin/getuser` | GET | Danh sách người dùng (idrole=2) |
| `/api/admin/getuser/:id` | GET | Chi tiết người dùng theo iduser |
| `/api/admin/updatestatus/:id` | PATCH | Toggle trạng thái Active↔Inactive |

#### 7.13.3 Quản lý danh mục mặc định (✅)

| Endpoint | Method | Mô tả |
|----------|--------|-------|
| `/api/admin/getcategory` | GET | Danh sách danh mục |
| `/api/admin/addcategory` | POST | Thêm danh mục |
| `/api/admin/updatecategory/:id` | PUT | Sửa danh mục |
| `/api/admin/deletecategory/:id` | DELETE | Xóa danh mục |

**Mapping classify ↔ type**: `income`↔`thu`, `expense`↔`chi`, `debt`↔`vay/no`

#### 7.13.4 Files liên quan

| Tầng | File |
|------|------|
| **Backend** | `modules/admin/admin.controller.js`, `admin.service.js`, `admin.repository.js`, `api/admin.routes.js` |
| **Frontend** | `pages/dashboard/DashboardPage.jsx`, `pages/users/UserListPage.jsx`, `pages/categories/CategoryPage.jsx`, `api/admin.api.js` |


## 8. Build Module Backend

> Backend gồm 6 module: Auth, Admin, Sync, Bank, AI, Notification. Đặc tả nghiệp vụ chi tiết xem Section 7.

### 8.1. Module Auth — ✅ Done

Module xác thực & quản lý người dùng (phần backend). Đặc tả chi tiết: **Section 7.1 A1**.

| Endpoint | Method | Trạng thái | Ghi chú |
|----------|--------|-----------|---------|
| `/api/auth/login` | POST | ✅ | Tự động khôi phục nếu tài khoản đang PendingDelete |
| `/api/auth/register` | POST | ✅ | |
| `/api/auth/refresh` | POST | ✅ | |
| `/api/auth/me` | GET | ✅ | |
| `/api/auth/logout` | POST | ✅ | |
| `/api/auth/change-password` | POST | ✅ | Yêu cầu mật khẩu cũ |
| `/api/auth/forgot-password` | POST | ✅ | Gửi mã OTP 6 số qua email (qua BullMQ) |
| `/api/auth/verify-otp` | POST | ✅ | Xác thực mã OTP (hiệu lực 5 phút) |
| `/api/auth/reset-password` | POST | ✅ | Đặt lại mật khẩu bằng temp_token (hiệu lực 15 phút) |
| `/api/auth/profile` | GET/PATCH| ✅ | Xem và cập nhật thông tin cá nhân (tên, số ĐT, địa chỉ) |
| `/api/auth/profile/request-email-change` | POST | ✅ | Gửi OTP xác nhận đổi email |
| `/api/auth/profile/confirm-email-change` | PATCH| ✅ | Xác nhận OTP và đổi email |
| `/api/auth/account` | DELETE | ✅ | Xóa tài khoản (Ân hạn 30 ngày - PendingDelete) |
| `/api/auth/cancel-delete` | POST | ✅ | Hủy yêu cầu xóa tài khoản |

**Files**: `modules/auth/auth.controller.js`, `auth.service.js`, `auth.repository.js`, `auth.validation.js`, `api/auth.routes.js`

### 8.2. Module Admin — ✅ Done

Module quản trị (dashboard, user, danh mục mặc định). Đặc tả chi tiết: **Section 7.13 C13**.

| Nhóm | Endpoints |
|------|-----------|
| Dashboard | `/api/admin/totaluser`, `/api/admin/totalcategories`, `/api/admin/getusertotime` |
| User | `/api/admin/getuser`, `/api/admin/getuser/:id`, `/api/admin/updatestatus/:id` |
| Category | `/api/admin/getcategory`, `/api/admin/addcategory`, `/api/admin/updatecategory/:id`, `/api/admin/deletecategory/:id` |

**Files**: `modules/admin/admin.controller.js`, `admin.service.js`, `admin.repository.js`, `api/admin.routes.js`

### 8.3. Module Sync — ✅ Done (MVP — 2026-08-12)

> **Quy tắc bắt buộc**: Khi có sự thay đổi CSDL, luôn phải cập nhật Module Sync theo CSDL mới - theo template Sync đã có & đang dùng.

#### 8.3.1. Tổng quan

| Chức năng | Endpoint | Trạng thái |
|----------|----------|-----------|
| Nhận batch operations từ client | `POST /api/sync/push` | ✅ Done |
| Trả data mới cho client | `GET /api/sync/pull` | ✅ Done |
| Trạng thái sync | `GET /api/sync/status` | ✅ Done |

> 🆕 **Cập nhật 2026-08-17:** Module Sync đã được cập nhật (`sync.validation.js`) để hỗ trợ đồng bộ các trường mới `provider` (manual/casso) và `external_transaction_id` của bảng `transaction` phục vụ cho tích hợp Webhook Ngân hàng.

**Mô hình**: Client-Led Sync (Offline-First), Client tự tạo UUID, Backend là source of truth.

**6 entity được sync**: wallet, transaction, budget, bill, goal, category — tất cả dùng UUID PK, thống nhất LWW conflict resolution.

**Files đã implement (2026-08-12):**

| File | Vai trò |
|------|---------|
| `api/sync.routes.js` | `POST /push`, `GET /pull`, `GET /status` + `authenticate` |
| `modules/sync/sync.controller.js` | Xử lý request/response, gọi service |
| `modules/sync/sync.service.js` | Core: processPush (LWW), processPull (filter), getStatus |
| `modules/sync/sync.repository.js` | CRUD 6 entity: upsert, pull, softDelete, count |
| `modules/sync/sync.validation.js` | Validate push/pull payload, UUID format, entity types |

#### 8.3.2. Nguyên tắc thiết kế

| Nguyên tắc | Cách làm |
|------------|----------|
| **Client tự tạo UUID** | Backend không sinh ID, chỉ validate UUID format |
| **Last-Write-Wins (LWW)** | So sánh `updated_at` — bản mới hơn thắng |
| **Soft delete** | Không DELETE, chỉ set `is_deleted = true` |
| **Idempotent** | Push cùng record nhiều lần không lỗi |
| **Ownership check** | `payload.idaccount` phải khớp với JWT token |

#### 8.3.3. Conflict Resolution Logic

```
Nếu record chưa tồn tại → INSERT → status: 'synced'
Nếu record tồn tại:
  - clientTime > serverTime → UPSERT → status: 'synced'
  - clientTime ≤ serverTime → giữ server → status: 'conflict' + serverRecord
  - operation='delete' → UPDATE is_deleted=true (soft delete)
```

#### 8.3.4. Thứ tự triển khai

| Giai đoạn | API | Mô tả | Trạng thái |
|-----------|-----|-------|-----------|
| **S1** | — | Nền móng: routes + controller + validation | ✅ Done |
| **S2** | `POST /push` | Batch upsert với LWW conflict resolution | ✅ Done |
| **S3** | `GET /pull` | Query data theo since + entities filter | ✅ Done |
| **S4** | Security | Ownership check + input validation | ✅ Done |
| **S5** | `GET /status` | Trạng thái sync | ✅ Done |

> ✅ **Sync Module MVP hoàn thành — 2026-08-12**: 10/10 test cases pass. 6 entity dùng chung pattern LWW. Tạm dừng ở mức MVP — sẵn sàng cho Client-app tích hợp.

#### 8.3.5. Giai đoạn 2 — Enhancements (đề xuất, chưa làm)

| Mã | Enhancement | Mô tả | Ưu tiên |
|----|-------------|-------|---------|
| **E1** | Real-time push | Socket.IO báo client khi có data mới từ thiết bị khác | 🔴 Cao |
| **E2** | Pagination cho pull | `limit` + `cursor` tránh quá tải | 🟡 Trung bình |
| **E3** | Delta sync | Chỉ gửi fields thay đổi | 🟢 Thấp |
| **E4** | Sync analytics | Audit log mỗi lần sync | 🟢 Thấp |
| **E5** | Retry queue | BullMQ retry push thất bại | 🟢 Thấp |

#### 8.3.6. Lưu ý: Thêm entity mới cần cập nhật code (không tự động)

> ⚠️ Sync module dùng hardcoded registry — KHÔNG tự động nhận diện bảng mới. Thêm entity mới cần sửa 3 file: `sync.validation.js` (VALID_ENTITIES), `sync.service.js` (UPSERT_MAP/PULL_MAP/ENTITY_KEYS), `sync.repository.js` (4 methods).

### 8.4. Module Bank — ⏸️ TẠM DỪNG HOÀN TOÀN (Lý do chính sách)

> ⚠️ **QUYẾT ĐỊNH ĐÓNG BĂNG PHẠM VI (2026-09-21):**
> Vì lý do chính sách (pháp lý, bảo mật dữ liệu mở ngân hàng Open Banking và định hướng tối ưu hóa đồ án), **Module Bank được tạm dừng hoàn toàn**.
> - **Nguyên tắc bảo tồn:** Toàn bộ chức năng, mã nguồn và CSDL đã xây dựng trước đây (Casso/SePay, `bank.service.js`, `bank.worker.js`, bảng `bank_account`...) **KHÔNG BỊ XÓA BỎ**, được lưu giữ làm tài liệu kỹ thuật tham chiếu.
> - **Phạm vi sắp tới:** Trong phạm vi xây dựng và hoàn thiện dự án sắp tới, hệ thống **sẽ không còn Module Bank**. Các luồng tự động hóa tập trung 100% vào **OCR Hóa đơn / Biên lai** và **Nhập liệu qua SMS / Manual**.

> **Lưu ý:** Kiến trúc và kiểm thử của Module Bank được đồng bộ theo CSDL mới (13 bảng v2).

#### 8.4.1. Tổng quan & Kiến trúc (Cập nhật 2026-08-26)

| Chức năng | Endpoint | Trạng thái | Ghi chú |
|----------|----------|-----------|---------|
| Nhận giao dịch realtime (Webhook) | `POST /api/bank/webhook` | ✅ Hoàn thành | Tích hợp BullMQ + Worker + chống trùng `(Provider, Bank_tran_id)` + TimingSafeEqual |
| Danh sách NH + số dư | `GET /api/bank/accounts` | ✅ Hoàn thành | Tự động đồng bộ từ Casso API vào bảng `bank_account` (`Id_bank_account` UUID PK) |
| Lịch sử giao dịch | `GET /api/bank/transactions` | ✅ Hoàn thành | Truy vấn lịch sử trực tiếp qua Casso API |

**Nhà cung cấp: Casso**
Kiến trúc đã được thiết kế lại tối giản, bảo mật và tương thích 100% CSDL mới:
- **❌ Bỏ hoàn toàn OAuth 2.0 per-user**: Không dùng `bank_connection` để lưu trữ token.
- **✅ 1 API Key duy nhất**: Toàn bộ Backend dùng chung 1 `CASSO_API_KEY` duy nhất (lưu trong `.env`) được cấp bởi Portal Admin của Casso.
- **✅ Bảo mật Webhook**: Xác thực `Secure-Token` bằng `crypto.timingSafeEqual` chống Timing Attacks. Khi queue gặp sự cố nội bộ, trả HTTP 200 graceful để tránh Casso spam retry.
- **✅ Bảng `bank_account`**: Ánh xạ tài khoản ngân hàng (của Casso) với `idaccount` (của User) để xác định quyền sở hữu (`Id_bank_account` UUID PK tự sinh).
- **✅ Bảng `wallet`**: Ví tạo từ liên kết ngân hàng có `Type = 'Banking'`, gắn `Id_bank_casso`, độ dài tên ví `VARCHAR(100)`.
- **✅ Bóc tách Webhook an toàn (Defensive Parsing)**: Hỗ trợ linh hoạt payload (Array / Single Object), fallback đa nguồn cho `account_number` (`subAccId`/`bank_sub_acc_id`), `bank_tran_id` (`tid`/`id`), `Amount` (giữ nguyên dấu ±), `Note` (`description`/`memo`), và tính toán số dư cộng dồn khi thiếu `cusum_balance` (kèm log cảnh báo).
- **✅ Webhook & Queue**: Giao dịch từ ngân hàng đẩy qua Webhook, đưa vào BullMQ (`bank-webhook`), sau đó `bank.worker.js` xử lý, lưu vào DB và phát sự kiện `transaction.created` (`transactionId = newTx.idtran`).



### 8.5. Module AI — Hệ Sinh Thái Trí Tuệ Nhân Tạo

> **Tài liệu nguồn sự thật chi tiết:** [`docs/AI/LogicBusinessAI.md`](docs/AI/LogicBusinessAI.md), [`docs/AI/AI_ARCHITECTURE_DIAGRAM.md`](docs/AI/AI_ARCHITECTURE_DIAGRAM.md).

#### 8.5.1. Danh mục 10 chức năng AI & Phân chia trách nhiệm (PO phê duyệt 2026-09-23)

| STT | Tên Chức Năng | Nơi Triển Khai | Trách Nhiệm Kỹ Thuật & Cơ Chế Phối Hợp | Trạng Thái |
|:---:|---|:---:|---|:---:|
| **1** | **Tự Động Phân Loại Giao Dịch** *(Transaction Classification)* | **Client-app** (T1)<br>+<br>**Backend** (T3) | • **Client-app:** Xử lý Tầng 1 (Keyword qua `CategorySuggestionEngine`) chạy cục bộ trên Drift SQLite v27. T2 không đưa lên client (đo sai 2/3).<br>• **Backend:** Giữ tầng sâu nhất (Tầng 3 - Cloud LLM Gemini Flash Few-Shot Reasoning), có lọc PII Masking. Phía Client-app hiện phân loại tại chỗ, không bắt buộc gọi Backend. | 🟢 **T1 chạy ở Client-app** (`CategorySuggestionEngine`)<br>• T2 không đưa lên client<br>• T3 sẵn sàng ở Backend |
| **2** | **Quét Hóa Đơn & Biên Lai** *(Smart Receipt OCR)* | **Client-app** (chụp/xác nhận)<br>+<br>**Backend** (tầng sâu) | • **Client-app:** Chụp ảnh, hiển thị và cho người dùng chỉnh sửa/xác nhận phương án ghi nhận.<br>• **Backend:** Giữ tầng sâu nhất dùng Gemini 3.5 Flash Multimodal để bóc tách ảnh phức tạp qua `POST /api/ai/ocr/parse`. | ⬜ **Client-app chưa làm** (lộ trình bước 6)<br>• Backend đã có `POST /api/ai/ocr/parse` |
| **3** | **Khử Trùng Lặp Giao Dịch** *(Transaction Deduplication)* | **Client-app** (trên máy)<br>+<br>**Backend** (OCR) | • **Client-app:** Gộp trùng tin biến động số dư đọc trên máy — thông báo app ngân hàng/ví điện tử (**MB Bank**, **MoMo**, **ZaloPay** - không đọc SMS) qua `NotificationListenerService` — cùng **ảnh biên lai người dùng chủ động chia sẻ** (bóc tách chữ qua ML Kit 100% on-device), và nhắc khi sổ đã có khoản cùng số tiền trong ngày. Kênh liên kết ngân hàng (Module Bank) và SMS server đã dừng hoàn toàn, không liên quan đến cơ chế chia sẻ biên lai cục bộ.<br>• **Backend:** Giữ mã `dedup.service.js` phục vụ OCR nội bộ. | 🟢 **Đã hoàn thành (Client-app, 2026-09-30 & 2026-10-02)**<br>*(Nghiệm thu trên máy thật)*<br>• Backend đã có cho OCR |
| **4** | **Trợ Lý Tài Chính Thông Minh** *(AI Financial Copilot / Chatbot)* | **Backend** (chính)<br>+<br>**Client-app** (offline) | • **Backend:** Trợ lý trực tuyến (DeepSeek, Gemini 3.5 Flash dự phòng + Token-Bucket Limiter + Snapshot Cache + Circuit Breaker + Dual-Phase Privacy Shield). Tuyệt đối không index dữ liệu người dùng lên vector DB.<br>• **Client-app:** Đã có trợ lý hỏi đáp chạy trên máy (Gemma 4 E2B + 9 tool chỉ đọc trên SQLite, dùng được khi mất mạng; xem chức năng 10). | 🟢 **Đã hoàn thành (Backend + Admin-web)**<br>*(Chi tiết tại `ChatbotAI.md`)* |
| **5** | **Dự Báo Chi Tiêu & Dòng Tiền** *(Cashflow Forecasting)* | **Client-app** (100%) | Chạy 100% tại Client-app (`du_bao_dong_tien.dart`). Dự báo số dư 30 ngày tới từ `Bills` và `Goals`. | 🟢 **Đã hoàn thành** *(Client-app)* |
| **6** | **Gợi Ý Thiết Lập Ngân Sách Thông Minh** *(Smart Budget)* | **Client-app** (100%) | Chạy 100% tại Client-app (`BudgetRepository.suggestAmount`). Tính toán tại chỗ theo cửa sổ cuộn linh hoạt $\le 90$ ngày từ lịch sử chi tiêu. | 🟢 **Đã hoàn thành** *(Client-app)* |
| **7** | **Đánh Giá Sức Khỏe Tài Chính & Lời Khuyên** *(Health Score & Insights)* | **Backend** (100%) | **Chốt Lối A (Backend tự tính):** Backend tự tính toán *Anonymized Financial Health Snapshot* từ CSDL PostgreSQL sẵn có (scoped `idaccount`), tính điểm FHS và cơ cấu 50/30/20, lưu đệm Redis TTL 120s. Cung cấp qua API `GET /api/ai/chatbot/snapshot` (đã gỡ 2026-11-07). | 🟢 **Đã hoàn thành (Backend + Admin-web)** |
| **8** | **Phát Hiện Chi Tiêu Bất Thường** *(Anomaly Detection)* | **Client-app** (100%) | Chạy 100% tại Client-app. Phát hiện chi tiêu đột biến qua ngưỡng người dùng đặt `nguongChiLon` và bộ luật `notification_rules.dart`. | 🟢 **Đã hoàn thành** *(Client-app)* |
| **9** | **Đề Xuất Điều Chỉnh Ngân Sách** *(Budget Rebalancing)* | **Client-app** (100%) | Hệ chuyên gia tính toán Essentiality Score, lựa chọn nguồn bù Donor C1–C7, chạy 100% offline trên SQLite v27 (`tai_phan_bo.dart`, `updateBudget`). | 🟢 **Đã hoàn thành** *(Client-app)* |
| **10**| **AI Edge (Edge AI / On-Device SLM)** | **Client-app** (100%) | Mô hình Gemma 4 E2B (~2.41GB, engine LiteRT-LM qua `flutter_gemma`) chạy trên máy `arm64-v8a` (GPU/CPU canary). Mô hình phục vụ màn Trợ lý AI (offline, gọi 9 tool chỉ đọc). Các khối Nhận xét và đề xuất ngân sách dùng mẫu câu (lối B). Mô hình không huấn luyện trên dữ liệu người dùng. | 🟢 **Đang chạy tại Client-app** *(9 tool chỉ đọc offline)* |

#### 8.5.2. Nguyên tắc phân chia kiến trúc giữa Client-app & Backend
- **Đưa các chức năng không thuần AI (thuật toán, thống kê, hệ chuyên gia, máy học on-device) lên Client-app:** Tốc độ phản hồi tức thì ($< 15\text{ms}$), không phụ thuộc mạng, bảo vệ quyền riêng tư 100% offline (F1 & Nghị định 13/2023/NĐ-CP), tối đa hóa trải nghiệm người dùng (UX).
- **Backend chỉ giữ 4 tác vụ cốt lõi:**
  1. Tầng sâu nhất gọi LLM của Tự động phân loại giao dịch (Tier 3 Classifier - Gemini Flash reasoning).
  2. Tầng sâu nhất gọi LLM của Quét hóa đơn & Biên lai (Receipt OCR - Gemini Flash multimodal).
  3. Trợ lý tài chính thông minh (Chatbot / Copilot - thuần AI, Function-calling + RAG kiến thức tĩnh).
  4. Đánh giá sức khỏe tài chính & Đưa ra lời khuyên (Financial Health Score & Insights - kết hợp gói thống kê từ Client-app).
- **Bảo mật:** Toàn bộ API Key (`GEMINI_API_KEY`) nằm an toàn tại Backend AI Gateway; **tuyệt đối không đưa API Key lên Client Mobile**. Áp dụng tầng lọc PII Masking (`masking.util.js`) trước khi gửi dữ liệu sang Google Gemini.
- **Nguyên tắc bảo tồn 100% mã nguồn Backend làm cơ sở cho Client-app:** Toàn bộ mã nguồn, dịch vụ và logic đã hoàn thành tại Backend (kể cả Deduplication Engine `dedup.service.js`, Tầng 1 Keyword Matcher, Tầng 2 NLP Matcher...) **VẪN ĐƯỢC GIỮ LẠI NGUYÊN VẸN TRONG BACKEND**, làm cơ sở đối chiếu, làm nền tảng tham chiếu chuẩn hóa cho Client-app xây dựng tiếp và hỗ trợ kiểm thử liên thông (fallback). **TUYỆT ĐỐI KHÔNG TỰ Ý XÓA BỎ NỘI DUNG ĐÃ LÀM TẠI BACKEND.**

#### 8.5.4. OCR hóa đơn

**Công nghệ**: Tesseract.js (self-hosted, miễn phí)

**Mô tả**: Dual-mode:
- **Offline (mobile)**: Google ML Kit / Tesseract on-device → trích xuất số tiền, cửa hàng, ngày → tạo giao dịch tạm → sync về backend.
- **Online (backend)**: Gửi ảnh hóa đơn → `POST /api/ai/ocr` → enqueue job `ocr-process-receipt` → Tesseract.js parse text → tạo transaction + emit event.

#### 8.5.5. AI phân loại giao dịch

**Công nghệ**: Self-train model (fastText hoặc BERT-tiny), chạy trên Node.js

**Dữ liệu huấn luyện**: CSV/JSON gồm cặp `{description, category}` từ danh mục hệ thống + dữ liệu mẫu (~500-1000 mẫu).

**Luồng**:
```
Mobile → tạo giao dịch → lưu Drift SQLite (sync_status=pending)
  → SyncEngine push batch → POST /api/sync/push
  → Backend lưu Transaction (UUID, description, amount, categoryId=null)
  → emit transaction.created
  → AI Worker pick job ai-classify-transaction
  → load model → predict category từ description
  → cập nhật categoryId cho transaction
  → emit transaction.classified
```

> **Lưu ý**: Client có thể phân loại offline trước (dùng model Flutter), backend AI classify là bước bổ sung để tăng độ chính xác.

#### 8.5.6. AI Phân tích hành vi chi tiêu

**Công nghệ**: Algorithmic (pattern recognition) + Self-train model

**Mô tả**: Phân tích lịch sử giao dịch để phát hiện:
- Nhóm chi tiêu theo danh mục (ăn uống chiếm X%, di chuyển Y%...)
- Thói quen chi tiêu theo thời gian (cuối tuần, đầu tháng, lễ Tết...)
- Phát hiện bất thường (transaction vượt ngưỡng, category mới xuất hiện đột ngột)
- So sánh với tháng trước / cùng kỳ năm trước

#### 8.5.7. AI Dự báo chi tiêu

**Công nghệ**: Self-train time-series model (Prophet, ARIMA, hoặc LSTM nhẹ)

**Mô tả**: Dựa trên lịch sử giao dịch 3-6 tháng gần nhất: dự báo tổng chi tiêu tháng tới, theo danh mục, gợi ý ngân sách.

#### 8.5.8. AI Đưa lời khuyên tài chính

**Công nghệ**: LLM API (OpenAI GPT-4o-mini / HuggingFace free inference)

**Rate Limit**: 1 lần/giờ/user | **Cache TTL**: 1 giờ | **Max Tokens**: 300

**Mô tả**: Kết hợp F013 (phân tích) + F014 (dự báo) → prompt LLM sinh lời khuyên cá nhân hóa.

**Prompt Template** (`modules/ai/prompts/financial-advice.txt`):
```text
[SYSTEM]
Bạn là cố vấn tài chính cá nhân chuyên nghiệp, tên là WealthWise.
Nguyên tắc: Chỉ đưa lời khuyên dựa trên dữ liệu thực tế, không phỏng đoán. Dùng tiếng Việt, thân thiện. Mỗi lời khuyên không quá 2 câu.

[CONTEXT]
Người dùng: {{fullname}} - Tháng: {{month}}/{{year}}
Thu nhập: {{income}} VNĐ | Tổng chi: {{totalExpense}} VNĐ ({{expensePercent}}%)
Top 5 danh mục chi: {{topCategories}}
So với tháng trước: {{expenseChange}}%
Cảnh báo: {{warnings}}

[QUESTION] Đưa ra 2-3 lời khuyên cụ thể để cải thiện tài chính tháng này.

[FORMAT] JSON: {"advice": [{"priority":"high|medium|low","category":"...","message":"..."}], "summary":"..."}
```

#### 8.5.9. AI Đề xuất phân bổ dòng tiền

**Công nghệ**: Algorithmic (core: 50/30/20, zero-based...) + LLM API (giải thích)

**Rate Limit (LLM)**: 2 lần/giờ/user | **Cache TTL**: 1 giờ | **Max Tokens**: 300

#### 8.5.10. Chatbot AI

**Công nghệ**: LLM API (OpenAI GPT-4o-mini) với multi-provider fallback (HuggingFace → Groq)

**Rate Limit**: 10 lần/phút/user | **Cache TTL**: 5 phút | **Max Tokens**: 500

#### 8.5.11. Thứ tự triển khai

| Giai đoạn | Nội dung | Ước lượng |
|-----------|----------|-----------|
| **1** | ai.service.js + ai.controller.js + ai.routes.js (nền móng) | 1-2 ngày |
| **2** | Phân loại GD — Chuẩn bị dữ liệu + train model | 2-3 ngày |
| **3** | Phân loại GD — BullMQ worker: predict → update DB → emit event | 1 ngày |
| **4** | OCR backend: Tesseract.js + endpoint + worker | 2-3 ngày |
| **5** | Phân tích hành vi chi tiêu (algorithmic) | 2-3 ngày |
| **6** | Dự báo chi tiêu (time-series model) | 2-3 ngày |
| **7** | Lời khuyên tài chính (LLM API) | 1-2 ngày |
| **8** | Đề xuất phân bổ dòng tiền (algorithmic + LLM) | 2-3 ngày |
| **9** | Chatbot AI (LLM API) | 2-3 ngày |

#### 8.5.12. Quy trình chuẩn xây dựng Self-train Models

```
┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐
│ DATA     │ → │ PREP &   │ → │ TRAIN &  │ → │ EXPORT   │ → │ SERVE    │
│ COLLECT  │   │ CLEAN    │   │ EVALUATE │   │ MODEL    │   │ (Worker) │
└──────────┘   └──────────┘   └──────────┘   └──────────┘   └──────────┘
```

| Bước | Công cụ | Output |
|------|---------|--------|
| 1. Data Collect | SQL query từ PostgreSQL qua Prisma | CSV/JSON raw |
| 2. Prep & Clean | Node.js script (lodash, csv-parser) | Train/test split (80/20) |
| 3. Train & Evaluate | Python script (scikit-learn/fastText/Prophet) | Model file + metrics |
| 4. Export Model | fastText `.bin` / ONNX `.onnx` / Prophet `.json` | File model nhẹ (~1-10MB) |
| 5. Serve | Node.js load model trong ai.worker.js | Inference qua BullMQ |

**Cấu trúc thư mục models:**
```
models/
├── transaction-classifier/  (train.py, training-data.csv, model.bin, labels.json, metrics.json)
├── behavior-analyzer/        (train.py, centroids.json, rules.json)
├── expense-forecaster/       (train.py, prophet-model.json, metrics.json)
└── budget-allocator/         (strategies.json)
```

**Training script convention** — mỗi model 1 file `train.py`:
```python
import sys, json
def train(data_path, output_path):
    # 1. Load 2. Preprocess 3. Train 4. Evaluate 5. Export
    return metrics
if __name__ == "__main__":
    metrics = train(sys.argv[1], sys.argv[2])
    print(json.dumps(metrics))
```

#### 8.5.13. Kiến trúc LLM API (lời khuyên, giải thích budget, chatbot)

**Multi-provider với fallback** — `modules/ai/llm/llmClient.js`:

| Provider | Model | Giới hạn free |
|----------|-------|---------------|
| **OpenAI** | GPT-4o-mini | $5 credit |
| **HuggingFace** | mistral-7b / zephyr-7b | Free (rate limit) |
| **Groq** | llama-3.1-8b | Free (~30 req/min) |

**Rate Limiter** (`llm/rate-limiter.js`) + **LLM Cache** (`llm/cache.js`, Redis-backed).

**Thư mục prompts:** `modules/ai/prompts/` — financial-advice.txt, budget-explanation.txt, chatbot-system.txt

#### 8.5.14. Kiến trúc Worker: Chạy chung vs Chạy riêng

- **GĐ1 (hiện tại)**: Chạy chung — model fastText nhẹ (~5MB) không ảnh hưởng event loop.
- **GĐ2 (production)**: Tách worker riêng khi cần scale hoặc model nặng hơn.

#### 8.5.15. Cấu trúc thư mục Module AI (Feature-based)

```
modules/ai/
├── ai.controller.js              # Router chung
├── ai.validation.js              # Validation chung
├── ai.jobs.js                    # Enqueue helpers
├── config.js                     # Model paths, thresholds
├── features/
│   ├── classify/                 # AI Phân loại giao dịch
│   │   ├── classify.controller.js / service.js / repository.js
│   │   ├── classify.preprocess.js / inference.js / config.json
│   │   ├── __tests__/
│   │   └── pipeline/ (train.py, evaluate.py, export.py, training-data.csv, model.bin, labels.json, metrics.json)
│   ├── ocr/                      # OCR hóa đơn
│   ├── behavior/                 # Phân tích hành vi
│   ├── forecast/                 # Dự báo chi tiêu
│   ├── advice/                   # Lời khuyên tài chính
│   ├── budget/                   # Phân bổ dòng tiền
│   └── chatbot/                  # Chatbot AI
├── llm/                          # Dùng chung cho advice/budget/chatbot
│   ├── llmClient.js / openaiProvider.js / huggingfaceProvider.js
│   ├── groqProvider.js / rate-limiter.js / cache.js
└── prompts/                      # Prompt templates
```

#### 8.5.16. Build nền móng AI (vỏ) ✅ Done — 2026-08-11

> **Đã gỡ 2026-12-12:** các tuyến `/api/ai/ocr`, `/api/ai/classify`, `ai.controller.js`, `ai.validation.js`, `ai.jobs.js`, `workers/ai.worker.js`, hai hàng đợi `ai-classify-transaction` và `ocr-process-receipt`, `features/ocr`, `features/dedup` không còn trong mã. Mô tả về chúng trong tài liệu này (mục này, sơ đồ kiến trúc, lộ trình OCR phía máy chủ) chỉ còn giá trị lịch sử. Còn lại: trợ lý AI `/api/ai/chatbot/*` (chỉ DeepSeek, đường Gemini đã gỡ cùng ngày; tài khoản quản trị chịu hạn mức như mọi người). Cùng ngày gỡ tiếp `features/classify`, `modules/ai/config.js` và các biến `GEMINI_*`: máy chủ không còn phân loại giao dịch và không dùng Gemini.

**API**: `POST /api/ai/classify` — pipeline HTTP → BullMQ → Worker (chưa có model thật).

| Method | Auth | Body | Success | Error |
|--------|------|------|---------|-------|
| POST | Bearer (user) | `{ transactionId: string }` | 202 `{ transactionId, jobId, status: "queued" }` | 400/401/404 |

**Files đã implement**: `api/ai.routes.js`, `modules/ai/ai.controller.js`, `ai.validation.js`, `ai.jobs.js`, `features/classify/*`, `workers/ai.worker.js`, `index.js`.

**Kết quả test**: 202 (hợp lệ), 400 (thiếu transactionId), 401 (không token) — all PASS.

> **Ghi chú**: Repository trả mock data vì bảng Transaction chưa có trong schema lúc build. Khi schema cập nhật, xóa `if (!prisma.transaction)` guard là code tự hoạt động.

### 8.6. Module Notification

> ⏳ Chưa triển khai — phát sinh dần trong quá trình làm & ghi nhận sau.

### 8.7. Module Admin & Admin-Web Integration (Cập nhật 2026-08-28)

#### 8.7.1. Danh sách Endpoints Module Admin & Auth Analytics

| Method | Endpoint | Auth | Quyền | Mô tả |
|--------|----------|------|-------|-------|
| `GET` | `/api/admin/totaluser` | JWT | `admin` | Lấy tổng số lượng người dùng hệ thống (`idrole=2`, `delete_at=null`) |
| `GET` | `/api/admin/totalcategories` | JWT | `admin` | Lấy tổng số danh mục mặc định của hệ thống (`is_default=true`, `delete_at=null`) |
| `GET` | `/api/admin/getusertotime` | JWT | `admin` | Thống kê số người dùng mới theo mốc thời gian và tính tỷ lệ tăng trưởng (%) so với kỳ trước. Hỗ trợ query: `period` (`today`, `7days`, `1month`, `1year`) hoặc `customType` (`date`, `month`, `year`) |
| `GET` | `/api/admin/login-stats` | JWT | `admin` | Thống kê tần suất đăng nhập của người dùng. Trả về timeline và summary metrics (`total`, `max`, `avg`). Hỗ trợ bộ lọc thời gian toàn cục |
| `GET` | `/api/admin/request-stats` | JWT | `admin` | Thống kê lưu lượng request toàn hệ thống (dựa trên bảng `audit_log`). Trả về timeline và summary metrics (`total`, `max`, `avg`). Hỗ trợ bộ lọc thời gian toàn cục |
| `GET` | `/api/auth/recent-activities` | JWT | `admin` | Lấy danh sách hoạt động / request gần đây kèm phân trang ngược: `page`, `limit` (5/10/20), `sort` (`asc`). Metadata gồm: `total`, `page`, `limit`, `totalPages` |
| `GET` | `/api/admin/getuser` | JWT | `admin` | Lấy danh sách tất cả người dùng kèm trạng thái và thông tin tài khoản |
| `GET` | `/api/admin/getuser/:id` | JWT | `admin` | Lấy chi tiết thông tin 1 người dùng |
| `PATCH` | `/api/admin/updatestatus/:id` | JWT | `admin` | Chuyển đổi trạng thái tài khoản người dùng (`Active` ↔ `Inactive`) |
| `GET` | `/api/admin/getcategory` | JWT | `admin` | Lấy danh sách danh mục mặc định |
| `POST` | `/api/admin/addcategory` | JWT | `admin` | Thêm mới danh mục mặc định |
| `PUT` | `/api/admin/updatecategory/:id` | JWT | `admin` | Cập nhật thông tin danh mục mặc định |
| `DELETE` | `/api/admin/deletecategory/:id` | JWT | `admin` | Xóa mềm danh mục mặc định (`delete_at = now`) |

#### 8.7.2. Cơ chế Bộ lọc Thời gian Toàn cục (Global Filter Context)
- **Tập trung hóa:** Thay vì mỗi biểu đồ có bộ lọc riêng lẻ, Dashboard của Admin-web sử dụng một bộ lọc toàn cục duy nhất tại Header để điều phối dữ liệu cho tất cả các thẻ Card và Biểu đồ.
- **Hỗ trợ 2 nhóm lựa chọn:**
  1. **Lọc nhanh:** `today` (Hôm nay / 24 giờ qua - Mặc định), `7days` (7 ngày qua), `1month` (30 ngày qua), `1year` (12 tháng qua).
  2. **Lọc chi tiết (Date Picker 3 Mode):**
     - Theo Ngày: `dd/mm/yyyy` (24 timeline points `00:00` - `23:00`).
     - Theo Tháng: `mm/yyyy` (1..N timeline points tương ứng với số ngày trong tháng).
     - Theo Năm: `yyyy` (12 timeline points `Thg 01` - `Thg 12`).

#### 8.7.3. Cơ chế Bảng Hoạt động Real-time & Phân trang Ngược
- **Mô hình Phân trang:**
  - Trang 1 là các bản ghi cũ nhất trong lịch sử.
  - Trang $N$ (`totalPages`) là các bản ghi mới nhất.
  - Mặc định khi tải trang: Tự động tải Trang $N$ với phân trang mặc định `5 / page`.
  - Bên trong trang $N$, danh sách được sắp xếp ngược (`reverse`) để bản ghi mới nhất nằm ngay trên cùng.
- **Tích hợp Real-time Socket.IO:**
  - Backend phát sự kiện `audit_activity` qua Socket.IO khi có request đến.
  - Admin-web tự động tăng tổng số bản ghi và đẩy bản ghi mới vào đầu bảng nếu đang đứng ở trang mới nhất.

## 9. Client-app

### 9.1 Tích Hợp Authentication (Client-app ↔ Backend)

> Hoàn thành: 2026-08-09

#### 9.1.1 Kết nối thực tế Client-app với Backend

| Thành phần | Mô tả |
|---|---|
| `AppConstants.baseUrl` | `http://localhost:3000/api` |
| `AuthRemoteDataSourceImpl` | Gọi API thực tế qua Dio: `POST /auth/login`, `POST /auth/register` |
| `AuthRepositoryImpl` | Lưu `accessToken` + `refreshToken` vào SecureStorage |
| `UserModel` | Mapping từ response backend: `idaccount`, `username`, `fullname`, `rolename` |

#### 9.1.2 AuthBloc — Scope

`AuthBloc` khởi tạo **một lần duy nhất** tại `main.dart` trong `MultiBlocProvider`. Tất cả các trang dùng chung instance này qua `context.read<AuthBloc>()`.

- **`LoginPage`**: `BlocListener<AuthBloc>` → `LoginSubmitted(email: username, password: password)`
- **`RegisterPage`**: `BlocListener<AuthBloc>` → `RegisterSubmitted(name, fullname, email, password)`
- **`ProfilePage`**: Nút Đăng xuất → dialog xác nhận → `LogoutRequested()` → `context.go('/login')`

#### 9.1.3 Offline Access

```
Lần đầu đăng nhập (bắt buộc online)
    → accessToken lưu SecureStorage
    → userJson cache SecureStorage (key: offline_user_data)

App khởi động:
    main.dart đọc accessToken
    → Có token  → initialLocation = '/home'  (offline OK)
    → Không có  → initialLocation = '/login' (phải online)

Đăng xuất:
    → Xóa token + xóa offline cache
    → Phải đăng nhập online lần sau
```

**Package bổ sung:** `crypto: ^3.0.6` (SHA-256 hash mật khẩu)

#### 9.1.4 CORS & Port cố định

| Service | Port |
|---|---|
| Backend (Node.js) | `3000` — `npm run dev` |
| Client-app (Flutter Web) | `9090` — `flutter run -d chrome --web-port 9090` |
| `CORS_ORIGIN` trong `.env` | `http://localhost:9090` |

#### 9.1.5 Files đã thay đổi

| File | Thay đổi |
|---|---|
| `core/constants/app_constants.dart` | baseUrl + offline cache keys |
| `auth/data/datasources/auth_remote_data_source.dart` | Dio API thực, `NetworkException` |
| `auth/data/repositories/auth_repository_impl.dart` | Online login, offline cache, logout xóa cache |
| `auth/presentation/bloc/auth_event.dart` | `RegisterSubmitted` thêm `fullname` |
| `auth/presentation/pages/login_page.dart` | BlocListener root, field username |
| `auth/presentation/pages/register_page.dart` | BlocListener root, thêm username/fullname |
| `profile/presentation/pages/profile_page.dart` | Nút Đăng xuất + dialog xác nhận |
| `core/constants/app_router.dart` | `createRouter(initialRoute)` factory |
| `main.dart` | Check token trước start → set initialLocation |
| `src/Backend/.env` | `CORS_ORIGIN=http://localhost:9090` |
| `pubspec.yaml` | `crypto: ^3.0.6` |

---

### 9.2. Tiến Độ Phát Triển & Kiến Trúc Core Offline-First (Cập nhật 2026-08-10)

#### 9.2.1 Cấu Trúc Core Infrastructure (Client-app)

Dự án Flutter Client-app đã triển khai hoàn thiện tầng Core hạ tầng Offline-first:

- **Database Engine**: Drift ORM (SQLite) hỗ trợ WAL Mode, Foreign Keys, MigrationStrategy và seed dữ liệu danh mục mặc định.
- **Data Access Objects (DAOs)**: Triển khai 6 DAOs tương ứng với 6 bảng cốt lõi (`Wallet`, `Transaction`, `Category`, `Budget`, `Bill`, `Goal`).
- **SyncEngine**: Triển khai cơ chế đồng bộ nền `SyncEngine` hỗ trợ debounce, lắng nghe kết nối mạng (Connectivity Listener) và quản lý hàng chờ Pending Queue.
- **Dependency Injection**: Cấu hình GetIt DI (`injection_container.dart`) đăng ký singleton cho `AppDatabase`, `SyncEngine`, `WalletLocalDataSource`, `WalletRepository`, `WalletCubit`.
- **Formatting & Exceptions**: Bổ sung `CurrencyFormatter` (locale `vi_VN`) và phân cấp ngoại lệ `AppExceptions` (`NetworkException`, `ServerException`, `CacheException`, `AuthException`, `ValidationException`).

#### 9.2.2 Chức Năng Quản Lý Ví (Wallet Feature - Plan 4)

- **Data Layer**:
  - `WalletEntity` (model domain)
  - `WalletLocalDataSourceImpl` (thao tác trực tiếp Drift DB)
  - `WalletRepositoryImpl` (quản lý UUID, tự động xử lý xung đột ví mặc định, trigger SyncEngine)
- **State Management**: `WalletCubit` xử lý 6 sealed states (`WalletInitial`, `WalletLoading`, `WalletLoaded`, `WalletError`, `WalletActionSuccess`, `WalletActionFailure`) hỗ trợ Optimistic UI.
- **Presentation Layer**:
  - `WalletListPage`: Hiển thị danh sách ví, số dư tổng, dialog xóa ví và xử lý state real-time.
  - `WalletAddPage`: Form tạo ví mới với validation, tích hợp `WalletCubit`.

#### 9.2.3 Quy Chuẩn Đặc Tả Đồng Bộ Backend (Backend Sync Spec)

Tài liệu đặc tả đồng bộ dữ liệu hai chiều giữa Client (Drift SQLite) và Backend (PostgreSQL NestJS) đã được khởi tạo tại [`2026-08-10-backend-sync-spec.md`](./docs/superpowers/backend/2026-08-10-backend-sync-spec.md):

- **Database Models Backend**: Định nghĩa 5 Prisma models tương ứng (`Wallet`, `Transaction`, `Budget`, `Bill`, `Goal`) sử dụng UUID Primary Key (`VARCHAR(36)`).
- **API Push & Pull**:
  - `POST /api/sync/push`: Client gửi mảng batch các thao tác (`create`, `update`, `delete`) kèm client timestamp.
  - `GET /api/sync/pull?since=<timestamp>`: Client kéo các thay đổi mới nhất từ server.
- **Conflict Resolution**: Áp dụng chiến lược **Last-Write-Wins (LWW)** dựa trên mốc thời gian `updatedAt`.

---

### 9.3 Cập Nhật Tiến Độ & Hoàn Thành Cơ Chế Đồng Bộ 2 Chiều (Cập nhật 2026-08-12)

#### 9.3.1 Hoàn Thành 100% Đồng Bộ 2 Chiều (Push & Pull) Cho 6 Mô-Đun Dữ Liệu Cốt Lõi
Hệ thống **SyncEngine** phía Client-app đã hoàn thiện đồng bộ hai chiều toàn diện giữa SQLite local (Drift) và PostgreSQL Server (Express/Prisma):

1. **Ví tài chính (Wallets)**: Đồng bộ đầy đủ số dư, tên ví, loại ví, màu sắc, biểu tượng, xóa mềm (`is_deleted`), bảo đảm khớp UUID và cập nhật tự động lên UI.
2. **Giao dịch Thu/Chi (Transactions)**: Đồng bộ thông tin giao dịch, loại Thu/Chi, số tiền, ngày tạo, ghi chú. Xử lý an toàn Ràng buộc khóa ngoại `category_id` (gửi `null` khi danh mục chưa liên kết trên backend), tự động khớp `localId` và trạng thái `synced`.
3. **Danh mục Chi tiêu (Categories)**: Đồng bộ danh mục tùy chỉnh do người dùng tạo; cô lập danh mục hệ thống mặc định.
4. **Ngân sách Chi tiêu (Budgets)**: Đồng bộ ngân sách chi tiêu giới hạn theo chu kỳ/tháng.
5. **Hóa đơn & Dịch vụ (Bills)**: Đồng bộ lịch nhắc hóa đơn, số tiền, ngày đến hạn và trạng thái đã thanh toán.
6. **Mục tiêu Tiết kiệm (Goals)**: Đồng bộ tiến độ tích lũy, số tiền mục tiêu và số tiền hiện tại.

#### 9.3.2 Tích Hợp Tự Động Đồng Bộ Tức Thì Khi Đăng Nhập & Cô Lập Dữ Liệu
- **Immediate Sync On Login**: Ngay khi đăng nhập thành công (`AuthSuccess`) hoặc khi màn hình Trang chủ (`HomePage`) mở ra, `SyncEngine.start(idaccount)` tự động kích hoạt quy trình Push & Pull dữ liệu lập tức mà không cần chờ người dùng thực hiện bất kỳ thao tác nào.
- **Account Data Isolation**: Khôi phục bộ lọc `idaccount` nghiêm ngặt trên tất cả các DAOs local (`WalletDao`, `TransactionDao`, `CategoryDao`, `BudgetDao`, `BillDao`, `GoalDao`). Khi đăng xuất (`LogoutRequested`), `SyncEngine.stop()` tự động xóa checkpoint `_lastPullTime`, đảm bảo dữ liệu giữa các tài khoản người dùng được cô lập tuyệt đối 100%.
- **Response Unpacking**: Khắc phục triệt để việc bóc tách gói tin kết quả bọc `ResponseHandler` (`topData['data']['results']` và `topData['data']['data']`), báo log chính xác `1/1 synced successfully`.
- **Tài liệu đặc tả**: Đã tạo và lưu trữ đầy đủ tài liệu chi tiết tại [`docs/sync/SYNC_DOCUMENTATION.md`](./docs/superpowers/sync/SYNC_DOCUMENTATION.md) và [`docs/bill/BILL_DOCUMENTATION.md`](./docs/bill/BILL_DOCUMENTATION.md).

---

### 9.4 Phân Tích & Thiết Kế Module Auth — Chuẩn Bị Hoàn Thiện (Cập nhật 2026-08-17)

#### 9.4.1 Giao Diện Mới Đã Thêm (Client-app)

Ba màn hình mới đã được thêm vào Client-app:

| Màn hình | File | Mô tả |
|----------|------|-------|
| Xác thực OTP | `lib/features/auth/presentation/pages/otp_page.dart` | Nhập mã OTP 6 số, hiển thị email đích |
| Đặt mật khẩu mới | `lib/features/auth/presentation/pages/reset_password_page.dart` | Nhập và xác nhận mật khẩu mới |
| Xác nhận xóa tài khoản | `lib/features/profile/presentation/pages/delete_account_page.dart` | Xác nhận bằng mật khẩu (không phải gõ chữ "XÓA") |

#### 9.4.2 Quyết Định Thiết Kế Auth Module

| # | Câu hỏi | Quyết định |
|---|---------|-----------|
| Q1 | Kênh gửi OTP | **Email** (SMTP/Nodemailer) |
| Q2 | Cơ chế xóa tài khoản | **Xóa mềm ngay** — `status = 'Deleted'` |
| Q3 | Đổi mật khẩu | **Revoke toàn bộ session** trên mọi thiết bị |
| Q4 | Trường cho phép sửa Profile | **fullname, phone, address, location** — Email cần OTP riêng |

#### 9.4.3 Client-app — Đã Triển Khai

- **Navigation routing**: `ForgotPasswordPage → OtpPage(email) → ResetPasswordPage(reset_token)` kết nối đúng qua GoRouter `extra` parameter
- **`AuthRemoteDataSource`**: Khai báo và implement đầy đủ 10 method mới (tất cả call đúng endpoint API)
- **`AuthRepository` + `AuthRepositoryImpl`**: Thêm 9 method mới; `logout()` giờ gọi API server trước khi xóa local token
- **`OtpPage`**: Nhận và hiển thị email, truyền `reset_token` sang màn hình tiếp theo
- **`ResetPasswordPage`**: Nhận `resetToken` param từ router

> Các phần `// TODO:` trong code là điểm kết nối API thực, đang dùng `Future.delayed` tạm. Khi Backend triển khai endpoint là bỏ delay và uncomment lời gọi API.

#### 9.4.4 Backend — Chờ Triển Khai

Tài liệu đầy đủ đã được viết tại `docs/superpowers/specs/2026-08-17-auth-backend-implementation-guide.md`.

9 endpoint mới cần Backend implement (theo thứ tự ưu tiên):

| Priority | Endpoint | Lý do |
|----------|----------|-------|
| 1 | `PATCH /api/auth/change-password` | Không phụ thuộc OTP |
| 2 | `DELETE /api/auth/account` | Không phụ thuộc OTP |
| 3 | `GET/PATCH /api/auth/profile` | Không phụ thuộc OTP |
| 4 | `POST /api/auth/forgot-password` | Cần email service |
| 5 | `POST /api/auth/verify-otp` | Cần bảng otp_code |
| 6 | `POST /api/auth/reset-password` | Cần verify-otp xong trước |
| 7 | `POST/PATCH /api/auth/profile/*email-change` | Phụ thuộc cả OTP + profile |

#### 9.4.5 CSDL — Thay Đổi Cần Migration

```bash
# 1. Thêm model otp_code vào prisma/schema.prisma
# 2. Thêm 'Deleted' vào CHECK constraint account.status
# 3. Chạy:
npx prisma migrate dev --name add_otp_code_and_deleted_status
npx prisma generate
```

## 10. Deploy Cloud Backend & Admin-web

Để phục vụ cho việc tích hợp Webhook (đặc biệt là Module Bank tích hợp Casso yêu cầu URL public), dự án đã được triển khai lên môi trường Cloud với cấu trúc phân tán như sau:

### 10.1. Kiến trúc triển khai

| Thành phần | Nền tảng Cloud | URL / Connection | Ghi chú |
|---|---|---|---|
| **Cơ sở dữ liệu (Database)** | **Supabase** | `postgresql://...` | Cung cấp PostgreSQL mạnh mẽ. Sử dụng `DATABASE_URL` (pooler) cho kết nối ứng dụng và `DIRECT_URL` cho Prisma migration. |
| **Redis (Message Queue)** | **Upstash** | `rediss://...` | Nền tảng serverless Redis. Cung cấp URL cho BullMQ để chạy Background Workers (AI, Bank webhook). |
| **Backend (Node.js/Express)** | **Render** | `https://managementfinance.onrender.com` | Triển khai từ thư mục `src/Backend`. Dùng Web Service trên Render để đảm bảo tiến trình Node.js và các worker chạy liên tục 24/7 (không bị sleep như Vercel). |
| **Admin-web (React/Vite)** | **Vercel** | `https://management-finance-gamma.vercel.app` | Triển khai từ thư mục `src/Admin-web`. Tối ưu hóa cực tốt cho Frontend tĩnh. Giao tiếp với Backend thông qua các biến môi trường API. |

### 10.2. Các biến môi trường quan trọng (Environment Variables)

**Tại Backend (Render):**
Bắt buộc phải cấu hình đầy đủ các biến môi trường thiết yếu để Backend hoạt động:
- `DATABASE_URL`: URL kết nối Supabase (chế độ Transaction pooler)
- `DIRECT_URL`: URL kết nối Supabase (chế độ Session - cho Prisma)
- `REDIS_URL`: URL kết nối Upstash Redis
- `JWT_SECRET`, `JWT_EXPIRES_IN`, `JWT_REFRESH_EXPIRES_IN`: Phục vụ Module Auth
- `MAIL_USER`, `MAIL_PASS`: Cấu hình gửi email (NodeMailer)
- `CASSO_API_KEY`, `CASSO_WEBHOOK_SECRET`: Phục vụ Module Bank (Casso)

**Tại Admin-web (Vercel):**
- `VITE_API_BASE_URL`: `https://managementfinance.onrender.com/api`
- `VITE_SOCKET_URL`: `https://managementfinance.onrender.com`

**Tại Client-app (Flutter):**
- Cần cập nhật hằng số URL trỏ về `https://managementfinance.onrender.com/api` khi build app thật.

---

## 11. Cập Nhật Tiến Độ & Hoàn Thành Module Admin & Admin-Web (2026-08-28)

### 11.1. Tái cấu trúc giao diện Admin-web & Loại bỏ hoàn toàn Ant Design
- Giao diện Admin-web đã được thiết kế lại toàn diện, chuyển đổi 100% sang Pure HTML + Tailwind CSS v4, tối ưu hóa tốc độ phản hồi và phong cách thẩm mỹ cao cấp (Modern FinTech UI).
- Hoàn thiện các trang:
  - **Login Page (`/login`)**: Đăng nhập phân quyền admin, validation form, animation loading.
  - **Dashboard Page (`/dashboard`)**: Tổng quan hệ thống, 4 Stat Cards, 2 biểu đồ phân tích thời gian thực, bảng nhật ký audit log.
  - **Users Management (`/users`)**: Danh sách người dùng, tìm kiếm, lọc trạng thái, xem chi tiết, khóa/mở khóa tài khoản.
  - **Categories Management (`/categories`)**: Danh mục mặc định hệ thống, thêm/sửa/xóa mềm/đồng bộ danh mục.
  - **System Monitor (`/system/queue`, `/system/config`)**: Giám sát hàng đợi BullMQ và cấu hình hệ thống.

### 11.2. Thống nhất Bộ lọc Toàn cục Dashboard (Global Unified Filter)
- Bộ lọc đặt tại Header Dashboard, mặc định là **Hôm nay** (`today` = 24 giờ của ngày hôm nay).
- Hỗ trợ các mốc lọc:
  - Hôm nay (`today`)
  - 7 Ngày (`7days`)
  - 1 Tháng (`1month` = 30 ngày qua)
  - 1 Năm (`1year` = 12 tháng qua)
  - Date Picker Modal 3 Chế độ: **Theo Ngày (`dd/mm/yyyy`)**, **Theo Tháng (`mm/yyyy`)**, **Theo Năm (`yyyy`)**.
- Bộ lọc áp dụng đồng bộ cho:
  - **Card Người dùng mới & % Tăng trưởng** (`getUserToTime`).
  - **Biểu đồ Tần suất Đăng nhập** (`getLoginStats`): Timeline mượt mà + Avg/Max metrics.
  - **Biểu đồ Lưu lượng Request** (`getRequestStats`): Timeline mượt mà + Avg/Max/Total metrics.
- Đã loại bỏ các nút lọc con cục bộ trên các biểu đồ để tránh phân mảnh trải nghiệm.

### 11.3. Bảng Theo Dõi Hoạt Động Thời Gian Thực & Phân Trang Chuẩn
- Kết nối **Socket.IO** lắng nghe event `audit_activity`: tự động ghi nhận mọi request đến backend và cập nhật tức thì lên Dashboard.
- **Cấu trúc cột bảng Hoạt động gần đây**:
  - `Người dùng` | `Hành động` | `Lý do` | `Trạng thái` | `Thời gian`.
  - Cột **Lý do (Reason)**: Hiển thị nguyên nhân chi tiết khi request bị từ chối/bị chặn/lỗi nghiệp vụ/ngắt kết nối hoặc `—` nếu request thành công bình thường.
- **Quy tắc phân trang chuẩn**:
  - Trang 1 luôn là các bản ghi mới nhất trong lịch sử (mặc định mở Trang 1).
  - Trang $N$ là các bản ghi cũ hơn theo thứ tự thời gian.
  - Phân trang hỗ trợ các tùy chọn: `5 / page`, `10 / page`, `20 / page`.
  - Bộ phân trang thông minh (Smart Pagination Window): hiển thị tối đa 3 số trang xung quanh trang hiện tại kết hợp dấu `...` thu gọn (vd: `1 2 3 ... 8` hoặc `1 ... 3 4 5 ... 8`), ngăn tràn vỡ giao diện.
  - Sửa dropdown chọn số dòng hiển thị (`appearance-none` + icon tùy chỉnh) tránh hiện tượng đè mũi tên vào chữ.
  - Thanh toolbar hiển thị phạm vi bản ghi (`1 - 5 of 36 items`) và điều hướng trang trực quan.

### 11.4. Bố Cục Trang & Tối Ưu Hiển Thị Trục X Biểu Đồ
- **Bố cục giao diện Dashboard**:
  - Bảng *Hoạt động gần đây* chiếm trọn 1 hàng full-width ở trên.
  - Biểu đồ *Tần suất đăng nhập* chiếm trọn 1 hàng riêng biệt (Full-width) nằm ngay dưới bảng Hoạt động gần đây.
  - Biểu đồ *Lưu lượng Request* chiếm trọn 1 hàng riêng biệt (Full-width) nằm tiếp theo ở dưới cùng.
  - 2 biểu đồ hoàn toàn không nằm chung hàng mà xếp chồng dọc (1 biểu đồ / 1 hàng) tạo không gian trực quan rộng rãi, rõ nét và hiển thị trọn vẹn mọi điểm dữ liệu.
- **Tối ưu hóa Trục X cho 2 Biểu đồ**:
  - Đổi phụ đề biểu đồ đăng nhập thành *"Tần suất đăng nhập"*.
  - Đơn vị đo hiển thị rõ ràng ở góc phải trục X: `(Tháng)`, `(Ngày)`, `(Giờ)` với khoảng đệm an toàn, không bị đè vào nhãn điểm dữ liệu cuối (`12` hay `23` hay `30`).
  - Phía bên trái trục X có khoảng cách đệm an toàn giữa giá trị `0` của trục Y và nhãn điểm `01` / `00`.
  - Trục X tính toán tọa độ SVG chính xác tuyệt đối với các điểm dữ liệu:
    - **1 Năm**: Hiển thị đầy đủ 12 tháng dạng `01` -> `12` kèm đơn vị `(Tháng)`.
    - **Hôm nay**: Hiển thị các mốc giờ `00`, `02`, `04`...`22`, `23` kèm đơn vị `(Giờ)`.
    - **1 Tháng (30 ngày)**: Hiển thị mốc ngày `01`, `05`, `10`, `15`, `20`, `25`, `30` kèm đơn vị `(Ngày)`.
    - **7 Ngày**: Hiển thị đầy đủ 7 ngày dạng `dd/mm` kèm đơn vị `(Ngày)`.
  - Tooltip khi hover vẫn hiển thị chi tiết tên đầy đủ và số liệu.

### 11.5. Cơ Chế Rate Limiting Linh Hoạt & Trải Nghiệm Người Dùng
- **Người dùng Client-app & Admin-web (Đã đăng nhập - Có Token JWT)**:
  - Tự động được **miễn giới hạn request** (`skip: (req) => !!req.headers.authorization`), cho phép người dùng thao tác liên tục, xem/sửa giao dịch, đồng bộ dữ liệu mượt mà 24/7 mà không lo bị chặn 429.
- **Bật / Tắt Rate Limit linh hoạt qua `.env`**:
  - Hỗ trợ đặt `RATE_LIMIT_MAX=0` hoặc `RATE_LIMIT_ENABLED=false` trong `.env` để tắt hoàn toàn rate limiter trên mọi môi trường nếu muốn mở tự do 100%.
  - Tích hợp `app.set('trust proxy', 1)` để khi chạy trên Cloud (Render, Cloudflare), IP của client được nhận diện chính xác qua reverse proxy.

### 11.6. Nâng Cấp Audit Log: Cột Reason & Phân Định Khóa/Mở Khóa Tài Khoản
- **Cột Reason (`VARCHAR(200) NULL`)**:
  - Ghi nhận nguyên nhân request bị từ chối, lỗi hoặc gián đoạn (401, 403, 429, 400, 500, Interrupted).
  - Tự động trích xuất lý do chi tiết từ `res.locals.errorMessage` hoặc mapping mã lỗi HTTP.
- **Phân định rõ ràng hành động quản trị tài khoản**:
  - Khi Admin cập nhật trạng thái người dùng sang `Inactive`: Ghi nhận chuẩn xác **"Khóa tài khoản"**.
  - Khi Admin cập nhật trạng thái người dùng sang `Active`: Ghi nhận chuẩn xác **"Mở khóa tài khoản"**.

### 11.7. Trải Nghiệm Khóa/Kích Hoạt Tài Khoản: Fullscreen Loading & Blocking Overlay
- **Fullscreen Blocking Overlay (`z-[9999]`)**:
  - Khi Admin bấm **Xác nhận** kích hoạt/vô hiệu hóa tài khoản, toàn bộ màn hình sẽ được làm mờ nhẹ (`backdrop-blur-sm` + `bg-black/40`), vô hiệu hóa mọi thao tác click chuột để ngăn người dùng bấm nhiều lần (chống double-click / race condition).
  - Hiển thị spinner xoay vòng mượt mà và hộp thông báo trạng thái ở chính giữa màn hình (*"Đang vô hiệu hóa tài khoản"* hoặc *"Đang kích hoạt tài khoản"*).
  - Nút "Xác nhận" và "Hủy bỏ" trong thanh Alert tự động disable và hiển thị icon loading cho đến khi Backend phản hồi thành công.

### 11.8. Quản Lý Danh Mục Mặc Định: Fullscreen Loading & Chống Trùng Lặp Thao Tác (Double-Submit Guard)
- **Fullscreen Blocking Overlay & Khóa toàn màn hình**:
  - Khi Thêm mới, Chỉnh sửa, Xóa hoặc Đồng bộ danh mục, hệ thống tự động kích hoạt lớp phủ làm mờ toàn màn hình (`z-[9999]`) và spinner xoay tròn trung tâm kèm trạng thái cụ thể (*"Đang tạo danh mục mới..."*, *"Đang cập nhật danh mục..."*, *"Đang xóa danh mục..."*, *"Đang đồng bộ danh mục hệ thống..."*).
  - Khóa toàn bộ input và nút bấm (`disabled`) trong modal/alert nhằm triệt tiêu hoàn toàn nguy cơ người dùng click nhiều lần (spam click) khi mạng/CSDL cloud xử lý chậm.
- **Bảo vệ chống trùng lặp 2 lớp (Frontend Guard & Backend Validation)**:
  - **Frontend**: Khóa hàm submit ngay khi phát hiện `processing.isProcessing = true`.
  - **Backend**: Trong `admin.service.js`, chỉ kiểm tra trùng lặp tên + phân loại danh mục (`insensitive mode`) đối với các danh mục mặc định hệ thống (`is_default: true`). Đối với danh mục tùy chỉnh của người dùng (`is_default: false`), hệ thống cho phép trùng tên để người dùng khác nhau có thể tạo danh mục tự do theo nhu cầu cá nhân.
- **Bảo Vệ Quyền Riêng Tư & Cách Ly Tuyệt Đối Danh Mục Người Dùng (Nghị định 13/2023 & Luật PDP 2025)**:
  - **Phạm vi quản trị của Admin**: Trang quản lý danh mục (`/categories`) và API Admin (`/api/admin/getcategory`, `addcategory`, `updatecategory/:id`, `deletecategory/:id`, `restorecategory/:id`) chỉ quản trị danh mục mặc định của hệ thống (`is_default: true, delete_at: null`). Gỡ bỏ hoàn toàn việc truy vấn, lọc hoặc hiển thị danh mục cá nhân của người dùng.
  - **Cơ chế Phòng vệ Chiều sâu (Defense-in-Depth)**:
    - *Masking dữ liệu cá nhân*: Nếu có danh mục người dùng (`is_default = false`) lọt vào Admin API, toàn bộ thông tin nhận diện (`name`, `keyword`, `created_by`, `created_by_name`) bắt buộc bị che mờ bằng `***` và cắm cờ `is_user_category: true`. Frontend hiển thị nhãn `[Dữ liệu riêng tư - Đã ẩn danh]` và khóa các thao tác Sửa/Xóa.
    - *Chặn đứng can thiệp trái phép*: Cấm tuyệt đối Admin sửa (`updateCategory`) hoặc xóa (`deleteCategory`) danh mục người dùng $\rightarrow$ Backend ném lỗi **HTTP 403 Forbidden**.
    - *Quản lý Xóa mềm & Tạo lại Danh mục Hệ thống*: Cho phép Admin xóa mềm danh mục hệ thống (`Delete_at = NOW()`). Khi xóa mềm, danh mục mẫu sẽ bị ẩn khỏi các API quản trị và API đồng bộ mẫu (`GET /api/sync/default-categories`) cho người dùng mới. Toàn bộ người dùng và giao dịch cũ đã nhân bản trước đó không bị ảnh hưởng. Danh mục đã xóa mềm hoàn toàn có thể tạo lại (hệ thống tự động restore `Delete_at = null`, cập nhật dữ liệu mới và bảo toàn UUID gốc). Trên giao diện Admin-web, nút Xóa được kích hoạt kèm Modal xác nhận cảnh báo an toàn.

### 11.9. Chuẩn Hóa Thanh Phân Trang Toàn Hệ Thống (Unified Pagination Component)
- **Component dùng chung (`src/Admin-web/src/components/common/Pagination.jsx`)**:
  - Tích hợp đồng nhất trên cả 3 trang: **Dashboard (Hoạt động gần đây)**, **User Management (Quản lý người dùng)** và **Category Management (Quản lý danh mục)**.
  - **Bên trái**: Hiển thị phạm vi bản ghi rõ ràng `{start} - {end} of {total} {items/người dùng/danh mục}`.
  - **Bên phải**:
    - Menu dropdown chọn số lượng bản ghi hiển thị trên mỗi trang (`5 / page`, `10 / page`, `20 / page`, `50 / page`).
    - Nút điều hướng Trước (`<`) / Sau (`>`).
    - Thuật toán hiển thị số trang thông minh dạng rút gọn với dấu ba chấm (`1`, `2`, `3`, `...`, `42`) khi danh sách có nhiều trang.
    - Tự động reset về trang 1 khi thay đổi bộ lọc tìm kiếm hoặc thay đổi số lượng bản ghi mỗi trang.

### 11.10. Dashboard: Fullscreen Loading Overlay Khi Thay Đổi Bộ Lọc Thời Gian
- **Trải nghiệm mượt mà & Khóa thao tác (`z-[9999]`)**:
  - Khi Admin chọn bộ lọc thời gian mới (*Hôm nay, 7 Ngày, 1 Tháng, 1 Năm* hoặc *Tùy chỉnh Ngày/Tháng/Năm*), hệ thống tự động kích hoạt lớp phủ làm mờ toàn màn hình (`backdrop-blur-sm` + `bg-black/40`) kèm spinner xoay vòng trung tâm và thông báo *"Đang tải dữ liệu báo cáo - Vui lòng chờ trong giây lát..."*.
  - Ngăn ngừa người dùng bấm liên tục đổi bộ lọc khi các API báo cáo thống kê và biểu đồ đang được tổng hợp từ máy chủ.

### 11.11. Bộ Kiểm Thử Trạng Thái Request & Lý Do Chặn (Test Suite: Req Status & Reason)
- **Thư mục lưu trữ**: `Test/test_req_statuses.js` và `Test/run_test.bat` (được đưa vào `.gitignore` để không đẩy lên GitHub).
- **Phạm vi kiểm thử 12 kịch bản tự động cho đủ 7 trạng thái**:
  1. `Pass` (HTTP 200/201): Đăng nhập thành công (`Reason: null`).
  2. `Pass` (HTTP 200): Lấy danh sách danh mục với Token hợp lệ (`Reason: null`).
  3. `Pass` (HTTP 200): Khóa / Mở khóa tài khoản (Ghi nhận rõ `"Khóa tài khoản"` / `"Mở khóa tài khoản"`).
  4. `Rejected` (HTTP 401): Gọi API không kèm Authorization Token (`Reason: "Chưa đăng nhập hoặc Token không hợp lệ"`).
  5. `Rejected` (HTTP 401): Đăng nhập sai mật khẩu (`Reason: "Sai tai khoan hoac mat khau"`).
  6. `Rejected` (HTTP 400): Thêm danh mục thiếu tên/loại (`Reason: "Thiếu tên hoặc loại danh mục"`).
  7. `Rejected` (HTTP 403): User thường gọi API Quản trị Admin (`Reason: "Không có quyền truy cập quản trị"`).
  8. `Fail` (HTTP 500): Lỗi máy chủ nội bộ (`Reason: "Lỗi máy chủ nội bộ trong quá trình xử lý"`).
  9. `Interrupted`: Request bị ngắt kết nối giữa chừng (`Reason: "Yêu cầu bị ngắt kết nối giữa chừng"`).
  10. `Accepted`: Tiếp nhận yêu cầu xử lý ngầm (`Reason: null`).
  11. `Pending`: Hàng đợi chờ tới lượt xử lý (`Reason: "Yêu cầu đang nằm trong hàng đợi chờ xử lý"`).
  12. `Processing`: Đang trong tiến trình xử lý (`Reason: "Yêu cầu đang trong tiến trình xử lý"`).

### 11.12. Đồng Bộ & Cập Nhật CSDL Theo Chuẩn Mới (New_Database.md - 2026-08-30)
- **Nâng cấp CSDL Supabase PostgreSQL & Prisma Schema**:
  - **`Role`**: Chuẩn hóa `Rolename` `varchar(40)`.
  - **`Account` / `User`**: Cập nhật `Type` `varchar(7)` (`Basic`, `Premium`), bổ sung `Update_at` mặc định `now()`.
  - **`Audit_log`**: Chuẩn hóa `Req_status` `varchar(12)`.
  - **`Category`**: `Classify` `varchar(7)`, `Keyword` `Text` (phân tách dấu `;`).
  - **`Bank_account`**: `Connect_status` `varchar(12)` (`Active`, `expired`, `Disconnected`).
  - **`Wallet`**: `Name` `varchar(40)`, `Type` `varchar(7)`, `Status` `varchar(7)`.
  - **`Budget`**: Thêm mới `Threshold_Warning_Amount`, `Threshold_Warning_Percent`, `Nexttime_recurrence`. Bỏ các cột tính toán tĩnh `Remaining`, `PercentSpent`.
  - **`Bill`**: Thêm mới `Start_date`, `Time_notification`. Đổi `Pay_status` sang `varchar(7)` (`Pending`, `Payed`, `Overdue`). Đổi tên cột `Due_date`.
  - **`Goal`**: Thêm mới `Start_date`, `Cycle_take_money`, `Time_cycle_take_money`, `Recurrence`, `Time_recurrence`.
  - **`Transaction`**: Chuẩn hóa đổi tên `Wallet_Transfer` $\rightarrow$ `Idwallet_transfer`, `Create_at` $\rightarrow$ `DateTransaction`, `Delete_at` $\rightarrow$ `Deleted_at`.
  - **`RefreshToken`**: Chuẩn hóa đổi tên `Expiry` $\rightarrow$ `Expired`, `Revoked` $\rightarrow$ `Status`.
- **Trạng thái thực thi**: Đã push schema lên Supabase và khởi tạo Prisma Client thành công 100%.

### 11.13. Tối Ưu Hóa Module Sync Theo CSDL Mới (2026-08-31)
- **Tập tin cập nhật**:
  - `src/Backend/modules/sync/sync.validation.js`: Bổ sung kiểm tra hợp lệ cho các cột mới và Enum chuẩn (`Thu/Chi/Vay/no`, `Pending/Payed/Overdue`, `Stop/Over`, `BankSync/Manual/Casso/ORC/SMS/Bill`).
  - `src/Backend/modules/sync/sync.repository.js`:
    - **Transaction**: Chuẩn hóa `date_transaction`, `idwallet_transfer`, `deleted_at`.
    - **Budget**: Bổ sung `threshold_warning_amount`, `threshold_warning_percent`, `nexttime_recurrence`, loại bỏ các cột tính toán tĩnh cũ.
    - **Bill**: Bổ sung `start_date`, `due_date`, `pay_status` (`Pending/Payed/Overdue`), `time_notification`.
    - **Goal**: Bổ sung `start_date`, `cycle_take_money`, `time_cycle_take_money`, `status_complete` (`'True'/'False'`), `recurrence`, `time_recurrence`.
    - **Soft Delete**: Tự động nhận diện chính xác cột `deleted_at` (bảng `transaction`) và `delete_at` (các bảng còn lại).
- **Kiểm thử tự động**: File `Test/test_sync_new_schema.js` kiểm tra toàn bộ luồng Batch Push 7 entities, Pull dữ liệu kèm các cột mới và Soft Delete $\rightarrow$ **PASS 100%**.

### 11.14. Nâng Cấp & Chuẩn Hóa Module Auth Theo CSDL Mới (2026-08-31)
- **Tập tin cập nhật**:
  - `src/Backend/modules/auth/auth.repository.js`:
    - Gán `Type: 'Basic'` mặc định và `Status: 'Active'` khi tạo tài khoản mới.
    - Chuẩn hóa `purpose` bảng `OTP_code` thành: `'Register'`, `'Reset_password'`, `'Change_email'`.
    - Cập nhật `getProfile`, `updateProfile` trả về đầy đủ `country_code`, `type`, `status`.
  - `src/Backend/modules/auth/auth.service.js`:
    - **RefreshToken**: Cập nhật ánh xạ sang cột `Expired` (thay vì `Expiry`) và `Status: false/true` (thay vì `Revoked`).
    - **Session & Response**: Mở rộng payload JWT và dữ liệu trả về cho các endpoint `login`, `register`, `me`: bổ sung `type`, `status`, `phone`, `country_code`.
    - **Token Reuse Detection**: Tự động thu hồi toàn bộ token của tài khoản khi phát hiện token cũ đã bị revoke (`Status = true`).
- **Kiểm thử tự động**:
  - `Test/test_auth_new_schema.js`: Kiểm thử trọn vẹn luồng Đăng ký OTP $\rightarrow$ Đăng nhập $\rightarrow$ Refresh Token $\rightarrow$ Logout $\rightarrow$ Profile $\rightarrow$ **PASS 100%**.
  - `Test/test_req_statuses.js`: Kiểm thử hồi quy 12/12 trạng thái Request & Audit Log $\rightarrow$ **PASS 100%**.

### 11.15. Nâng Cấp Module Bank & Mở Rộng Độ Dài Tên Ví Wallet (2026-08-31)
- **Cập nhật CSDL Supabase PostgreSQL & Prisma Schema**:
  - Cột `Name` trong bảng `Wallet` được nâng cấp từ `varchar(40)` lên `varchar(100)` theo chỉ đạo của PO để lưu trữ trọn vẹn tên ví ngân hàng dài.
- **Tập tin cập nhật**:
  - `src/Backend/modules/bank/bank.repository.js`: Chuẩn hóa `Connect_status = 'Active'` và dùng `crypto.randomUUID()`.
  - `src/Backend/workers/bank.worker.js`:
    - Gán `date_transaction: txDate` (ánh xạ `DateTransaction`) khi tạo giao dịch từ webhook ngân hàng.
    - Gán `provider: 'BankSync'` và hỗ trợ tên ví dài tối đa 100 ký tự.
- **Kiểm thử tự động**:
  - `Test/test_bank_new_schema.js`: Kiểm thử luồng Upsert Bank Account từ Casso $\rightarrow$ Tạo ví liên kết với Name dài 73+ ký tự $\rightarrow$ Tạo giao dịch webhook $\rightarrow$ Chống trùng lặp (Idempotency) $\rightarrow$ **PASS 100%**.

### 11.16. Hoàn Thiện 100% Module Bank & Tách Biệt Module Notification (2026-08-31)
- **Cập nhật CSDL Supabase PostgreSQL & Prisma Schema**:
  - Bổ sung cột **`Status`** (`Varchar(10)`) vào bảng **`Transaction`** với ràng buộc `Check in (Pending, Confirmed, Rejected, Fail) - Default Confirmed`.
  - Các giao dịch tự động từ `BankSync`, `SMS`, `ORC` được khởi tạo là `Pending` chờ duyệt; giao dịch `Manual` mặc định là `Confirmed`.
- **Tập tin cập nhật**:
  - `src/Backend/modules/bank/bank.repository.js`: Bổ sung `getPendingTransactions`, `confirmTransaction`, `rejectTransaction`, `failTransaction`.
  - `src/Backend/modules/bank/bank.service.js` & `bank.controller.js` & `bank.routes.js`:
    - Thêm API `GET /api/bank/pending-transactions` (lấy danh sách giao dịch chờ duyệt).
    - Thêm API `POST /api/bank/confirm-transaction` (xác nhận duyệt và gán danh mục).
    - Thêm API `POST /api/bank/reject-transaction` (từ chối giao dịch ngân hàng).
  - `src/Backend/workers/bank.worker.js`: Tạo giao dịch với `status: 'Pending'` và phát sự kiện `bank_transaction.pending` lên EventBus.
  - `src/Backend/modules/notification/notification.service.js`: Lắng nghe sự kiện `bank_transaction.pending` từ EventBus và phát Socket.io realtime `bank_transaction.incoming` tới phòng riêng `account_${idaccount}` của Client. Tách biệt hoàn toàn xử lý thông báo khỏi Module Bank.
  - `src/Backend/modules/sync/sync.validation.js` & `sync.repository.js`: Bổ sung hỗ trợ và validation cho trường `status` (`Pending`, `Confirmed`, `Rejected`, `Fail`).
- **Kiểm thử tự động**:
  - `Test/test_bank_full_flow.js`: Kiểm thử trọn vẹn luồng Webhook Casso $\rightarrow$ Ghi nhận `Pending` $\rightarrow$ Phát sự kiện Notification $\rightarrow$ Lấy danh sách Pending $\rightarrow$ Duyệt `Confirmed` $\rightarrow$ Từ chối `Rejected` $\rightarrow$ Đồng bộ Sync $\rightarrow$ **PASS 100%**.
  - `Test/test_sync_new_schema.js`: Hồi quy Module Sync $\rightarrow$ **PASS 100%**.

### 11.17. Tối Ưu Hóa & Nâng Cấp Module Admin Theo CSDL Mới (2026-08-31)
- **Tập tin cập nhật**:
  - `src/Backend/modules/admin/admin.repository.js`:
    - Bổ sung `type: true` (Basic/Premium) và `update_at: true` trong các truy vấn người dùng `getAllUsers`, `getUserById`.
    - Chuẩn hóa truy vấn `auditlog` cho `getLoginLogsByRange` và `getRequestLogsByRange`.
  - `src/Backend/modules/admin/admin.service.js`:
    - Map `type: u.account.type || 'Basic'` và `updated_at` vào DTO trả về cho Admin Web.
    - Validate ràng buộc `classify` (`Thu`, `Chi`, `Vay/nợ`, `Vay/no`) trong `addCategory` và `updateCategory`.
- **Kiểm thử tự động**:
  - `Test/test_admin_new_schema.js`: Kiểm thử trọn vẹn Dashboard Stats, User Management, Category Management, Audit Log Stats $\rightarrow$ **PASS 100%**.

### 11.18. Đồng Bộ Toàn Diện & Xóa Bỏ Mâu Thuẫn Trong Đặc Tả CSDL New_Database.md (2026-09-01)
- **Rà soát & Chuẩn hóa Nguồn sự thật (`docs/Rule_Project/New_Database.md`)**:
  - **`Category.Classify`**: Đồng bộ 100% giữa Bảng mục 2.6 và Ràng buộc mục 3.2.6 thành `nvarchar(7) Check in (Thu, Chi, Vay/nợ)`.
  - **`Bank_account.Connect_status`**: Chuẩn hóa thành `varchar(12) Check in (Active, Expired, Disconnected) - Default Active`, loại bỏ hoàn toàn mâu thuẫn `Active, Inactive` cũ.
  - **`Bill.Pay_status`**: Chuẩn hóa thành `varchar(7) Check in (Pending, Payed, Overdue) - Default Pending`, xóa bỏ mâu thuẫn gán giá trị boolean `FALSE`.
  - **`Budget`**: Xóa bỏ các cột cũ `PercentSpent` ở phần ràng buộc 3.2.9, đồng bộ chuẩn xác với `Threshold_Warning_Amount`, `Threshold_Warning_Percent` (Check `>= 0 AND <= 100`), `Nexttime_recurrence`.
  - **`Goal.Status_complete`**: Chuẩn hóa `varchar(20) Check in (True, False) - Default 'False'`.
  - **`Transaction`**: Đồng bộ ràng buộc `Status IN (Pending, Confirmed, Rejected, Fail)` và `Provider IN (Manual, BankSync, SMS, ORC, Bill)`.
  - **`RefreshToken`**: Đồng bộ `Expired` và `Status (Boolean Default False)`.
  - **`Wallet`**: Khắc phục lỗi chính tả `IncludeInTotal` và sửa `Id_bank_casso` thành `varchar(36)`.
- **Tập tin Backend cập nhật**:
  - `src/Backend/modules/sync/sync.validation.js` & `src/Backend/modules/admin/admin.service.js`: Hỗ trợ đầy đủ phân loại danh mục `Vay/nợ` và `Vay/no`.
- **Kiểm thử tự động**:
  - Toàn bộ test suite `test_bank_full_flow.js`, `test_admin_new_schema.js`, `test_sync_new_schema.js` đạt **PASS 100%**.

### 11.19. Triển Khai Hoàn Tất Chức Năng AI Phân Loại Giao Dịch (3-Tier Hybrid & Chuẩn RAG) (2026-09-02)
- **Chuẩn hóa Nguồn Sự Thật & Tài Liệu Module AI**:
  - Tạo tài liệu nguồn sự thật [docs/AI/Standard_RAG.md](docs/AI/Standard_RAG.md) định chuẩn 4 giai đoạn RAG (Indexing, Retrieval, Generation, Ragas Evaluation).
  - Hoàn thiện tài liệu đặc tả [docs/AI/Classify.md](docs/AI/Classify.md) và [docs/AI/Data_Casso_Banking/TemplateData.md](docs/AI/Data_Casso_Banking/TemplateData.md) bao phủ toàn bộ 4 kênh đầu vào (Receipt OCR, SMS Banking, Casso BankSync, Nhập tay) và cấu trúc DTO đầu ra.
- **Xây dựng Mã Nguồn Backend Module AI**:
  - `classify.preprocess.js`: Chuẩn hóa văn bản tiếng Việt Unicode NFC (`cleanVietnameseText`), loại bỏ ký tự rác/mã hex giao dịch, hỗ trợ `removeVietnameseTones`.
  - `pipeline/keyword.matcher.js`: Thuật toán so khớp Tầng 1 với `Category.Keyword` của user trong CSDL (Tốc độ $0 - 5ms$, Confidence $\ge 0.95$).
  - `pipeline/nlp.matcher.js`: Thuật toán Tầng 2 tính độ tương đồng từ vựng N-gram / Jaccard Similarity (Tốc độ $5 - 15ms$, chi phí $0$đ) và tạo Top-3 `suggested_categories`.
  - `pipeline/llm.classifier.js`: Tầng 3 Few-Shot LLM Reasoning (Gemini Flash) theo chuẩn Strict Grounding và Context Ordering hình chữ U khi độ tin cậy $< 0.60$.
  - `classify.repository.js`: Truy vấn danh mục người dùng và phương thức `appendCategoryKeyword` phục vụ Self-Learning.
  - `classify.service.js`: Điều phối phân loại đa tầng (`classifySingle`, `classifyBatch`, `recordFeedback`).
  - `classify.controller.js` & `classify.routes.js`: Định tuyến 3 API endpoints `POST /api/ai/classify/single`, `POST /api/ai/classify/batch`, `POST /api/ai/classify/feedback`.
  - `src/Backend/workers/bank.worker.js`: Tích hợp tự động phân loại khi nhận Webhook giao dịch mới từ Casso.
- **Kiểm thử tự động toàn diện**:
  - `Test/test_ai_classify_3tier.js`: Kiểm thử trọn vẹn Preprocessing, Tier 1 Keyword Matcher, Tier 2 NLP Matcher, Batch Mode cho Receipt OCR, và Cơ chế Tự học (Self-Learning Feedback Loop) $\rightarrow$ **PASS 100%**.
  - `Test/test_bank_full_flow.js`: Kiểm thử hồi quy BankSync $\rightarrow$ **PASS 100%**.

### 11.20. Tối Ưu Hóa & Chuẩn Hóa So Khớp Chữ Thường Module AI Phân Loại Giao Dịch (2026-09-03)
- **Chuẩn Hóa So Khớp Không Phân Biệt Hoa/Thường (Case-Insensitive) & Dấu Phẩy Phân Tách**:
  - `src/Backend/modules/ai/features/classify/classify.repository.js`: Tự động tạo sẵn `namecategory_lower` và `keyword_lower` ngay khi query từ CSDL lên; chuẩn hóa cơ chế tự học `appendCategoryKeyword` phân tách và nối lại bằng dấu phẩy `,` không có khoảng trắng (`existingKeywords.join(',')`).
  - `src/Backend/modules/ai/features/classify/pipeline/keyword.matcher.js`: Bổ sung `counterpart_name` (đã lowercased) vào chuỗi tìm kiếm `fullSearchText` và `fullSearchNoTone` để nhận diện giao dịch chuyển khoản ngân hàng Casso (Shopee, Grab, Highlands...); phân tách từ khóa bằng dấu phẩy `,` (`rawKw.split(',')`).
  - `src/Backend/modules/ai/features/classify/pipeline/nlp.matcher.js`: Bổ sung `counterpart_name` vào chuỗi tìm kiếm và thay thế dấu phẩy bằng khoảng trắng (`.replace(/,/g, ' ')`) tránh lỗi dính dấu phẩy khi tokenize từ vựng.
- **Kiểm thử tự động**:
  - `Test/test_ai_classify_3tier.js`: Bổ sung test case 2.5 cho Casso counterpart_name viết HOA lẫn lộn $\rightarrow$ **PASS 100%**.

### 11.21. Triển Khai Logic Unique Category (2 Nhóm Ràng Buộc) Cho Admin-web & Backend (2026-09-03)
- **Đặc tả nghiệp vụ chốt**:
  - **Nhóm 1 (`Idaccount & namecategory`)**: 1 tài khoản không được sở hữu $> 1$ danh mục trùng tên (bất kể `classify`).
  - **Nhóm 2 (`Is_default & namecategory`)**: Không được phép có 2 danh mục hệ thống (`is_default = true`) trùng tên (bất kể `classify`).
  - **Chuẩn so sánh**: So sánh không phân biệt hoa/thường (`.toLowerCase()`), nhưng khi lưu vào CSDL **lưu đúng giá trị gốc ban đầu** người dùng nhập vào.
  - Áp dụng cho cả **Thêm** (`addCategory`) và **Sửa** (`updateCategory` - loại trừ chính nó).
- **Tập tin cập nhật**:
  - `src/Backend/modules/admin/admin.service.js`: Triển khai kiểm tra 2 nhóm unique cho `addCategory` và `updateCategory`, loại bỏ phụ thuộc vào `classify`.
  - `src/Backend/modules/admin/admin.controller.js`: Truyền `req.user.idaccount` vào `updateCategory` và trả đúng mã HTTP status code từ `error.statusCode` (400 thay vì 500).
  - `src/Admin-web/src/pages/categories/CategoryPage.jsx`: Bổ sung pre-validation kiểm tra trùng lặp danh mục hệ thống ngay tại Client-side trước khi submit form; bắt lỗi Backend và hiển thị thông báo rõ ràng.
- **Kiểm thử tự động & Frontend Build**:
  - `Test/test_category_unique_rules.js`: Bộ test 10 kịch bản bao phủ toàn diện 2 nhóm unique, case-insensitive, bảo toàn chữ hoa/thường khi lưu, loại trừ chính nó khi update $\rightarrow$ **PASS 100%**.
  - `Test/test_admin_auth_fixes.js`: Kiểm thử hồi quy Auth Admin-web $\rightarrow$ **PASS 100%**.
  - `Admin-web Build`: `rtk npm run build` tại `src/Admin-web` $\rightarrow$ **Build thành công 100%** (0 lỗi).

### 11.22. Hoàn Thiện Kiến Trúc AI Phân Loại Giao Dịch 2 Cấp Độ (Type & Category) (2026-09-03)
- **Kiến Trúc Phân Loại 2 Cấp Độ (2-Level Classification Pipeline)**:
  - **Cấp 1: Phân Loại Loại Giao Dịch (`Type: 'Transaction'` vs `Type: 'Transfer'`)**:
    - Áp dụng **3 Cơ sở đối soát CSDL thực tế**:
      1. *Cơ sở 1 (Mặt hàng `items`)*: Có mảng danh sách mặt hàng tiêu dùng từ hóa đơn $\rightarrow$ 100% là `Transaction`.
      2. *Cơ sở 2 (Đối soát CSDL User)*: Trùng tên user (`account.User.fullname`) HOẶC trùng STK ví của user (`wallet.bank_account.account_number`) $\rightarrow$ 100% là `Transfer` nội bộ. Người lạ / công ty $\rightarrow$ `Transaction`.
      3. *Cơ sở 3 (Ngữ nghĩa nội dung `note`)*: Nhận diện từ khóa chuyển tiền nội bộ (`"chuyen sang vi"`, `"nap vi"`, `"tiet kiem"`...) $\rightarrow$ `Transfer`.
  - **Cấp 2: Quy Tắc Xử Lý Danh Mục (`Category`)**:
    - Khi là **`Transfer`**: **HOÀN TOÀN BỎ QUA PHÂN LOẠI DANH MỤC**, trả về `category_id: null` (`Idcategory = NULL` trong CSDL), bảo vệ toàn vẹn dòng tiền không bị trừ ảo vào chi phí và tiết kiệm 100% tài nguyên RAG/LLM.
    - Khi là **`Transaction`**: Kích hoạt bộ 3 Tầng phân loại danh mục (Tier 1 Keyword $\rightarrow$ Tier 2 NLP $\rightarrow$ Tier 3 Gemini LLM).
- **Tập Tin Triển Khai**:
  - `src/Backend/modules/ai/features/classify/pipeline/type.detector.js`: Engine nhận diện loại giao dịch dựa trên 3 cơ sở đối soát CSDL.
  - `src/Backend/modules/ai/features/classify/classify.repository.js`: Thêm `getUserProfileAndWallets(idaccount)` lấy profile và ví user.
  - `src/Backend/modules/ai/features/classify/classify.service.js`: Triển khai `classifyTransaction(idaccount, params)` (hợp nhất 2 cấp độ) và `classifyExtractedReceipt(idaccount, extraction)` (tích hợp sẵn sàng cho Receipt OCR).
  - `src/Backend/modules/ai/features/classify/classify.controller.js` & `classify.routes.js`: Định tuyến endpoint mới `POST /api/ai/classify/transaction`.
- **Kiểm Thử Tự Động TDD**:
  - `Test/test_ai_classify_2level.js`: **23/23 tests PASS 100%**.
  - `Test/test_ai_classify_3tier.js`: Kiểm thử hồi quy 3-Tier Classify $\rightarrow$ **PASS 100%**.
  - `Test/test_category_unique_rules.js`: Kiểm thử hồi quy Category Unique $\rightarrow$ **PASS 100%**.

### 11.23. Hoàn Thành Xây Dựng Chức Năng Receipt & Bank Transfer OCR (F013) & Notification Module (2026-09-03)
- **Kiến Trúc & SRP Chuẩn Hóa**:
  - Module OCR đóng vai trò Tầng Thị Giác Máy Tính (Vision & Extraction Layer): Nhận diện hình ảnh chứng từ, bóc tách cấu trúc, tự phục hồi dữ liệu thị giác (Self-Healing), gán nhãn Provider (`'ORC'` | `'BankSync'` | `'SMS'`), trích xuất mã `bank_tran_id` chống trùng, chuyển giao cho Classify phân loại 2 cấp, đóng gói DTO và phát sự kiện Realtime Notification lên Client-app.
  - Xây dựng tích hợp hệ thống Notification: EventBus publish sự kiện `ocr.completed`, Socket.io `emitOcrCompleted` gửi thông báo trực tiếp vào phòng riêng `account_<idaccount>`.
- **Tập Tin Triển Khai**:
  - `src/Backend/modules/ai/features/ocr/pipeline/vision.extractor.js`: Trích xuất đa phương thức bằng Gemini 3.5 Flash Multimodal REST API (`inlineData` Base64) với Structured JSON Output. Hỗ trợ 3 loại chứng từ (`RECEIPT`, `BANK_TRANSFER`, `SMS_BANKING`).
  - `src/Backend/modules/ai/features/ocr/ocr.service.js`: Triển khai Self-Healing (cộng dồn `items` khi thiếu `total_amount`, fallback ngày giờ), bắt lỗi HTTP 422 `OCR_PARSE_FAILED` khi ảnh mờ, gán Provider, điều phối gọi `classifyExtractedReceipt`, đóng gói DTO theo 3 kịch bản chuẩn và phát sự kiện `ocr.completed`.
  - `src/Backend/modules/ai/features/ocr/ocr.controller.js` & `ocr.routes.js`: Định tuyến API `POST /api/ai/ocr/parse`.
  - `src/Backend/api/ai.routes.js`: Mount router `/ocr`.
  - `src/Backend/core/socket.js`: Thêm helper `emitOcrCompleted(idaccount, ocrData)`.
  - `src/Backend/core/event-bus.js`: Tách biệt subscriber client (duplicate) trong Redis pub/sub để chống lỗi subscriber mode, kết hợp EventEmitter nội bộ.
  - `src/Backend/modules/notification/notification.service.js`: Đăng ký listener lắng nghe sự kiện `ocr.completed` và tự động phát thông báo Realtime Socket.io.
- **Kiểm Thử Tự Động TDD**:
  - `Test/test_ai_ocr_full_flow.js`: **18/18 tests PASS 100%** bao phủ đầy đủ 7 nhóm kiểm thử (Hóa đơn mua sắm Provider ORC, Chuyển tiền nội bộ Provider BankSync với category_id = null, Chuyển tiền bên thứ 3 với danh mục gợi ý, SMS Banking Provider SMS, Self-Healing, Bắt lỗi HTTP 422, và Realtime Notification Event).
  - `Test/test_ai_classify_2level.js`: **23/23 tests PASS 100%**.

### 11.24. Hoàn Thành Xây Dựng Bộ Khử Trùng Lặp Dữ Liệu Tại Module AI (AI Deduplication Engine) (2026-09-03)
- **Kiến Trúc & Quy Trình Khử Trùng Lặp (Deduplication / Idempotency)**:
  - Bổ sung tầng kiểm tra khử trùng lặp CSDL ngay tại Module AI, chạy ngay sau khi OCR bóc tách và **TRƯỚC KHI chuyển sang Classify AI**.
  - **Bộ 3 Cấp Độ Quy Tắc Khử Trùng**:
    1. *Quy tắc 1 (Strict Unique Code Matching)*: Khẳng định 100% khi trùng mã duy nhất `bank_tran_id` (`invoice_no` hoặc mã FT ngân hàng/SMS) kết hợp với `provider` và `idaccount`.
    2. *Quy tắc 2 (Fuzzy Invoice Matching)*: Áp dụng khi hóa đơn bán lẻ không in mã số hóa đơn $\rightarrow$ đối soát đồng thời: cùng `Idaccount`, `Provider = 'ORC'`, trùng số tiền thực tế `Amount == total_amount`, cùng ngày phát sinh `DateTransaction` và tên `merchant_name` trong `Note`.
    3. *Quy tắc 3 (Transfer / SMS Matching)*: Đối soát chuyển khoản / SMS khi khuyết mã FT qua số tiền, ngày giao dịch và thông tin đối ứng.
  - **Cơ Chế Bảo Vệ Tài Nguyên Tuyệt Đối**: Khi phát hiện trùng lặp $\rightarrow$ chặn đứng xử lý ngay lập tức, ném mã lỗi HTTP **`409 Conflict`** (`TRANSACTION_ALREADY_EXISTS`) kèm chi tiết `existing_transaction`, phát sự kiện Socket/EventBus `ocr.duplicate`, và **TUYỆT ĐỐI KHÔNG gọi Classify AI** (tiết kiệm 100% token, tài nguyên server và thời gian response).
- **Tập Tin Triển Khai**:
  - `src/Backend/modules/ai/features/dedup/dedup.repository.js`: Truy vấn đối soát CSDL bảng `transaction` (tìm theo `bank_tran_id` hoặc fuzzy invoice/transfer).
  - `src/Backend/modules/ai/features/dedup/dedup.service.js`: Engine thực thi 3 quy tắc khử trùng lặp.
  - `src/Backend/modules/ai/features/ocr/ocr.service.js`: Tích hợp gọi `dedupService.checkDuplicate` trước khi gọi `classifyService`, chặn đứng pipeline và phát sự kiện `ocr.duplicate`.
  - `src/Backend/modules/ai/features/ocr/ocr.controller.js`: Xử lý HTTP status code `409 Conflict` trả về DTO lỗi chuẩn hóa cho Client-app.
  - `src/Backend/core/socket.js`: Thêm helper `emitOcrDuplicate(idaccount, duplicateData)`.
  - `src/Backend/modules/notification/notification.service.js`: Lắng nghe sự kiện `ocr.duplicate` và đẩy socket thông báo tức thì tới Client.
  - `docs/AI/ORC.md`: Cập nhật sơ đồ kiến trúc 1.1, mục 3.4 (Bộ quy tắc khử trùng), mục 4 và mục 5.3 (DTO HTTP 409 Conflict).
- **Kiểm Thử Tự Động TDD**:
  - `Test/test_ai_dedup_flow.js`: **10/10 tests PASS 100%** (Strict Code, Nhận diện mã nhóm `_grp_`, Fuzzy Invoice, Transfer, Chặn đứng HTTP 409, Chứng minh Classify AI không bị gọi, Phát sự kiện Socket Notification).
  - `Test/test_ai_ocr_full_flow.js`: **18/18 tests PASS 100%**.
  - `Test/test_ai_classify_2level.js`: **23/23 tests PASS 100%**.

### 11.25. Hoàn Thiện Quy Trình Toàn Diện Online/Offline, Giải Pháp Unique Constraint & Vòng Đời Dữ Liệu OCR (2026-09-04)
- **Giải Pháp Chống Xung Đột Ràng Buộc Unique CSDL (`_grp_${idx+1}`)**:
  - Ràng buộc `@@unique([provider, bank_tran_id])` trên Supabase PostgreSQL ngăn chặn trùng lặp giao dịch bên thứ ba.
  - Khi lưu theo nhóm danh mục (`option_grouped`), nếu nhiều giao dịch con cùng chung `bank_tran_id = invoice_no` sẽ gây lỗi vi phạm CSDL.
  - Đã triển khai: Backend Classify tự động gán hậu tố phân nhóm `bank_tran_id = ${baseBankTranId}_grp_${idx + 1}` kèm `provider = 'ORC'`, bộ Deduplication đối soát cả mã gốc lẫn tiền tố `${code}_grp_`, bảo đảm tính toàn vẹn 100%.
- **Chuẩn Hóa Quy Trình Đa Nền Tảng (Online vs. Offline)**:
  - *Luồng Online:* Chụp ảnh $\rightarrow$ Backend Gemini LLM Vision $\rightarrow$ Deduplication $\rightarrow$ Classify 2 cấp độ $\rightarrow$ Trả DTO & Realtime Socket $\rightarrow$ Client Review $\rightarrow$ Lưu SQLite $\rightarrow$ Đồng bộ qua `POST /api/sync/push`.
  - *Luồng Offline:* Chụp ảnh $\rightarrow$ On-Device OCR (ML Kit / Tesseract) $\rightarrow$ Local Deduplication SQLite $\rightarrow$ Offline Keyword Matcher SQLite $\rightarrow$ Gom nhóm danh mục $\rightarrow$ Client Review $\rightarrow$ Lưu SQLite $\rightarrow$ Chờ đồng bộ khi có Internet.
- **Xử Lý Chuyển Đổi Mạng Đột Ngột & Vòng Đời Dữ Liệu (Data Lifecycle in Stateless Architecture)**:
  - *Đang Offline có mạng bất ngờ:* Giữ nguyên hoàn tất luồng Offline (State Consistency).
  - *Đang Online mất mạng đột ngột:* Client bắt Timeout/SocketException báo lỗi dừng lại, tuyệt đối không ghi dở dang SQLite, số dư ví an toàn 100%.
  - *Cơ chế In-Memory RAM tại Backend:* Dữ liệu OCR chỉ tồn tại trong RAM của tiến trình, tự động dọn dẹp bởi Garbage Collector khi ngắt kết nối; CSDL Cloud không sinh bản ghi rác.
  - *Không chặn nhầm khi quét lại:* Do lần quét dở dang chưa từng được lưu vào DB, người dùng có mạng trở lại quét lại hóa đơn đó sẽ được bóc tách bình thường.
- **Tài Liệu Cập Nhật Đồng Bộ**:
  - `docs/AI/ORC.md` (Mục 7: Quy trình toàn diện Online/Offline & Vòng đời dữ liệu).
  - `docs/progress/Backend.md` (Mục 8 & 10: Tiến độ Backend OCR, Deduplication, Unique Constraint).
  - `docs/progress/Client-app.md` (Mục 6: Quy trình Client-app 2 luồng Online/Offline, xử lý mạng và an toàn số dư ví).

### 11.26. Kế Hoạch Chuyển Đổi Module Bank Từ Casso Sang SePay Bank Hub (2026-09-05)
- **Bối Cảnh & Lý Do Chuyển Đổi**:
  - Casso cũ yêu cầu người dùng cuối (End-user) phải có tài khoản Casso, gây bất tiện lớn cho người dùng đại chúng của ứng dụng di động.
  - Chuyển sang nền tảng **SePay Bank Hub**: Doanh nghiệp tích hợp chuyên nghiệp, hỗ trợ cơ chế **Hosted Link (In-App WebView)** cho phép người dùng cuối đăng nhập Internet Banking trực tiếp của hơn 20+ ngân hàng Việt Nam mà **hoàn toàn KHÔNG cần tạo tài khoản SePay**.
  - Webhook IPN chuẩn hóa gửi biến động số dư theo thời gian thực (< 2 giây), bảo mật cao qua Webhook API Key và Basic Auth.
- **Quy Tắc Nghiệp Vụ Bất Di Bất Dịch Cho Ví `Banking`**:
  - Ví tạo từ liên kết ngân hàng có `Type = 'Banking'`.
  - **Khóa chỉnh sửa thủ công:** Nghiêm cấm người dùng tự sửa số dư ví (`balance`), đổi tên hoặc đổi loại ví trên cả Client-app và Admin-web. Dropdown chọn ví khi tạo giao dịch thủ công (`Provider = 'Manual'`) sẽ tự động ẩn hoặc vô hiệu hóa ví Banking.
  - **Chỉ biến động qua 3 nguồn dữ liệu:**
    1. `SePay Bank Hub` (tự động đồng bộ qua Webhook IPN $\rightarrow$ Socket.io $\rightarrow$ người dùng duyệt).
    2. `ORC AI` (quét hóa đơn chụp ảnh có chọn ví thanh toán là ví ngân hàng).
    3. `SMS Parser` (đọc tin nhắn biến động số dư ngân hàng).
- **Phân Tách Bộ Tài Liệu Đặc Tả Kỹ Thuật (3 Module)**:
  - `docs/Bank/Backend.md`: Đặc tả chi tiết SePay Client SDK, cấu hình môi trường, xử lý Webhook IPN an toàn, BullMQ Worker, quy tắc ví Banking, checklist Cloud (HTTPS, CORS, Rate Limit).
  - `docs/Bank/Admin-web.md`: Màn hình Quản lý tài khoản ngân hàng liên kết, Giám sát giao dịch BankSync, Giám sát Webhook IPN Logs (kèm cơ chế Retry), Dashboard KPIs & Realtime Socket.io, checklist Cloud (Vercel, HTTPS, RBAC).
  - `docs/Bank/Client-app.md`: Luồng liên kết ngân hàng qua In-App WebView (JavaScript Message Channel / DeepLink), Quy tắc khóa sửa ví Banking trên UI Flutter, Lắng nghe biến động số dư thời gian thực (Socket.io), Màn hình Hộp thư giao dịch chờ duyệt (Bank Inbox UI với gợi ý AI: Confirm/Reject), Xử lý Offline/Reconnect.

### 11.27. Hoàn Thành Triển Khai Nền Móng & Tích Hợp SePay Bank Hub Tại Backend (2026-09-05)
- **Mã Nguồn Backend Đã Triển Khai**:
  - `src/Backend/modules/bank/sepay/sepay.client.js`: SePay Bank Hub Client SDK, tự động quản lý Access Token qua Basic Auth, in-memory token cache (`cachedToken`), hàm `createLinkToken` sinh Hosted Link URL gắn với `customer_id: "account_${idaccount}"`, hàm `getBankAccounts`.
  - `src/Backend/modules/bank/sepay/sepay.webhook.js`: Xác thực Webhook ApiKey Timing-Safe bằng `crypto.timingSafeEqual`, chuẩn hóa (normalize) đa biến thể payload SePay IPN (`gateway`, `amount`, `transfer_type`, `accumulated`, `reference_code`, `account_number`, `content`).
  - `src/Backend/workers/bank.worker.js`: Nâng cấp hàm `processSepayTransaction` xử lý IPN, cập nhật số dư lũy kế `accumulated`, tự động gọi AI Classify 3-Tier gợi ý danh mục chi tiêu, tạo transaction `Pending` với `provider = 'BankSync'`, chống trùng lặp tuyệt đối (Idempotency), phát Socket.io `bank_transaction.incoming` tới User và `admin.bank_transaction_created` tới Admin.
  - `src/Backend/modules/bank/bank.service.js`: Tích hợp `createLinkUrl`, `getAccounts`, `enqueueWebhookJob` (phản hồi SePay Webhook < 500ms).
  - `src/Backend/modules/bank/bank.repository.js`: Hỗ trợ ánh xạ SePay account (`id_casso_account = bank_account_xid`) và tự động khởi sinh ví Banking trong bảng `wallet`.
  - `src/Backend/modules/bank/bank.controller.js`: Bổ sung endpoint `POST /api/bank/link-url` và nâng cấp `handleWebhook`.
  - `src/Backend/api/bank.routes.js`: Định tuyến `router.post('/link-url', authenticate, bankController.createLinkUrl)`.
  - `src/Backend/config/index.js` & `.env.example`: Cập nhật 5 biến cấu hình SePay Bank Hub (`SEPAY_BANKHUB_API_URL`, `SEPAY_CLIENT_ID`, `SEPAY_CLIENT_SECRET`, `SEPAY_COMPANY_XID`, `SEPAY_WEBHOOK_API_KEY`).
  - Dọn dẹp: Đã xóa hoàn toàn thư mục Casso cũ `src/Backend/modules/bank/casso/`.
- **Kiểm Thử Tự Động TDD Khép Kín**:
  - `Test/test_bank_sepay_flow.js`: **9/9 tests PASS 100%** (Token manager, Hosted Link token, ApiKey Timing-Safe check, Payload normalization, Controller routing, Worker IPN processing, Accumulated balance update, Idempotency duplicate check).
  - Regression testing: `Test/test_ai_dedup_flow.js` (10/10 PASS), `Test/test_ai_classify_2level.js` (23/23 PASS).

### 11.28. Chuẩn Hóa Kiến Trúc Module Bank Sang SePay Cá Nhân (my.sepay.vn) — Not Bank Hub (2026-09-07)
- **Bối Cảnh & Quyết Định Chuyển Đổi**:
  - **Lý do không dùng SePay Bank Hub:** Bank Hub là giải pháp B2B Open Banking đòi hỏi pháp nhân Doanh nghiệp (Giấy phép ĐKKD) và hợp đồng thương mại, không phù hợp với dự án cá nhân / Đồ án tốt nghiệp của sinh viên.
  - **Lý do không dùng RPA / Playwright:** Môi trường Cloud Render (Free/Starter 512MB RAM) sẽ bị OOM Crash server khi khởi chạy Chromium, bị Cloudflare/Turnstile chặn, đồng thời OTP ngân hàng chỉ tồn tại 30-60 giây gây đứt gãy luồng tự động.
  - **Giải pháp tối ưu — SePay Cá Nhân (`my.sepay.vn`):**
    1. Chủ hệ thống (Admin/Sinh viên) chỉ cần 1 tài khoản SePay cá nhân miễn phí, liên kết thủ công tài khoản ngân hàng thực tế (MBBank, Vietcombank...), và cấu hình 1 Webhook URL công khai duy nhất trỏ về Backend Render (`https://managementfinance.onrender.com/api/bank/webhook`).
    2. **Zero Credential Risk:** Người dùng cuối trên Client-app **tuyệt đối không nhập mật khẩu Internet Banking hay mã OTP ngân hàng**. Người dùng chỉ khai báo thông tin công khai: Số tài khoản, Tên ngân hàng, Tên chủ thẻ qua endpoint `POST /api/bank/register-account`.
    3. Backend tự động định tuyến biến động số dư: Tra cứu `accountNumber` từ payload SePay gửi về $\rightarrow$ Tìm ra `idaccount` người dùng $\rightarrow$ Cập nhật số dư lũy kế `accumulated` $\rightarrow$ AI gợi ý danh mục $\rightarrow$ Bắn Socket.io thời gian thực tới điện thoại người dùng.
- **Cập Nhật Toàn Bộ Bộ Tài Liệu Đặc Tả (`docs/Bank/`)**:
  - [`docs/Bank/SePay.md`](docs/Bank/SePay.md): Tổng quan toàn bộ cơ chế SePay Cá Nhân, luồng mapping danh tính không cần mật khẩu, cấu trúc JSON payload thực tế dạng `camelCase` (`accountNumber`, `transferAmount`, `transferType: "in"|"out"`, `referenceCode`, `accumulated`), bảng ánh xạ CSDL PostgreSQL, quy tắc bảo toàn số dư ví `Banking`.
  - [`docs/Bank/Backend.md`](docs/Bank/Backend.md): Đặc tả mã nguồn Backend cho SePay Cá Nhân, tối giản biến môi trường (`SEPAY_WEBHOOK_API_KEY`, `SEPAY_API_TOKEN`), xác thực timing-safe, module `sepay.webhook.js` chuẩn hóa payload camelCase, worker `bank.worker.js` mapping user theo STK + chống trùng `@@unique([provider, bank_tran_id])`, hướng dẫn 3 bước kết nối trên Render và `my.sepay.vn`.
  - [`docs/Bank/Admin-web.md`](docs/Bank/Admin-web.md): Màn hình quản lý tài khoản ngân hàng người dùng khai báo, giám sát giao dịch BankSync, nhật ký Webhook IPN Logs (kèm cơ chế Retry), Dashboard KPIs & Realtime Socket.io.
  - [`docs/Bank/Client-app.md`](docs/Bank/Client-app.md): Loại bỏ hoàn toàn WebView và Hosted Link của Bank Hub; thay bằng màn hình `BankRegisterPage` nhập STK + Tên NH + Tên chủ thẻ; quy tắc khóa sửa số dư ví Banking; lắng nghe Socket.io `bank_transaction.incoming` (rung, chuông, banner nổi); màn hình Bank Inbox duyệt giao dịch (Confirm/Reject).
- **Mã Nguồn & Kiểm Thử TDD Khép Kín**:
  - Endpoint `POST /api/bank/register-account` đã tích hợp đầy đủ tại Controller, Service, Repository, Routes.
  - Bộ chuẩn hóa `sepay.webhook.js` hỗ trợ song song cả chuẩn camelCase của SePay Cá Nhân lẫn biến thể snake_case.
  - `Test/test_bank_sepay_flow.js`: Nâng cấp và đạt **11/11 tests PASS 100%**.

### 11.29. Hoàn Tất Toàn Bộ 11 Bản Vá & Hoàn Thiện Hệ Thống Backend Theo Khảo Sát `docs/superpowers/backend/CAN-LAM/` (2026-09-07)
- **1. Bảo Mật Socket.io & Cách Ly Dữ Liệu Người Dùng Tuyệt Đối**:
  - `src/Backend/core/socket.js`: Thêm middleware `io.use()` xác thực JWT handshake token trước khi thiết lập kết nối; tự động đưa socket vào room riêng `account_${idaccount}` (hoặc `admin_room` nếu role Admin).
  - Loại bỏ hoàn toàn sự kiện `join_account` tự khai báo thiếu xác thực.
  - Loại bỏ toàn bộ `io.emit()` broadcast toàn cục rò rỉ dữ liệu (`emitBankTransaction`, `emitOcrCompleted`, `emitOcrDuplicate`), chuyển sang `io.to('account_${idaccount}').emit(...)`.
  - `emitAuditActivity` chỉ gửi vào `admin_room`.
  - Cập nhật Admin-web (`useSocket.js`, `DashboardPage.jsx`) truyền `auth: { token }` khi kết nối Socket.io.
- **2. Vá 3 Lỗ Hổng Cơ Chế `/sync/push`**:
  - `src/Backend/modules/sync/sync.service.js`: Xóa bản ghi không tồn tại trả về `status: 'synced', message: 'Already absent'` (idempotent, không làm tăng error counter).
  - Chuẩn hóa mã lỗi và ánh xạ SQLSTATE (`FOREIGN_KEY_VIOLATION`, `UNIQUE_VIOLATION`, `CONSTRAINT_VIOLATION`, `CATEGORY_NAME_DUPLICATE`, `ACCOUNT_NOT_FOUND`), che giấu hoàn toàn Prisma raw trace khỏi client.
  - `src/Backend/modules/sync/sync.repository.js`: Sửa `upsertBudget` cả nhánh create và update kiểm tra `=== undefined` để giữ nguyên giá trị `time_recurrence = null` cho ngân sách theo ngày cụ thể.
- **3. Phân Quyền Cập Nhật Từ Khóa AI (Self-Learning Feedback Loop)**:
  - `src/Backend/modules/ai/features/classify/classify.repository.js` & `classify.service.js`: Thêm kiểm tra `category.create_by === idaccount` và ném HTTP 403 Forbidden nếu client cố gắn từ khóa vào danh mục mặc định hệ thống (`is_default = true`) hoặc danh mục của người khác.
- **4. Đóng Băng 13 Stable UUIDs Cho Danh Mục Mặc Định**:
  - `src/Backend/prisma/seed.js`: Gán 13 UUID cố định vĩnh viễn vào `DEFAULT_CATEGORIES`, chuyển sang cơ chế `upsert` theo `idcategory`, đảm bảo mọi môi trường dev/staging/production có ID đồng nhất và không sinh bản ghi trùng lặp.
- **5. Thu Hẹp `validClassify`**:
  - `src/Backend/modules/sync/sync.validation.js`: Thu hẹp tập giá trị cho phép về đúng `['Thu', 'Chi', 'Vay/no']`, loại bỏ các giá trị không hợp lệ.
- **6. Sửa Lỗi Logic OCR & Dedup Fuzzy Matching (Rule 3)**:
  - `src/Backend/modules/ai/features/classify/classify.service.js`: Sửa lời gọi `classifyBatch` trong `classifyExtractedReceipt` truyền đúng đối số object `{ items: batchItems, merchant, source: 'OCR' }`.
  - `src/Backend/modules/ai/features/dedup/dedup.repository.js`: Nâng cấp hàm `findFuzzyTransfer` thêm lọc nhà cung cấp `provider: ['BankSync', 'SMS']`, sắp xếp `orderBy: { date_transaction: 'desc' }`, đối soát `counterpartAccount` và `note` để tránh chặn nhầm mã lỗi HTTP 409 giữa các giao dịch cùng số tiền trong ngày.
  - `ocr.controller.js` & `classify.controller.js`: Chặn và loại bỏ các tham số `_mock*` query params khi ứng dụng vận hành trên môi trường Production (`NODE_ENV === 'production'`).
- **7. Migration CSDL PostgreSQL & Ràng Buộc Nâng Cao**:
  - Đã thực thi script SQL migration [`src/Backend/database/)2_can_lam_all_migrations.sql`](src/Backend/database/%292_can_lam_all_migrations.sql):
    - Dọn dẹp an toàn các danh mục mặc định cũ sinh ngẫu nhiên.
    - Tạo 2 Partial Unique Indexes: `uq_category_owner_name` và `uq_category_default_name` (áp dụng khi `Delete_at IS NULL` kèm chuẩn hóa NFC).
    - Tạo Trigger `trg_category_name_cross_default`: Ngăn chặn tạo danh mục cá nhân trùng tên với danh mục mặc định hệ thống.
    - Tạo bảng `category_group_membership` (`Idmembership`, `Idaccount`, `Idcategory`, `Idgroup`, `Update_at`, `Delete_at`) kèm ràng buộc duy nhất `(Idaccount, Idcategory)`.
    - Thêm cột `transaction.Idgoal` foreign key liên kết với `goal.Idgoal`.
    - Nâng cấp ràng buộc `uq_transaction_external` thành `UNIQUE ("Idaccount", "Provider", "Bank_tran_id")` (per-account).
    - Bổ sung các cột `goal.auto_deposit_amount`, `goal.auto_deposit_wallet_id`, `goal.auto_deposit_last_run`, `goal.Priority`.
- **8. Tích Hợp Mô Hình Mới Vào Sync Engine & Prisma**:
  - Cập nhật `src/Backend/prisma/schema.prisma` và tái sinh Prisma Client.
  - Cập nhật `src/Backend/modules/sync/sync.repository.js`: Thêm ánh xạ `categoryGroupMembership`, `transaction.idgoal`, `goal.auto_deposit_*`, `goal.priority`; viết các hàm `upsertCategoryGroupMembership`, `getCategoryGroupMembershipsByAccount`, hỗ trợ Soft Delete cho entity mới.
  - Cập nhật `sync.service.js` và `sync.validation.js` đăng ký đầy đủ entity mới với priority 15.
- **9. Kiểm Thử Toàn Diện & Hồi Quy Đạt Chuẩn 100%**:
  - [`Test/test_can_lam_fixes.js`](Test/test_can_lam_fixes.js): **10/10 tests PASS (100%)**.
  - [`Test/test_category_unique_rules.js`](Test/test_category_unique_rules.js): **PASS 100%**.
  - [`Test/test_sync_new_schema.js`](Test/test_sync_new_schema.js): **PASS 100%**.
  - [`Test/test_bank_sepay_flow.js`](Test/test_bank_sepay_flow.js): **11/11 tests PASS (100%)**.
  - [`Test/test_ai_dedup_flow.js`](Test/test_ai_dedup_flow.js): **10/10 tests PASS (100%)**.

### 11.30. Hoàn Thiện Mô Hình Danh Mục Template & Cloned, Nâng Cấp Admin-Web & Thống Nhất Thương Hiệu FinanceAdmin (2026-09-07)
- **1. Chuyển đổi Mô hình Danh mục Mẫu (Template & Cloned Model)**:
  - **Nguyên lý:** Toàn bộ danh mục mặc định hệ thống (`is_default = true`) đóng vai trò là **Bộ khung mẫu (Template)** chuẩn do Admin quản lý.
  - **Cấp phát cho người dùng:** Khi người dùng đăng ký mới, Client-app gọi API `GET /api/sync/default-categories` để lấy danh sách template, sau đó tự sinh 1 bộ danh mục cá nhân tương ứng (`is_default = false`, `create_by = idaccount`, UUID riêng) lưu vào SQLite cục bộ và đồng bộ lên Backend qua `POST /api/sync/push`. Backend không tự động tạo danh mục cho người dùng.
  - **Cập nhật 2026-11-17 (thay đoạn trên):** Backend tạo bản danh mục riêng cho **mọi** tài khoản lúc tạo tài khoản (đăng ký, quản trị do Admin tạo), cùng giao tác (`modules/account/personal-categories.js`). `/api/sync/pull` không còn trả hàng `is_default = true`; Admin sửa khuôn chỉ áp cho tài khoản tạo sau thay đổi, không phát `sync.completed` tới máy người dùng. Tài khoản cũ bù bằng `scripts/bu_danh_muc_ca_nhan.js`. Xem `docs/progress/Backend.md` mục 30.
  - **Gỡ bỏ trigger kiểm tra chéo (`trg_category_name_cross_default`)**: Người dùng được phép sở hữu danh mục cá nhân trùng tên với danh mục mẫu hệ thống. File migration `src/Backend/database/5_Drop_Cross_Default_Category_Trigger.sql` đã gỡ bỏ trigger và function kiểm tra chéo.
  - **Tái xác lập 2 Partial Unique Indexes chuẩn hóa NFC & case-insensitive**:
    - `uq_category_owner_name`: `UNIQUE ("Create_by", lower(regexp_replace(btrim(normalize("NameCategory", NFC)), '\s+', ' ', 'g')))` WHERE `Is_default = FALSE AND Delete_at IS NULL`.
    - `uq_category_default_name`: `UNIQUE (lower(regexp_replace(btrim(normalize("NameCategory", NFC)), '\s+', ' ', 'g')))` WHERE `Is_default = TRUE AND Delete_at IS NULL`.
- **2. Bảo Vệ Danh Mục Hệ Thống (System Category Protection)**:
  - **Cấm xóa danh mục hệ thống**: `admin.service.deleteCategory` kiểm tra và từ chối ngay với HTTP 400 Bad Request nếu `is_default === true`. Trên giao diện Admin-web, nút Xóa bị vô hiệu hóa kèm tooltip giải thích.
  - **Cấm chuyển đổi danh mục người dùng thành hệ thống**: `admin.service.updateCategory` chặn nâng cấp danh mục thường thành danh mục hệ thống (`is_default = true`). Trên Admin-web modal chỉnh sửa, trường `isDefault` bị vô hiệu hóa khi sửa danh mục người dùng.
  - **Tạo mới độc lập**: Admin có thể tạo mới danh mục hệ thống trùng tên với danh mục người dùng đã có.
  - **Endpoint mới**: `GET /api/sync/default-categories` trả về danh sách template danh mục hệ thống đang hoạt động.
- **3. Nâng Cấp & Chuẩn Hóa Admin-web (FinanceAdmin)**:
  - **Đồng bộ thương hiệu FinanceAdmin**: Thống nhất thương hiệu `FinanceAdmin` trên Sidebar (`Sidebar.jsx`), Trang Quên mật khẩu (`ForgotPasswordPage.jsx`), Tiêu đề HTML (`index.html`) và Trang Đăng nhập (`LoginPage.jsx`).
  - **Tiện ích chuẩn hóa chuỗi (`src/Admin-web/src/utils/string.js`)**: Cung cấp hàm `normalizeCategoryName` (NFC, trim, lowercase, collapse whitespace) cho client-side validation trùng lặp và `normalizeVietnameseUnaccent` hỗ trợ tìm kiếm danh mục tiếng Việt không dấu.
  - **Trang Quản lý danh mục (`CategoryPage.jsx`)**: Tìm kiếm thông minh tiếng Việt (có dấu & không dấu), chặn double-submit, vô hiệu hóa nút xóa danh mục hệ thống, bảo vệ trường Mặc định khi chỉnh sửa.
  - **Hook Socket.io tập trung (`useSocket.js`)**: Quản lý vòng đời kết nối Socket.IO tập trung, truyền `auth: { token }`, tự động gỡ bỏ listener khi unmount (`socket.off`) tránh rò rỉ bộ nhớ tại `DashboardPage.jsx`.
  - **Dọn dẹp mã nguồn**: Loại bỏ các endpoint API chết (`getQueueStatus`, `getSystemConfig`) khỏi `admin.api.js` và xóa thư mục trống `src/Admin-web/src/pages/system`.
- **4. Kiểm thử tự động**:
  - `Test/test_category_template_rules.js`: **8/8 tests PASS (100%)**.
  - `Test/test_can_lam_fixes.js`: **10/10 tests PASS (100%)**.
  - `npm run build` trong `src/Admin-web`: **Thành công 100% (0 errors, 137 modules transformed)**.

### 11.31. Khảo Sát & Xóa Bỏ Bảng Thừa `category_group_membership` Khỏi Toàn Bộ Hệ Thống (2026-09-07)
- **1. Nguyên nhân & Bối cảnh**:
  - Bảng `category_group_membership` phát sinh do sai sót từ phía Client-app đề xuất trước đây nhằm gom nhóm danh mục mặc định.
  - Sau khi PO chốt áp dụng **Mô hình Template & Cloned Model**, mỗi người dùng sở hữu bộ danh mục cá nhân riêng độc lập. Phân cấp nhóm danh mục được gom trực tiếp bằng quan hệ tự tham chiếu `category.idgroup` (`is_group = true`).
  - Do đó bảng trung gian `category_group_membership` hoàn toàn thừa, không có dữ liệu (0 bản ghi) và không còn giá trị sử dụng.
- **2. Các công việc đã thực thi**:
  - **CSDL PostgreSQL / Supabase**: Tạo và thực thi script migration [`src/Backend/database/6_Drop_Category_Group_Membership.sql`](src/Backend/database/6_Drop_Category_Group_Membership.sql) với lệnh `DROP TABLE IF EXISTS "category_group_membership" CASCADE;`.
  - **Prisma Schema**: Gỡ bỏ model `category_group_membership` và các relations liên quan khỏi `account` và `category` trong `src/Backend/prisma/schema.prisma`. Tái sinh Prisma Client thành công (`rtk npx prisma generate`).
  - **Sync Engine**: Gỡ bỏ entity `categoryGroupMembership` / `category_group_membership` khỏi `sync.validation.js` (`VALID_ENTITIES`, `ENTITY_PK_MAP`), `sync.service.js` (`UPSERT_MAP`, `PULL_MAP`, `ENTITY_KEYS`, `ENTITY_PRIORITY`), và `sync.repository.js` (xóa các hàm upsert, query, count và mapping `softDelete`).
  - **Test Suites**: Cập nhật [`Test/test_can_lam_fixes.js`](Test/test_can_lam_fixes.js) loại bỏ Test 5 và cleanup liên quan.
  - **Tài liệu nguồn sự thật**: Cập nhật [`docs/Rule_Project/Rule_project.md`](docs/Rule_Project/Rule_project.md) mục 1.6, đánh dấu Deprecated & Obsolete cho `docs/superpowers/backend/DA-XONG/CATEGORY_GROUP_MEMBERSHIP_SYNC.md` và `docs/superpowers/backend/CAN-LAM/README.md`.
- **3. Kết quả kiểm thử**:
  - `Test/test_can_lam_fixes.js`: **9/9 tests PASS (100%)**.
  - `Test/test_category_template_rules.js`: **8/8 tests PASS (100%)**.
  - `Test/test_sync_new_schema.js`: **PASS 100%** (Tất cả 7 entity cốt lõi sync push/pull/softDelete trơn tru).

### 11.32. Khắc Phục Triệt Để Sai Lệch Múi Giờ Audit Log & Dashboard Admin-Web (2026-09-07)
- **1. Nguyên nhân gốc rễ**:
  - Dữ liệu trong CSDL Supabase PostgreSQL lưu timestamp chuẩn UTC.
  - Khi Backend chạy trên Cloud server (Vercel/Render/Docker), múi giờ hệ thống là UTC (`TZ=UTC`), dẫn đến các hàm `date.getHours()` trả về giờ UTC (07:28 thay vì 14:28 tại Việt Nam GMT+7).
  - Bảng "Hoạt động gần đây" trên Admin-web hiển thị trực tiếp chuỗi server gửi về mà không convert theo giờ địa phương của trình duyệt.
  - Các biểu đồ `getLoginStats` và `getRequestStats` gom bucket theo giờ server UTC và bộ lọc `today` bị lệch 7 tiếng so với ngày sinh hoạt tại Việt Nam.
- **2. Các giải pháp đã triển khai (Defense-in-depth)**:
  - **Backend (`src/Backend/modules/auth/auth.service.js`)**: Viết helper `formatVnTime` sử dụng `Intl.DateTimeFormat` chuẩn múi giờ `Asia/Ho_Chi_Minh` (GMT+7) cho cả API `getRecentActivities` và Socket.io real-time `emitAuditActivity`. Trả về trường `time_req` dạng ISO 8601 UTC string.
  - **Backend (`src/Backend/modules/admin/admin.service.js`)**: Viết helper `getVnTimeParts` để gom bucket 24 giờ và thống kê theo ngày/tháng chuẩn múi giờ Việt Nam. Chuẩn hóa `resolveFilterContext` tính `startDate` và `endDate` cho bộ lọc `'today'` (và custom date) chuẩn theo múi giờ Việt Nam (+7).
  - **Frontend (`src/Admin-web/src/pages/dashboard/DashboardPage.jsx`)**: Thêm helper `formatActivityTime` tự động convert `time_req` sang múi giờ của trình duyệt người dùng (`HH:mm` trong ngày hoặc `HH:mm DD/MM` nếu khác ngày).
- **3. Kết quả kiểm thử**:
  - API `getRecentActivities` trả về đúng giờ Việt Nam (`14:28` thay vì `07:28`).
  - `npm --prefix src/Admin-web run build`: **Thành công 100% (137 modules transformed)**.
  - `Test/test_can_lam_fixes.js`: **9/9 tests PASS (100%)**.

### 11.33. Xác Thực Quy Tắc Nghiệp Vụ: Danh Mục Đã Xóa Mềm Có Thể Tạo Mới Cùng Tên (2026-09-07)
- **1. Yêu cầu nghiệp vụ**: Danh mục đã xóa mềm (`Delete_at IS NOT NULL`) phải được phép tạo mới lại với cùng tên và cùng id người tạo (`Create_by` / `Idaccount`).
- **2. Kết quả kiểm tra hiện trạng**:
  - Hệ thống **đã có sẵn và hoạt động hoàn hảo 100%** trên cả 3 tầng:
    - **PostgreSQL / Supabase**: Partial Unique Index `uq_category_owner_name` có điều kiện lọc `WHERE "Is_default" = FALSE AND "Delete_at" IS NULL`. Bản ghi đã xóa mềm bị loại khỏi cây index nên không gây xung đột khóa duy nhất.
    - **Backend Admin Service**: `addCategory` và `updateCategory` có bộ lọc `delete_at: null`, bỏ qua các danh mục đã xóa mềm khi kiểm tra trùng tên.
    - **Backend Sync Engine**: `upsertCategory` ủy quyền cho PostgreSQL Partial Unique Index xử lý và chấp nhận tạo mới sau khi danh mục cũ đã soft delete.
    - **Client-app (SQLite Drift)**: `categoryDao.getNamesInUse` chỉ lấy các danh mục có `isDeleted = false AND deletedAt IS NULL`, cho phép người dùng tạo lại danh mục trùng tên với danh mục đã xóa mềm.
- **3. Kiểm chứng thực nghiệm**:
  - Đã chạy kiểm thử tự động tại [`Test/test_soft_deleted_category_recreation.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/Test/test_soft_deleted_category_recreation.js):
    - Đang active tạo trùng tên $\rightarrow$ Bị chặn chính xác bởi CSDL (`Unique constraint failed`).
    - Sau khi xóa mềm $\rightarrow$ Tạo mới cùng tên thành công qua Prisma CSDL, qua `adminService.addCategory` và qua `syncRepository.upsertCategory`.

### 11.34. Bổ Sung Bộ Lọc Người Tạo & Từ Khóa Cho Quản Lý Danh Mục Admin-Web (2026-09-07)
- **1. Yêu cầu nghiệp vụ**:
  - Thêm 2 trường lọc trong modal Lọc danh mục: Người tạo (Dropdown chọn người dùng, mặc định 'Tất cả') và Từ khóa (Keyword input text, mặc định rỗng, so khớp chuỗi con).
  - Nâng cấp API tìm kiếm Backend `GET /api/admin/getcategory` hỗ trợ nhận các tham số lọc `created_by`, `keyword`, `is_default`, `classify`.
- **2. Triển khai kỹ thuật**:
  - **Backend**:
    - `src/Backend/modules/admin/admin.repository.js`: Cập nhật `getAllCategories(filters)` áp dụng điều kiện lọc `where` theo `created_by` (hỗ trợ cả idaccount số và username chuỗi), `keyword` (`mode: 'insensitive'`, `contains` - so khớp ký tự chuỗi con), `is_default`, `classify`.
    - `src/Backend/modules/admin/admin.service.js`: Truyền `filters` xuống repository, bổ sung trường `created_by_id: c.create_by` trong kết quả danh mục; bổ sung trường `idaccount: u.account.idaccount` trong `getUsers()` để frontend gán `value` cho dropdown người tạo.
    - `src/Backend/modules/admin/admin.controller.js`: Chuyển tiếp `req.query` vào `adminService.getCategories(req.query)`.
  - **Frontend Admin-web**:
    - `src/Admin-web/src/api/admin.api.js`: Nâng cấp `getCategories: (params) => axiosClient.get('/admin/getcategory', { params })`.
    - `src/Admin-web/src/pages/categories/CategoryPage.jsx`:
      - Gọi `adminApi.getUsers()` lấy danh sách người dùng cho dropdown Người tạo.
      - Mở rộng state `filter` với `createdBy` và `keyword`.
      - Nâng cấp Modal Lọc dạng lưới 2x2 gồm: Mặc định, Loại danh mục, Người tạo, Từ khóa (Keyword).
      - Nút "Đặt lại" và "Áp dụng" kích hoạt lại `fetchCategories(params)`.
      - Nút "Lọc" hiển thị chấm trạng thái (active indicator) khi có bất kỳ bộ lọc nào đang được áp dụng.
- **3. Kiểm chứng & Chất lượng**:
### 11.35. Triển Khai Cơ Chế Lưu Trữ Dữ Liệu Tự Động & Chốt Chặn Bảo Mật CSDL (2026-09-10)
- **1. Yêu cầu & Căn cứ pháp lý:**
  - Tuân thủ Nghị định 13/2023/NĐ-CP (PDPD), Nghị định 53/2022/NĐ-CP (An ninh mạng) và Luật Kế toán 2015.
  - Xây dựng mô hình lai kết hợp PostgreSQL Security Triggers và Backend Schedulers quản lý vòng đời lưu trữ dữ liệu.
- **2. Triển khai kỹ thuật:**
  - **Tầng CSDL (PostgreSQL Engine):**
    - `src/Backend/database/10_Data_Security_And_Retention_Triggers.sql`:
      + Trigger `trg_protect_auditlog` trên bảng `audit_log`: Chặn tuyệt đối `UPDATE` (Bảo đảm tính Append-only) và chặn `DELETE` nếu log chưa đủ 12 tháng (365 ngày) theo Nghị định 53/2022/NĐ-CP.
      + Trigger `trg_protect_transaction` trên bảng `transaction`: Chặn `DELETE` vật lý nếu giao dịch chưa đủ 5 năm theo Luật Kế toán 2015 (bắt buộc dùng Soft Delete `Deleted_at`).
  - **Tầng Backend (Scheduler Service):**
    - `src/Backend/core/scheduler.service.js`:
      + `runDailyOtpPurgeTask()`: Tự động xóa sạch mã `otp_code` tạo quá 24 giờ.
      + `runDailyRefreshTokenPurgeTask()`: Tự động xóa sạch `refreshtoken` hết hạn hoặc bị thu hồi quá 30 ngày.
      + `processFullSoftDelete(idaccount)`: Nâng cấp quy trình khi tài khoản hết 30 ngày ân hạn `PendingDelete`: thực thi ẩn danh hóa triệt để PII (`fullname = 'Người dùng đã xóa'`, `phone = null`, `address = null`, email ẩn danh dạng `deleted_<idaccount>_<random>@anonymized.local`, mật khẩu gán hash vô hiệu), xóa ảnh chứng từ và ghi chú giao dịch riêng tư nhưng bảo toàn số tiền, ví, ngày để giữ sổ cái kế toán 5 năm.
      + `runDailyMaintenanceRoutine()`: Điều phối chạy tự động toàn bộ chu trình bảo trì và thanh lọc vào 00:00:00 UTC+7 mỗi ngày.
- **3. Kiểm thử & Nghiệm thu chất lượng:**
  - `Test/test_data_retention_and_security_rules.js`: **6/6 tests PASS (100%)** qua quy trình TDD chuẩn mực (Red $\rightarrow$ Green).
  - `Test/test_user_soft_delete_and_auth_rules.js`: **4/4 tests PASS (100%)**.
  - `Test/test_admin_new_schema.js`: **PASS 100%**, xác nhận trigger CSDL bảo vệ vững chắc ngay cả trong thao tác dọn dẹp hệ thống.

### 11.36. Hoàn Tất 100% Bản Vá Kỹ Thuật CAN-LAM, Migration 12 & Đồng Bộ Toàn Diện Hệ Thống (2026-09-11)
- **1. Triển khai Migration 12 & Cập nhật Lược đồ CSDL**:
  - `src/Backend/database/12_Can_Lam_Align_Schema_Fixes.sql`:
    - `category`: Bổ sung cột `Color VARCHAR(9)` (mã màu hex đại diện cho danh mục).
    - `transaction`: Bổ sung cột `Idbill VARCHAR(36)` kèm khóa ngoại liên kết `bill(Idbill) ON DELETE SET NULL`.
    - `bill`: Bổ sung cột `Previous_bill_id VARCHAR(36)` (chuỗi hóa đơn định kỳ), `Period_end DATE`, `Auto_pay BOOLEAN DEFAULT FALSE`, `Anchor_day SMALLINT (1..31)`; ràng buộc `chk_bill_pay_status` mở rộng nhận thêm `'Skipped'`.
    - `wallet`: `DROP INDEX IF EXISTS "uq_wallet_saving_active"` (cho phép người dùng tạo nhiều ví tiết kiệm linh hoạt). Bổ sung `uq_wallet_account_name_active` và `uq_wallet_default_active`.
    - `goal`: Giá trị `Priority` chuẩn hóa giữ nguyên `NULL` hoặc số nguyên dương theo quy ước đánh số thưa (CSDL không có ràng buộc CHECK).
    - `budget`: `Threshold_Warning_Percent` cho phép `NULL` (không ép default 0, đã áp Migration 13).
  - Đồng bộ `src/Backend/prisma/schema.prisma` và sinh lại `PrismaClient` bằng `rtk npx prisma generate`.
- **2. Hoàn thiện các bản vá mã nguồn Backend theo 15 tài liệu CAN-LAM**:
  - **Auth & Error Handling**: Mở rộng `ResponseHandler.unauthorized`/`forbidden` trải phẳng `code`, `idaccount`, `reason_inactive` ra cấp gốc JSON; xử lý phân biệt lỗi cấu hình hệ thống (503) và lỗi tài khoản không hợp lệ; `auth.service.js` kiểm tra trạng thái tài khoản khi đăng nhập và refresh token; `getProfile` trả `countdown`.
  - **Realtime Socket.io**: Handshake JWT token xác thực tài khoản và ngắt kết nối ngay khi tài khoản bị vô hiệu/xóa; cách ly phòng `account_${idaccount}`; phát sự kiện ngân hàng duy nhất qua EventBus (`bank_transaction.pending`) tới Socket.io (`emitBankTransaction`), loại bỏ phát lặp 2 lần; phát sự kiện `sync.completed` sau khi đồng bộ dữ liệu.
  - **Sensitive Note Filter (Luhn & Password)**: Áp dụng chuẩn `CARD_SHAPE` kết hợp thuật toán Luhn (`luhnOk`) chỉ lọc số thẻ tín dụng thực sự (13–19 số), chấm dứt bắt nhầm số điện thoại, mã đơn hàng hay chuỗi sinh tự động; lọc mật khẩu tường minh `[:=]`, không bắt nhầm cụm từ đời thường ("mật khẩu wifi") và loại bỏ từ "pin" để bảo vệ ghi chú thường gặp ("Thay pin: 350000").
  - **AI Dedup Fuzzy Match**: Giải mã `decrypt(note)` trước khi so khớp mờ cho `findFuzzyInvoice` và `findFuzzyTransfer`.
  - **Sync Engine**: Triển khai Idempotent Delete (xóa bản ghi không tồn tại trả `synced: 1` thành công); tách biệt `validateBatch` (400) và `validateOperation` (`CONSTRAINT_VIOLATION`); chuẩn hóa loại giao dịch `Expense`, `Income`, `Debt`, `Loan` về `Transaction`; bắt lỗi `22001`, `23502` sang `CONSTRAINT_VIOLATION`; ba mã riêng `BILL_ALREADY_PAID`, `WALLET_NAME_DUPLICATE`, `WALLET_DEFAULT_DUPLICATE` trả mã riêng biệt.
  - **Chuẩn hóa Provider**: Thống nhất `'OCR'` trên toàn bộ codebase (thay thế triệt để `'ORC'`).
- **3. Di chuyển tài liệu hoàn tất**:
  - Toàn bộ tài liệu kỹ thuật hoàn thành từ `docs/superpowers/backend/CAN-LAM/` đã được chuyển sang `docs/superpowers/backend/DA-XONG/`.
  - Cập nhật mục lục `DA-XONG/README.md` và thông báo `CAN-LAM/README.md`.
- **4. Kiểm thử & Nghiệm thu chất lượng (Local Test Suites Trên Máy Dev)**:
  - Các script kiểm thử chạy trên máy dev của backend thông qua thư mục nội bộ `Test/` (được `.gitignore`, không nằm trong git repo dự án):
  - `Test/test_can_lam_fixes.js`: **9/9 tests PASS (100%)** trên môi trường phát triển cục bộ.
  - `Test/test_sensitive_note_filter.js`: **15/15 tests PASS (100%)**.
  - `Test/test_category_unique_rules.js`: **PASS 100%**.
  - `Test/test_data_security_encryption_and_masking.js`: **13/13 tests PASS (100%)**.
  - `Test/test_sync_new_schema.js`: **PASS 100%**.
- **5. Đồng bộ tài liệu nguồn sự thật**:
  - `docs/Rule_Project/New_Database.md`: Đồng bộ toàn diện 39 điểm (ND01-ND39) theo Migration 12, 13 và CSDL thực tế (13 bảng, 171 cột).
  - `docs/Rule_Project/Rule_project.md`: Đồng bộ 13 điểm (RP01-RP13) về quy trình sync, lỗi, xác thực và ràng buộc.
  - `docs/Rule_Project/Data_Security.md`: Ghi nhận giải thuật Luhn và trigger `trg_protect_auditlog`.
  - `docs/progress/Backend.md` & `docs/progress/Client-app.md`: Ghi nhận chi tiết các API, Schema và Socket event mới.

### 11.37. Hoàn Tất Đợt Yêu Cầu Kỹ Thuật Đa Tầng Theo CAN-LAM 20 (CON_LAI_SAU_CBBEEB4.md) (2026-09-12)
- **1. Chốt chặn thanh toán hai lần cho hóa đơn (`chanTraHaiLan` & `BILL_ALREADY_PAID`)**:
  - Tại `src/Backend/modules/sync/sync.repository.js`: Bổ sung kiểm tra `chanTraHaiLan` trước khi `create` và `update` giao dịch. Nếu giao dịch liên kết `idbill` mà hóa đơn đó đã có một giao dịch chi tiêu chưa xóa mềm (`Deleted_at IS NULL`) thì lập tức ném lỗi `BILL_ALREADY_PAID`.
  - Xử lý triệt để bẫy thứ tự trong cùng lô (`dangXoaTrongLo`): Người dùng hoàn tác khoản trả (xóa T1) rồi trả lại (ghi T2) trong cùng 1 đợt push sẽ không bị chặn nhầm.
- **2. Chốt khởi động an toàn cho `BLIND_INDEX_SECRET`**:
  - Tại `src/Backend/utils/crypto.util.js`: Kiểm tra `BLIND_INDEX_SECRET`, ném Exception và dừng server ngay lập tức ở môi trường Production nếu thiếu secret; đưa ra cảnh báo `[SECURITY]` ở môi trường dev.
- **3. Chuẩn hóa mã phản hồi 401 khi Refresh Token bị thu hồi cho tài khoản bị khóa/xóa (Lỗ hổng G36)**:
  - Tại `src/Backend/modules/auth/auth.service.js`: Nhánh `storedToken.status === true` gọi `getAccountValidity` và `accountRejection`. Trả về mã HTTP 401 kèm `code: 'ACCOUNT_DELETED'` hoặc `'ACCOUNT_INACTIVE'`, `idaccount`, `reason_inactive`. Khắc phục triệt để lỗi đăng xuất âm thầm không có hộp thoại báo lý do trên Client-app khi ngoại tuyến.
- **4. Khóa bảo vệ Mock Input (`ALLOW_MOCK_INPUT=true`)**:
  - Tại `ocr.controller.js` và `classify.controller.js`: Bắt buộc kiểm tra `ALLOW_MOCK_INPUT === 'true'` mới nhận dữ liệu mock từ request body. Cập nhật file cấu hình môi trường `.env` và `.env.example`.
- **5. Loại bỏ triệt để ký hiệu 'ORC'**:
  - Loại bỏ provider `'ORC'` khỏi dòng 308 của `sync.repository.js`. Sửa các chú thích JSDoc tại `ocr.service.js` và `dedup.service.js` thành `'OCR'`.
- **6. Cập nhật Sổ Ghi Migration & Cảnh Báo Partial Index**:
  - Cập nhật Sổ ghi Migration 5–13 trong `Rule_project.md` §3.2.
  - Bổ sung cảnh báo nghiêm cấm chạy `prisma migrate dev` / `prisma db push` làm mất mệnh đề `WHERE` của 5 partial unique index.
  - Sửa 8 điểm lệch tài liệu trong `New_Database.md`, `Rule_project.md`, `Backend.md`.
- **7. Kiểm thử & Nghiệm thu (Local Test Suites Trên Máy Dev)**:
  - `Test/test_con_lai_fixes.js`: **PASS 5/5 (100%)** (chặn trả hai lần, bẫy thứ tự `dangXoaTrongLo`, cập nhật cùng giao dịch, `WALLET_NAME_DUPLICATE`, refresh token G36).
  - `Test/test_can_lam_fixes.js`: **PASS 9/9 (100%)** kiểm thử tích hợp hồi quy.
  - `Test/test_admin_category_privacy.js`: **PASS 5/5 (100%)** kiểm thử bảo mật dữ liệu nhạy cảm danh mục người dùng.

### 11.38. Thiết Lập Tài Liệu Chuẩn Triển Khai Cloud & Tự Động Hóa CI/CD (GitHub + Render + Vercel + Supabase + Upstash) (2026-09-12)
- **Tài liệu nguồn sự thật:** [`docs/Deploy/CloudDeploy.md`](docs/Deploy/CloudDeploy.md).
- **Kiến trúc hạ tầng Cloud đa nền tảng:**
  1. **GitHub (SCM & CI/CD Trigger):** Trung tâm quản lý phiên bản, kích hoạt tự động hóa triển khai đồng thời lên Render và Vercel mỗi khi có commit mới vào branch.
  2. **Render (Backend API & WebSocket):** Triển khai `src/Backend`, Root Directory `src/Backend`, Build `npm install`, Start `npm start`, tự động kết nối Supabase và Upstash Redis.
  3. **Vercel (Admin-web Frontend):** Triển khai `src/Admin-web` (React + Vite), cấu hình SPA routing và Reverse Proxy qua `vercel.json`, tự động phân phối trên Edge CDN toàn cầu.
  4. **Supabase (PostgreSQL Cloud):** CSDL quan hệ chính 13 bảng, cung cấp cổng Connection Pooling `6543` và cổng Direct `5432`.
  5. **Upstash (Serverless Redis):** Đảm nhận hàng đợi BullMQ (xử lý nền AI/OCR), Redis Pub/Sub (EventBus), Socket.IO Adapter qua chuỗi TLS `rediss://`.
- **Phân định cơ chế Development vs Production:**
  - Chốt khóa mã hóa AES-256 (`DATA_ENCRYPTION_KEY`) & Blind Index (`BLIND_INDEX_SECRET`): nghiêm ngặt trên production, dừng server ngay nếu thiếu hoặc sai định dạng.
  - Che giấu chi tiết lỗi (Error Obfuscation): ẩn toàn bộ stack trace/lỗi CSDL 500 trên production.
  - Ghi log CSDL Prisma: chỉ log `['error']` trên production; log toàn bộ `['query', 'error', 'warn']` trên development.
  - Cửa hậu Mock Input: khóa 100% trên production, bắt buộc qua AI xử lý thật.
- **Quy định chiến lược của PO (Giai đoạn hiện tại):** Toàn bộ các môi trường (kể cả Render Cloud) thống nhất triển khai theo chế độ `DEVELOPMENT` (`NODE_ENV=development`) để thuận tiện debug, test liên thông và theo dõi log. Chỉ chuyển đổi sang `PRODUCTION` sau khi hoàn thiện toàn bộ dự án và có yêu cầu/phê duyệt bằng văn bản từ PO.

### 11.39. Nghiên Cứu & Thiết Kế Kiến Trúc Edge AI Cân Đối Ngân Sách Trên Mobile App (Client-app) (Cập nhật 2026-09-22)
- **Tài liệu nguồn sự thật:** [`docs/AI/AI_Edge-SLM.md/Client-app.md`](docs/AI/AI_Edge-SLM.md/Client-app.md), [`docs/AI_EDGE_FEATURE.md`](docs/AI_EDGE_FEATURE.md).
- **Mô hình kiến trúc phân tầng:**
  1. **Tầng 1 (Feature Engineering - Hệ chuyên gia thống kê định kỳ & chạy nền):** Biến đổi raw transactions từ SQLite cục bộ (Drift v24) thành các đặc trưng toán học (tỷ trọng chi tiêu, hệ số biến thiên $CV$, regularity, độ dốc xu hướng). Tính toán tại chỗ, không cần bảng cache riêng.
  2. **Tầng 2 (Reasoning & Optimization Engine - Hệ chuyên gia luật cân đối có trọng số):** Tính Essentiality score (học theo hành vi), đo độ co giãn elasticity, tự động phát hiện thâm hụt và chọn nguồn bù từ các donor có độ linh hoạt cao; ràng buộc mục tiêu tiết kiệm.
  3. **Tầng 3 (On-Device Edge AI / SLM - Diễn giải & Hội thoại):** Mô hình ngôn ngữ nhỏ **Gemma 4 E2B** (`gemma-4-E2B-it.litertlm`, 2,41 GB qua `flutter_gemma` + `flutter_gemma_litertlm`) nhận JSON từ Tầng 2 làm grounding context để diễn giải tự nhiên; fallback 2 lớp sang template string khi runtime lỗi hoặc máy không hỗ trợ arm64-v8a.
- **Hệ thống quy tắc nghiệp vụ điều chỉnh theo thực tế thi công (Business Rules A-H):**
  - *Nhóm A (Làm sạch & Nhận diện):* A1 (ngưỡng chi lớn `nguongChiLon` người dùng đặt), A2 (không thêm cột `is_one_time`), A3 (hoàn tiền `type = 'thu'`), A4 (chặn uncategorized), A5 (hoãn sang giai đoạn sau), A6 (chi cố định lấy từ `Bills` và auto-deposit của `Goals`).
  - *Nhóm B (Cảnh báo & Dự phóng):* B1 (cold-start dùng prior nhóm, luật thống kê hoãn tới khi $\ge 6$ tháng dữ liệu), B2 (ngưỡng kép $\ge 10\%$ và $\ge 50.000đ$, thi hành trong `notification_rules.dart`), B3 (khóa chống trùng theo kỳ ngân sách của `AppNotifications`), B4-B5 (dự phóng theo cửa sổ cuộn $\le 90$ ngày mượn `suggestAmount`), B6 (tối đa 1 đề xuất/tuần qua khóa `budgetRebalance:<tuần ISO>`).
  - *Nhóm C (Nguồn bù & Giới hạn):* C1 (essentiality $\ge 0.75 \rightarrow$ Protected cấm cắt), C2 (manual override tối cao), C3 (max cut ratio $25\% \rightarrow 15\%$), C4 (vùng đệm donor $\ge 100.000đ$), C5 (ngưỡng điều chuyển có ý nghĩa), C6 (khi chưa có thống kê, essentiality $= 0.5$ cho mọi danh mục nên xếp hạng quy về dư địa), C7 (xử lý cạn kiệt nguồn bù `insufficient_slack`).
  - *Nhóm D (Mục tiêu & Thu nhập biến động):* D1 (thu nhập theo `thuNhapCua()`, tính tại chỗ theo cửa sổ cuộn ngày linh hoạt `cuaSoNhinLai` `[max(now - 90 ngày, giao dịch đầu tiên), now)` theo `AI_Edge-SLM.md/Client-app.md`), D2 & D4 (hoãn sang giai đoạn sau), D3 (suy từ `Goals` còn hạn; AI không sửa số tiền đích hay hạn mục tiêu), D5 (ràng buộc trần ngân sách tuyệt đối).
  - *Nhóm E (Tương tác & Phản hồi):* E1 (trạng thái pending bắt buộc), E2 (chấp nhận từng phần), E3 (ghi nhận `user_final_change`), E4 (hoãn sang giai đoạn sau), E5 (phân biệt trực quan resolved vs insufficient slack).
  - *Nhóm F (Bảo mật on-device):* F1 (gói số đặc trưng, kế hoạch tái phân bổ và bảng phản hồi không rời khỏi máy; giao dịch thô đồng bộ với backend theo kiến trúc offline-first; căn cứ Nghị định 13/2023/NĐ-CP), F2 (ranh giới mã hóa), F3 (cô lập mạng zero network access cho SLM on-device).
  - *Nhóm G (Định dạng & Làm tròn):* G1 (làm tròn tiền đến bội số 10.000đ), G2 (làm tròn % 1 chữ số thập phân), G3 (luôn hiển thị Data Card số liệu thô song song).
  - *Nhóm H (Hiệu năng mobile):* H1 (chạy trong Dart Background Isolate giữ 60/120 FPS), H2 (quản lý pin & nhiệt độ), H3 (ngưỡng rơi về mẫu câu là RAM $< 4\text{GB}$ hoặc không phải arm64-v8a), H4 (chỉ 1 bảng SQLite cục bộ `ai_rebalancing_feedbacks` kèm cột `categories.ai_co_dinh`).

### 11.40. Quyết Định Đóng Băng & Tạm Dừng Hoàn Toàn Module Bank Do Lý Do Chính Sách (2026-09-21)
- **Bối cảnh & Nguyên nhân:** Xuất phát từ lý do chính sách (các quy định bảo mật thông tin tài khoản ngân hàng, hạn chế về giấy phép kết nối bên thứ 3 và việc đảm bảo an toàn dữ liệu người dùng cá nhân theo Nghị định 13/2023/NĐ-CP), dự án đã ra quyết định **tạm dừng hoàn toàn Module Bank**.
- **Nguyên tắc thực thi:**
  1. **Không xóa bỏ chức năng/code đã có:** Giữ nguyên trạng toàn bộ mã nguồn `src/Backend/modules/bank/`, `src/Backend/workers/bank.worker.js`, các bảng migration CSDL liên quan đến `bank_account`, và tài liệu kỹ thuật đã viết.
  2. **Loại khỏi phạm vi sắp tới:** Trong phạm vi xây dựng và hoàn thiện hệ thống sắp tới, Module Bank sẽ **không còn nằm trong lộ trình triển khai, kiểm thử hay đánh giá nghiệm thu**.
  3. **Tập trung luồng tự động hóa thay thế:** Luồng thu thập và tạo giao dịch tự động của ứng dụng sẽ tập trung tối đa vào **Module OCR (Gemini 3.5 Flash đọc hóa đơn/biên lai chuyển khoản)** và **Cơ chế ghi nhận giao dịch từ SMS / Nhập tay**.

### 11.41. Chuẩn Hóa Thuật Ngữ Edge AI, Kiến Trúc Cloud AI & Bảo Mật Dữ Liệu Phân Tầng (2026-09-22)
- **Thống nhất tên gọi Edge AI:**
  - Đồng bộ thuật ngữ chuẩn ngành **Edge AI** (thay vì "AI Edge") trên toàn bộ hệ thống tài liệu.
  - Làm rõ phân định kỹ thuật: Tầng 1 (Feature engineering) và Tầng 2 (Rule-engine) là **hệ chuyên gia toán học & thống kê tất định**; Tầng 3 (On-device SLM chạy mô hình ngôn ngữ Gemma 4 E2B qua LiteRT-LM) mới là **Edge AI**.
- **Giải quyết Mâu thuẫn ① (Quyền riêng tư dữ liệu tài chính & Server RAG):**
  - Chốt vững cam kết **F1** và tuân thủ tuyệt đối Nghị định 13/2023/NĐ-CP: Toàn bộ dữ liệu tài chính người dùng (`Transaction`, `Wallet`, `Bill`, `Goal`, `Budget`) **TUYỆT ĐỐI KHÔNG index lên Vector DB phía server**.
  - Pipeline RAG phía Backend chỉ áp dụng duy nhất cho **Kiến thức tài chính chung/tĩnh** (mẹo tiết kiệm, quy tắc 50/30/20, thuế TNCN).
  - Khi Trợ lý ảo (Chatbot) cần thông tin tài chính cá nhân của người dùng, hệ thống sử dụng cơ chế **Function-Calling** truy vấn cấu trúc an toàn qua API backend được bọc bởi JWT token xác thực chủ sở hữu (`idaccount`).
- **Giải quyết Mâu thuẫn ② (Kiến trúc Cloud AI & Tầng bảo mật PII cho Classifier Tầng 3):**
  - **Giữ kiến trúc Cloud AI:** Backend đóng vai trò AI Gateway quản lý API Key an toàn tại server; **tuyệt đối không đưa API Key lên Client Mobile**.
  - **Xây dựng tầng lọc PII Masking trước khi gửi Cloud LLM:** Bổ sung hàm tiện ích `maskTransactionDescription` tại [`src/Backend/utils/masking.util.js`](src/Backend/utils/masking.util.js). Trước khi văn bản giao dịch và merchant được chuyển tiếp tới Google Gemini, bộ lọc tự động:
    1. Lọc và loại bỏ số thẻ tín dụng (thuật toán Luhn), mã CVV/CVC, mật khẩu bằng `filterSensitiveNote`.
    2. Che số điện thoại: định dạng `[SĐT]`.
    3. Che số tài khoản ngân hàng: định dạng `[STK]`.
    4. Che địa chỉ email: định dạng `[EMAIL]`.
  - **Thi hành Strict Grounding chống ảo giác danh mục:** Bộ phân loại `llm.classifier.js` kiểm tra nghiêm ngặt kết quả trả về từ LLM; nếu model trả về `category_id` không thuộc danh sách danh mục hợp lệ của người dùng, hệ thống lập tức từ chối (`return null`), ngăn chặn triệt để UUID lạ ghi vào CSDL.

### 11.42. Quyết Định Phân Định Phạm Vi 10 Chức Năng Hệ Sinh Thái AI Giữa Client-App & Backend (2026-09-23)
- **Tài liệu nguồn sự thật:** [`docs/AI/LogicBusinessAI.md`](docs/AI/LogicBusinessAI.md).
- **Quyết định chiến lược của PO:** 
  - Toàn bộ các chức năng không thuần AI (thuật toán, thống kê, hệ chuyên gia, máy học on-device) có tốc độ xử lý nhanh được đưa lên **Client-app (Mobile)** nhằm giảm triệt để độ trễ mạng, chạy offline mượt mà, bảo vệ dữ liệu cá nhân theo cam kết F1 và tối đa hóa trải nghiệm người dùng (UX).
  - Backend đóng vai trò AI Gateway giữ bí mật `GEMINI_API_KEY` (không đưa lên mobile) và chỉ đảm nhận các chức năng thuần AI và gọi Cloud LLM.
- **Bảng phân định phạm vi & trạng thái 10 chức năng AI:**
  1. **Tự động phân loại giao dịch:** Client-app xử lý T1 (Keyword qua `CategorySuggestionEngine`) trên SQLite v27; T2 không đưa lên mobile; Backend giữ tầng sâu nhất (T3 - Gemini Flash reasoning có PII Masking) $\rightarrow$ 🟢 *T1 chạy ở Client-app • T3 có ở Backend, Client chưa gọi*.
  2. **Quét hóa đơn & biên lai (Smart Receipt OCR):** Client-app chưa làm (lộ trình bước 6); Backend đã có `POST /api/ai/ocr/parse` gọi Gemini 3.5 Flash Multimodal $\rightarrow$ ⬜ *Client-app chưa làm*.
  3. **Khử trùng lặp giao dịch (Deduplication Engine):** Client-app xử lý gộp trùng tin biến động số dư đọc trên máy (thông báo app ngân hàng/ví điện tử MB Bank, MoMo, ZaloPay - không đọc SMS) và ảnh biên lai người dùng chủ động chia sẻ (bóc tách ML Kit 100% on-device), nhắc khi sổ đã có khoản cùng số tiền trong ngày; chống quét trùng biên lai đi kèm spec OCR phía Client. Kênh ngân hàng và SMS server vẫn dừng. Backend giữ `dedup.service.js` phục vụ OCR nội bộ $\rightarrow$ 🟢 *Đã hoàn thành (Client-app, 2026-09-30 & 2026-10-02)* • Backend đã có cho OCR.
  4. **Trợ lý tài chính thông minh (AI Financial Copilot / Chatbot):** Backend xây dựng hoàn tất theo `ChatbotAI.md` (Dual-Phase Privacy Shield + On-Demand Function-Calling + Hybrid Static RAG + SSE Stream) và giao diện Admin-web Copilot $\rightarrow$ 🟢 *Đã hoàn thành (Backend + Admin-web)*.
  5. **Dự báo chi tiêu & dòng tiền (Cashflow Forecasting):** Đẩy qua Client-app (`du_bao_dong_tien.dart` 30 ngày) $\rightarrow$ 🟢 *Đã hoàn thành (Client-app)*.
  6. **Gợi ý thiết lập ngân sách thông minh (Smart Budget):** Đẩy qua Client-app (`suggestAmount` cửa sổ $\le 90$ ngày) $\rightarrow$ 🟢 *Đã hoàn thành (Client-app)*.
  7. **Đánh giá sức khỏe tài chính & Đưa ra lời khuyên (Health Score & Insights):** Chốt Lối A (Backend tự tính toán chỉ số FHS thang điểm 100, quy tắc 50/30/20, quỹ khẩn cấp từ PostgreSQL, nhúng thẳng vào Snapshot của Chatbot; API riêng `/snapshot`, `/financial-health` đã gỡ 2026-11-07) $\rightarrow$ 🟢 *Đã hoàn thành (Backend + Admin-web)*.
  8. **Phát hiện chi tiêu bất thường (Spending Anomaly Detection):** Đẩy qua Client-app (ngưỡng `nguongChiLon` & `notification_rules.dart`) $\rightarrow$ 🟢 *Đã hoàn thành (Client-app)*.
  9. **Đề xuất điều chỉnh ngân sách (Budget Rebalancing):** Chức năng mới xây dựng hoàn toàn tại Client-app (hệ chuyên gia Donor C1–C7 trên SQLite v27) $\rightarrow$ 🟢 *Đã hoàn thành (Client-app)*.
  10. **AI Edge (Edge AI / On-Device SLM):** Chạy mô hình Gemma 4 E2B trên thiết bị phục vụ màn Trợ lý AI (offline, 9 tool chỉ đọc trên SQLite v27) $\rightarrow$ 🟢 *Đang chạy tại Client-app*.
- **Nguyên tắc bảo tồn 100% mã nguồn Backend làm cơ sở đối chiếu:**
  - Các chức năng được chuyển giao hoặc đưa lên Client-app (như T1 Keyword Matcher, T2 NLP Matcher, Bộ khử trùng Deduplication Engine `dedup.service.js`...) **HIỆN TẠI VẪN ĐƯỢC GIỮ LẠI NGUYÊN VẸN TRONG BACKEND**, làm cơ sở chuẩn hóa (ground truth baseline) cho đội ngũ Client-app đối soát, kế thừa và xây dựng tiếp.
  - **QUY TẮC CỐT LÕI: TUYỆT ĐỐI KHÔNG TỰ Ý XÓA BỎ BẤT KỲ MÃ NGUỒN HAY TÀI LIỆU NÀO ĐÃ LÀM TẠI BACKEND.**

### 11.43. Triển Khai Hoàn Thiện Chức Năng Chatbot AI (AI Financial Copilot) & Sức Khỏe Tài Chính FHS Tại Backend & Admin-Web (2026-09-26)
- **Tài liệu nguồn sự thật:** [`docs/AI/ChatbotAI.md`](docs/AI/ChatbotAI.md), [`docs/superpowers/plans/2026-09-26-chatbot-ai-backend-admin-implementation.md`](docs/superpowers/plans/2026-09-26-chatbot-ai-backend-admin-implementation.md).
- **1. Triển khai Backend Core (Kiến trúc Zero Database Migration - An toàn tuyệt đối 100% CSDL):**
  - **SDK Gemini:** Cài đặt và tích hợp `@google/generative-ai` (sử dụng model linh hoạt `process.env.GEMINI_MODEL || 'gemini-3.5-flash'`).
  - **Dual-Phase Privacy Shield (`pii.masker.js`):** Tự động phát hiện và che giấu toàn diện thông tin cá nhân PII (số điện thoại `[SĐT]`, số tài khoản ngân hàng `[STK]`, số thẻ thanh toán quốc tế `[SỐ_THẺ]` theo thuật toán Luhn, email `[EMAIL]`). Toàn bộ số liệu tài chính trong Snapshot và Tools trước khi gửi lên Cloud LLM đều được làm mờ (anonymize) và che giấu ghi chú giao dịch.
  - **Snapshot Engine & Đánh giá Sức khỏe Tài chính FHS (`financial.snapshot.service.js`):**
    + Triển khai theo Lối A (Backend tự tính toán từ PostgreSQL hiện có không cần di chuyển dữ liệu).
    + Công thức thu nhập thực tế chuẩn `thuNhapCua`: Tự động loại trừ các giao dịch vay nợ, thu nợ, chuyển ví nội bộ để tránh tính ảo thu nhập.
    + Cơ cấu ngân sách 50/30/20 (Thiết yếu - Linh hoạt - Tích lũy) tính toán trực tiếp từ chi tiêu thực tế.
    + Chỉ số Quỹ khẩn cấp (`emergencyFundMonths`) và Tỷ lệ nợ trên thu nhập (`debtToIncomeRatio` tính từ chi trả nợ trên thu nhập thực tế trong cửa sổ nhìn lại).
    + Chấm điểm FHS tổng thể thang điểm 100 và phân hạng (Tốt, Cần cải thiện, Nguy cơ).
  - **On-Demand Tools Executor (`financial.tools.js` & `tools.executor.js`):**
    + 4 công cụ đào sâu theo chuẩn Function Calling: `get_category_transactions`, `compare_spending_periods`, `get_bill_details`, `get_goal_simulation`.
    + 100% câu truy vấn Prisma được scoped nghiêm ngặt theo `idaccount` từ JWT token xác thực (chống rò rỉ chéo dữ liệu đa người dùng).
  - **Hybrid Static RAG (`hybrid.search.js` & `rag/data/`):**
    + Nạp 3 bộ cẩm nang tài chính tĩnh: `thue_tncn_2026.json` (biểu thuế lũy tiến từng phần Luật Thuế TNCN mới 2026), `quy_tac_50_30_20.json` (hoạch định ngân sách Elizabeth Warren), `quan_ly_no_an_toan.json` (phương pháp Tuyết lăn Snowball & Tuyết lở Avalanche).
    + Thuật toán Phrase Matching + RRF chấm điểm từ khóa, chỉ nạp tri thức liên quan trực tiếp vào ngữ cảnh gợi ý, loại bỏ tạp âm.
  - **Trình Điều Phối Hội Thoại & Luồng SSE Streaming (`chatbot.service.js`, `chatbot.controller.js`):**
    + Hỗ trợ giao thức `text/event-stream` truyền tải thời gian thực các sự kiện: `event: meta` (FHS, trích dẫn RAG), `event: delta` (từng đoạn văn bản sinh ra), `event: done` và `event: error`.
    + Vòng lặp Function Calling linh hoạt (tự động phát hiện khi Gemini yêu cầu gọi tool và gửi lại tool output để suy luận tiếp).
    + Cơ chế Graceful Fallback (`_streamFallbackResponse`): Phân tích số liệu tài chính cục bộ tự động khi đường truyền Gemini API gặp sự cố hoặc hết hạn mức, người dùng luôn nhận được câu trả lời tài chính thực tế.
    + Bắt gọn sự kiện ngắt kết nối `req.on('close')` để hủy tác vụ Gemini tức thì, tiết kiệm tài nguyên.
  - **Định tuyến & Giới hạn tải (`chatbot.routes.js`):**
    + Gắn tại `/api/ai/chatbot` với 3 endpoint: `POST /chat/stream` (SSE streaming + Redis Token-Bucket Limiter), `POST /chat` (JSON fallback), và `POST /reset` (Làm mới phiên hội thoại). `GET /snapshot` (alias `/financial-health`) đã gỡ 2026-11-07; snapshot FHS vẫn tính nội bộ (lưu đệm Redis 120s) để đưa vào ngữ cảnh.
- **2. Triển khai Frontend Admin-web (Trợ lý Copilot AI & Kiểm thử trực quan):**
  - **API Client SSE Stream (`src/Admin-web/src/api/chatbot.api.js`):** Sử dụng `ReadableStream.getReader()` và `TextDecoder` đọc và bóc tách các event `meta`, `delta`, `done` mượt mà.
  - **Giao diện người dùng Copilot (`src/Admin-web/src/pages/ai/`):**
    + `FinancialHealthCard.jsx`: Thẻ trực quan hóa điểm FHS thang 100, thanh 3 màu phân bổ 50/30/20, số tháng quỹ khẩn cấp và tỷ lệ nợ.
    + `ChatMessageBubble.jsx`: Hiển thị tin nhắn Markdown đẹp mắt, avatar phân định, hiệu ứng typing stream và khối trích dẫn nguồn căn cứ pháp lý/cẩm nang RAG.
    + `PromptSuggestionChips.jsx`: 4 chip câu hỏi mẫu thông minh theo nghiệp vụ tài chính.
    + `AICopilotPage.jsx`: Màn hình Chatbot Copilot hoàn chỉnh kèm bảng Metadata Inspector hỗ trợ Admin/Tester kiểm tra chi tiết raw snapshot, RAG matching và log hệ thống.
  - **Routing & Navigation:** Thêm route `/ai-copilot` và icon `smart_toy` ("Trợ lý AI Copilot") trên thanh điều hướng chính (`Sidebar.jsx`).
- **3. Kiểm thử tự động (TDD Suite):**
  - Bộ kiểm thử Backend tại `src/Backend/tests/`: **19/19 tests PASS 100%** (`financial.snapshot.test.js`, `chatbot.tools.test.js`, `chatbot.rag.test.js`, `chatbot.api.test.js`).
  - Frontend Admin-web Build: `rtk npm run build` **thành công 100% (0 errors, 142 modules transformed)**.

### 11.44. Chuẩn Hóa Toàn Diện Múi Giờ Việt Nam (Asia/Ho_Chi_Minh — GMT+7) Toàn Hệ Thống Backend & Admin-web (2026-09-26)
- **1. Yêu cầu & Bối cảnh phát sinh:**
  - Loại bỏ hoàn toàn sự phụ thuộc vào múi giờ UTC của hạ tầng máy chủ Cloud (Render, Linux, Docker) và múi giờ cục bộ của trình duyệt người quản trị.
  - Khắc phục triệt để lỗi biểu đồ Dashboard hiển thị lệch 7 tiếng (~10:00 thay vì 17:47) và bảo đảm toàn bộ chu trình lập lịch, reset đếm ngược 30 ngày, thanh lọc dữ liệu định kỳ, bộ lọc báo cáo hoạt động chính xác 100% theo ngày lịch Việt Nam.
- **2. Triển khai Kỹ thuật Backend:**
  - `src/Backend/index.js` & `.env.example`: Thiết lập `process.env.TZ = process.env.TZ || 'Asia/Ho_Chi_Minh'` tại dòng đầu tiên và bổ sung `TZ=Asia/Ho_Chi_Minh` vào biến môi trường mẫu.
  - `src/Backend/core/scheduler.service.js`:
    + Viết lại `getMsUntilNextMidnightVietnam()` bằng `Intl.DateTimeFormat` múi giờ `Asia/Ho_Chi_Minh` để tính toán khoảng cách ms đến mốc 00:00:00 ngày tiếp theo tại Việt Nam, độc lập với múi giờ vật lý của máy chủ.
    + Chu trình bảo trì hàng ngày (`runDailyMaintenanceRoutine`): Kích hoạt đúng 00:00:00 giờ Việt Nam để thực thi giảm đếm ngược 30 ngày tài khoản chờ xóa (`runDailyCountdownTask`), kích hoạt xóa mềm & ẩn danh hóa PII khi về 0 (`processFullSoftDelete`), thanh lọc mã OTP quá 24h (`runDailyOtpPurgeTask`), thanh lọc Refresh Token hết hạn/thu hồi quá 30 ngày (`runDailyRefreshTokenPurgeTask`).
  - `src/Backend/modules/admin/admin.service.js`:
    + Hàm `getVnTimeParts`: Bóc tách ngày giờ chuẩn Việt Nam bằng `Intl.DateTimeFormat`.
    + Toàn bộ gom nhóm biểu đồ đăng nhập (`getLoginStats`), lưu lượng request (`getRequestStats`) dùng `getVnTimeParts(log.time_req)` để phân bổ vào đúng bucket giờ/ngày/tháng.
    + Toàn bộ bộ lọc `resolveFilterContext` (`today`, `7days`, `1month`, `1year`, `customDate`, `customMonth`, `customYear`) tạo mốc ISO tường minh kèm offset `+07:00`.
  - Kiểm thử hồi quy (`src/Backend/tests/unit/admin.stats.timezone.test.js`): Giả lập môi trường `TZ=UTC` kiểm chứng log 17:47 GMT+7 (10:47 UTC) rơi chính xác vào bucket 17:00 và phân bổ ngày chính xác 100%. Bộ kiểm thử Backend đạt **22/22 tests PASS (100%)**.
- **3. Triển khai Kỹ thuật Admin-web (Frontend):**
  - `src/Admin-web/src/utils/format.js`: Tích hợp plugin `utc` và `timezone` cho thư viện `dayjs`, thiết lập mặc định `dayjs.tz.setDefault('Asia/Ho_Chi_Minh')`. Cập nhật `formatDate`, `formatDateTime`, `formatRelativeTime` luôn định dạng theo giờ Việt Nam.
  - `src/Admin-web/src/pages/dashboard/DashboardPage.jsx`:
    + Hàm `getVnDateParts` và `formatActivityTime`: Định dạng sự kiện và so sánh `isToday` theo giờ Việt Nam.
    + Khởi tạo state toàn cục (`customFilter`, `viewYear`, `viewMonth`, `isFutureDate`, `isFutureMonth`, `isFutureYear`) bám sát ngày lịch hiện tại tại Việt Nam.
    + Real-time Socket `audit_activity`: Tìm đúng bucket giờ Việt Nam `hourKey` để cộng dồn lưu lượng thời gian thực.
  - `src/Admin-web/src/components/common/UserDetailModal.jsx` & `AICopilotPage.jsx`: Hiển thị ngày tạo, ngày xóa và timestamp tin nhắn theo múi giờ `Asia/Ho_Chi_Minh`.
  - Frontend Build: `rtk npm run build` thành công **100% (0 errors)**.

### 11.45. Khử Lệch & Chuẩn Hóa Hoàn Toàn Chatbot AI Theo Rà Soát Client-app (2026-09-27)
- **1. Thống nhất Mô Hình AI:** Chuyển đổi và đồng bộ mô hình AI Chatbot trên toàn bộ mã nguồn (`chatbot.service.js`, `AICopilotPage.jsx`) và tài liệu kiến trúc sang `gemini-3.8-flash` (đọc linh hoạt qua `process.env.GEMINI_MODEL`), loại bỏ triệt để nhầm lẫn giữa Gemini 2.0 / 2.5.
- **2. Tính Toán Nợ Thực Tế:** Xóa bỏ hoàn toàn hằng số nợ giả lập `debtToIncomeRatio: 0.1` và cờ giả định `hasHighInterestDebt: false`. Hàm `calculateDebtToIncomeRatio` tính toán chính xác từ các giao dịch chi trả nợ, vay, lãi suất thực tế trong CSDL chia cho tổng thu nhập.
- **3. Cam Kết Sơ Đồ PII & Ngữ Cảnh Tên Người Dùng:** Điều chỉnh ô sơ đồ trong `ChatbotAI.md` phản ánh đúng thuật toán (bảo tồn số tiền giao dịch chính xác, không tự ý làm tròn số hay khử tên người khác không trong context). Bổ sung truy vấn `fullname` từ `prisma.user` theo `idaccount` và nạp vào `maskPII(text, { userName })` cùng `toolsExecutor.executeTool` để che mờ `[TÊN_NGƯỜI_DÙNG]`.
- **4. Đồng Bộ Endpoint:** Cập nhật tài liệu khớp thực tế 4 endpoint của chatbot (`POST /chat/stream`, `GET /snapshot`, `POST /chat`, `POST /reset`).
- **5. Chuẩn Hóa Luồng Fallback & Done Event:** Bổ sung cấu trúc `event: done` trong `ChatbotAI_Moblie.md` cho cả nhánh thành công và nhánh Fallback mang cờ `fallback: true` kèm lý do minh bạch; hướng dẫn Client không lưu tin nhắn lỗi hệ thống vào `LocalChatMessages`.
- **6. Loại Bỏ Số Liệu Giả Lập Trong Snapshot:** Xóa bỏ snapshot giả lập `healthScore: 65`, 50/30/20 và 1.5 tháng quỹ khẩn cấp trong khối catch của `generateSnapshot`. Khi lỗi CSDL, trả về `null` minh bạch; tầng controller trả về HTTP 503 Service Unavailable.
- **7. Tinh Chỉnh Thuật Toán Snapshot:**
  - Lọc ngân sách còn hiệu lực tại thời điểm snapshot (`start <= now` và `end IS NULL OR end >= now`), khử trùng lặp cảnh báo (mỗi danh mục tối đa 1 cảnh báo).
  - Bổ sung từ khóa danh mục thiết yếu (`di chuyển`, `giao thông`, `xăng`, `giáo dục`) và nghĩa vụ nợ (`vay`, `nợ`, `đi vay`, `cho vay`). Mọi danh mục còn lại mặc định xếp vào `wantsAmount` (thay vì bị loại bỏ làm hụt 78% chi tiêu).
- **8. Nghiệm thu:** Vượt qua 100% các câu lệnh kiểm tra nghiêm ngặt (6 lệnh `grep` ra 0 dòng sai lệch, 39/39 unit tests PASS 100%, Admin-web build thành công 100%). Chuyển tài liệu `CHATBOT_AI_CON_LECH_SAU_8BBDD97.md` sang `DA-XONG/`.

### 11.46. Dọn Dẹp Thư Mục Tồn Dư & Đồng Bộ Hóa Chuẩn Mô Hình AI Cho Classify & OCR (2026-09-28)
- **1. Dọn dẹp cấu trúc thư mục:** Xóa bỏ hoàn toàn 4 thư mục rỗng tàn dư của giai đoạn đầu (`advice`, `behavior`, `budget`, `forecast` trong `src/Backend/modules/ai/features/`), phản ánh chuẩn xác hiện trạng cây thư mục chỉ chứa 4 module AI cốt lõi: `classify`, `ocr`, `dedup`, `chatbot`.
- **2. Đồng bộ mô hình Google Gemini 3.8 Flash:**
  - Đồng bộ REST URL trong `llm.classifier.js` (Phân loại giao dịch Tầng 3) và `vision.extractor.js` (Bóc tách hóa đơn OCR) sang đọc linh hoạt từ `process.env.GEMINI_MODEL || 'gemini-3.8-flash'`.
  - Cập nhật tài liệu kỹ thuật [`docs/AI/LogicBusinessAI.md`](docs/AI/LogicBusinessAI.md) và [`docs/AI/ORC.md`](docs/AI/ORC.md) khớp chuẩn mô hình.
- **3. Thanh lọc cấu hình tàn dư OpenAI:**
  - Trong `src/Backend/modules/ai/config.js`: Thay `defaultProvider: 'openai'` thành `gemini`, gán model mặc định `gemini-3.8-flash`, dọn dẹp các token key cũ của advice/budget.
  - Trong `llm.classifier.js`: Bỏ trường `this.openaiApiKey` và các chú thích thừa.
- **4. Bảo toàn ranh giới Client-app:** Giữ nguyên 100% mã nguồn `src/Client-app/` và đảm bảo toàn vẹn các API contract.

### 11.47. Triển Khai Hoàn Thiện Module Notification Toàn Diện (Backend & Admin-web) (2026-09-29)
- **1. Tầng Lưu Trữ & Bộ Đệm (Notification Store):**
  - Triển khai `src/Backend/modules/notification/notification.store.js` hỗ trợ song song Redis List (`notifications:account:{idaccount}`, `notifications:admin`) và In-Memory fallback khi không có Redis.
  - Tự động cắt tỉa giới hạn 50 thông báo gần nhất cho mỗi tài khoản và Admin, thời gian sống (TTL) 30 ngày. Không can thiệp schema PostgreSQL và không đụng vào SQLite của Client-app.
- **2. Tầng Realtime & EventBus (Socket.io + Service):**
  - Mở rộng `src/Backend/core/socket.js` với `emitAdminNotification` (gửi tới room `admin_room`) và `emitSystemBroadcast` (gửi toàn bộ client kết nối).
  - Hoàn thiện `src/Backend/modules/notification/notification.service.js` tự động lưu Store và phát Socket.io khi tiếp nhận các sự kiện: `ocr.completed`, `ocr.duplicate`, `bank_transaction.pending`, `sync.completed`, `system.overload`, `security.alert`, `account.countdown`.
  - Cung cấp các method `broadcast`, `sendDirectNotification`, `sendAdminAlert`.
- **3. Tầng Giao Diện Lập Trình (REST API & Validation):**
  - `src/Backend/modules/notification/notification.validation.js`: Validate tham số phân trang (`page`, `limit`) và nội dung broadcast (`title`, `message`, `level`).
  - `src/Backend/modules/notification/notification.controller.js`: Xử lý 7 endpoints chuẩn hóa với `ResponseHandler`.
  - `src/Backend/api/notification.routes.js`:
    - `GET /api/notifications`: Xem danh sách thông báo (phân trang, lọc chưa đọc).
    - `GET /api/notifications/unread-count`: Đếm thông báo chưa đọc.
    - `PATCH /api/notifications/:id/read`: Đánh dấu 1 thông báo đã đọc.
    - `POST /api/notifications/read-all`: Đánh dấu tất cả thông báo đã đọc.
    - `GET /api/notifications/admin`: Admin xem danh sách cảnh báo hệ thống.
    - `PATCH /api/notifications/admin/:id/read`: Admin đánh dấu cảnh báo đã đọc.
    - `POST /api/notifications/broadcast`: Admin phát thông báo tới toàn hệ thống.
- **4. Tầng Xử Lý Tác Vụ Nền (BullMQ Worker):**
  - `src/Backend/modules/notification/notification.jobs.js`: Helper đưa job `send-email` và `send-socket` vào queue `send-notification`.
  - `src/Backend/workers/notification.worker.js`: Worker xử lý gửi email cảnh báo bảo mật bất đồng bộ qua `emailService.sendSecurityAlert`.
  - Tích hợp nạp worker trong `src/Backend/index.js` khi Redis khả dụng.
- **5. Frontend Admin-web Header Integration:**
  - `src/Admin-web/src/api/notification.api.js`: Gọi API cảnh báo admin và broadcast.
  - `src/Admin-web/src/components/layout/Header.jsx`: Nâng cấp chuông thông báo hiển thị badge đếm số cảnh báo chưa đọc thời gian thực qua Socket.io `admin.notification`, dropdown hiển thị danh sách cảnh báo phân cấp màu sắc (CRITICAL, WARNING, INFO) và đánh dấu đã đọc.
  - Admin-web build: `rtk npm run build` thành công **100% (0 errors)**.
- **6. Kiểm Thử Khép Kín (TDD 100% PASS):**
  - Toàn bộ 4 test suites mới (`notification.store.test.js`, `notification.service.test.js`, `notification.controller.test.js`, `notification.worker.test.js`) đạt 100% pass.
  - Toàn bộ hệ thống Backend đạt **87/87 tests PASS 100% (25 test suites)**.

### 11.48. Nâng Cấp Hệ Thống Bảo Trì & Phát Thông Báo (Maintenance & Notification Hub) (2026-10-02)
- **1. Phân Định Chế Độ Bảo Trì Kỹ Thuật (Im Lặng) vs. Bảo Trì Khẩn Cấp (Emergency Auto-Broadcast):**
  - Bổ sung cờ `isEmergency` vào `MaintenanceManager` và `maintenance.middleware.js`:
    + *Bảo trì kỹ thuật (im lặng):* Chặn lưu lượng Client-app với HTTP 503 `MAINTENANCE_MODE`, giữ Admin thông luồng, **hoàn toàn không phát thông báo cảnh báo** tới người dùng.
    + *Bảo trì khẩn cấp (Emergency Checkbox):* Chặn lưu lượng Client-app, đồng thời **tự động phát thông báo khẩn cấp (CRITICAL)** dạng broadcast qua Socket.io tới toàn bộ Client-app và người dùng online.
- **2. Quy Tắc Ghi Đè Khẩn Cấp Tự Động Hủy Lịch Bảo Trì Đã Hẹn (PO Policy):**
  - Khi có lịch bảo trì đã hẹn trước trong tương lai, nhưng xảy ra sự cố và Admin kích hoạt *Bảo trì khẩn cấp*, hệ thống lập tức **tự động hủy timer và xóa sạch lịch hẹn trước đó** (`scheduled = null`), ưu tiên 100% cho xử lý sự cố. Admin sẽ tự cài đặt lại lịch mới sau khi sự cố khắc phục.
- **3. Tính Năng Lên Lịch Thời Điểm Bảo Trì (Scheduled Maintenance):**
  - Cho phép Admin chọn mốc thời gian bảo trì (Datetime-local theo giờ Việt Nam GMT+7).
  - Tự động kích hoạt bảo trì đúng thời điểm đã hẹn kèm thông báo sự kiện nếu có chọn chế độ khẩn cấp.
  - Cung cấp API và nút bấm hủy lịch bảo trì chủ động (`DELETE /api/admin/system/maintenance/schedule`).
- **4. Nâng Cấp Giao Diện Admin-Web:**
  - `Sidebar.jsx`: Đổi tên mục menu `Phát Thông Báo` thành `Bảo trì & Thông báo` (`/broadcast`).
  - `BroadcastPage.jsx`: Tái cấu trúc thành trung tâm điều hành 2 tab hiện đại:
    + Tab 1: *Điều Hành Bảo Trì* (Banner trạng thái toàn cục, Khối kích hoạt tức thì + Checkbox Khẩn cấp, Khối Lên lịch bảo trì + Card lịch hẹn + Hủy lịch + Ghi chú quy tắc).
    + Tab 2: *Phát Thông Báo Hệ Thống* (Form phát sóng thủ công đa cấp độ INFO / WARNING / CRITICAL, Live Preview).
  - `ServerHealthPanel.jsx`: Đồng bộ nhận diện trạng thái bảo trì thường vs khẩn cấp và hiển thị thông tin lịch hẹn kèm liên kết điều hướng sang Hub bảo trì.
### 11.49. Triển Khai Hệ Thống Máy Học AIOps Sentinel — Tự Động Học Baseline & Phát Hiện Xâm Nhập / Sự Cố Thời Gian Thực (2026-10-03)
- **1. Kiến Trúc Máy Học Lai 2 Tầng (Hybrid 2-Tier AI Engine):**
  - Chạy ngầm trực tiếp trong tiến trình Node.js (In-process Online Learning), siêu nhẹ ($< 15\text{MB}$ RAM, $< 1\%$ CPU), không làm chậm Event Loop.
  - **Tier 1 — Dynamic Hourly Baseline (EWMA & IQR):** Tự động học đường chuẩn hệ thống theo 24 giờ múi giờ Việt Nam (`Asia/Ho_Chi_Minh` GMT+7) với hệ số suy giảm $\alpha = 0.15$.
  - **Tier 2 — Multivariate Threat Scorer:** Tương quan chéo đa chỉ số, phân loại chính xác các hình thái tấn công và sự cố phần cứng:
    + *Dò vét mật khẩu (Brute-Force Auth):* `failedLogins >= 5` trong 10 giây.
    + *Tái sử dụng Token đã thu hồi (Token Hijacking / Replay Attack):* `tokenReuseAttacks >= 1`.
    + *Rà quét lỗ hổng SQLi / Path Traversal (Malicious Request Probes):* `malformedRequests >= 3`.
    + *Tấn công từ chối dịch vụ (DDoS Flood) vs. Lưu lượng tự nhiên (Organic Peak):* Tự động phân loại dựa trên tỷ lệ lỗi 4xx/5xx, số lượng IP duy nhất và payload độc hại. Nếu tăng trưởng tự nhiên lành mạnh, Threat Score duy trì an toàn ($< 50$).
    + *Nghẽn Event Loop & Rò rỉ bộ nhớ (Memory Leak):* `eventLoopLagMs >= 120ms` hoặc `ramPercent >= 90%`.
  - **Cơ chế Anti-Poisoning:** Chỉ cập nhật đường chuẩn khi Threat Score $< 70$, ngăn chặn kẻ tấn công thao túng hoặc làm sai lệch mô hình máy học.
- **2. Tầng Thu Thập & Chuẩn Hóa Chỉ Số (Feature Collector):**
  - `src/Backend/modules/aiops/feature.collector.js`: Chu kỳ trích xuất sliding window 10 giây.
  - Thu thập 12 chỉ số động: `requestsPerMin`, `errorRate4xx`, `errorRate5xx`, `failedLogins`, `tokenReuseAttacks`, `malformedRequests`, `eventLoopLagMs`, `cpuPercent`, `ramPercent`, `dbPoolActive`, `loadSheddingCount`, `distinctIpsCount`.
  - **Tuân thủ Data Security & Pháp luật:** 100% Zero PII. Địa chỉ IP được băm HMAC-SHA256 64 ký tự bằng khóa `BLIND_INDEX_SECRET` (`ipLookupHash`, từ G4.1a 2026-11-13; trước đó SHA-256 muối cố định cắt 16 ký tự), không lưu IP thô trong memory hoặc log.
- **3. Tầng Điều Phối & Báo Động Realtime (AIOps Service & APIs):**
  - `src/Backend/modules/aiops/aiops.service.js`: Duy trì bộ đệm trượt 60 mẫu gần nhất (10 phút) phục vụ trực quan hóa dữ liệu.
  - Tự động phát sự kiện Socket.io `admin.security_alert` vào room `admin_room` khi Threat Score $\ge 70$.
  - Tự động kích hoạt cơ chế gửi email khẩn cấp tới quản trị viên khi Threat Score $\ge 85$ (mức độ CRITICAL).
  - Tích hợp Express Middleware thu thập request metrics trong `app.js` và khởi động sampler trong `index.js`.
  - Cung cấp các REST endpoints cho Admin:
    + `GET /api/admin/aiops/status`: Lấy Threat Score, trạng thái nguy cơ, phân tích bất thường và hành động khuyến nghị tức thời.
    + `GET /api/admin/aiops/history`: Lấy chuỗi 60 mẫu chỉ số phục vụ vẽ biểu đồ thời gian thực.
    + `POST /api/admin/aiops/calibrate`: Cho phép quản trị viên tái hiệu chuẩn đường chuẩn máy học.
- **4. Giao Diện Quản Trị AIOps Sentinel & Banner Toàn Cục (Admin-web):**
  - `src/Admin-web/src/pages/system/AIOpsPage.jsx`: Xây dựng bằng 100% Pure HTML + Tailwind CSS v4:
    + *Threat Score Gauge:* Đồng hồ đo rủi ro bán nguyệt SVG thời gian thực với kim xoay mượt mà (Xanh 0-69, Vàng 70-84, Đỏ 85-100).
    + *Threat Timeline:* Biểu đồ đường SVG trực quan hóa 60 mẫu lịch sử gần nhất kèm đường ngưỡng cảnh báo (70) và nguy cấp (85).
    + *Root Cause Analysis:* Bảng bóc tách nguyên nhân bất thường chi tiết kèm giải thích tiếng Việt.
    + *1-Click Mitigation Modal:* Kích hoạt chế độ bảo trì khẩn cấp lập tức khi phát hiện nguy cơ cao.
  - `AppLayout.jsx`: Bổ sung dải Banner Báo Động Đỏ nhấp nháy toàn cục ở đỉnh màn hình khi Threat Score $\ge 85$, cung cấp nút điều hướng xem phân tích và nút 1-click kích hoạt Bảo trì khẩn cấp trực tiếp.
  - `Header.jsx`: Đồng bộ nhận sự kiện `admin.security_alert` đẩy trực tiếp vào chuông thông báo Admin.
  - `Sidebar.jsx` & `routes.jsx`: Đăng ký menu `AIOps Sentinel` (icon `security`) và route `/aiops`.
- **5. Kiểm Thử Khép Kín & Nghiệm Thu:**
  - Toàn bộ 3 test suites Backend mới (`aiops.collector.test.js`, `aiops.detector.test.js`, `aiops.service.test.js`): **18/18 tests PASS 100%**.
  - Admin-web production build (`rtk npm run build`): **Thành công 100% (160 modules transformed, 0 errors)**.

### 11.50. Nâng Cấp Hệ Thống Phòng Vệ Chủ Động AIOps — Tự Động Chặn Đứng Nguồn Tấn Công & Cô Lập Nguồn Request Bất Thường (Active Quarantine Shield) (2026-10-03)
- **1. Cơ Chế Chặn Đứng Tự Động & Cô Lập (Active Quarantine Manager):**
  - Triển khai `src/Backend/modules/aiops/aiops.quarantine.js`: Quản lý danh sách IP bị cô lập trong bộ nhớ In-Memory với tra cứu $O(1)$ siêu tốc ($< 0.1\text{ms}$).
  - Cắt đứt kết nối ngay tại đầu Express Pipeline với mã HTTP 403 Forbidden (`AIOPS_QUARANTINED`), giải phóng tài nguyên CPU/RAM/DB tức thì.
  - **Miễn trừ Fast-Lane:** Toàn bộ kết nối quản trị Admin-web (`req.isAdmin = true`) được miễn trừ tuyệt đối 100%, không bị ảnh hưởng.
- **2. 4 Kịch Bản Kích Hoạt Tự Động Phong Tỏa (Auto-Quarantine Triggers):**
  - *Tấn công DoS Request Burst:* 1 IP gửi $> 120$ request trong 10s $\implies$ Tự động phong tỏa 15 phút.
  - *Tấn công rà quét lỗ hổng SQLi / Path Traversal:* 1 IP gửi request chứa chuỗi nguy hại $\ge 3$ lần $\implies$ Tự động phong tỏa 30 phút.
  - *Tấn công dò mật khẩu (Brute-Force Auth):* 1 IP thất bại liên tiếp 5 lần đăng nhập trong 10s $\implies$ Tự động phong tỏa 15 phút.
  - *Tấn công chiếm đoạt Token (Token Hijacking):* 1 IP gửi refresh token đã bị thu hồi $\implies$ Tự động phong tỏa 15 phút.
- **3. Thông Báo Real-Time Socket.io & REST APIs Quản Trị:**
  - Phát sự kiện Socket.io `admin.security_blocked` tới room `admin_room` ngay thời khắc 1 nguồn bị chặn.
  - Cung cấp 2 REST endpoints cho Admin:
    + `GET /api/admin/aiops/quarantine`: Lấy danh sách toàn bộ các nguồn IP đang bị cô lập (đã mask 2 octet cuối để tuân thủ `Data_Security.md`).
    + `DELETE /api/admin/aiops/quarantine/:hash`: Mở khóa / gỡ chặn thủ công cho IP (đã bỏ 2026-11-14, dùng `unblock-ip`).
- **4. Giao Diện Admin-Web Phản Ứng Tức Thì:**
  - `AppLayout.jsx`: Hiển thị Toast cảnh báo nổi bật góc màn hình `🛡️ [AIOps Đã Chặn Đứng Nguồn Tấn Công] IP ... | Lý do: ...` khi phát hiện tấn công.
  - `AIOpsPage.jsx`: Bổ sung bảng **Danh Sách Nguồn Đang Bị Cô Lập (Active Quarantine Blacklist)** kèm đếm thời gian còn lại, số lần vi phạm (Hits) và nút **"Gỡ Chặn (Unblock)"**.
- **5. Kiểm Thử Khép Kín:**
  - Bộ test `aiops.quarantine.test.js`: **8/8 tests PASS 100%**.
  - Toàn bộ 4 test suites AIOps Backend: **26/26 tests PASS 100%**.
  - Admin-web build (`rtk npm run build`): **Thành công 100% (160 modules transformed, 0 errors)**.

### 11.51. Triển Khai Kiến Trúc Real-Time Toàn Diện Cho Admin-Web (Full Real-Time Architecture) (2026-10-03)
- **1. Mục Tiêu & Kiến Trúc Hướng Sự Kiện Tập Trung (Centralized Event-Driven Architecture):**
  - Chuyển đổi 100% các thông số, thẻ số liệu, bảng dữ liệu, biểu đồ xu hướng và cảnh báo trên toàn bộ Admin-web sang cơ chế Real-time tức thì qua Socket.io Event Bus chuyên dụng cho Quản trị viên (`admin_room`), loại bỏ hoàn toàn việc phải F5 tải lại trang hoặc phụ thuộc polling gián đoạn.
  - Phân quyền & Bảo mật nghiêm ngặt: Chỉ Admin đã xác thực JWT (`idrole === 1`) mới được gia nhập `admin_room`. Tuyệt đối tuân thủ `Data_Security.md`: không phát tán PII thô (Mật khẩu, Token, Raw IP) qua Socket.io.
- **2. Tầng Phát Sự Kiện Tập Trung Backend & System Metrics Streamer:**
  - `src/Backend/core/socket.js`: Xây dựng các dispatcher chuyên dụng:
    + `emitUserRegistered(userData, stats)`: Phát tới `admin_room` khi có người dùng đăng ký mới.
    + `emitUserLoggedIn(loginData)`: Phát tới `admin_room` khi người dùng đăng nhập thành công.
    + `emitUserStatusChanged(statusData)`: Phát tới `admin_room` khi thay đổi trạng thái tài khoản (Active, Inactive, PendingDelete, CancelDelete).
    + `emitCategoryUpdated(categoryData)`: Phát tới `admin_room` khi thêm/sửa/xóa danh mục hệ thống.
    + `emitMaintenanceChanged(maintenanceStatus)`: Phát đồng thời `admin.maintenance_changed` cho Admin và `system.maintenance_changed` cho toàn bộ Client.
    + `emitSystemMetricsStream(metrics)`: Phát nhịp tim thông số phần cứng định kỳ.
  - `src/Backend/index.js`: Khởi động **System Metrics Streamer Timer** (chu kỳ 3 giây/lần):
    + Stream liên tục các thông số: `uptimeSeconds`, `uptimeFormatted`, `eventLoopLagMs`, `cpuPercent`, `ramPercent`, `ramRssMb`, `requestsPerMin`, `threatScore`, `threatStatus`, `activeQuarantines`, `maintenance`, `dbPool`.
    + Tối ưu hóa kích thước payload $< 450$ bytes, non-blocking với `.unref()` timer.
- **3. Tích Hợp Hook Sự Kiện Nghiệp Vụ Tại Các Service Backend:**
  - `src/Backend/modules/auth/auth.service.js`: Phát `emitUserRegistered` (cả đăng ký OTP lẫn tài khoản thường), `emitUserLoggedIn` (đăng nhập thành công), `emitUserStatusChanged` (khi lên lịch xóa hoặc hủy xóa tài khoản).
  - `src/Backend/modules/admin/admin.service.js`: Phát `emitUserStatusChanged` trong `updateStatus` và `deleteUser`; phát `emitCategoryUpdated` trong `addCategory`, `updateCategory`, `deleteCategory`.
  - `src/Backend/core/resilience/maintenance.manager.js`: Phát `emitMaintenanceChanged` khi bật/tắt bảo trì tức thời, lên lịch bảo trì hoặc hủy lịch hẹn.
- **4. Nâng Cấp Toàn Diện Các Trang Giao Diện Admin-Web Phản Ứng Tức Thì:**
  - `ServerHealthPanel.jsx`: Nhận luồng `admin.metrics_stream` (3s/lần) và `maintenance_changed`, loại bỏ hoàn toàn polling 30s cũ.
  - `DashboardPage.jsx`:
    + Lắng nghe `admin.user_registered`: Tự động tăng `totalUsers` và `newUsers.current`, cập nhật trực tiếp tỉ lệ tăng trưởng.
    + Lắng nghe `admin.user_logged_in`: Tự động nảy số lượng đăng nhập theo khung giờ trên biểu đồ `loginStats`.
    + Lắng nghe `admin.category_updated`: Tự động tăng/giảm thẻ `totalCategories`.
  - `UserListPage.jsx`:
    + Lắng nghe `admin.user_registered`: Tự động chèn tài khoản mới vào đầu bảng danh sách người dùng với highlight viền nổi bật.
    + Lắng nghe `admin.user_status_changed`: Cập nhật trực tiếp Badge trạng thái (`Active`, `Inactive`, `PendingDelete`) của từng dòng mà không cần tải lại bảng.
  - `CategoryPage.jsx`: Lắng nghe `admin.category_updated`, tự động đồng bộ lại danh sách và các thẻ phân loại Thu/Chi tức thời khi có thao tác từ tab/quản trị viên khác.
  - `AuditLogPage.jsx`: Lắng nghe `audit_activity`, tự động chèn nhật ký request mới nhất lên đầu bảng khi đang ở Trang 1.
  - `BroadcastPage.jsx`: Lắng nghe `admin.maintenance_changed` và `system.maintenance_changed`, tự động chuyển công tắc bảo trì (Thường/Khẩn cấp) và cập nhật/xóa Card lịch hẹn bảo trì ngay khi có thay đổi.
  - `AIOpsPage.jsx`: Kết nối trực tiếp luồng `admin.metrics_stream` mỗi 3s giúp đồng hồ Threat Score và các chỉ số tài nguyên hệ thống nhảy số mượt mà; giảm polling dự phòng xuống 60s.
- **5. Kiểm Thử Khép Kín & Nghiệm Thu:**
  - Bộ test mới `admin.realtime.socket.test.js`: **7/7 tests PASS 100%**.
  - Bộ test `admin.priority.maintenance.test.js`: **8/8 tests PASS 100%**.
  - Toàn bộ 4 test suites AIOps Backend: **26/26 tests PASS 100%**.
  - Admin-web build (`rtk npm run build`): **Thành công 100% (160 modules transformed, 0 errors)**.

### 11.52. Hoàn Tất Hệ Thống Tài Liệu Kỹ Thuật Chuyên Sâu Cho Toàn Bộ Chức Năng Admin-Web (docs/Admin-web/) (2026-10-03)
- **1. Mục Tiêu & Chuẩn Hóa:**
  - Thiết lập bộ tài liệu kỹ thuật nguồn sự thật (Single Source of Truth) toàn diện cho toàn bộ 11 chức năng đã và đang vận hành trên phân hệ quản trị Admin-web tại thư mục `docs/Admin-web/`.
  - Mỗi chức năng được tách thành 1 file `.md` độc lập, cấu trúc chuẩn hóa gồm 9 phần: Mục đích nghiệp vụ, Cơ chế hoạt động & Sequence Diagram, Các chỉ số/công thức/cách tính, Giới hạn kỹ thuật, Công dụng, Tính năng đi kèm, Ảnh hưởng đến Hệ thống & Mobile App (Client-app), Danh mục API & Socket.io, và Xử lý ngoại lệ.
- **2. Danh Mục 12 Tài Liệu Đã Ban Hành:**
  - `README.md`: Tổng quan kiến trúc tổng thể, sơ đồ Mermaid kết nối 3 phân hệ, mục lục sitemap 11 chức năng, ma trận ảnh hưởng tới Mobile App và cam kết an toàn dữ liệu `Data_Security.md`.
  - `01-authentication-and-authorization.md`: Hệ thống xác thực token JWT kép, Silent Refresh, phân quyền `idrole === 1`, Cache Invalidation, và Làn khẩn cấp cứu hộ `X-Emergency-Admin-Key`.
  - `02-dashboard-and-analytics.md`: Động cơ phân tích thống kê theo ngữ cảnh thời gian (Contextual Time Filter Engine), công thức tăng trưởng `Growth %`, thuật toán gom nhóm bucket $O(N)$ theo múi giờ `Asia/Ho_Chi_Minh` (GMT+7), biểu đồ SVG tương tác và bảng hoạt động người dùng.
  - `03-server-health-and-sla-monitoring.md`: Công thức đo lường Uptime SLA 30 ngày chuẩn hóa, đo tải CPU đa nhân, RAM (RSS vs OS Free/Total), Event Loop Lag micro-timer, DB Connection Pool Bulkhead, và Load Shedding counter.
  - `04-user-management-and-lifecycle.md`: Vòng đời tài khoản 5 trạng thái (`Active`, `Inactive`, `PendingDelete`, `Deleted`), quy tắc mặt nạ hóa PII (Email, Phone, Address), cơ chế cưỡng chế đăng xuất Socket `force_logout` khi khóa tài khoản, và giao dịch xóa mềm 5 bước an toàn (Prisma Transaction).
  - `05-category-management.md`: Quản lý danh mục mặc định hệ thống, chuẩn hóa canonical classify (`Thu`, `Chi`, `Vay/no`), cơ chế tự động phục hồi (Restore) danh mục đã xóa, và phòng vệ chiều sâu cấm truy cập danh mục riêng tư của người dùng.
  - `06-audit-logging-and-traceability.md`: Hệ thống nhật ký truy vết Append-only bất biến, phân loại 7 mã trạng thái HTTP, bộ lọc giảm nhiễu Noise Reduction, ánh xạ tên hành động tiếng Việt `formatActionName`, và luồng stream log thời gian thực.
  - `07-maintenance-and-resilience.md`: Quản trị chế độ bảo trì 2 tầng (Thông thường im lặng vs Khẩn cấp CRITICAL), Làn ưu tiên Quản trị viên (Fast-Lane), và **Quy tắc cốt lõi của PO: Kích hoạt bảo trì khẩn cấp tự động xóa sạch lịch hẹn trước**.
  - `08-broadcast-and-notification.md`: Hệ thống phát sóng thông báo toàn mạng (Info, Warning, Critical) qua Socket.io room chung, hộp thư cảnh báo an ninh Header cho Admin, và xử lý lưu trữ ngoại tuyến cho người dùng tắt mạng.
  - `09-aiops-sentinel-and-quarantine.md`: Hệ thống AI giám sát bất thường In-process, mô hình học máy EWMA Baseline 24h ($\alpha = 0.15$), Multivariate Threat Scorer (0 - 100), chống đầu độc mô hình Anti-Poisoning, và Tường lửa chủ động (Active Quarantine Shield) tự động chặn đứng nguồn IP tấn công với HTTP 403 `AIOPS_QUARANTINED`.
  - `10-ai-copilot-and-financial-health.md`: Trợ lý tài chính thông minh SSE Streaming (`ReadableStream`), RAG Hybrid Search, PII Masking, và Thẻ chấm điểm sức khỏe tài chính FHS 50/30/20 vĩ mô.
  - `11-full-realtime-architecture.md`: Trục điều phối sự kiện tập trung qua kênh bảo mật `admin_room`, bảng đối soát 9 sự kiện Socket.io, gói tin Micro-payload $< 450$ bytes, độ trễ $< 50\text{ms}$, và cơ chế dọn dẹp listener chống rò rỉ bộ nhớ.

### 11.53. Tái Thiết Toàn Diện Bộ Test Suite V2 Cho Backend & Admin-Web Chuẩn Hóa Theo Chức Năng Thực Tế (2026-10-03)
- **1. Mục Tiêu & Chủ Trương (PO Directive):**
  - Khảo sát toàn diện hệ thống mã nguồn Backend và Admin-web, xây dựng lại bộ test suite v2 độc lập bám sát 100% các chức năng thực tế đã triển khai, thay thế hoàn toàn các bộ test cũ bị lệch lạc.
  - Tuân thủ nghiêm ngặt nguyên tắc bảo mật `Data_Security.md` (Zero PII, hash IP, scoping theo userId/idaccount), giữ nguyên tình trạng đóng băng Module Bank, và áp dụng Karpathy Simplicity Guidelines.
- **2. Kết Quả Triển Khai Backend V2 Test Suites (Node Native Test Runner — 42/42 tests PASS 100% trong 1.8s):**
  - Khắc phục lỗi đảo ngược logic BullMQ worker trong `src/Backend/index.js` (chỉ khởi chạy workers khi `redisOk === true`).
  - Xây dựng test runner độc lập đa nền tảng `src/Backend/tests/run-v2.js` với lệnh chạy `rtk npm run test:v2`:
    + `sync.engine.test.js` (9 tests): Batch & Operation validation (6 entities: wallet, transaction, budget, bill, goal, category), FK dependency ordering (Create: Category -> Wallet -> Budget -> Transaction; Delete: Transaction -> Sub-entities -> Wallet -> Category), LWW Conflict resolution.
    + `auth.lifecycle.test.js` (8 tests): Cặp Username-Password validation, Vòng đời xóa tài khoản (PendingDelete 30 ngày ân hạn & Hủy xóa), Chuẩn hóa Audit Log request status (Pass, Accepted, Rejected, Fail, Interrupted).
    + `admin.operations.test.js` (7 tests): Bảo vệ quyền riêng tư người dùng (Cấm sửa/xóa danh mục cá nhân), Unique tên danh mục hệ thống, Bảo vệ tài khoản Admin & PendingDelete, Capping Audit Log tối đa 200 items.
    + `aiops.multivector.test.js` (7 tests): Phân rã 4 vectơ rủi ro độc lập (auth, traffic, exploit, resource), Hành động phòng vệ riêng từng vectơ, Dynamic CCU scaling (100 - 50,000 CCU), Active Quarantine Shield với Zero Raw IP (IP Masking).
    + `resilience.pipeline.test.js` (7 tests): DB Bulkhead (80% Client / 20% Admin headroom), Intelligent Load Shedding (HTTP 503 khi lag > 100ms, Admin bypass), Retry Storm Guard (chặn từ lần 4 với HTTP 429), Request Timeout ceiling (30s, bỏ qua SSE).
    + `core.scheduler.test.js` (4 tests): Giờ nửa đêm Việt Nam (GMT+7), Daily OTP purge (>24h), Daily refresh token purge (>30d), Scheduler lifecycle an toàn không rò rỉ timer.
- **3. Kết Quả Triển Khai Admin-Web Test Suites (Vitest v1.6.1 + React Testing Library + JSDOM — 35/35 tests PASS 100% trong 2.9s):**
  - Cài đặt hạ tầng kiểm thử chuẩn hóa cho Vite 5.4 tại `src/Admin-web`: `vitest.config.js`, `src/tests/setup.js` và lệnh chạy `rtk npm test`:
    + `components.test.jsx` (6 tests): ConfirmModal, Pagination (smart page numbers, prev/next disable), EmptyState & Loading spinner.
    + `auth.page.test.jsx` (4 tests): Form đăng nhập, Toggle ẩn/hiện mật khẩu, Gọi `login()` & điều hướng `/dashboard`, Xử lý lỗi API.
    + `categories.page.test.jsx` (5 tests): Tải danh mục mặc định (`is_default = true`), Nút "Làm mới" đồng bộ thủ công không dùng socket (theo PO), Che mờ danh mục cá nhân (`***`), Pre-validation chống trùng tên, Thêm danh mục hệ thống.
    + `users.page.test.jsx` (5 tests): Hiển thị danh sách, Badge `PendingDelete` kèm đếm ngược ngày và khóa thao tác "Chỉ xem", Vô hiệu hóa bắt buộc lý do, Kích hoạt tài khoản, Lắng nghe Socket `admin.user_status_changed`.
    + `audit.page.test.jsx` (4 tests): Tải bảng audit logs, Lọc trạng thái (Pass, Fail, Rejected...), Chèn log thời gian thực qua Socket `audit_activity`, Capping query $\le 200$ items.
    + `aiops.page.test.jsx` (5 tests): 4 Vectơ Rủi Ro độc lập & Threat Score Gauge, Quarantine Shield với Zero Raw IP, Gỡ chặn IP với hash, Thông điệp phòng vệ riêng cho từng vector, Luồng nhịp tim Socket `admin.metrics_stream`.
    + `broadcast.page.test.jsx` (6 tests): 2 chế độ bảo trì (Kỹ thuật im lặng vs Khẩn cấp phát cảnh báo), Tắt bảo trì khôi phục hệ thống, Form phát thông báo toàn mạng (Info/Warning/Critical), Cập nhật Realtime qua Socket `admin.maintenance_changed`.
- **4. Tổng Kết Toàn Diện:**
  - **77/77 tests PASS 100% (Backend: 42, Admin-web: 35)**.
  - Mã nguồn kiểm thử sạch sẽ, không phụ thuộc ngoại cảnh, chạy tốc độ cao (< 5 giây tổng thời gian).

### 11.54. Chuyển Dịch Toàn Diện Hệ Thống Cloud Sang Môi Trường Production & Chuẩn Hóa Biến Môi Trường (2026-10-03)
- **1. Quyết Định Chiến Lược & Chủ Trương (PO Directive):**
  - Chính thức kích hoạt môi trường **Production** (`NODE_ENV=production`) cho toàn bộ hệ thống Cloud: **Backend (Render)** và **Admin-web (Vercel)**, chấm dứt giai đoạn chạy tạm ở chế độ development trên Cloud.
  - Vận hành hệ thống theo tiêu chuẩn an ninh sản xuất cao nhất: Kích hoạt mã hóa At-Rest 256-bit chuẩn Nghị định 13/2023/NĐ-CP & PCI-DSS v4.0, ẩn giấu toàn bộ stack trace lỗi 500 (`error-handler.js`), khóa triệt để cờ mock input (`ALLOW_MOCK_INPUT=false`), và tắt toàn bộ log truy vấn SQL thô trên Cloud (`PRISMA_LOG_QUERY=false`).
- **2. Tối Ưu Hóa & Khắc Phục Triệt Để Hiện Tượng Log Cloud:**
  - **Giải mã lệnh `prisma:query DEALLOCATE ALL`:** Xác định đây là cơ chế dọn dẹp prepared statements tiêu chuẩn của Prisma ORM khi dùng chung socket connection pool với PgBouncer (cổng 6543 Supabase), hoàn toàn không phải lỗi (HTTP 200 OK 0.709ms).
  - **Phân tách cờ log Prisma (`src/Backend/config/db.js`):** Tách biệt việc in log truy vấn CSDL khỏi `NODE_ENV === 'development'`, chuyển thành `process.env.PRISMA_LOG_QUERY === 'true'`. Trên Cloud Render, đặt `PRISMA_LOG_QUERY=false` giúp luồng log sạch 100%, không bị spam câu lệnh SQL và bảo vệ dữ liệu nhạy cảm.
  - **Loại trừ nhiễu Audit Log định kỳ (`src/Backend/middleware/audit-log.middleware.js`):** Bổ sung các route giám sát tự động (`/admin/aiops`, `/admin/system/health`, `/admin/maintenance/status`, `/admin/audit-logs`) vào danh sách loại trừ ghi audit log. Chấm dứt hiện tượng nạp hàng loạt bản ghi `INSERT INTO audit_log` và bắn socket `audit_activity` giả mạo khi Admin-web thực hiện polling giám sát.
- **3. Cập Nhật Nguồn Sự Thật Triển Khai Cloud (`docs/Deploy/CloudDeploy.md`):**
  - Bổ sung 10 nhóm biến môi trường Production bí mật bắt buộc trên Render Dashboard: Core runtime, PostgreSQL Supabase Pooler (`DATABASE_URL`, `DIRECT_URL`), Upstash Redis TLS (`REDIS_URL`), Chuẩn mã hóa At-Rest (`DATA_ENCRYPTION_KEY`, `BLIND_INDEX_SECRET`), JWT Authentication kép (`JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET`), Quản trị cứu hộ (`ADMIN_EMERGENCY_KEY`, `ADMIN_ALERT_EMAIL`), CORS & Rate Limit (`CORS_ORIGIN`, `RATE_LIMIT_ENABLED`), Trí tuệ nhân tạo Gemini (`GEMINI_API_KEY`, `GEMINI_MODEL`), Mail SMTP, và Khóa Mock Input (`ALLOW_MOCK_INPUT=false`).
  - Cung cấp sẵn các lệnh 1-line Node.js Crypto Generator giúp PO/DevOps sinh bộ khóa 256-bit an toàn chỉ trong 1 thao tác.
  - Cập nhật hướng dẫn Manual Redeploy (Clear build cache & deploy) và bảng chỉ số đối soát giữa Development Local và Production Cloud.
- **4. Kiểm Định Chất Lượng:**
  - Backend Test Suites V2: **42/42 tests PASS 100%**.
  - Admin-web Test Suites: **35/35 tests PASS 100%**.
  - Toàn hệ thống: **77/77 tests PASS 100%**, sẵn sàng vận hành sản xuất ổn định, an toàn.

### 11.55. AIOps Root Cause Analysis (RCA): Nhật Ký Sự Cố CSDL Bền Vững (PostgreSQL), Định Danh Đối Tượng Vi Phạm Hợp Pháp & Phân Trang Server-Side (2026-10-03)
- **1. Quyết Định Chiến Lược & Chủ Trương Của PO:**
  - **Khẳng định tính pháp lý của việc định danh đối tượng vi phạm:** Việc ghi nhận danh tính đối tượng (Actor Identity) thực hiện hành vi bất thường là **100% hợp pháp và bắt buộc** theo Luật An ninh mạng 2018 (Điều 26), Nghị định 53/2022/NĐ-CP (lưu vết sự cố an ninh mạng tối thiểu 12 tháng) và Nghị định 13/2023/NĐ-CP (Điều 17 - Xử lý dữ liệu cá nhân không cần sự đồng ý trong trường hợp khẩn cấp bảo vệ an ninh quốc gia, trật tự an toàn xã hội, phòng chống gian lận). Tuân thủ nghiêm ngặt chuẩn `Data_Security.md`: IP được che bớt an toàn (`113.161.xx.xx`), băm SHA-256 (`actor_hash`), User-Agent, Username/UserID (nếu đã xác thực), và Endpoint mục tiêu; tuyệt đối không thu thập hoặc lưu trữ mật khẩu, OTP hay số thẻ ngân hàng.
  - **Chuyển dịch sang Nhật Ký CSDL Bền Vững (Persistent Journal):** Chấm dứt cơ chế bảng tạm snapshot trong RAM (tắt trình duyệt hoặc restart server là mất). Toàn bộ các trường hợp bất thường phải được lưu trữ vĩnh viễn vào CSDL PostgreSQL phục vụ điều tra truy vết sau này.
  - **Tích hợp Phân Trang & Bộ Lọc Nâng Cao:** Triển khai phân trang Server-side linh hoạt và giao diện `Pagination.jsx` kèm các bộ lọc vector, trạng thái, ô tìm kiếm giúp Admin quản trị lịch sử sự cố dễ dàng.
- **2. Kiến Trúc CSDL & Triển Khai Backend:**
  - **Tạo bảng CSDL `aiops_incident` (PostgreSQL):** Migration SQL `15_create_aiops_incident_table.sql` và Prisma schema model `aiops_incident` với 22 trường dữ liệu chi tiết và 5 chỉ mục tối ưu hóa tốc độ truy vấn (`idx_aiops_incidents_status`, `idx_aiops_incidents_vector`, `idx_aiops_incidents_detected_at`, `idx_aiops_incidents_actor_hash`, `idx_aiops_incidents_code`).
  - **AIOps Incident Repository (`src/Backend/modules/aiops/aiops.repository.js`):** Xây dựng tầng truy xuất dữ liệu độc lập hỗ trợ `initTable()` tự động tạo bảng khi khởi động, `upsertIncident()` cộng dồn số lần lặp (`hits`) và gia hạn `last_seen_at`, `markMitigated()`, `autoMitigateStaleIncidents(60)` tự động đánh dấu giảm thiểu khi sự cố chấm dứt > 60s, `getIncidents()` hỗ trợ phân trang SQL và tìm kiếm full-text, `clearIncidents()` dọn dẹp CSDL khi nghiệm thu, kèm cơ chế tự động chuyển đổi Fallback bộ nhớ in-memory khi CSDL ngoại tuyến.
  - **Bộ Thu Thập Đặc Trưng & Phát Hiện Bất Thường Giàu Ngữ Cảnh:**
    + `FeatureCollector`: Bổ sung hàm che giấu IP `_maskIp()`, băm SHA-256 đối tượng, thu thập User-Agent, Target Endpoint, Username/UserID từ JWT payload, và trích xuất danh sách nghi phạm `suspectActors`.
    + `AnomalyDetector`: Làm giàu 100% các bất thường của cả 4 vectơ (Auth, Traffic, Exploit, Resource) với thông tin đối tượng vi phạm, đơn vị đo lường, chẩn đoán nguyên nhân gốc rễ (Root Cause Diagnosis) và hành động phòng vệ tự động đã thực hiện.
  - **Dịch Vụ AIOps & API Tuyến Quản Trị:**
    + `AIOpsService`: Tích hợp Repository, tự động ghi nhận sự cố vào PostgreSQL mỗi chu kỳ nhịp tim (tick), phát sự kiện Socket.io `admin.anomaly_detected` theo thời gian thực tới `admin_room`.
    + Tuyến API mới: `GET /api/admin/aiops/incidents` (phân trang & bộ lọc), `POST /api/admin/aiops/incidents/clear` (làm sạch CSDL nghiệm thu; **đã bỏ 2026-11-13**, nhật ký sự cố không có đường xóa hàng loạt).
- **3. Triển Khai Giao Diện Quản Trị Admin-Web:**
  - **Client API (`src/Admin-web/src/api/aiops.api.js`):** Bổ sung `getIncidents(params)` hỗ trợ URLSearchParams linh hoạt và `clearIncidents()` (**đã bỏ 2026-11-13**).
  - **Tái Cấu Trúc Khối 4 Trang AIOps (`src/Admin-web/src/pages/system/AIOpsPage.jsx`):**
    + Header thông minh với huy hiệu đếm tổng số sự cố từ CSDL (`{incidentTotal} sự cố ghi nhận trong CSDL`) và nút "Làm sạch CSDL".
    + Thanh công cụ điều khiển: Nút lọc nhanh 4 Vectơ (Xác thực, Lưu lượng, Khai thác, Tài nguyên), Nút lọc Trạng thái (Đang diễn ra `ACTIVE`, Đã giảm thiểu `MITIGATED`), và Ô tìm kiếm đa năng (IP, Hash, User, Endpoint, Mã).
    + Bảng dữ liệu 6 cột toàn diện: Thời điểm & Trạng thái (đếm số lần lặp `hits`, vệt nhấp nháy đỏ), Đối tượng vi phạm (Actor Identity - Masked IP, SHA-256 Hash tag `#...`, User badge, Endpoint mục tiêu, User-Agent), Vector & Mã bất thường, Chỉ số đo được vs Ngưỡng (kèm tỷ lệ vượt ngưỡng `Vượt X.Xx`), Bóc tách nguyên nhân & Hành động xử lý, và Trạng thái cô lập Shield.
    + Tích hợp linh kiện phân trang chuẩn `Pagination.jsx` với các tùy chọn 5, 10, 20, 50 sự cố/trang.
    + Tích hợp hộp thoại xác nhận an toàn `ConfirmModal.jsx` trước khi thực hiện thao tác xóa sạch CSDL.
    + Lắng nghe sự kiện Socket.io `admin.anomaly_detected` cập nhật ngay lập tức các sự cố mới vào danh sách mà không làm gián đoạn hoặc mất dữ liệu cũ.
- **4. Kiểm Thử & Nghiệm Thu Toàn Diện:**
  - **Backend Test Suite:** **45/45 tests PASS 100%** (Section 4 mới bổ sung 3 tests kiểm thử trọn vẹn vòng đời lưu trữ, định danh actor và phân trang server-side).
  - **Admin-web Test Suite:** **39/39 tests PASS 100%** (bổ sung 4 tests mới 5.6 - 5.9 kiểm thử render RCA CSDL, bộ lọc vector/trạng thái, realtime socket injection, và clear modal).
  - **Tổng toàn hệ thống:** **84/84 tests PASS 100%**.
  - **Vite Production Build:** Thành công trong 1.84s với 0 cảnh báo lỗi cú pháp.

### 11.56. AIOps Target Concurrency Scaler: Cơ Chế Lưu Cứng 2 Lớp (PostgreSQL Supabase & Browser LocalStorage) Bảo Đảm Tính Ổn Định Tuyệt Đối Của Hệ Thống (2026-10-03)
- **1. Quyết Định Chiến Lược & Chủ Trương Của PO:**
  - **Khắc phục triệt để hiện tượng nhảy số 100 CCU:** Giá trị "Số người dùng đồng thời" (Target Concurrency) không được phép phụ thuộc đơn thuần vào bộ nhớ tạm in-memory RAM của tiến trình máy chủ. Giá trị này phải được **lưu cứng (hard-persisted)** bền vững, không tự ý thay đổi khi tải lại trang, đăng nhập lại tài khoản, hoặc khi máy chủ (Render Cloud) tự động khởi động lại / scale up.
  - **Mục tiêu tính ổn định:** Bảo đảm hệ thống luôn duy trì đúng quy mô vận hành chuẩn kỳ vọng (mặc định 1,000 CCU, hoặc giá trị Admin đã thiết lập), giữ vững trần bảo vệ DoS, ngưỡng cách ly IP và chỉ số Baseline RPM an toàn theo thời gian thực.
- **2. Kiến Trúc CSDL & Triển Khai Backend:**
  - **Tạo bảng CSDL `aiops_setting` (PostgreSQL):** Migration SQL `16_create_aiops_setting_table.sql` và Prisma schema model `aiops_setting` (`key VARCHAR(64) PRIMARY KEY`, `value TEXT NOT NULL`, `updated_at TIMESTAMP(6)`). Bảng này đã được đồng bộ trực tiếp lên CSDL Cloud Supabase (PostgreSQL AWS Tokyo) với giá trị mặc định khởi tạo `target_concurrency = '1000'`.
  - **AIOps Setting Repository (`src/Backend/modules/aiops/aiops.repository.js`):** Bổ sung các phương thức `getSetting(key, defaultValue)` và `setSetting(key, value)` với câu lệnh `INSERT ... ON CONFLICT (key) DO UPDATE` (UPSERT) cùng bộ nhớ đệm `_settingsFallback` bảo đảm hoạt động thông suốt cả khi CSDL tạm ngắt kết nối.
  - **AIOps Service Khôi Phục Tham Số Khi Khởi Động (`src/Backend/modules/aiops/aiops.service.js`):** Phương thức `loadPersistedSettings()` được gọi ngay trong hàm `start()`, tự động đọc giá trị `target_concurrency` đã lưu trong CSDL để tái nạp vào mô hình chịu tải của `AnomalyDetector` và `FeatureCollector`.
  - **AIOps Controller & Tuyến API Cập Nhật Quy Mô:** Cập nhật hàm `setScale(req, res)` thành async để chờ `setConcurrencyScale()` hoàn tất việc ghi cứng giá trị mới vào CSDL PostgreSQL trước khi phản hồi thành công về cho Admin-web.
- **3. Triển Khai Giao Diện Quản Trị Admin-Web:**
  - **Lớp Lưu Cứng Cục Bộ Tức Thì (`localStorage`):** Trong `AIOpsPage.jsx`, các state `selectedConcurrency` và `customConcurrency` sử dụng hàm khởi tạo lười (lazy initializer) đọc trực tiếp từ `localStorage.getItem('aiops_target_concurrency')` (mặc định 1,000 CCU), loại bỏ 100% hiện tượng giật số hoặc hiển thị 100 CCU trước khi API round-trip hoàn tất.
  - **Đồng Bộ Hai Chiều An Toàn:** Khi API `getStatus()` trả về `targetConcurrency` từ Server, Admin-web cập nhật đồng bộ vào `localStorage`. Khi Admin nhấn nút "Áp Dụng" hoặc chọn nút mẫu nhanh (500, 1,000, 2,000, 5,000 người), giá trị được ghi ngay vào `localStorage` và gửi API `POST /api/admin/aiops/scale` lưu vào CSDL.
  - **Bảo Vệ Luồng Socket.io (`admin.metrics_stream`):** Kiểm tra chặt chẽ giá trị `metrics.targetConcurrency` từ Socket stream; nếu giá trị rỗng/không hợp lệ hoặc nhỏ hơn 1, hệ thống từ chối cập nhật đè lên cấu hình đang áp dụng.
- **4. Kiểm Thử & Nghiệm Thu Hoàn Hảo:**
  - **Backend Test Suite:** **46/46 tests PASS 100%** (bổ sung test 4.4 kiểm thử kiểm chứng khôi phục scale từ CSDL qua vòng đời service mới).
  - **Admin-web Test Suite:** **40/40 tests PASS 100%** (bổ sung test 5.10 kiểm thử duy trì giá trị CCU từ LocalStorage và ghi nhớ khi apply).
  - **Tổng toàn hệ thống:** **86/86 tests PASS 100%**, build production Vite hoàn tất sạch sẽ không một lỗi.

### 11.57. AIOps Root Cause Analysis (RCA): Tích Hợp Nút Phong Tỏa IP Thủ Công & Gỡ Chặn Tức Thì Trực Tiếp Tại Bảng Sự Cố (2026-10-03)
- **1. Quyết Định Chiến Lược & Chủ Trương Của PO:**
  - **Trao quyền can thiệp chủ động cho Quản Trị Viên (Admin):** Tại bảng Bóc Tách & Phân Tích Nguyên Nhân Bất Thường (Root Cause Analysis - RCA), ngoài việc chờ đợi thuật toán Sentinel tự động kích hoạt cách ly khi đủ ngưỡng, Admin có toàn quyền chủ động bấm nút **"Phong Tỏa IP"** để chặn đứng ngay lập tức bất kỳ nguồn request khả nghi nào (Brute-force, SQLi injection probe, DoS burst).
  - **Mở khóa linh hoạt:** Nếu một IP đã bị đưa vào danh sách cô lập, hệ thống cho phép Admin bấm nút **"Gỡ chặn"** để mở khóa tức thì ngay trên cùng một hàng sự cố mà không cần chuyển qua bảng Blacklist khác.
- **2. Kiến Trúc Backend & Khiên Chắn Cách Ly Đa Chiều (Dual-Index Shield):**
  - **Nâng cấp `AIOpsQuarantine` (`src/Backend/modules/aiops/aiops.quarantine.js`):** Bổ sung cấu trúc lưu trữ `_byHash` song hành cùng `_map`. Phương thức `quarantineActor({ rawIp, ipHash, maskedIp, reason, durationMs })` cho phép phong tỏa an toàn qua `actor_hash` đạt chuẩn `Data_Security.md`. Khi request gửi đến máy chủ, middleware tính `hashIp(clientIp)` và đối chiếu $O(1)$ với cả `_map` và `_byHash`, lập tức ngắt kết nối với mã lỗi HTTP 403 Forbidden. Phương thức `unblock` giải phóng phong tỏa đồng thời trên cả hai chỉ mục.
  - **Tuyến API Quản Trị Mới:** Khai báo route `POST /api/admin/aiops/quarantine` (yêu cầu phân quyền Admin) xử lý bởi `aiopsController.quarantineActor`, tự động ghi Audit Log an ninh (`req.auditActionName = 'Phong tỏa IP thủ công (...)`) và phát sự kiện Socket.io `admin.security_blocked` tới tất cả Admin clients.
- **3. Triển Khai Giao Diện Quản Trị Admin-Web:**
  - **Client API (`src/Admin-web/src/api/aiops.api.js`):** Bổ sung hàm `quarantineActor(payload)`.
  - **Cột Thao Tác & Phòng Vệ (`AIOpsPage.jsx`):**
    + Nếu IP đã bị phong tỏa (`isQuarantined`): Hiển thị huy hiệu `Đã phong tỏa Shield` màu đỏ kèm nút `Gỡ chặn` (underline nhỏ gọn).
    + Nếu là sự cố tài nguyên nội bộ (`vector === 'resource'` hoặc `actor = 'Hệ thống'`): Hiển thị huy hiệu `Nội bộ hệ thống` (ngăn Admin thao tác phong tỏa nhầm máy chủ).
    + Nếu là nguồn IP ngoại vi chưa bị phong tỏa: Hiển thị nút **"Phong Tỏa IP"** (đỏ cảnh báo `bg-red-50 hover:bg-red-100 text-red-700 border border-red-200 font-bold px-2.5 py-1 rounded-lg text-[10px] inline-flex items-center gap-1 active:scale-95`).
    + Tích hợp hộp thoại xác nhận an toàn `ConfirmModal`: hiển thị rõ Masked IP, SHA-256 Hash, thời hạn 15 phút và cảnh báo HTTP 403. Sau khi xác nhận, tự động cập nhật danh sách phong tỏa và hiển thị Toast thông báo thành công.
- **4. Kiểm Thử & Nghiệm Thu Hoàn Hảo:**
  - **Backend Test Suite:** **47/47 tests PASS 100%** (test 3.4 kiểm thử phong tỏa qua hash và chặn 403 thành công).
  - **Admin-web Test Suite:** **41/41 tests PASS 100%** (test 5.11 kiểm thử click nút Phong Tỏa IP, mở modal và gọi API).
  - **Tổng toàn hệ thống:** **88/88 tests PASS 100%**, build production Vite hoàn tất sạch sẽ trong 3.80s.

### 11.58. Cơ Chế Triệt Tiêu IP Thô (Zero Raw IP) & Bảo Vệ Quyền Riêng Tư Theo Thiết Kế Cho Phiên Đăng Nhập RefreshToken (2026-10-03)
- **1. Quyết Định Chiến Lược & Chủ Trương Của PO (Áp Dụng Phương Án A):**
  - **Khảo sát rủi ro pháp lý:** Bảng `refreshtoken` trước đây ghi nhận địa chỉ IP của thiết bị khi đăng nhập kèm với `Idaccount`. Dù việc lưu vết IP phiên đăng nhập là hợp pháp theo Luật An ninh mạng 2018 (Điều 26) và Nghị định 53/2022/NĐ-CP (lưu vết phiên tối thiểu 12 tháng phục vụ an ninh/chống chiếm đoạt tài khoản), việc lưu trữ IP thô (`raw IP`) gắn chặt với mã tài khoản người dùng vẫn tiềm ẩn rủi ro tái định danh thiết bị/vị trí chính xác của cá nhân nếu CSDL bị rò rỉ, có nguy cơ vi phạm Luật Bảo vệ dữ liệu cá nhân 2025 (Luật số 91/2025/QH15) và Nghị định 13/2023/NĐ-CP.
  - **PO phê duyệt thực thi Phương Án A (Zero Raw IP):** Triệt tiêu hoàn toàn IP thô trong CSDL bằng cách áp dụng cơ chế mặt nạ hóa (IP Masking) ngay tại tầng ứng dụng trước khi lưu vào CSDL, đồng thời làm sạch toàn bộ dữ liệu lịch sử trên CSDL Cloud Supabase.
- **2. Kiến Trúc Kỹ Thuật & Triển Khai Backend:**
  - **Tiện ích Mặt nạ hóa IP (`src/Backend/utils/masking.util.js`):**
    + Bổ sung hàm `maskIp(rawIp)`: Với IPv4, tự động che mờ 2 byte cuối thành `a.b.xx.xx` (ví dụ `113.161.45.67` $\rightarrow$ `113.161.xx.xx`); với IPv6, giữ 2 nhóm đầu và che mờ các nhóm còn lại (`2001:0db8:xxxx:xxxx:...`); xử lý an toàn giá trị rỗng/null.
  - **Áp dụng tại Cổng Xác Thực (`src/Backend/modules/auth/auth.service.js`):**
    + Tích hợp `maskIp()` trực tiếp vào hàm `getDeviceInfo(req)`. Mọi phiên đăng nhập mới (`login`) khi tạo bản ghi vào bảng `refreshtoken` đều được tự động lưu trữ dưới dạng IP đã che mờ (`a.b.xx.xx`).
  - **Migration CSDL & Đồng Bộ Cloud Supabase (`AWS Tokyo`):**
    + Viết mã Migration SQL `src/Backend/database/17_mask_refreshtoken_ip_address.sql` sử dụng hàm `REGEXP_REPLACE` chuẩn hóa toàn bộ các bản ghi `refreshtoken` cũ có dạng IPv4 về `\1.\2.xx.xx`.
    + Chạy tập lệnh đồng bộ `src/Backend/sync_to_supabase.js`, cập nhật thành công 100% bản ghi trên CSDL Cloud Supabase PostgreSQL (`aws-0-ap-northeast-1.pooler.supabase.com:5432/postgres`), xác nhận qua Prisma client toàn bộ IP đều ở định dạng `127.0.xx.xx` hoặc `a.b.xx.xx`.
- **3. Hiện Trạng An Toàn Tuyệt Đối Của Toàn Bộ CSDL:**
  - Bảng `refreshtoken`: Chỉ lưu IP đã che mờ (`a.b.xx.xx`).
  - Bảng `aiops_incident`: Chỉ lưu IP đã che mờ (`a.b.xx.xx`) và mã băm SHA-256 đối tượng vi phạm.
  - Bảng `audit_log`: Hoàn toàn không lưu trường địa chỉ IP.
  - $\rightarrow$ **100% CSDL không còn bất kỳ trường nào lưu địa chỉ IP thô của người dùng.** Vừa giữ vững khả năng nhận diện vùng mạng lạ của phiên đăng nhập để cảnh báo an ninh, vừa bảo đảm tuân thủ pháp luật tối đa (Privacy by Design).
- **4. Kiểm Định Chất Lượng Toàn Diện:**
  - **Backend Test Suite (`src/Backend/tests/v2/auth.lifecycle.test.js`):** Bổ sung trọn vẹn Suite 4 gồm 3 tests kiểm thử chuyên sâu:
    + Test 4.1: Che mờ IPv4 chuẩn xác (`113.161.45.67` $\rightarrow$ `113.161.xx.xx`).
    + Test 4.2: Che mờ IPv6 và xử lý header chuỗi IP `x-forwarded-for`.
    + Test 4.3: Xử lý an toàn khi IP không xác định / null.
    + Kết quả: **50/50 tests PASS 100%** trong 1.94s.
  - **Admin-web Test Suite:** **41/41 tests PASS 100%** trong 2.92s.
  - **Tổng toàn hệ thống:** **91/91 tests PASS 100%**.

### 11.59. Nâng Cấp Dung Lượng Các Cột Hash & IP (Overflow Guard 256/512 Ký Tự) Loại Bỏ Nguy Cơ Tràn Dữ Liệu CSDL (2026-10-04)
- **1. Quyết Định Chiến Lược & Chủ Trương Của PO:**
  - **Khảo sát rủi ro kỹ thuật:** Rà soát toàn bộ cấu trúc bảng CSDL phát hiện các cột lưu mã băm hoặc địa chỉ IP có dung lượng hẹp như `refreshtoken.IP_address` (`VARCHAR(45)`), `aiops_incident.actor_hash` (`VARCHAR(64)`), `bank_account.Account_number_hash` (`VARCHAR(64)`), hay các bẫy giới hạn biên `VARCHAR(255)` (`refreshtoken.Token_hash`, `otp_code.code_hash`).
  - **PO chỉ đạo:** Đảm bảo CSDL lưu trữ an toàn các giá trị băm (Hash), triệt tiêu hoàn toàn nguy cơ khai báo cột chỉ có 40 hoặc 45 ký tự trong khi chuỗi hash/token có thể dài tới 256 ký tự (như SHA-256 kèm tiền tố thuật toán, SHA-512, hoặc token bảo mật 256 ký tự), ngăn ngừa triệt để lỗi ngoại lệ `value too long for type character varying(...)` trong môi trường sản xuất.
- **2. Kiến Trúc CSDL & Triển Khai Migration 18:**
  - **Tạo Migration SQL `18_expand_hash_and_ip_columns_capacity.sql`:**
    + `refreshtoken.IP_address`: Nâng cấp từ `VARCHAR(45)` lên `VARCHAR(256)`. Dung lượng này đảm bảo an toàn 100% cho mọi định dạng: IPv4, IPv6, Masked IP (`a.b.xx.xx`), chuỗi băm IP SHA-256 lẫn định danh thiết bị.
    + `refreshtoken.Token_hash`: Nâng cấp từ `VARCHAR(255)` lên `VARCHAR(512)`. Loại trừ hoàn toàn bẫy 255/256 ký tự đối với token băm.
    + `aiops_incident.actor_hash`: Nâng cấp từ `VARCHAR(64)` lên `VARCHAR(256)`. Chứa được mọi định dạng băm có tiền tố (như `sha256:...`, SHA-512 128 chars).
    + `aiops_incident.actor_identity`: Nâng cấp từ `VARCHAR(100)` lên `VARCHAR(256)`.
    + `aiops_incident.id`: Nâng cấp từ `VARCHAR(64)` lên `VARCHAR(256)`.
    + `bank_account.Account_number_hash`: Nâng cấp từ `VARCHAR(64)` lên `VARCHAR(256)`.
    + `otp_code.code_hash`: Nâng cấp từ `VARCHAR(255)` lên `VARCHAR(512)`.
  - **Đồng Bộ Cloud Supabase PostgreSQL (AWS Tokyo):**
    + Cập nhật và thực thi qua `sync_to_supabase.js`. CSDL Supabase PostgreSQL đã cập nhật thành công 100% metadata cho toàn bộ 7 cột trên mà không gây downtime hay khóa bảng.
  - **Đồng Bộ Prisma ORM & Mã Nguồn Tầng Dữ Liệu:**
    + Cập nhật các trường tương ứng trong `src/Backend/prisma/schema.prisma` và chạy `rtk npx prisma generate` sinh lại Client.
    + Cập nhật hàm `initTable()` trong `src/Backend/modules/aiops/aiops.repository.js` đồng bộ định nghĩa `VARCHAR(256)`.
- **3. Kiểm Định Chất Lượng Toàn Diện:**
  - **Backend Test Suite (`src/Backend/tests/v2/auth.lifecycle.test.js`):** Bổ sung test 4.4 kiểm chứng cơ chế chống tràn dữ liệu hash 256 ký tự và token hash 512 ký tự:
    + **51/51 tests PASS 100%** trong 1.99s.
  - **Admin-web Test Suite:** **41/41 tests PASS 100%** trong 7.60s.
  - **Tổng toàn hệ thống:** **92/92 tests PASS 100%**.

### 11.60. Giải Quyết Cảnh Báo Prisma Deprecation, Khởi Động Grace Period & Tinh Chỉnh Nới Rộng 4 Vector Rủi Ro AIOps (2026-10-04)
- **1. Quyết Định Chiến Lược & Chủ Trương Của PO:**
  - **Vấn đề 1 (Prisma Deprecation Warning trên Render Cloud):** Log build Cloud báo cảnh báo `warn The configuration property 'package.json#prisma' is deprecated and will be removed in Prisma 7. Please migrate to a Prisma config file`. PO yêu cầu xử lý triệt để cảnh báo lỗi thời, chuẩn hóa cấu hình Prisma hiện đại.
  - **Vấn đề 2 (Báo động giả nghiêm trọng khi vừa khởi động Cloud & Siết quá chặt 4 Vector):** Vừa khởi động backend trên Render, hệ thống đã kích hoạt Load Shedding (`lagMs: 197`) và Sentinel báo động `Threat Score: 75 | Status: CRITICAL {"anomaliesCount": 1, "action": "EMERGENCY_MAINTENANCE"}`. PO chỉ đạo: nới rộng các điểm của cả 4 vector rủi ro ra, không siết quá chặt; người dùng vô tình nhập sai mật khẩu vài lần, hoặc mở 2 tab trình duyệt gây trùng token, hoặc máy chủ vừa khởi động bị trễ event loop tức thời thì tuyệt đối không được báo động đỏ hay phong tỏa tài khoản/IP.
- **2. Nguyên Nhân Gốc Rễ (Root Cause Analysis - RCA):**
  - **Cơ chế Load Shedding quá nhạy cảm khi Cold-Start:** Ngưỡng lag mặc định trước đây là 100ms mà không có thời gian ân hạn khởi động (Grace Period). Render gửi request thăm dò sức khỏe `HEAD /` ngay lúc Node.js đang nạp các module nặng (Prisma, BullMQ, Redis) gây lag thoáng qua 197ms, khiến request bị từ chối với HTTP 503.
  - **Lỗ hổng tính tỷ lệ lỗi 5xx không có cỡ mẫu tối thiểu:** Cửa sổ 10s chỉ có đúng 1 request (từ Render health check) và request đó bị 503, khiến Sentinel tính `errorRate5xx = 1.0 (100%)`.
  - **Ngưỡng 4 Vector bị siết quá chặt:**
    + Vector Auth trước đây: Chỉ cần 1 lần token reuse (`tokenReuseAttacks >= 1`) hoặc 8 lần đăng nhập sai đã kích hoạt báo động. Trong thực tế, người dùng mở song song 2 tab trình duyệt hoặc F5 nhanh dễ gây ra token reuse 1-2 lần hoàn toàn vô hại.
    + Vector Exploit: Chỉ 3 malformed requests đã kích hoạt cách ly IP.
    + Hành động khẩn cấp: Chỉ cần 1 chỉ số chạm 75 điểm đã vội vàng đề xuất `EMERGENCY_MAINTENANCE`.
- **3. Kiến Trúc Kỹ Thuật & Giải Pháp Triển Khai Toàn Diện:**
  - **Chuẩn hóa cấu hình Prisma (`src/Backend/package.json`):**
    + Loại bỏ hoàn toàn khối cấu hình lỗi thời `"prisma": { "seed": "node prisma/seed.js" }` trong `package.json`. Chuyển sang định dạng script chuẩn `"prisma:seed": "node prisma/seed.js"`.
    + Chạy `rtk npx prisma generate` xác nhận Prisma Client (`v6.19.3`) biên dịch sạch sẽ 100%, không còn bất kỳ cảnh báo deprecation nào.
  - **Cơ chế Cold-Start Warmup & Miễn Trừ Kiểm Tra Sức Khỏe Máy Chủ (`src/Backend/middleware/load-shedding.middleware.js`):**
    + Bổ sung thời gian ân hạn khởi động (`warmupMs = 45,000ms` / 45s trong môi trường production): Trong 45s đầu tiên, Event Loop Monitor ghi nhận độ trễ nhưng Load Shedding không từ chối request của hệ thống.
    + Thêm chốt chặn Bypass cho request gốc (`path === '/'` với method `HEAD` hoặc `GET` từ Render/AWS Health Checker): Các request thăm dò sức khỏe sống còn này luôn được thông suốt, đảm bảo container backend cloud luôn đạt trạng thái `Healthy/Live`.
    + Nâng ngưỡng ngắt tải mặc định từ 100ms lên 250ms trong `src/Backend/core/resilience/event-loop-monitor.js`.
  - **Tinh chỉnh nới rộng & Chống Báo Động Giả Toàn Diện Cho 4 Vector Rủi Ro:**
    + **Bộ thu thập đặc trưng (`src/Backend/modules/aiops/feature.collector.js`):**
      * Thêm cơ chế Warmup 45s cho `_getEventLoopLag()`: khống chế điểm lag tối đa 10ms trong 45s đầu khởi động máy chủ.
      * Nới rộng ngưỡng cách ly IP chủ động:
        - `failedLogins`: Tối thiểu $\ge 15$ lần liên tiếp từ 1 IP duy nhất mới đưa vào diện nghi vấn (thay vì 5 lần). Người dùng gõ nhầm 1-14 lần hoàn toàn không bị ảnh hưởng.
        - `tokenReuse`: Tối thiểu $\ge 5$ lần lặp lại từ 1 IP mới nghi vấn đánh cắp token (thay vì chỉ 1 lần). Chống tuyệt đối tình trạng mở 2 tab trình duyệt bị chặn.
        - `malformed`: Tối thiểu $\ge 8$ requests mang payload độc hại (thay vì 3 lần).
    + **Mô hình đánh giá bất thường (`src/Backend/modules/aiops/anomaly.detector.js`):**
      * **Vector 1 (Auth):** `bruteForceThreshold = Math.max(25, Math.round(N * 0.025))`. Với $< 25$ lần lỗi: chỉ tính điểm thông thường (tối đa 15 điểm), tuyệt đối không báo động đỏ. `tokenReuseAttacks` chỉ báo động khi $\ge 5$ lần; 1-4 lần chỉ tính điểm nhẹ 5-20 điểm.
      * **Vector 2 (Traffic):** Yêu cầu cả 2 điều kiện: lưu lượng tuyệt đối $\ge 300$ req/phút VÀ tỷ lệ tăng vọt $\ge 3.5\times$ đường chuẩn baseline mới đánh giá rủi ro DDoS.
      * **Vector 3 (Exploit):** Ngưỡng cảnh báo nâng lên $\ge 8$ mẫu độc hại; 1-7 mẫu chỉ cho tối đa 25 điểm an toàn.
      * **Vector 4 (Resource):** Nới rộng ngưỡng trễ Event Loop lên $\ge 250$ms (nghiêm trọng khi $\ge 400$ms). Đặc biệt: áp dụng bẫy cỡ mẫu tối thiểu `minRequestsFor5xx = 10` trước khi tính tỷ lệ lỗi 5xx, triệt tiêu 100% bẫy 1 request lỗi khiến tỷ lệ thành 100%.
      * **Điều kiện kích hoạt Bảo Trì Khẩn Cấp (EMERGENCY_MAINTENANCE):** Áp dụng nguyên tắc khủng hoảng đa trụ cột (`severeResourceCrisis`): Chỉ đề xuất khi `resourceScore >= 85` VÀ có sự sụp đổ đồng thời của ít nhất 2 trụ cột tài nguyên cốt lõi (Lag $\ge 70$ và 5xx $\ge 70$, hoặc Lag $\ge 70$ và RAM $\ge 70$, hoặc RAM $\ge 70$ và 5xx $\ge 70$).
      * **Phân cấp Composite Tier nới rộng:** $< 40$: NORMAL (Bình thường); $40 - 69$: ELEVATED (Giám sát nội bộ, người dùng không bị can thiệp); $70 - 84$: WARNING; $\ge 85$: CRITICAL.
- **4. Kiểm Định Chất Lượng Toàn Diện:**
  - **Backend Test Suite (`test:v2`):** **51/51 tests PASS 100%** trong 1.98s.
  - **Backend Unit Test Suite (`tests/unit/*.test.js`):** **28/28 tests PASS 100%** trong 1.10s.
  - **Admin-web Test Suite:** **41/41 tests PASS 100%**.
  - **Tổng toàn hệ thống:** **120/120 tests PASS 100%**.

### 11.61. Thẻ Tình Trạng Vận Hành Hệ Thống Tại AIOps, Nút Kết Thúc Bảo Trì & Quản Lý Lịch Trình Chống Xung Đột Tại Broadcast (2026-10-04)
- **1. Quyết Định Chiến Lược & Yêu Cầu Cốt Lõi Của PO:**
  - **Yêu cầu 1 (AIOps Sentinel - Thẻ Tình Trạng Hệ Thống):** Thêm 1 thẻ/tab trực tiếp phía trên tab *Quy Mô Người Dùng Mục Tiêu & Mô Hình Chịu Tải (Target Concurrency Scaler)* hiển thị tình trạng thực tế của toàn hệ thống:
    * Khi hệ thống hoạt động ổn định: Hiển thị trạng thái **"Đang hoạt động"** với **Badge màu xanh lá nhạt** (`bg-emerald-100 text-emerald-800 border-emerald-300`).
    * Khi hệ thống đang trong phiên bảo trì: Hiển thị trạng thái **"Đang bảo trì"** (kèm huy hiệu phân loại Khẩn cấp/Kỹ thuật, lý do bảo trì, thời điểm kích hoạt và nút điều hướng tới trang Điều Hành Bảo Trì).
  - **Yêu cầu 2 (Broadcast - Nút Kết Thúc Bảo Trì, Giờ Kết Thúc Dự Kiến & Chống Xung Đột Lịch Trình):**
    * Tab *Kích Hoạt Bảo Trì Tức Thì*: Khi hệ thống đang ở chế độ bảo trì, bổ sung nút nổi bật **"Kết Thúc Bảo Trì — Khôi Phục Hệ Thống"**, đồng thời ẩn hoàn toàn các nút bật bảo trì để tránh thao tác vô lý hoặc gây xung đột.
    * Tab *Lên Lịch Thời Điểm Bảo Trì*: Bổ sung input chọn **"Thời điểm kết thúc bảo trì (Dự kiến)"** (`scheduledEndAt`).
    * Cơ chế đồng bộ & Chống xung đột trạng thái (State-Aware Conflict Prevention): Khi hệ thống đang trong phiên bảo trì trực tiếp (`active === true`), giao diện Admin-web tự động khóa form lên lịch mới để tránh tình trạng cài đặt phiên bảo trì chồng chéo, xung đột với phiên đang diễn ra; Backend kiểm tra tính hợp lệ `scheduledEndAt > scheduledAt`, từ chối nhận lịch khi đang bảo trì, và tự động kích hoạt bộ hẹn giờ kết thúc (`_autoEndTimer`) khi tới giờ hẹn.
- **2. Kiến Trúc Kỹ Thuật & Giải Pháp Triển Khai Backend:**
  - **Nâng cấp `MaintenanceManager` (`src/Backend/core/resilience/maintenance.manager.js`):**
    * Mở rộng hàm `scheduleMaintenance({ scheduledAt, scheduledEndAt, reason, isEmergency, createdBy })`:
      - Chặn xung đột: `if (this.active) throw new Error('Hệ thống hiện đang trong phiên bảo trì trực tiếp. Vui lòng kết thúc bảo trì trước khi lên lịch trình mới.');`
      - Kiểm định thời gian: Bắt buộc `new Date(scheduledEndAt) > new Date(scheduledAt)` nếu có cung cấp `scheduledEndAt`.
      - Lưu trữ `scheduledEndAt` trong payload trạng thái `this.scheduled`.
      - Tự động kết thúc bảo trì thông minh (`_autoEndTimer`): Khi bộ hẹn giờ `_scheduledTimer` kích hoạt phiên bảo trì tại `scheduledAt`, hệ thống tự động lập timer `_autoEndTimer` căn theo `scheduledEndAt`. Khi hết thời gian bảo trì dự kiến, hệ thống tự động gọi `this.setMaintenance(false, ...)` mở lại hệ thống cho người dùng mà không đòi hỏi thao tác thủ công của kỹ sư trực.
      - Hủy timer tự động kết thúc nếu Admin chủ động tắt bảo trì hoặc hủy lịch hẹn sớm.
  - **Controller & API Routes (`src/Backend/modules/admin/admin.controller.js`):**
    * Tiếp nhận và truyền tham số `scheduledEndAt` an toàn từ `req.body` xuống `scheduleMaintenance()`.
- **3. Kiến Trúc Giao Diện & Trải Nghiệm Admin-web:**
  - **AIOps Sentinel (`src/Admin-web/src/pages/system/AIOpsPage.jsx`):**
    * Quản lý state `maintenanceStatus`, nạp trạng thái song song qua `adminApi.getMaintenanceStatus()`.
    * Lắng nghe sự kiện Socket.io `admin.maintenance_changed` và `system.maintenance_changed` cập nhật tức thời thời gian thực (Zero-refresh).
    * Thẻ Tình Trạng Hệ Thống đặt nổi bật ngay trên khối Target Concurrency Scaler:
      - Khi bình thường: Badge xanh lá nhạt chuẩn nhận diện PO `bg-emerald-100 text-emerald-800 border-emerald-300`, hiển thị "Tình Trạng Hệ Thống: Đang hoạt động".
      - Khi bảo trì: Badge màu hổ phách/đỏ "Đang bảo trì", hiển thị lý do, thời điểm bắt đầu và liên kết nhanh sang `/broadcast`.
  - **Điều Hành Bảo Trì & Phát Thông Báo (`src/Admin-web/src/pages/system/BroadcastPage.jsx`):**
    * Cột Trái ("Kích Hoạt Bảo Trì Tức Thì"):
      - Khi `active === false`: Hiển thị form nhập lý do, checkbox khẩn cấp và nút Bật Bảo Trì.
      - Khi `active === true`: Ẩn toàn bộ nút bật bảo trì, hiển thị thẻ thông tin phiên bảo trì đang diễn ra và nút hành động đơn nhất **"Kết Thúc Bảo Trì — Khôi Phục Hệ Thống"** (`bg-emerald-600 hover:bg-emerald-700`).
    * Cột Phải ("Lên Lịch Thời Điểm Bảo Trì"):
      - Khi `active === true`: Thay thế form bằng hộp cảnh báo màu hổ phách "Chế độ bảo trì đang kích hoạt", ngăn chặn tạo lịch trùng lặp và hướng dẫn kết thúc phiên bảo trì trước.
      - Khi `active === false`: Lưới 2 cột cho phép chọn *Thời điểm bắt đầu* và *Thời điểm kết thúc (Dự kiến)*, kèm ràng buộc `min` datetime và xác thực `end > start`.
      - Khi đã có lịch hẹn: Hiển thị đầy đủ cả thời điểm bắt đầu và thời điểm kết thúc dự kiến kèm nút hủy lịch.
- **4. Kiểm Định Chất Lượng Toàn Diện:**
  - **Backend Unit Tests (`src/Backend/tests/unit/admin.priority.maintenance.test.js`):** Bổ sung 3 test cases (9, 10, 11) kiểm tra `scheduledEndAt`, thời gian hợp lệ và chặn xung đột khi bảo trì trực tiếp $\rightarrow$ **11/11 tests PASS 100%**.
  - **Backend Multi-Vector Tests (`src/Backend/tests/v2/aiops.multivector.test.js`):** **12/12 tests PASS 100%**.
  - **Admin-web Test Suite (`src/Admin-web/src/tests/`):** 7 file kiểm thử với **45/45 tests PASS 100%** (trong đó `aiops.page.test.jsx` đạt 13/13 tests và `broadcast.page.test.jsx` đạt 8/8 tests).
  - **Tổng toàn hệ thống:** **68/68 tests PASS 100%** không một lỗi hồi quy.

### 11.62. Bật/Tắt Từng Vector Rủi Ro Kèm Popup Xác Nhận & Bộ Lọc Thời Gian Xu Hướng Đa Mức Ưu Tiên Tuyệt Đối Tại AIOps Sentinel (2026-10-04)
- **1. Quyết Định Chiến Lược & Yêu Cầu Cốt Lõi Của PO:**
  - **Yêu cầu 1 (Khối 4 Vector Rủi Ro):**
    * Bổ sung nút BẬT/TẮT độc lập cho từng vector trong 4 vector rủi ro (`auth`, `traffic`, `exploit`, `resource`).
    * **Nguyên tắc khi TẮT (Measure Only — Zero Impact):** Hệ thống VẪN TIẾP TỤC ĐO LƯỜNG và hiển thị sub-score độc lập của vector đó trên UI để Admin quan sát, nhưng **tuyệt đối KHÔNG tính vector bị tắt vào Threat Score tổng hợp** (Threat Score chỉ tính trên các vector đang bật) và **KHÔNG kích hoạt các biện pháp phòng vệ tự động** (như chặn IP, rate limit hay đề xuất bảo trì khẩn cấp) của vector đó.
    * **Quy tắc Popup xác nhận (Always Confirm):** Bắt buộc phải luôn xuất hiện Popup (`ConfirmModal`) cảnh báo và yêu cầu xác nhận trước khi thực hiện chuyển đổi trạng thái BẬT hoặc TẮT bất kỳ vector nào.
  - **Yêu cầu 2 (Biểu Đồ Xu Hướng 4 Vectơ Rủi Ro Độc Lập):**
    * **Bộ select thời gian nhanh (Presets):** Cho phép quan sát xu hướng theo năm (12 tháng qua), tháng (30 ngày qua), ngày (24 giờ qua), và thời gian thực (10 phút — 60 mẫu gần nhất).
    * **Bộ lọc khoảng thời gian tùy biến chi tiết (Precision Range Picker):** Cho phép người dùng chọn chi tiết chính xác từ năm đến năm, từ tháng đến tháng, từ ngày đến ngày.
    * **Quy tắc Ưu Tiên Cốt Lõi (PO Priority Rule):** Phải **ƯU TIÊN BỘ LỌC CHỌN CHÍNH XÁC THAY VÌ BỘ SELECT** nếu cả 2 bộ lọc đều được áp dụng đồng thời. Khi bộ lọc chính xác đang kích hoạt, dữ liệu biểu đồ và tham số truy vấn backend bắt buộc lấy theo khoảng thời gian chính xác `from` $\rightarrow$ `to`, bộ select nhanh tạm thời được bỏ qua kèm chỉ dẫn trực quan cho Admin.
- **2. Kiến Trúc Kỹ Thuật Backend:**
  - **Anomaly Detector (`src/Backend/modules/aiops/anomaly.detector.js`):**
    * Bổ sung state `vectorConfig = { auth: true, traffic: true, exploit: true, resource: true }`.
    * Cung cấp các phương thức `setVectorEnabled(vectorName, isEnabled)` và `setVectorConfig(newConfig)`.
    * Trong `evaluate(sample)`:
      - Tính toán điểm số thô độc lập cho cả 4 vector để phục vụ đo lường.
      - Composite `threatScore`: Chỉ lấy giá trị lớn nhất trong số các vector có trạng thái `this.vectorConfig[v] === true`. Nếu tất cả vector bị tắt, `threatScore` trả về mức an toàn tối thiểu (5 điểm).
      - `vectorDefenses`: Khi vector bị tắt, tự động đặt `disabled: true`, `defenseAction: 'MONITOR'`, và `status: 'NORMAL'`.
      - Ràng buộc khủng hoảng tài nguyên (`severeResourceCrisis`): Bắt buộc kiểm tra `this.vectorConfig.resource === true` mới được đề xuất bảo trì khẩn cấp.
      - Trả về trường `vectorConfig` trong kết quả đánh giá để đồng bộ luồng Stream.
  - **AIOps Service (`src/Backend/modules/aiops/aiops.service.js`):**
    * Lưu trữ cấu hình `vector_toggles` bền vững vào CSDL PostgreSQL qua `AIOpsRepository.setSetting/getSetting`.
    * `toggleVector(vectorName, isEnabled)`: Cập nhật Detector, lưu vào CSDL, và phát sóng sự kiện thời gian thực `admin.vector_config_changed` qua Socket.io.
    * `getHistory({ range, from, to })`: Hỗ trợ đa dạng khung thời gian (`realtime`, `day`, `month`, `year`) kết hợp bộ nội suy toán học `interpolateTimeline`, và thực thi nghiêm ngặt PO Priority Rule: Nếu có `from` và `to` thì ưu tiên truy vấn theo khoảng chính xác, bỏ qua `range`.
  - **Controller & Routes (`src/Backend/modules/aiops/aiops.controller.js` & `src/Backend/api/admin.routes.js`):**
    * `GET /api/admin/aiops/vectors`: Trả về trạng thái cấu hình hiện tại của 4 vector.
    * `POST /api/admin/aiops/vectors/toggle`: Tiếp nhận payload `{ vector, enabled }` để bật/tắt vector.
    * Nâng cấp `GET /api/admin/aiops/history`: Tiếp nhận các query params `range`, `from`, `to`.
- **3. Kiến Trúc Giao Diện & Trải Nghiệm Admin-web:**
  - **AIOps API Client (`src/Admin-web/src/api/aiops.api.js`):**
    * Bổ sung các hàm `getVectorConfig()`, `toggleVector(vector, enabled)`.
    * Nâng cấp `getHistory(params)` tự động chuyển tiếp `range`, `from`, `to` qua `URLSearchParams`.
  - **AIOps Sentinel Page (`src/Admin-web/src/pages/system/AIOpsPage.jsx`):**
    * **Khối 4 Vector Rủi Ro:**
      - Mỗi thẻ vector trang bị Toggle Switch kèm nhãn trạng thái và accessibility role (`data-testid="toggle-vector-<key>"`).
      - Khi click toggle: Luôn mở `ConfirmModal` xác nhận hành động BẬT hoặc TẮT, giải thích rõ nguyên tắc "Vẫn đo lường nhưng không tính vào Threat Score".
      - Khi vector TẮT: Hiển thị Banner cảnh báo màu vàng nhạt `Chế độ chỉ đo lường — Bỏ qua khỏi Threat Score`, thanh tiến trình chuyển màu xám và huy hiệu phòng vệ hiển thị `Đã tắt phòng vệ — Chỉ đo lường`.
    * **Khối Biểu Đồ Xu Hướng 4 Vectơ Rủi Ro:**
      - Tiêu đề biểu đồ động tự thích ứng theo khung thời gian đang chọn (Thời gian thực, 24 giờ qua, 30 ngày qua, 12 tháng qua, hoặc Tùy biến chính xác).
      - Hàng 1 (Presets): 4 nút chọn nhanh `Thời gian thực (10 phút)`, `Ngày (24 giờ qua)`, `Tháng (30 ngày qua)`, `Năm (12 tháng qua)`.
      - Hàng 2 (Precision Range Picker): Bộ chọn chế độ (Theo Ngày, Theo Tháng, Theo Năm), 2 input `Từ` và `Đến` kèm các loại input tương ứng (`date`, `month`, `number`), nút `Lọc Chính Xác` và nút `Xóa bộ lọc`.
      - **Banner Ưu Tiên Bộ Lọc Chính Xác:** Khi áp dụng khoảng thời gian chi tiết, banner màu vàng hổ phách nổi bật khẳng định quyền ưu tiên tuyệt đối của bộ lọc chính xác, làm mờ các nút preset và cung cấp nút 1-click quay lại dùng bộ select nhanh.
      - Lắng nghe Socket.io `admin.vector_config_changed` đồng bộ trạng thái toggle tức thời giữa nhiều phiên Admin đang mở.
- **5. Hoàn Thiện 5 Yêu Cầu Cốt Lõi Về Biểu Đồ Xu Hướng & Dữ Liệu Thực Tế 100% (AIOps Sentinel):**
  - **Dữ Liệu Thật 100% — Loại bỏ triệt để mọi cơ chế Fake/Synthetic Data (Yêu cầu 2 của PO):**
    * Backend Service (`src/Backend/modules/aiops/aiops.service.js`): Xóa bỏ hoàn toàn các hàm sinh dữ liệu giả lập (`_generateDayHistory`, `_generateMonthHistory`, `_generateYearHistory`, `_generateCustomRangeHistory`). Viết lại hàm `getHistory({ range, from, to })` chỉ lọc đúng các mẫu thực tế đã được hệ thống ghi nhận (`this._history`).
    * Nếu trong khoảng thời gian người dùng chọn không có mẫu thực tế nào (hoặc hệ thống chưa chạy thời điểm đó), Backend trả về `[]`.
    * Frontend (`src/Admin-web/src/pages/system/AIOpsPage.jsx`): Tích hợp Empty State trung thực, thông báo rõ ràng "Không có dữ liệu đo lường trong khoảng thời gian đã chọn (Hệ thống cam kết 100% dữ liệu thực tế, không sinh dữ liệu ảo giả lập)", kèm nút 1-click quay về thời gian thực.
  - **Tooltip Chi Tiết Ngày Tháng Năm Giờ Phút Giây (Yêu cầu 1 của PO):**
    * Thêm tiện ích `formatFullDateTime` (`src/Admin-web/src/utils/format.js`) xuất chuỗi chuẩn hóa `DD/MM/YYYY HH:mm:ss` theo múi giờ `Asia/Ho_Chi_Minh`.
    * Cập nhật Tooltip SVG: Hiển thị đầy đủ ngày tháng năm giờ phút giây khi rê chuột vào từng điểm mẫu.
  - **Trục X Hiển Thị Số Liệu Rõ Ràng & Độc Lập (Yêu cầu 3 của PO):**
    * Thiết kế `xAxisConfig` useMemo tự động tính toán các mốc phân chia trục X:
      + Bộ chọn nhanh (Presets): Thời gian thực (`1 -> 30 Mẫu`), Ngày (`1 -> 24 Giờ`), Tháng (`1 -> 30 Ngày`), Năm (`1 -> 12 Tháng`).
      + Bộ lọc chính xác (Precision Range): Theo Ngày (`1 -> diffDays Ngày`), Theo Tháng (`1 -> diffMonths Tháng`), Theo Năm (`fromYear -> toYear`).
    * Vẽ đường trục hoành, các vạch tick nhỏ (`x1={t.x} y1="155" x2={t.x} y2="161"`), text nhãn số liệu (`y="174"`), gridlines dọc mờ định vị thời gian và nhãn đơn vị ở góc phải biểu đồ.
  - **Nút "Làm Mới" Bộ Lọc Chính Xác (Yêu cầu 4 của PO):**
    * Bổ sung nút "Làm mới" (`data-testid="refresh-custom-range-btn"`) ngay cạnh nút "Lọc Chính Xác". Khi click, xóa sạch input `Từ/Đến`, hủy trạng thái applied và tự động đồng bộ lại preset đang chọn.
  - **Loại Bỏ Hoàn Toàn Chữ Thừa `_toggle_drop_down` (Yêu cầu 5 của PO):**
    * Thay thế mã icon Material Symbols bị lỗi ligature font (`history_toggle_drop_down`) bằng icon chuẩn quốc tế `schedule`, loại bỏ 100% tình trạng font fallback hiển thị text `_TOGGLE_DROP_DOWN`.
  - **Kiểm Thử Toàn Diện Sau Nâng Cấp:**
    * Backend unit tests: **7/7 tests PASS 100%** (bao gồm test lọc dữ liệu thật và trả về rỗng khi không có mẫu).
    * Backend multivector integration tests: **12/12 tests PASS 100%**.
    * Admin-web unit tests: **52/52 tests PASS 100%** (bổ sung tests 5.19 & 5.20 kiểm tra nút Làm Mới, vạch Trục X và icon schedule).
    * Toàn bộ hệ thống: **95/95 tests PASS 100%**.

- **6. Hệ Thống Global Floating Alert Toast Trong Admin-web & Bảo Toàn Icon Chuông Thông Báo (🔔):**
  - **Chuyển Đổi Toàn Bộ Thông Báo Về Dạng Alert Nổi (Floating Toast Alert):**
    * Tạo `AlertContext` & `AlertProvider` (`src/Admin-web/src/store/alert.context.jsx`): Cung cấp các tiện ích `showAlert`, `success`, `error`, `warning`, `info`, `removeAlert`, `clearAllAlerts`, tự động dọn timer và hỗ trợ hook `useAlertSafe` tránh lỗi khi chạy unit test.
    * Tạo Component `AlertToast` & `AlertContainer` (`src/Admin-web/src/components/common/AlertToast.jsx`): Hiển thị cố định tại góc trên bên phải màn hình (`fixed top-20 right-6 z-[9999]`). Thẻ AlertItem trang bị icon tương ứng theo 4 cấp độ, hiệu ứng trượt mượt mà (`slide-in-from-right-6`), nút đóng nhanh "x" và thanh tiến trình thời gian (progress bar) tự đóng sau 4.5-6 giây.
    * Tích hợp ở cấp ứng dụng cao nhất (`src/Admin-web/src/App.jsx`): Bọc `<AlertProvider>` và `<AlertContainer />` bên ngoài RouterProvider để mọi trang, mọi route đều hiển thị Alert nổi bất kể người dùng cuộn ở đầu trang, giữa trang hay đáy trang.
  - **Liên Kết Alert Toast Trên Các Trang Chức Năng:**
    * `AIOpsPage.jsx`: Chuyển đổi toàn bộ phản hồi thao tác (`feedback`) và socket chặn đứng tấn công sang `alert.success` / `alert.error`.
    * `BroadcastPage.jsx`: Chuyển đổi toàn bộ phản hồi bật/tắt bảo trì khẩn cấp, lên lịch và phát thông báo sang `alert.success` / `alert.error`.
    * `CategoryPage.jsx`: Thay thế các popup thô `window.alert` bằng các thông báo Alert Toast sang trọng, hiển thị Alert khi lưu/xóa/đồng bộ danh mục.
    * `UserListPage.jsx`: Kích hoạt Alert Toast khi vô hiệu hóa, kích hoạt hoặc xóa tài khoản người dùng.
  - **Bảo Toàn Nguyên Vẹn Hoạt Động Của Icon Chuông Thông Báo (🔔) Trên Header:**
    * Chiếc chuông thông báo trên Header (`src/Admin-web/src/components/layout/Header.jsx`) giữ nguyên vẹn 100% tính năng: Badge đếm số đỏ chưa đọc (như số 14), dropdown xem danh sách cảnh báo từ CSDL, nút làm mới danh sách, và đánh dấu đã đọc.
    * Đồng bộ thời gian thực: Khi Socket.io nhận sự kiện `admin.notification` hoặc `admin.security_alert`, hệ thống vừa tăng badge số đếm trên chuông, vừa bắn Alert Toast nổi trên màn hình để Admin nắm bắt tức thời.
  - **Kiểm Thử Toàn Diện Hệ Thống Alert:**
    * Tạo bộ test mới `src/Admin-web/src/tests/alert.system.test.jsx`: Kiểm thử đầy đủ 5 trường hợp (bắn success, error/warning/info xếp chồng, bấm 'x' đóng thủ công, tự đóng sau duration, và kiểm tra tính ổn định của icon chuông cùng badge 14).
    * Toàn bộ Admin-web Test Suite: **57/57 tests PASS 100%** trên cả 8 file kiểm thử.
    * Toàn bộ hệ thống: **100/100 tests PASS 100%**.

### 11.60. Tối Ưu Hóa Trải Nghiệm & Tính Minh Bạch AIOps Sentinel & Nhật Ký Kiểm Toán (2026-10-04)
- **1. Thiết Kế Lại Toàn Diện Popup Xác Nhận (ConfirmModal):**
  - Khắc phục triệt để lỗi nút "Xác nhận" bị tàng hình do phụ thuộc CSS variable không tồn tại trong Tailwind CSS 4.
  - Thiết kế lại `src/Admin-web/src/components/common/ConfirmModal.jsx` theo phong cách hiện đại: Hộp thoại bo góc mềm mại (`rounded-2xl bg-white shadow-2xl border border-slate-200`), badge icon tròn theo ngữ nghĩa (Xanh Emerald cho BẬT/kích hoạt, Đỏ cho TẮT/nguy hiểm), nút Close (x) ở góc trên, hộp thông điệp bo góc dễ đọc và 2 nút "Hủy bỏ" & "Xác nhận..." cân đối, rõ ràng, hỗ trợ phím Escape và hiệu ứng loading spinner.
- **2. Điều Tra & Khắc Phục Triệt Để Bất Thường Đăng Nhập 30 lần thất bại/10s (Auth Brute-force):**
  - **Nguyên nhân gốc rễ (Root Cause):** Bộ kiểm thử `src/Backend/tests/unit/aiops.service.test.js` khi giả lập 30 lần `collector.recordFailedLogin()` đã không mock repository, dẫn đến việc instance test kết nối thẳng vào CSDL PostgreSQL thật qua `defaultAIOpsIncidentRepository`. Mỗi lần chạy test suite, hệ thống tự động ghi thêm bản ghi sự cố `AUTH_BRUTE_FORCE` (30 lần thất bại/10s) vào bảng CSDL `aiops_incident`. Khi PO đăng nhập thật và mở trang AIOps, bảng RCA truy vấn CSDL và hiển thị lại toàn bộ các bản ghi giả lập này.
  - **Khắc phục triệt để:** Cách ly hoàn toàn test suite bằng mock repository in-memory, tuyệt đối không chạm CSDL thật; đồng thời thực hiện dọn sạch các bản ghi giả lập rác trong CSDL và bổ sung logic ghi nhận tên tài khoản mục tiêu (`req.body?.username || req.body?.email`) khi có tấn công dò mật khẩu thật.
- **3. Bổ Sung Alert Toast Thông Báo Khi Nhấn Nút "Làm Mới" AIOps:**
  - Trong `AIOpsPage.jsx`, xây dựng hàm `handleManualRefresh` kích hoạt tải lại dữ liệu AIOps và sự cố CSDL đồng thời phát Alert Toast `alert.success('Đã làm mới dữ liệu AIOps Sentinel thành công!')` giúp Quản trị viên nhận biết phản hồi hệ thống tức thì.
- **4. Bảng Nhật Ký Kiểm Toán (Audit Log) Hiển Thị Tài Khoản Kèm IP Tương Ứng:**
  - Backend: Cập nhật `queryAuditLogs` trong `admin.repository.js` lấy địa chỉ IP mới nhất từ bảng `refreshtoken` (`account.refreshtoken.ip_address`), đồng thời truyền `ip` qua middleware và sự kiện Socket.io `audit_activity`.
  - Frontend: Trong `AuditLogPage.jsx`, cột **TÀI KHOẢN** hiển thị tên tài khoản, UID và địa chỉ IP (`IP: 127.0.0.1`) với icon router nổi bật, định dạng font mono chuyên nghiệp.
- **5. Bảng RCA Hiển Thị Đối Tượng Vi Phạm Kèm Cả IP Và Tên Tài Khoản Vi Phạm:**
  - Backend: `feature.collector.js` khi bắt lỗi 401 trên route login trích xuất tài khoản mục tiêu đưa vào `ipStat.targetAccount` và map vào `suspectActors`.
  - Frontend: Bảng RCA trong `AIOpsPage.jsx` tại cột 2 "Đối tượng vi phạm (Actor)" giờ đây hiển thị rõ ràng địa chỉ IP vi phạm (`IP: 127.0.0.1`), đi kèm huy hiệu tên tài khoản (`TK: admin` hoặc `Khách vãng lai / Ẩn danh`) và endpoint mục tiêu.
- **6. Nghiệm Thu & Kiểm Thử:**
  - Admin-web Test Suite: **57/57 tests PASS 100%**.
  - Backend Operations & AIOps Test Suites: **100% PASS**.
  - Production Build (Vite): Thành công 100% với 0 lỗi cú pháp.

### 11.61. Khắc Phục Triệt Để Các Lỗ Hổng Logic Làn Ưu Tiên Admin & Chặn IP (2026-10-04)
- **1. Xóa Bỏ Hoàn Toàn Làn Ưu Tiên Dựa Trên Dữ Liệu Client Tự Khai:**
  - Nguyên tắc cốt lõi (Data_Security.md): **Quyền ưu tiên chỉ được cấp dựa trên điều Server tự kiểm chứng được**. Thứ client tự gửi chỉ dùng làm nhãn phục vụ thống kê/telemetry (`req.isAdminWebClient`).
  - `src/Backend/middleware/admin-priority.middleware.js`: Bỏ hoàn toàn nhánh cấp `req.isAdmin = true` cho `/auth/login` và `/auth/refresh` khi client gửi header `x-client-platform: admin-web` hoặc Origin/Referer chứa domain admin.
- **2. Xóa Bỏ Hoàn Toàn Fast-Lane 2 Bỏ Qua Kiểm Tra IP Bị Cách Ly Trong AIOps:**
  - `src/Backend/modules/aiops/aiops.quarantine.js`: Xóa trọn khối Fast-lane 2 (trước đây bỏ qua kiểm tra IP bị cách ly nếu `username` chứa `"admin"`, `email === 'admin'` hoặc `isAdminWebClient`).
  - Mọi request từ IP đang bị phong tỏa khi gửi tới `/api/auth/login` đều bị chặn đứng với HTTP 403 `AIOPS_QUARANTINED`, vô hiệu hóa nguy cơ kẻ tấn công từ IP bị cách ly tiếp tục brute-force tài khoản admin hoặc tài khoản thường chứa chuỗi "admin" (như `badminton99`).
- **3. Chuyển Đổi Sang Xác Thực Chữ Ký Số JWT Thật Sự (`jwt.verify`):**
  - Trong `admin-priority.middleware.js` và `rate-limiter.js`: Thay thế hoàn toàn `jwt.decode` bằng `jwt.verify(token, secret)` với secret thật từ cấu hình server. Các token giả mạo mang payload `{ role: "admin" }` không ký hoặc ký sai secret bị loại bỏ 100%.
  - Khóa khẩn cấp `x-emergency-admin-key`: Chuyển phép so sánh chuỗi sang `crypto.timingSafeEqual` với kiểm tra độ dài buffer chống tấn công Timing Attack.
- **4. Cơ Chế Đăng Nhập Quản Trị Viên Khi Hệ Thống Bảo Trì / Quá Tải:**
  - `src/Backend/middleware/maintenance.middleware.js`: Cho phép route `/api/auth/login` đi qua lớp bảo trì để tiếp nhận thông tin xác thực.
  - `src/Backend/modules/auth/auth.service.js`: Trong hàm `login`, sau khi đã xác thực mật khẩu bcrypt thành công: Nếu hệ thống đang bật chế độ bảo trì và tài khoản KHÔNG PHẢI là Quản trị viên (`idrole !== 1` và `rolename !== 'admin'`), server ném lỗi HTTP 503 `MAINTENANCE_MODE`. Chỉ tài khoản Quản trị viên đã kiểm tra credentials trong CSDL mới được cấp token và đăng nhập để cứu hộ hệ thống.
- **5. Gắn Bộ Giới Hạn Tần Suất Đăng Nhập (`authLimiter`):**
  - `src/Backend/api/auth.routes.js`: Gắn trực tiếp middleware `authLimiter` (50 request / 15 phút) vào toàn bộ 8 endpoint xác thực công khai: `/register/send-otp`, `/register/verify-otp`, `/register`, `/login`, `/refresh`, `/forgot-password`, `/verify-otp`, `/reset-password`.
  - `src/Backend/middleware/rate-limiter.js`: Xóa bỏ các kẽ hở trong hàm `skip` của `authLimiter` (không còn bỏ qua theo `req.isAdmin` hay `req.originalUrl.includes('/admin')` dễ bị bypass bằng query string). `generalLimiter` chỉ miễn trừ khi token có chữ ký hợp lệ do server phát hành.
- **6. Nghiệm Thu & Kiểm Thử TDD Khép Kín:**
  - `src/Backend/tests/unit/aiops.quarantine.test.js`: Đảo ngược ca 10 (IP cách ly mang `isAdminWebClient` bị chặn 403), bổ sung ca 9 (IP cách ly gửi username admin bị chặn 403), ca 11 (Admin có server-verified credentials được qua): **12/12 tests PASS 100%**.
  - `src/Backend/tests/unit/admin.priority.maintenance.test.js`: Kiểm thử token giả mạo, token thật ký đúng, header tự khai không cấp isAdmin, khóa khẩn cấp timingSafeEqual, route login qua lớp bảo trì: **17/17 tests PASS 100%**.
  - Toàn bộ suite AIOps (Collector, Detector, Service): **27/27 tests PASS 100%**.
  - Toàn bộ suite v2 (Multi-vector, Resilience, Auth lifecycle, Admin operations, Sync engine, Core scheduler): **58/58 tests PASS 100%**.
  - Admin-web Vitest: **57/57 tests PASS 100%**.
  - Cập nhật tài liệu: Chuyển `SOAT_UU_TIEN_ADMIN_VA_CHAN_IP.md` sang `docs/superpowers/backend/DA-XONG/` với trạng thái hoàn tất vá lỗi toàn diện.

### 11.62. Phê Duyệt Thông Báo Client-app Dùng Quyền PACKAGE_USAGE_STATS Nhắc Ghi Sau Khi Dùng App Ngân Hàng (2026-10-04)
- **1. Quyết định của Product Owner (PO) về Quyền riêng tư & Nghị định 13/2023/NĐ-CP:**
  - **Đồng ý với Client-app (Không yêu cầu thêm):** Tính năng nhắc nhở ghi chép sau khi dùng app ngân hàng $\ge$ 20s (MB Bank, MoMo, ZaloPay) chạy 100% On-Device Offline trên Android (`PACKAGE_USAGE_STATS`, WorkManager 15p).
  - Không truyền bất kỳ dữ liệu nào ra mạng hay lưu trữ lên server; có màn hình đồng ý bắt buộc liệt kê rõ 3 app; công tắc riêng trong Cài đặt (mặc định TẮT); tự động xóa bản ghi cục bộ sau 30 ngày hoặc khi đăng xuất. Đáp ứng đầy đủ cam kết Data Minimization và quy định pháp luật.
- **2. Đồng bộ Nguồn sự thật (Single Source of Truth):**
  - Cập nhật [`docs/AI/LogicBusinessAI.md`](docs/AI/LogicBusinessAI.md) tại Chức năng 3 bổ sung nguồn thứ 3: *"nhắc ghi sau khi dùng app ngân hàng $\ge$ 20s (quyền `PACKAGE_USAGE_STATS`, 100% on-device offline)"* bên cạnh 2 nguồn đã có (*đọc thông báo biến động* và *chia sẻ ảnh biên lai*).
  - Cập nhật [`docs/progress/Client-app.md`](docs/progress/Client-app.md) tại Mục 15 ghi nhận kiến trúc và thiết kế tính năng đang được Client-app xây dựng.
  - Lưu giữ `CLIENT_NHAC_SAU_APP_NGAN_HANG.md` tại [`docs/superpowers/backend/CAN-LAM/`](docs/superpowers/backend/CAN-LAM/) để Client-app theo dõi quá trình xây dựng và nghiệm thu chức năng trên thiết bị di động.
  - Thư mục `docs/superpowers/backend/CAN-LAM/` ghi nhận 1 mục đang triển khai tại Client-app (Mục 34). Backend hoàn tất 100% trách nhiệm tư vấn & bảo mật.

### 11.63. Khắc Phục Sự Cố Real-time Socket.IO & Nâng Cấp Bộ Chuẩn Hóa CORS Động Cho Vercel/Render (2026-10-04)
- **1. Bối cảnh & Nguyên nhân gốc rễ:**
  - Audit Log và các màn hình Admin-web (Dashboard, AIOps, Broadcast) bị kẹt ở trạng thái *"🟡 Đang kết nối..."* do `useSocket.js` thiếu fallback URL khi build trên Vercel, khiến client kết nối về Vercel (`https://management-finance-gamma.vercel.app/socket.io/`) và nhận lại file HTML thay vì handshake socket.
  - Vercel Serverless không hỗ trợ chuyển tiếp WebSockets qua `rewrites`. Client bắt buộc phải kết nối trực tiếp tới Render (`https://managementfinance.onrender.com`).
  - Biến môi trường `CORS_ORIGIN` cũ trên Render chỉ cho phép `https://managementfinance-admin.vercel.app`, từ chối domain thực tế `https://management-finance-gamma.vercel.app`.
- **2. Giải pháp kỹ thuật đã triển khai:**
  - **Backend (`src/Backend/config/cors.js`):** Xây dựng bộ chuẩn hóa `isOriginAllowed` và `createCorsOriginValidator` tự động nhận diện tất cả các domain Vercel thuộc dự án (`/^https:\/\/(management-finance|managementfinance)[a-z0-9-]*\.vercel\.app$/`), localhost mọi cổng, và danh sách trong `CORS_ORIGIN`. Áp dụng đồng bộ cho cả Express (`app.js`) và Socket.IO (`core/socket.js`).
  - **Admin-web (`src/Admin-web/src/hooks/useSocket.js`):** Cung cấp fallback URL mặc định an toàn sang `https://managementfinance.onrender.com` khi chạy production; bổ sung cơ chế tự động nạp lại token mới nhất từ `localStorage` và thử lại khi gặp lỗi xác thực `Authentication error`.
  - **Tài liệu triển khai (`docs/Deploy/CloudDeploy.md`):** Cập nhật hướng dẫn cấu hình biến môi trường Vercel (`VITE_API_BASE_URL`, `VITE_SOCKET_URL`), cập nhật mẫu `CORS_ORIGIN`, và phân tích nguyên nhân hiệu năng của gói Free Render (Cold start 30–50s, 0.1 vCPU, 512MB RAM, double proxy hop).
- **3. Kiểm chứng & Đo lường:**
  - Unit test CORS Backend: **6/6 tests PASS 100%** (`tests/unit/cors.test.js`).
  - Toàn bộ test suite Backend: **220/220 tests PASS 100%**.
  - Toàn bộ test suite Admin-web: **57/57 tests PASS 100%**.

### 11.64. Thiết Lập DB Safety Guard, Tách Biệt Test Integration & Thẩm Tra Tính Toàn Vẹn CSDL Supabase (2026-10-05)
- **1. Thẩm tra thực tế CSDL PostgreSQL Supabase Cloud:**
  - Kết nối trực tiếp và kiểm tra `pg_indexes` cùng `information_schema.triggers` trên Supabase Tokyo pooler.
  - **Kết quả: 100% CSDL an toàn, nguyên vẹn, chưa hề bị ảnh hưởng.** Toàn bộ 7 Partial Indexes (`account_Email_key`, `user_Email_key`, `uq_category_default_name`, `uq_category_owner_name`, `idx_bill_previous_bill`, `idx_transaction_bill`, `idx_transaction_goal`) có mệnh đề `WHERE` và 4 Triggers bảo mật (`trg_protect_auditlog`, `trg_protect_transaction`, `trg_check_phone_encrypted`, `trg_check_bank_account_encrypted`) đều đang hoạt động tốt.
- **2. Thiết lập DB Safety Guard & Ràng buộc quy tắc (Rule 10):**
  - Xây dựng `src/Backend/scripts/db-guard.js`: Chặn đứng với Exit code 1 nếu kỹ sư chạy `prisma migrate dev` hoặc `prisma db push` trên CSDL Supabase Cloud hoặc môi trường production, nhằm ngăn ngừa việc Prisma xóa bỏ các Partial Unique Indexes và Triggers.
  - Xây dựng `src/Backend/scripts/verify-db-indexes.js`: Script kiểm tra sức khỏe và tính toàn vẹn của chỉ mục định kỳ (`npm run db:verify-indexes`).
  - Cập nhật `.agents/AGENTS.md` (RULE 10) và `docs/Rule_Project/Rule_project.md` (mục 12.9).
- **3. Chuẩn hóa & Tách biệt Test Suite Backend cho CI/CD:**
  - Tách bài test gọi trực tiếp Google Gemini streaming (`tests/integration/chatbot.api.test.js`) sang script riêng `"test:integration"`.
  - Cấu hình `"test": "node --test tests/unit/**/*.test.js tests/v2/**/*.test.js"` chạy hoàn toàn độc lập/mocked nội bộ: **217/217 tests PASS 100% trong 3.9 giây**, đảm bảo tính ổn định và tốc độ tối ưu cho pipeline CI/CD.
- **4. Đồng bộ Flutter SDK cho Client-app:**
  - Nâng cấp Flutter SDK trên máy trạm từ `3.44.5` lên `3.47.6` (Dart SDK `>= 3.13.0`) để tương thích với `background_downloader: ^9.6.2` (Edge AI Gemma 4 E2B).

### 11.65. Hoàn Tất Đơn 36 (SOAT_SAU_GOP_B38367E): Tăng Cường Bảo Mật, Vá Lách Lớp Bảo Trì & Chuẩn Hóa Cấu Hình Backend (2026-10-05)
- **1. Bối cảnh & Đề xuất từ Client-app:**
  - Sau khi gộp commit `b38367e` (hoàn tất đơn 35), Client-app đã tiến hành rà soát chéo và phát hiện 6 điểm kỹ thuật cần củng cố ở Backend: 1 điểm mức vừa (lách bảo trì bằng query string) và 5 điểm nhẹ về bảo mật cấu hình, cắt tải, CORS và unit test.
- **2. Chi tiết giải pháp kỹ thuật đã triển khai:**
  - **Điểm 1 (Vá lách bảo trì qua query string):** Trong `src/Backend/middleware/maintenance.middleware.js`, tách bỏ triệt để query string `(req.originalUrl || req.path || '').split('?')[0]` và chỉ miễn trừ khi phương thức đúng là `req.method === 'POST'` và đường dẫn là `/api/auth/login`. Chặn hoàn toàn các request bypass như `/api/sync/push?x=/auth/login`.
  - **Điểm 2 (Loại bỏ fallback 'secret' & chốt chặn khởi động):** Xóa bỏ hoàn toàn chuỗi fallback `'secret'` trong `admin-priority.middleware.js` và `rate-limiter.js`. Tại `src/Backend/config/index.js`, thêm cơ chế fail-fast `process.exit(1)` khi khởi động môi trường `production` nếu thiếu biến `JWT_ACCESS_SECRET` hoặc `JWT_REFRESH_SECRET`.
  - **Điểm 3 (Loại bỏ đặc quyền chưa xác thực theo URL path):** Xóa bỏ việc gán `req.isAdmin = true` chỉ dựa vào tiền tố URL `/api/admin/*` tại `admin-priority.middleware.js`. Đồng bộ toàn bộ các tầng (`rate-limiter.js`, `load-shedding.middleware.js`, `retry-guard.middleware.js`, `db-bulkhead.js`, `aiops.quarantine.js`, `feature.collector.js`) kiểm tra nghiêm ngặt `req.isAdmin === true` sau khi đã giải mã token hoặc qua emergency key.
  - **Điểm 4 (Chuẩn hóa nhận diện test của Load Shedding):** Sửa `load-shedding.middleware.js`, loại bỏ vế `process.argv.some(a => a.includes('test'))`, chỉ dựa vào `NODE_ENV === 'test' || Boolean(NODE_TEST_CONTEXT)` nhằm ngăn chặn việc tắt nhầm cơ chế warmup 45s khi mã nguồn nằm trong thư mục có chữ "test".
  - **Điểm 5 (Siết chặt CORS):** Sửa `src/Backend/config/cors.js`, ràng buộc regex cho phép `localhost` và `127.0.0.1` chỉ có hiệu lực ở môi trường `development` (`process.env.NODE_ENV !== 'production'`).
  - **Điểm 6 (Bổ sung Unit Test bảo trì):** Bổ sung 3 ca test (ca 18, 19, 20) trong `tests/unit/admin.priority.maintenance.test.js` kiểm tra toàn diện nhánh bảo trì của `auth.service.login`: User thường bị từ chối với 503 `MAINTENANCE_MODE`, Admin được phép đăng nhập lấy token, và mật khẩu sai trả về 401 không lộ trạng thái bảo trì.
- **3. Đo lường & Nghiệm thu:**
  - `node --test tests/unit/admin.priority.maintenance.test.js`: **20/20 PASS 100%**.
  - Toàn bộ test suite Backend (`rtk npm test`): **220/220 tests PASS 100%** (0 failure).
  - Grep kiểm tra chuỗi `'secret'` trong middleware: **0 kết quả**.
  - Grep kiểm tra `process.argv` trong load-shedding: **0 kết quả**.
  - Chuyển `SOAT_SAU_GOP_B38367E.md` sang `docs/superpowers/backend/DA-XONG/` (tổng cộng 54 tệp hoàn tất trong `DA-XONG/`). Thư mục `CAN-LAM/` ghi nhận 0 mục chờ Backend.

### 11.66. Xây Dựng Hoàn Chỉnh Module Payment (PayOS) & Vòng Đời Gói Premium (2026-10-05)
- **1. Bối cảnh & Nghiệp vụ:**
  - Người dùng cuối khi đăng ký tài khoản thành công luôn mặc định là gói `Basic`.
  - Cung cấp tính năng nâng cấp lên tài khoản `Premium` (mặc định 49,000 VNĐ / 30 ngày) thông qua cổng thanh toán PayOS (VietQR / Ngân hàng).
  - Ngăn chặn triệt để mọi hành vi sửa đổi bất hợp pháp loại tài khoản tại CSDL: Không có API công khai nào cho phép cập nhật `type` hay `premium_expires_at`. Việc kích hoạt quyền Premium hoàn toàn do Webhook PayOS đảm nhiệm sau khi đã xác thực chữ ký số HMAC-SHA256 và đối soát nguyên tử qua Prisma `$transaction`.
- **2. Chi tiết kỹ thuật đã triển khai:**
  - **Migration CSDL DDL (`database/19_create_payment_subscription_tables.sql`):** Bổ sung cột `premium_expires_at` tại bảng `account`; tạo 2 bảng `payment_order` (lưu đơn hàng, orderCode, trạng thái PENDING/PAID, checkoutUrl) và `payment_transaction` (nhật ký giao dịch đối soát, hash SHA-256 webhook). Tuân thủ nghiêm ngặt **Rule 10 (DB Guard)** và **Data_Security.md** (không lưu số thẻ, CVV).
  - **Prisma Schema (`schema.prisma`):** Bổ sung 2 model `payment_order`, `payment_transaction` và cập nhật quan hệ tại `account`. Chạy `prisma generate` an toàn.
  - **Thư viện `@payos/node` & Config:** Cài đặt `@payos/node`; nạp cấu hình `clientId`, `apiKey`, `checksumKey`, `premiumPriceVnd` tại `src/Backend/config/index.js`.
  - **Micro-module Payment (`src/Backend/modules/payment/`):**
    - `payos.client.js`: Singleton bọc PayOS SDK, sinh `orderCode` an toàn dạng số nguyên $\le 2^{53}-1$, tạo link thanh toán VietQR và thẩm tra chữ ký số Webhook HMAC-SHA256 (`verifyWebhookData`).
    - `payment.repository.js`: Thực thi các truy vấn CSDL, sanitize BigInt an toàn JSON, xử lý kích hoạt atomic Prisma `$transaction`.
    - `payment.service.js`: Xử lý tạo đơn hàng, chống Replay Attack (Idempotency), cộng dồn thời hạn 30 ngày (Stacking: nếu tài khoản còn hạn Premium thì `newExpiry = current_expiry + 30 days`), xóa cache xác thực `invalidateAccountCache` và phát sự kiện qua EventBus + Socket.IO realtime.
    - `payment.controller.js`: Xử lý các request/response theo chuẩn `ResponseHandler`.
  - **API Endpoints (`src/Backend/api/payment.routes.js` mounted at `/api/payment`):**
    - `POST /api/payment/create-order` (JWT): Tạo đơn hàng & lấy link thanh toán.
    - `GET /api/payment/order-status/:orderCode` (JWT): Kiểm tra trạng thái đơn hàng.
    - `GET /api/payment/subscription-info` (JWT): Lấy thông tin gói, ngày hết hạn và số ngày còn lại.
    - `GET /api/payment/history` (JWT): Lịch sử mua gói có phân trang.
    - `POST /api/payment/webhook` (Public - PayOS): Tiếp nhận webhook thanh toán, verify HMAC-SHA256.
  - **Cơ chế Lập lịch Daily Hygiene (00:00:00 UTC+7):**
    - Mở rộng `src/Backend/core/scheduler.service.js` với hàm `runDailyPremiumExpirationTask`:
      1. Tự động cảnh báo trước 3 ngày qua EventBus (`payment.expiring_soon`).
      2. Tự động chuyển về `Basic` khi `premium_expires_at <= now`, xóa cache bộ nhớ và phát sự kiện `payment.expired` + Socket.IO hạ cấp.
  - **Tài liệu đặc tả:** Lưu trữ đầy đủ tại [`docs/Payment/PAYMENT_PAYOS_SPEC.md`](docs/Payment/PAYMENT_PAYOS_SPEC.md) và [`docs/Payment/README.md`](docs/Payment/README.md).
- **3. Đo lường & Kiểm thử:**
  - 4 bộ unit test độc lập: `payment.config.test.js`, `payos.client.test.js`, `payment.repository.test.js`, `payment.service.test.js`, `payment.api.test.js`, `payment.scheduler.test.js`.
  - Toàn bộ test suite Backend (`rtk npm test`): **243/243 tests PASS 100%** (0 failure).

### 11.67. Cập Nhật CSDL PostgreSQL Thật (Supabase Tokyo) & Hướng Dẫn Cấu Hình Cổng PayOS Thực Tế (2026-10-05)
- **1. Hoàn tất Cập nhật CSDL PostgreSQL Supabase Thật (100% Real Data):**
  - Thực thi an toàn script `src/Backend/database/19_create_payment_subscription_tables.sql` thông qua `src/Backend/scripts/apply_migration_19.js` kết nối trực tiếp Supabase Cloud (`DIRECT_URL`).
  - Thẩm tra cấu trúc CSDL thực tế:
    - Bảng `account`: Đã có cột `premium_expires_at` (`timestamp without time zone`, NULL).
    - Tạo mới 2 bảng: `payment_order` và `payment_transaction`.
    - Tạo thành công 6 chỉ mục hiệu năng: `idx_account_premium_expires`, `idx_payment_order_account`, `idx_payment_order_status`, `idx_payment_order_code`, `idx_payment_transaction_order`, `idx_payment_transaction_account`.
  - Chạy thẩm tra chỉ mục và triggers (`rtk npm run db:verify-indexes`): **100% Partial Indexes (Soft-delete) và Triggers bảo mật (`trg_protect_auditlog`, `trg_protect_transaction`, `trg_check_phone_encrypted`, `trg_check_bank_account_encrypted`) đều an toàn nguyên vẹn.**
- **2. Kiểm Thử Tích Hợp CSDL Thật Không Mockup (Real Database Integration Test):**
  - Xây dựng bài test tích hợp `src/Backend/tests/integration/payment.db.integration.test.js`:
    1. Tạo đơn hàng `payment_order` thật trên PostgreSQL Supabase.
    2. Truy vấn đơn hàng bằng mã `order_code` thật (BigInt).
    3. Kích hoạt giao dịch nâng cấp tài khoản nguyên tử qua Prisma `$transaction` thật: Cập nhật đơn hàng thành `PAID`, lưu nhật ký `payment_transaction` và chuyển `account.type` sang `'Premium'` kèm thời hạn `premium_expires_at`.
    4. Thẩm tra truy vấn gói và phân trang lịch sử giao dịch.
    5. Tự động rollback và dọn dẹp dữ liệu test an toàn.
  - Kết quả kiểm thử: **4/4 integration tests PASS 100%** trên Supabase Cloud.
- **3. Hướng Dẫn Cấu Hình & Công Cụ Chẩn Đoán Kết Nối PayOS:**
  - Ban hành tài liệu chi tiết từng bước: [`docs/Payment/PAYOS_SETUP_GUIDE.md`](docs/Payment/PAYOS_SETUP_GUIDE.md).
  - Cập nhật biến môi trường PayOS trong `.env.example` và `.env` (`PAYOS_CLIENT_ID`, `PAYOS_API_KEY`, `PAYOS_CHECKSUM_KEY`).
  - Xây dựng công cụ kiểm tra kết nối PayOS tự động: `src/Backend/scripts/test_payos_connection.js` (lệnh `rtk npm run payos:test`).
  - Xây dựng công cụ đăng ký & xác nhận Webhook URL với PayOS API: `src/Backend/scripts/confirm_payos_webhook.js` (lệnh `rtk npm run payos:confirm-webhook <url>`).
- **4. Ban Hành Tài Liệu Hướng Dẫn Tích Hợp Dành Cho Client-App:**
  - Ban hành tài liệu: [`docs/Payment/CLIENT_INTEGRATION_GUIDE.md`](docs/Payment/CLIENT_INTEGRATION_GUIDE.md).
  - Cung cấp:
    1. Checklist 8 hạng mục Client-app cần làm (Profile badge, Màn hình Paywall, Gọi API, 2 Phương án hiển thị thanh toán, Lắng nghe Realtime, Màn hình Chúc mừng, Lịch sử mua gói, Banner cảnh báo hết hạn).
    2. Chi tiết 5 API contract endpoints (kèm ví dụ request/response).
    3. Hướng dẫn 2 phương án hiển thị VietQR và nút "Mở ứng dụng ngân hàng" (Deep link).
    4. Code mẫu tham khảo cho Flutter (Dart) và React Native / React Web (TypeScript/Axios).

### 11.68. Tinh Chỉnh Giao Diện & Hành Vi Tính Năng Lên Lịch Bảo Trì (Admin-web Broadcast) (2026-10-06)
- **1. Chuẩn hóa Checkbox Phát Thông Báo:**
  - Loại bỏ nhãn "Kèm chế độ khẩn cấp" ở cột Lên lịch hẹn giờ bảo trì (tránh chồng chéo với chức năng Bảo trì tức thì ở cột trái).
  - Thay bằng checkbox: **"Tự động phát thông báo cho Client & Admin khi tới giờ hẹn"** kèm mô tả giải thích phát sóng realtime qua Socket.IO.
  - Refactor state từ `scheduleEmergency` sang `scheduleNotify`.
- **2. Tinh Gọn Giao Diện:**
  - Xóa bỏ hoàn toàn dòng thông tin kỹ thuật nội bộ `Cổng kiểm tra bảo trì: /health/admin`.
  - Căn chỉnh thanh footer của thẻ card gọn gàng sang góc phải.
- **3. Khắc Phục Nút Làm Mới Trạng Thái & Reset Biểu Mẫu:**
  - Xây dựng hàm `handleResetScheduleFormAndRefresh` thực hiện đồng thời:
    1. Xóa sạch dữ liệu đang nhập dở tại form (`scheduleDatetime = ''`, `scheduleEndDatetime = ''`, `scheduleReason = ''`, `scheduleNotify = false`).
    2. Xóa thông báo phản hồi cũ (`setMaintenanceFeedback`).
    3. Thêm cờ `isRefreshing` kích hoạt hiệu ứng xoay icon `animate-spin` tạo phản hồi thị giác rõ ràng.
    4. Gọi `fetchMaintenance()` tải lại trạng thái bảo trì mới nhất từ Backend.
    5. Hiển thị thông báo phản hồi: *"Đã làm mới trạng thái và xóa trắng biểu mẫu lên lịch thành công."*
- **4. Kiểm Thử & Đo Lường:**
  - Cập nhật và bổ sung 3 test cases mới (6.9, 6.10, 6.11) trong `src/Admin-web/src/tests/broadcast.page.test.jsx`: **11/11 tests PASS 100%**.
  - Toàn bộ test suite của Admin-web: **60/60 tests PASS 100%** (0 failure).
  - Đóng gói Vite production build (`rtk npm run build`): Thành công không lỗi.

### 11.69. Hoàn Tất Toàn Bộ Tồn Đọng CAN-LAM (Mục 37 Đồng Bộ Offline Đẩy Muộn & Mục 38 PayOS Premium Client) (2026-10-06)
- **1. Xử Lý Dứt Điểm Bỏ Sót Bản Ghi Đẩy Muộn Khi Đồng Bộ Offline (Mục 37):**
  - **Căn nguyên kỹ thuật:** `sync.repository.js` trước đây dùng chung 1 cột `update_at` cho cả hai cơ chế: phân xử Last-Write-Wins LWW (cần giờ ghi trên máy) và lọc delta incremental pull `GET /api/sync/pull` (cần giờ ghi nhận trên server). Khi máy B offline ghi giao dịch lúc 14:43, máy A kéo lúc 14:44 (`since = 14:44`), sau đó lúc 14:45 máy B mới online đẩy lên server thì máy A vĩnh viễn không bao giờ kéo được giao dịch này vì điều kiện `update_at > since` (14:43 < 14:44) không thỏa mãn.
  - **Kiến trúc giải pháp Dual Timestamp:**
    1. Áp dụng Migration 20 (`database/20_add_server_update_at_sync_tables.sql` qua `scripts/apply_migration_20.js`): Thêm cột `Server_update_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP`, 6 chỉ mục hiệu năng `(Idaccount, Server_update_at)` và 6 triggers `trg_set_server_update_at_*` cho 6 bảng đồng bộ (`category`, `wallet`, `budget`, `bill`, `goal`, `transaction`).
    2. Cập nhật `schema.prisma` và tái tạo Prisma Client tương thích an toàn theo Rule 10 DB Guard.
    3. Cập nhật `sync.repository.js`: Toàn bộ 6 hàm `get*ByAccount` chuyển sang lọc `server_update_at: since ? { gt: new Date(since) } : undefined` và sắp xếp `orderBy: { server_update_at: 'asc' }`. Tất cả thao tác `create`, `update`, `softDelete` gán `server_update_at: new Date()`.
    4. Cập nhật `sync.service.js`: Checkpoint `maxSince` ưu tiên lấy `server_update_at` lớn nhất của batch (fallback `update_at`).
    5. **Bảo toàn 100% LWW**: Giữ nguyên `update_at` làm khóa so sánh LWW (`if (new Date(mapped.update_at) > new Date(existing.update_at))`).
- **2. Mở Rộng API Subscription Info & Khớp Nối Module PayOS Phía Client (Mục 38):**
  - `src/Backend/modules/payment/payment.service.js`: Bổ sung 3 trường cấu hình `limits: { wallets: 3, budgets: 3, goals: 3 }`, `price: 49000`, `packageDays: 30` vào API `GET /api/payment/subscription-info`, cho phép Client-app tự thi hành đặc quyền Basic/Premium mà không cần hardcode hay chờ cập nhật ứng dụng.
  - Đính chính 5 điểm tài liệu `docs/Payment/CLIENT_INTEGRATION_GUIDE.md` và bản sao trong CAN-LAM (socket event `account.upgraded`, URL Admin, base URL 3000, Dio/url_launcher, `accountType`); bỏ cụm từ "đồng bộ đa thiết bị tức thì".
- **3. Đóng & Lưu Trữ Danh Sách Cần Làm:**
  - Lưu trữ các mục 34, 37, 38 sang `docs/superpowers/backend/DA-XONG/` (tổng cộng 57 tài liệu lưu trữ).
  - Cập nhật `docs/superpowers/backend/CAN-LAM/README.md`: 0 mục tồn đọng (Sạch sẽ 100%).
- **4. Kiểm Thử Tự Động & Thẩm Tra CSDL:**
  - Bộ kiểm thử tự động Backend: **245/245 tests PASS 100%** (bao gồm 2 test mới cho `server_update_at` delta pull và test mở rộng cho `limits, price, packageDays`).
  - Thẩm tra chỉ mục CSDL (`npm run db:verify-indexes`): Toàn bộ Partial Indexes và Triggers an toàn 100%.

### 11.70. Khắc Phục Lệch Hai Đồng Hồ 7 Giờ Trong Server_update_at Bằng Migration 21 (2026-10-07)
- **1. Vấn Đề Kỹ Thuật (Mục 40 CAN-LAM):**
  - **Hiện tượng:** Cột `Server_update_at` trên 6 bảng đồng bộ có kiểu `TIMESTAMP(6) WITHOUT TIME ZONE`. Khi PostgreSQL chạy với múi giờ phiên `Asia/Bangkok` hoặc `Asia/Ho_Chi_Minh` (UTC+7), mệnh đề `CURRENT_TIMESTAMP` gán vào cột tự động đổi sang giờ phiên (+7h), trong khi Prisma ORM (`new Date()`) luôn gửi giờ chuẩn UTC.
  - **Hệ quả:** Hàng INSERT mang giờ UTC, hàng UPDATE qua trigger `set_server_update_at()` nhảy trước 7 tiếng, khiến `/sync/pull` trả lặp lại thừa trong 7 tiếng và làm sai checkpoint `maxSince` của Client-app.
- **2. Giải Pháp Triển Khai (Migration 21):**
  - Áp dụng Migration 21 (`database/21_fix_server_update_at_utc.sql` qua `scripts/apply_migration_21.js`):
    1. Sửa Trigger function `set_server_update_at()`: `NEW."Server_update_at" = (now() AT TIME ZONE 'UTC');`.
    2. Sửa `DEFAULT` của 6 cột `Server_update_at` trên 6 bảng đồng bộ thành `(now() AT TIME ZONE 'UTC')`.
    3. Cập nhật file nguồn `database/20_add_server_update_at_sync_tables.sql` để đồng bộ.
- **3. Thẩm Tra Thực Tế & Kiểm Định:**
  - Script `scripts/verify_utc_clock.js` giả lập `SET timezone = 'Asia/Bangkok'`: Độ lệch giữa trigger `Server_update_at` và `(now() AT TIME ZONE 'UTC')` đạt **0 ms** (triệt tiêu hoàn toàn độ lệch 7 giờ).
  - Bổ sung regression test 5.3 trong `tests/v2/sync.engine.test.js`. Toàn bộ Backend test suite đạt **246/246 tests PASS 100%**.
  - Đóng và lưu trữ mục 40 sang `docs/superpowers/backend/DA-XONG/SERVER_UPDATE_AT_HAI_DONG_HO.md` (đạt 58 tài liệu lưu trữ). Xác nhận phản hồi cho Client-app: giữ 1 mốc chung `min(maxSince)` là chuẩn xác và an toàn nhất.

### 11.71. Triển Khai CSDL Phân Quyền Tính Năng Động Theo Loại Tài Khoản (Bước 3) (2026-10-07)
- **1. Mục Tiêu & Yêu Cầu Nghiệp Vụ:**
  - Chuyển đổi mô hình phân quyền tính năng từ hardcoded tĩnh sang cấu hình động hoàn toàn trong CSDL (Database-Driven Dynamic Feature Permissions).
  - Phù hợp với kết quả khảo sát từ Client-app (`docs/superpowers/backend/CAN-LAM/PHAN_QUYEN_THEO_GOI_KHAO_SAT.md`).
  - Hỗ trợ 2 dạng đặc trưng tính năng:
    + `LIMIT` (giới hạn số lượng bản ghi cục bộ): ví dụ `wallets`, `budgets`, `goals` (Basic = 3; Premium = null/không giới hạn).
    + `TOGGLE` (bật/tắt phân quyền chức năng đặc biệt): ví dụ `ai_assistant`, `ai_quick_input` (Basic = false; Premium = true).
  - Cung cấp nền tảng CSDL sẵn sàng cho Admin-web chỉnh sửa cấu hình phân quyền (Bước 4) và Client-app thực thi ràng buộc (Bước 5).
- **2. Kiến Trúc CSDL & DDL (Migration 22):**
  - **Bảng `feature`:**
    + `id` (VARCHAR(50), PK): Định danh tính năng dạng slug (ví dụ: `wallets`, `budgets`, `goals`, `ai_assistant`, `ai_quick_input`).
    + `name` (VARCHAR(100)): Tên hiển thị tiếng Việt.
    + `description` (TEXT): Mô tả chi tiết chức năng.
    + `type` (VARCHAR(20)): Kiểu phân quyền (`LIMIT` hoặc `TOGGLE`).
    + `category_group` (VARCHAR(50)): Nhóm hiển thị (ví dụ: `core`, `ai`).
    + `default_limit` (INT): Giá trị giới hạn mặc định.
    + `default_enabled` (BOOLEAN): Trạng thái kích hoạt mặc định.
    + `created_at`, `updated_at`: Dấu vết thời gian chuẩn UTC.
  - **Bảng `account_type_permission`:**
    + `id` (VARCHAR(36), PK): UUID bản ghi phân quyền.
    + `account_type` (VARCHAR(20)): Loại tài khoản (`Basic`, `Premium`).
    + `feature_id` (VARCHAR(50), FK trỏ `feature.id` ON DELETE CASCADE).
    + `is_enabled` (BOOLEAN): Cờ bật/tắt quyền (dành cho loại `TOGGLE`).
    + `limit_value` (INT): Hạn mức tối đa (dành cho loại `LIMIT`, null biểu thị không giới hạn).
    + `created_at`, `updated_at`: Dấu vết thời gian chuẩn UTC.
    + Ràng buộc Unique `(account_type, feature_id)` ngăn trùng lặp.
  - Áp dụng thành công lên Supabase Cloud qua `database/22_create_feature_permission_tables.sql` và script an toàn `scripts/apply_migration_22.js`.
  - Seed đầy đủ 5 tính năng cốt lõi và 10 bản ghi phân quyền ban đầu cho cả 2 loại tài khoản `Basic` và `Premium`.
- **3. Cập Nhật Prisma ORM & Backend Layer:**
  - Khai báo model `feature` và `account_type_permission` trong `prisma/schema.prisma`.
  - Chạy `npx prisma generate` sinh type an toàn.
  - Xây dựng `permissionRepository` (`src/Backend/modules/payment/permission.repository.js`) với hàm `getPermissionsByAccountType(accountType)` hỗ trợ cấu chế fallback an toàn `DEFAULT_PERMISSIONS` khi database offline.
  - Tích hợp động vào API `getSubscriptionInfo(idaccount)` trong `payment.service.js`: trả về đồng thời `limits` và `features` linh hoạt theo trạng thái hiệu lực gói cước của người dùng (tự động hạ cấp về Basic nếu Premium hết hạn).
- **4. Kiểm Thử & Thẩm Tra:**
  - Viết suite kiểm thử unit test `permission.repository.test.js` (4 tests) và cập nhật `payment.service.test.js` (5 tests).
  - Toàn bộ Backend test suite đạt **251/251 tests PASS 100%**.
  - Sẵn sàng bước vào Bước 4: Xây dựng UI & API phân quyền động trên Admin-web.

### 11.72. Triển Khai Tính Năng Phân Quyền Động Tại Admin-Web (Bước 4) (2026-10-07)
- **1. Mục Tiêu & Đặc Trưng Nghiệp Vụ:**
  - Xây dựng giao diện và hệ thống API quản trị cho phép Admin cấu hình phân quyền tính năng động theo loại tài khoản (`Basic` và `Premium`).
  - Hỗ trợ trực quan hóa theo từng **Nhóm chức năng** (`category_group`: Tài nguyên, Trí tuệ nhân tạo).
  - Áp dụng chuẩn kiểm soát đầu vào:
    + Tính năng có số lượng (`LIMIT`): Ô nhập số (Number Input) cho phép chỉnh sửa giới hạn cụ thể, đi kèm Checkbox "Không giới hạn" (unlimited, lưu `null` vào CSDL).
    + Tính năng logic (`TOGGLE`): Checkbox trực quan (Check = Bật/Cho phép, Not check = Tắt/Khóa).
- **2. Triển Khai Backend Admin API:**
  - **`GET /api/admin/permissions`**: Trả về danh sách tính năng và ma trận phân quyền của các loại tài khoản (`Basic`, `Premium`).
  - **`PUT /api/admin/permissions`**: Nhận danh sách thay đổi `{ updates: [...] }`, validate tham số và lưu vết qua `permissionRepository.updatePermission`.
  - Bổ sung methods `getPermissionsMatrix` và `updatePermissionsMatrix` trong `admin.service.js` và `admin.controller.js`.
  - Đăng ký routes bảo vệ bởi middleware `authenticate` và `authorize('admin')` trong `src/Backend/api/admin.routes.js`.
- **3. Triển Khai Frontend Admin-Web:**
  - API Client Layer: Bổ sung `getPermissions` và `updatePermissions` trong `src/Admin-web/src/api/admin.api.js`.
  - Giao diện người dùng: Tạo trang `src/Admin-web/src/pages/system/PermissionManagementPage.jsx`:
    + Trình bày phân nhóm theo Accordion/Card Table rõ ràng.
    + Cơ chế phát hiện thay đổi chưa lưu (dirty state tracker) và nút "Lưu tất cả thay đổi" nổi bật kèm số lượng pending updates.
    + Hỗ trợ nút "Khôi phục / Làm mới" và thông báo Toast Alert thành công/thất bại.
  - Điều hướng: Đăng ký route `/permissions` trong `src/Admin-web/src/router/routes.jsx` và thêm mục "Phân quyền gói cước" vào `src/Admin-web/src/components/layout/Sidebar.jsx`.
- **4. Kiểm Thử & Xác Thực Toàn Diện:**
  - Viết suite unit test `src/Backend/tests/unit/admin.permission.test.js` (5 tests PASS 100%).
  - Chạy toàn bộ test suite Backend: **256/256 tests PASS 100%**.
  - Kiểm thử đóng gói giao diện: Vite build production thành công trong 7.33s không có lỗi.
  - Sẵn sàng bước vào Bước 5: Áp dụng ràng buộc phân quyền cho từng tính năng tại Client-app.

### 11.73. Áp Dụng Ràng Buộc Phân Quyền Tính Năng Động Tại Client-App (Bước 5) (2026-10-07)
- **1. Mục Tiêu & Cơ Chế Thực Thi:**
  - Hoàn tất bước cuối cùng trong chuỗi 5 bước phát triển tính năng phân quyền động theo loại tài khoản: kết nối trực tiếp Client-app Flutter với CSDL Backend và giao diện cấu hình Admin-web.
  - Xóa bỏ hoàn toàn cơ chế kiểm tra tĩnh cứng (hardcode 3/3/3 và cờ `laPremium` cố định).
  - Tự động áp dụng mọi thay đổi phân quyền do Admin thiết lập ngay khi người dùng đăng nhập, khi ứng dụng hoạt động trở lại sau nền, hoặc khi có sự kiện thời gian thực từ Socket.IO.
- **2. Nâng Cấp Tầng Domain Phân Quyền (`lib/features/premium/domain/`):**
  - **`TranGoi` (Tài nguyên có hạn mức `LIMIT`):**
    + Chuyển đổi các trường `vi`, `nganSach`, `mucTieu` sang kiểu `int?` (`null` = không giới hạn).
    + `TranGoi.tuJson` nhận diện rõ ràng giá trị `null` từ Backend (`limits: { wallets: null, ... }`) là không giới hạn, đồng thời duy trì giá trị dự phòng 3 khi server không truyền key.
    + Cập nhật logic `conTaoDuoc`: Nếu `tran == null` hoặc tài khoản là Premium còn hạn thì luôn cho phép tạo mới (`Duoc()`). Nếu có hạn mức cụ thể, kiểm tra `dangCo >= tran`.
  - **`TrangThaiGoi` (Tính năng logic `TOGGLE`):**
    + Bổ sung trường `quyenTinhNang: Map<String, bool>` để lưu cấu hình tính năng động từ trường `features` của API `/payment/subscription-info`.
    + Cung cấp phương thức `duocDung(String maTinhNang, {bool Function()? fallback})`: ưu tiên đọc cấu hình động, tự động fallback an toàn nếu không tìm thấy.
    + Cập nhật serialization/deserialization trong `toJson` và `tuJsonKho` bảo đảm đồng bộ bền vững ngoại tuyến trong local storage.
- **3. Nâng Cấp State Management (`GoiCubit`):**
  - Cung cấp hai getters tiện ích thời gian thực:
    + `duocDungAiAssistant`: Kiểm tra quyền sử dụng Trợ lý AI (hỏi đáp và lệnh tạo).
    + `duocDungAiQuickInput`: Kiểm tra quyền sử dụng Nhập nhanh giao dịch bằng câu nói/văn bản.
  - Tự động phát trạng thái (emit) cho toàn bộ cây widget khi cấu hình phân quyền thay đổi.
- **4. Áp Dụng Ràng Buộc Trực Tiếp Vào Giao Diện:**
  - **Màn hình Trợ Lý AI (`ai_chat_page.dart`):**
    + Đọc cờ `duocDungAiAssistant` từ `context.watch<GoiCubit>()`.
    + Khi bị khóa: vô hiệu hóa ô nhập chat, làm mờ chip gợi ý câu hỏi, và hiển thị băng thông báo kèm nút "Nâng cấp Premium" trực quan.
  - **Màn hình Nhập Nhanh Giao Dịch (`add_transaction_page.dart`):**
    + Đọc cờ `duocDungAiQuickInput` từ `context.watch<GoiCubit>()`.
    + Khi bị khóa: vô hiệu hóa ô nhập nhanh, chuyển nút "Điền" thành nút "Nâng cấp", hiển thị dòng gợi ý "Nâng cấp để đọc câu bằng AI".
  - **Ràng Buộc Giới Hạn Tài Nguyên (`app_router.dart`):**
    + Tự động áp dụng trần động mới qua `redirectTaoTheoGoi` và `conTaoDuoc` cho cả 3 tuyến đường tạo Ví (`/wallets/add`), Ngân sách (`/budget/rules`), và Mục tiêu (`/goals/add`).
- **5. Kiểm Thử & Xác Thực Toàn Diện:**
  - 112/112 tests của module Premium trên Client-app PASS 100%.
  - 47/47 tests tầng Domain phân quyền PASS 100%.
  - Unit tests cho `GoiCubit` và `ly_do_khoa_test.dart` PASS 100%.
  - Toàn bộ chuỗi 5 bước phân quyền động theo loại tài khoản đã hoàn tất trọn vẹn và nhất quán trên cả 3 phân hệ: CSDL Supabase, Admin-web, và Client-app Flutter.

### 11.74. Triển Khai Toàn Diện Hệ Thống Phân Quyền Động 17 Tính Năng & Real-Time Toàn Hệ Thống (2026-10-07)
- **1. Quy Mô & Kiến Trúc Tổng Thể:**
  - Hoàn thiện và nâng cấp toàn bộ hệ thống phân quyền động từ 5 tính năng cốt lõi lên **toàn bộ 17 tính năng** trên cả 3 phân hệ (CSDL Supabase Cloud, Backend Node.js, Admin-web ReactJS, Client-app Flutter).
  - Phân loại rõ ràng thành 4 nhóm nghiệp vụ:
    + **Nhóm 1 - Tài nguyên có hạn mức (`LIMIT`):** `wallets` (3), `budgets` (3), `goals` (3), `bills` (3), `custom_categories` (5).
    + **Nhóm 2 - Trí tuệ nhân tạo (`TOGGLE`):** `ai_assistant` (Chatbot AI), `ai_quick_input` (Nhập nhanh), `ocr_receipt` (Quét hóa đơn), `ai_edge_model` (Mô hình SLM On-device), `smart_budget_rebalancing` (Tái phân bổ ngân sách thông minh).
    + **Nhóm 3 - Báo cáo & Phân tích (`TOGGLE`):** `financial_health_fhs` (Điểm sức khỏe tài chính), `export_reports` (Xuất báo cáo PDF/Excel), `cashflow_forecast` (Dự báo dòng tiền), `anomaly_spending_insights` (Phát hiện chi tiêu bất thường).
    + **Nhóm 4 - Tự động hóa & Tiện ích (`TOGGLE`):** `bill_auto_pay` (Tự động thanh toán hóa đơn), `goal_auto_deposit` (Tự động trích quỹ mục tiêu), `bank_notification_parser` (Đọc thông báo biến động số dư ngân hàng).
- **2. CSDL PostgreSQL Supabase Cloud:**
  - Tạo và thực thi script migration an toàn: `src/Backend/database/23_seed_all_features_permissions.sql`.
  - Nạp đầy đủ 17 tính năng vào bảng `feature` và 34 bản ghi ma trận quyền vào bảng `account_type_permission` (cho cả 2 loại tài khoản: Standard/Basic và Premium).
  - Áp dụng cơ chế Idempotent (`ON CONFLICT (code) DO UPDATE`, `ON CONFLICT (idaccount_type, idfeature) DO UPDATE`) bảo đảm toàn vẹn dữ liệu, không ảnh hưởng đến trigger bảo vệ và soft-delete.
- **3. Backend Node.js — Chặn Cứng & Real-Time Đẩy Sự Kiện:**
  - **Middleware Chặn Cứng (`requireFeature(featureId)`):**
    + Chặn đứng các truy cập API không được cấp quyền bằng mã lỗi HTTP 403 Forbidden (`code: FEATURE_DISABLED`).
    + Tự động bypass cho tài khoản Quản trị viên (`idrole = 1`).
    + Gắn vào các tuyến đường quan trọng: Chatbot AI (`/chat`, `/chat/stream`, `/financial-health`), OCR Quét hóa đơn (`/ocr/parse`, `/ocr/`).
  - **Cơ Chế Real-Time Socket.IO (`socket.js`):**
    + Bổ sung hàm `emitToAccount(idaccount, event, data)` và `emitPermissionsUpdated(updates)`.
    + Phát cả hai sự kiện `account.permissions_updated` và `account.upgraded` tới các socket đang kết nối của user ngay khi Admin bấm "Lưu" thay đổi ma trận quyền.
  - **Fallback An Toàn (`permission.repository.js`):**
    + Cập nhật `DEFAULT_PERMISSIONS` bao quát toàn bộ 17 tính năng giúp hệ thống luôn hoạt động ổn định kể cả khi mất kết nối CSDL tạm thời.
  - **Kiểm thử Backend:** **262/262 tests PASS 100%**.
- **4. Admin-Web — Giao Diện Quản Trị Trực Quan & Thao Tác Tức Thì:**
  - Nâng cấp `src/Admin-web/src/pages/system/PermissionManagementPage.jsx`:
    + Bổ sung icon và nhãn tiếng Việt chi tiết cho toàn bộ 17 tính năng và 4 nhóm nghiệp vụ.
    + Nhập số cho các tính năng `LIMIT` (0 = vô hiệu hóa, bỏ trống = không giới hạn), toggle checkbox cho các tính năng `TOGGLE`.
    + Lưu ma trận quyền hàng loạt qua API `PUT /api/admin/permissions` và nhận phản hồi tức thời.
  - **Kiểm thử Admin-web:** Vitest **60/60 tests PASS 100%**, Vite build production thành công trong 3.72s.
- **5. Client-App Flutter — Đồng Bộ Nhẹ & Ràng Buộc Thời Gian Thực:**
  - **Real-Time Event Mapping (`realtime_event.dart`):**
    + Ánh xạ sự kiện `account.permissions_updated` từ Socket.IO thành `RealtimeEvent.taiKhoanNangCap`.
    + Client-app phản ứng tức thời bằng cách gọi nhẹ API `/payment/subscription-info` (~300 bytes JSON), cập nhật bộ nhớ cục bộ `FlutterSecureStorage` và phát trạng thái qua `GoiCubit`. Tuyệt đối không ép chạy full sync SQLite, tiết kiệm pin và băng thông.
  - **Mở Rộng Hạn Mức Động (`tran_goi.dart` & `dem_dang_hoat_dong.dart`):**
    + Mở rộng `TranGoi` và `LoaiTran` hỗ trợ thêm `hoaDon` và `danhMucRieng`.
    + Bổ sung bộ đếm `DemDangHoatDong` cho hóa đơn đang theo dõi và danh mục tùy chỉnh của người dùng (`isDefault = false`).
  - **State Management & UI Getters (`goi_cubit.dart`):**
    + Cung cấp đầy đủ getters: `duocOcrReceipt`, `duocDungEdgeAi`, `duocXuatBaoCao`, `duocDuBaoDongTien`, `duocTuDongTraHoaDon`, `duocTuDongTrichMucTieu`.
  - **Kiểm thử Client-app:** Toàn bộ **116/116 tests** trong `test/features/premium/` và **80/80 tests** trong `test/features/ai_chat/` PASS 100%.
- **6. Kết Luận & Nguồn Sự Thật:** Toàn bộ hệ thống quản lý phân quyền tính năng động theo loại tài khoản đã hoàn tất 100%, bảo đảm tính nhất quán, bảo mật (chặn 2 đầu Client & Backend) và cập nhật thời gian thực tức thời.

### 11.75. Bảo Trì Bền Vững Qua Khởi Động Lại & Độ Khả Dụng Theo Kỳ (2026-11-15)
- **Bảo trì:** `maintenance_history` là nguồn sự thật; khởi động thì khoá người dùng tới khi đọc được CSDL (fail-closed), khôi phục phiên `ONGOING` và lịch `SCHEDULED` (`core/resilience/maintenance.manager.js`). Chi tiết: `docs/Admin-web/07-maintenance-and-resilience.md` mục 2.2.
- **Độ khả dụng:** bảng `server_session` (migration 52), `GET /api/admin/system/availability` theo tháng / quý / năm; "Chạy liên tục" = `process.uptime()`, không trừ bảo trì. Admin-web: thẻ "Độ khả dụng · Tháng MM/YYYY" + hộp chọn kỳ (`pages/dashboard/components/AvailabilityModal.jsx`). Chi tiết: `docs/Admin-web/03-server-health-and-sla-monitoring.md` mục 3.1.
- Kế hoạch: `docs/superpowers/plans/2026-11-15-bao-tri-ben-vung-va-do-kha-dung.md`. Tiến độ: `docs/progress/Backend.md` mục 26.16.

---

## 16. Quy Chuẩn Kiểm Thử Spec-Driven, Test-First & Kiểm Thử 2 Tầng (Rule 11)

> **Cập nhật:** 2026-10-31  
> **Nguồn sự thật:** `docs/Rule_Project/testing-guidelines.md` và `.agents/AGENTS.md` (Rule 11)  
> **Phạm vi áp dụng:** Mọi bài test trên cả 3 module (`src/Backend`, `src/Admin-web`, `src/Client-app`).

### 16.1. Bốn Nguyên Tắc Kiểm Thử Cốt Lõi (Spec-Driven Test-First)
1. **Test dựa vào đặc tả nghiệp vụ 100%:** Mọi bài test bắt buộc phải phản ánh đúng tiêu chí chấp thuận (Acceptance Criteria) và kịch bản nghiệp vụ do PO Cấp cao / Lead PO đặc tả. Tuyệt đối không viết test hình thức.
2. **Viết Test TRƯỚC KHI hiện thực Code (Test-First / Red Phase):** Nghiêm cấm viết code trước rồi mới viết test sau. Bắt buộc viết test trước mô tả đúng kết quả mong đợi (chạy FAIL / RED khi chưa có code) để làm khung định hướng cho code.
3. **Sau khi hiện thực Code mới chạy Test kiểm chứng (Verification / Green Phase):** Hiện thực lượng code vừa đủ để thỏa mãn tiêu chí kiểm thử. Sau khi code xong, chạy test kiểm chứng: code đạt khi test chuyển sang PASS / GREEN cho cả 2 Tầng.
4. **Cập nhật Test TRƯỚC KHI cập nhật Code khi nghiệp vụ thay đổi:** Khi có bất kỳ thay đổi logic/nghiệp vụ nào, BẮT BUỘC cập nhật đặc tả $\rightarrow$ cập nhật bản test trước (chạy FAIL) $\rightarrow$ sau đó mới cập nhật mã nguồn (chuyển sang PASS). CẤM TUYỆT ĐỐI sửa code trước rồi sửa test theo code.

### 16.2. Kiến Trúc Kiểm Thử 2 Tầng Bắt Buộc (2-Tier Testing)
Mọi bài test khi viết mới hoặc sửa đổi bắt buộc phải bao quát 2 tầng:
1. **Tầng 1 — Hiển thị & Thao tác tại Giao diện:** Kiểm tra render đầy đủ components/controls, xử lý đúng tương tác của người dùng mà không bị crash hay throw unhandled exception.
2. **Tầng 2 — Hoạt động Thực tế & Tác động Hệ thống:** Kiểm tra tính năng thực sự hoạt động và tạo ra tác động đo lường được (Database persistence, Root DOM attributes, Socket events, Web Audio API, Authorization enforcement, Toast timer tự đóng).
> ⚠️ **TIÊU CHÍ SỐNG CÒN:** *"Nếu thao tác được trên giao diện nhưng không tạo ra tác động thực sự đến hệ thống như mong muốn thì bài test BẮT BUỘC ĐÁNH RỚT (FAIL)."*

---

## 17. Hệ Thống Chuyển Đổi Ngôn Ngữ Admin-web (Language Switcher & I18n Engine)

> **Cập nhật:** 2026-10-09  
> **Nguồn sự thật:** `src/Admin-web/src/locales/`, `src/Admin-web/src/store/language.context.jsx`, `docs/superpowers/plans/2026-04-09-admin-web-language-switcher.md`  
> **Phạm vi áp dụng:** Toàn bộ 100% nội dung trên tất cả các màn hình của `src/Admin-web`, độc lập phía client, không ảnh hưởng API backend.

### 17.1. Kiến Trúc & Triết Lý Thiết Kế
- **Thuần React Context (Zero External Dependency):** Không cài thêm thư viện cồng kềnh (`i18next`, `react-intl`) nhằm bảo toàn kích thước gói bundle và tốc độ tải trang.
- **Từ Điển Tập Trung & Modular:** Đặt tại `src/Admin-web/src/locales/` gồm `vi.js`, `en.js` và `index.js`, phân tách theo các namespace trực quan:
  - `common`: Từ khóa dùng chung (Lưu, Hủy, Làm mới, Tìm kiếm, Trạng thái, Phân trang...).
  - `nav`: Danh mục thanh điều hướng Sidebar.
  - `header`: Thông tin thanh điều hướng trên, chuông cảnh báo, widget chuyển ngữ.
  - `settings`: Toàn bộ các tabs cấu hình hệ thống Admin.
  - `dashboard`: Tiêu đề, thẻ KPI, bộ lọc thời gian, biểu đồ, hoạt động gần đây.
  - `users`: Quản lý danh sách người dùng, bộ lọc tìm kiếm, bảng dữ liệu, modal vô hiệu hóa / kích hoạt / xóa người dùng.
  - `categories`: Quản lý danh mục mặc định, thẻ KPI, tabs phân loại, modal thêm / sửa / xóa / đồng bộ danh mục.
  - `permissions`: Ma trận phân quyền gói cước (Basic vs Premium), hạn mức tài nguyên (LIMIT), công tắc logic (TOGGLE).
  - `auditLogs`: Nhật ký hoạt động kiểm toán hệ thống, bộ lọc thời gian & trạng thái, bảng nhật ký request.
  - `broadcast`: Điều hành bảo trì 2 cấp độ (Kỹ thuật / Khẩn cấp), lên lịch bảo trì và phát sóng thông báo toàn hệ thống.
  - `auth`: Màn hình Đăng nhập (kèm widget [EN | VI] góc trên), Quên mật khẩu.
  - `aiops`: Giám sát AIOps Sentinel, Threat Score Gauge, 4 Vector rủi ro độc lập, cách ly IP (Quarantine), làm sạch sự cố CSDL.
  - `lockScreen`, `appLayout`, `commonStatus`.
- **Hàm Dịch Thuật Thông Minh `t(keyPath, params)`:**
  - Hỗ trợ cú pháp chuỗi phân cấp (Dot-notation, e.g., `'nav.dashboard'`, `'users.stats.total'`).
  - Hỗ trợ thế tham số động (Parameter interpolation, e.g., `{count}`, `{user}`).
  - Cơ chế an toàn với `useLanguageSafe()`: tự động fallback sang Tiếng Việt (`vi`) khi component được render ngoài context (như trong các bài test cũ), không gây lỗi runtime.

### 17.2. Giao Diện & Trải Nghiệm Người Dùng (UI/UX)
- **Header Pill Toggle:** Nút chuyển đổi dạng segmented pill bo góc tròn `[ EN | VI ]` đặt tại Header cạnh icon chuông thông báo. Trạng thái kích hoạt hiển thị nền xanh đậm `bg-blue-600 text-white font-bold`, hover hiển thị tooltip tam giác ngược `"Ngôn ngữ giao diện"` (khi ở Tiếng Việt) hoặc `"Interface language"` (khi ở Tiếng Anh).
- **Màn hình Đăng nhập (LoginPage):** Tích hợp widget chuyển ngữ `[ EN | VI ]` tại góc trên bên phải, cho phép Admin chuyển đổi ngôn ngữ ngay trước khi đăng nhập.
- **SettingsModal Cài Đặt 2 Chiều:** Bổ sung lựa chọn ngôn ngữ trực quan trong Tab "Giao diện & Hiển thị", đồng bộ trạng thái tức thì hai chiều với Header Pill Toggle.

### 17.3. Tác Động Hệ Thống Thực Tế (Tuân Thủ Rule 11 — 2-Tier Testing)
1. **Persistence:** Tự động lưu lựa chọn người dùng vào `localStorage` với khóa `admin_language`, tự động phục hồi ngôn ngữ khi tải lại trang (F5).
2. **Root DOM Injection:** Tự động gắn thuộc tính `document.documentElement.lang` và `data-language` tương ứng (`vi` hoặc `en`).
3. **Re-rendering Toàn Cục:** Re-render tức thời toàn bộ nội dung của tất cả các màn hình (Dashboard, Users, Categories, Permissions, Audit Logs, Broadcast, AIOps, Auth, Modals, Badges) sang ngôn ngữ đã chọn mà không cần reload trang.

### 17.4. Lộ Trình Triển Khai Chuyển Đổi Đa Ngôn Ngữ (Implementation Phases)
- **Giai đoạn 1 — Shared Components, Modals & Shell Layouts (HOÀN THÀNH 100%):**
  - Chuyển đổi toàn diện: `ConfirmModal.jsx`, `EmptyState.jsx`, `Loading.jsx`, `AlertToast.jsx`, `ServerHealthPanel.jsx`, `AppLayout.jsx`, `LockScreenModal.jsx`, `SettingsModal.jsx`.
  - Bộ kiểm thử 2 tầng: `phase1.i18n.test.jsx` (6/6 tests PASS).
- **Giai đoạn 2 — Core Business Pages (HOÀN THÀNH 100%):**
  - Chuyển đổi toàn diện: `DashboardPage.jsx`, `UserListPage.jsx`, `UserDetailPage.jsx`, `CategoryPage.jsx`, `PermissionManagementPage.jsx`.
  - 100% các chuỗi hardcoded được thay thế bằng hàm `t(...)` thông qua `useLanguageSafe()`.
  - Bộ lọc địa phương, danh mục hệ thống, thông báo xác nhận và ma trận phân quyền hỗ trợ đa ngôn ngữ hoàn hảo, đồng bộ tức thời khi chuyển đổi EN/VI.
  - Bộ kiểm thử 2 tầng: `phase2.i18n.test.jsx` (5/5 tests PASS).
- **Giai đoạn 3 — System & Operations Pages (HOÀN THÀNH 100%):**
  - Chuyển đổi toàn diện 5 trang vận hành & an ninh số chuyên sâu: `AuditLogPage.jsx`, `BroadcastPage.jsx`, `AIOpsPage.jsx`, `LoginPage.jsx`, `ForgotPasswordPage.jsx`.
  - Nâng cấp hàm `t(keyPath, fallbackOrParams, maybeParams)` trong `language.context.jsx` hỗ trợ đầy đủ 3 kiểu gọi:
    + `t(keyPath, params)`
    + `t(keyPath, fallbackString)`
    + `t(keyPath, fallbackString, paramsObject)`: Đảm bảo nội suy chính xác các placeholder động như `{count}` ngay cả khi có truyền chuỗi fallback.
  - Đồng bộ widget chuyển ngữ góc trên `[ EN | VI ]` cho cả `LoginPage.jsx` và `ForgotPasswordPage.jsx`.
  - Chuẩn hóa đa ngôn ngữ 100% cho cấu hình phát thanh khẩn cấp (`BroadcastPage`), bộ lọc nhật ký hệ thống (`AuditLogPage`).
  - **Triệt để 100% Đa Ngôn Ngữ AIOps Sentinel (`AIOpsPage.jsx`):**
    + Loại bỏ hoàn toàn mọi chuỗi tiếng Việt hardcoded còn sót lại trong toàn bộ 5 khối giao diện.
    + Khối 0 (Target Concurrency Scaler): Presets, inputs, 3 thẻ RPM trần & firewall threshold.
    + Khối 1 (Threat Score Gauge & Sentinel Analysis): Nấc đo (0, 60, 80, 90+), Intrusion & Hardware Signals, Sentinel Recommendations.
    + Khối 1.5 (4 Vector Risk Cards): Authentication, Traffic, Exploit, Resource, toggle switches, telemetry rows và mitigation notes.
    + Khối 2 (Active Quarantine Blacklist): Masked IP, Hits, TTL countdown, nút Gỡ chặn, empty state.
    + Khối 3 (Biểu đồ SVG Multi-Vector Trend): Observation windows, Precision Date Range filter (ngày/tháng/năm), threshold guides, dynamic tooltips và chart footer.
    + Khối 4 (Root Cause Analysis - RCA Persistent Journal): Search bar, vector pills, status pills, metric vs threshold, actor identity, phân trang và empty state.
    + Tất cả Action Modals: Dọn dẹp sự cố CSDL (Clean DB Modal), Cách ly IP thủ công (Quarantine Modal), Bật/Tắt Vector phòng vệ (Toggle Vector Modal).
  - Bộ kiểm thử 2 tầng: `phase3.i18n.test.jsx` (10/10 tests PASS 100%).

### 17.5. Kết Quả Kiểm Thử Toàn Cục & Build Production
- **Bộ Test Suite Toàn Diện:** **16/16 test files PASS 100%**, tổng cộng **112/112 unit & integration tests PASS** (bảo đảm zero regression).
- **Build Production:** `rtk npm run build` (Vite v5.4.21) thành công 100%, 168 modules transformed, sinh bundle sạch sẽ trong ~3.4s.

### 17.6. Hoàn Thiện Cơ Chế Tắt/Bật 4 Vector Rủi Ro AIOps & Triệt Tiêu Cảnh Báo RAM Khẩn Cấp Khi Tắt Vector (2026-10-10)
- **Vấn đề cốt lõi:** Khi quản trị viên tắt Vector 4 (Sức khỏe Tài nguyên), nút bật/tắt trước đây chỉ mang tính UI bề mặt; chỉ số RAM/Resource vẫn bị đẩy vào mảng tính Threat Score và hàm `checkAndAlertCloudHealth` trong `notification.service.js` vẫn gửi cảnh báo khẩn cấp `RAM_CRITICAL` mỗi 5 phút do RAM > 85%.
- **Giải pháp triển khai toàn diện (5 Bước):**
  1. `anomaly.detector.js`: Khi vector bị tắt (`vectorConfig[v] === false`), hệ thống vẫn tiếp tục đo lường `vectorScores[v]` để hiển thị trên UI, nhưng **hoàn toàn loại trừ** khỏi mảng `activeScores` tính Threat Score, **ngăn chặn toàn bộ việc push anomaly** (`anomalies.length = 0`), và gán cờ `vectorDefenses[v].disabled = true`.
  2. `aiops.service.js`: Nâng cấp `toggleVector()` kích hoạt tái đánh giá tức thì với mẫu đo hiện tại, cập nhật ngay `_currentStatus` (Threat Score hạ về 5 ngay lập tức), cập nhật mẫu cuối cùng trong ring buffer lịch sử và trả về `currentStatus` mới trong phản hồi API.
  3. `notification.service.js`: Trong `checkAndAlertCloudHealth()`, tích hợp kiểm tra `defaultAIOpsService.getVectorConfig().resource !== false`. Khi Vector Resource bị tắt, hệ thống vẫn đọc RAM bình thường nhưng **hoàn toàn triệt tiêu cảnh báo `RAM_CRITICAL`** và trả về `ramAlert: false`.
  4. `index.js`: Bổ sung trường `vectorConfig` vào payload phát nhịp tim thời gian thực của `emitSystemMetricsStream(payload)` (3s/lần) tới `admin_room`.
  5. `AIOpsPage.jsx`:
     - Trong `handleConfirmToggleVector`: Cập nhật ngay `statusData` từ `resData.currentStatus` giúp Threat Score phản hồi tức thì về mức bình thường.
     - Trong biểu đồ SVG xu hướng: Đường Composite Score loại trừ các vector bị tắt, chỉ lấy giá trị cao nhất từ các vector đang bật.
- **Kiểm thử 2 Tầng (2-Tier Testing Architecture):**
  - **Tầng 1 (UI Interaction & Rendering):** Đảm bảo tất cả 4 switch toggle hoạt động, mở popup xác nhận chuẩn hóa, hiển thị badge "Chế độ chỉ đo lường — Bỏ qua khỏi Threat Score", đóng modal mượt mà và hiển thị thông báo phản hồi.
  - **Tầng 2 (System Impact & Behavioral Verification):** Khi Vector Resource bị TẮT, ngay cả khi RAM đạt 96% và lag 500ms, hệ thống vẫn đo lường 85 điểm Resource nhưng Threat Score tổng thể không tăng (giữ nguyên 5/100 NORMAL), không sinh Anomaly vào CSDL/Socket, và `checkAndAlertCloudHealth` triệt tiêu hoàn toàn cảnh báo RAM khẩn cấp (`ramAlert: false`).
  - Toàn bộ test suite Backend (34/34 tests) và Admin-web (21/21 tests trong `aiops.page.test.jsx`) đạt **100% PASS**.

### 17.7. Khắc Phục Triệt Để Lỗ Hổng Bypass Màn Hình Khóa & Tiêu Hủy Token JWT Khi Khóa Màn Hình (2026-10-10)
- **Vấn đề an ninh:** Khi Admin vắng mặt quá 60 phút (theo thiết lập Auto-Lock), màn hình Admin-web bị khóa nhưng mã nguồn cũ chỉ đặt `isLocked: true` trong React memory và không xóa JWT Token khỏi `localStorage`. Kẻ xấu chỉ cần bấm F5 (Reload) hoặc mở lại trang sau khi offline là có thể bypass hoàn toàn màn hình khóa để vào Dashboard mà không cần mật khẩu.
- **Giải pháp triển khai bảo mật toàn diện (4 Tầng):**
  1. `constants.js`: Bổ sung 4 hằng số quản lý phiên khóa an toàn: `STORAGE_KEYS.IS_LOCKED`, `STORAGE_KEYS.LOCKED_AT`, `STORAGE_KEYS.LOCKED_USER`, `STORAGE_KEYS.LAST_ACTIVE_AT`.
  2. `settings.context.jsx`:
     - Khởi tạo `isLocked` và `lockedAt` trực tiếp từ `localStorage`.
     - `lockScreen()`: Tiêu hủy 100% `ACCESS_TOKEN` và `REFRESH_TOKEN` khỏi `localStorage`, lưu cờ `IS_LOCKED = 'true'` và snapshot `LOCKED_USER`.
     - `unlockScreen(password)`: Gửi yêu cầu đăng nhập lại tới `/api/auth/login` với mật khẩu gõ từ bàn phím. Khi thành công, nhận cặp token mới, lưu vào `localStorage`, gỡ bỏ hoàn toàn cờ `IS_LOCKED` và chuyển sang `UNLOCKED`.
     - Inactivity & Activity Watcher: Theo dõi mốc `LAST_ACTIVE_AT` liên tục. Khi người dùng offline hoặc đóng tab rồi quay lại sau hơn 60 phút, hệ thống tự động kích hoạt khóa và xóa token ngay khi mở lại trang.
     - `safeClearCache()`: Bảo toàn các key khóa màn hình trong `protectedKeys`.
  3. `LockScreenModal.jsx`: Sử dụng `LOCKED_USER` để hiển thị avatar, tên và email Admin khi token đã bị xóa. Nút Mở khóa cho phép click để kích hoạt validation báo lỗi khi mật khẩu rỗng. Bấm Đăng xuất xóa sạch toàn bộ storage và chuyển về `/login`.
  4. `ProtectedRoute.jsx` & `auth.context.jsx`: Cho phép render `AppLayout` kèm `LockScreenModal` khi `isLocked === true`, ngăn chặn tuyệt đối việc truy cập nội dung hoặc bypass.
- **Bộ Kiểm Thử 2 Tầng (`settings.autolock.security.test.jsx`):**
  - Đạt **9/9 tests PASS 100%** (Tầng 1: UI inputs, toggle, modal; Tầng 2: Token Destruction, F5 Reload Persistence, 60-min Offline Auto-lock, Fresh Token Issuance, Wrong Password Rejection).
  - Toàn bộ test suite Admin-web đạt **17/17 test files PASS (122/122 tests PASS 100%)**.

### 17.8. Đo Lường Chuẩn Xác Phần Cứng CPU & RAM Thực Tế Của Máy Chủ (Host Machine), Triệt Tiêu Gán Cứng Giá Trị & Khắc Phục Tụt RAM Stream (2026-10-11)
- **Vấn đề cốt lõi & Nguyên nhân gốc rễ:**
  1. *CPU đo sai hoặc đứng yên*: Trước đây code sử dụng `os.cpus()` với công thức `(total - idle) / total`. Trong Node.js, `cpu.times` là tổng tick cộng dồn kể từ khi máy tính khởi động (boot), nên giá trị này chỉ là trung bình nhiều ngày/tuần, không phản ánh mức tải tức thời của server đang chạy.
  2. *RAM trên Dashboard bị tụt về `0/100 MB`*: API `getSystemHealth` ban đầu có trả về `ram.usedMb` và `ram.totalMb`. Tuy nhiên sau đó 3 giây, luồng socket `admin.metrics_stream` chỉ gửi `ramPercent` và `ramRssMb`. Hàm `handleMetricsStream` trong `ServerHealthPanel.jsx` ghi đè `ram: { percent, rssMb }` làm mất `usedMb` và `totalMb`, khiến thanh Gauge `value={ram?.usedMb ?? 0} max={ram?.totalMb ?? 100}` lập tức hiển thị `0/100 MB`.
- **Giải pháp triển khai đồng bộ (Backend & Frontend):**
  1. `SystemHardwareMonitor` (`src/Backend/core/resilience/system-hardware-monitor.js`):
     - Đo CPU thời gian thực chuẩn xác bằng kỹ thuật **Delta Ticks** giữa các lần lấy mẫu (1,000ms sliding interval):
       $$\% \text{CPU} = \text{round}\left(100 \times \frac{\Delta \text{total} - \Delta \text{idle}}{\Delta \text{total}}\right)$$
     - Đo RAM hệ thống thật từ `os.totalmem()` và `os.freemem()` của máy tính đang chạy: `totalMb`, `usedMb`, `freeMb`, `percent`, `rssMb`.
  2. `admin.service.js` & `index.js`:
     - Tích hợp `defaultSystemHardwareMonitor.getMetrics()`.
     - API `getSystemHealth` và Socket stream nhịp tim 3s `admin.metrics_stream` gửi đầy đủ: `cpuPercent`, `cpuCores`, `ramPercent`, `ramUsedMb`, `ramTotalMb`, `ramFreeMb`, `ramRssMb`.
  3. `feature.collector.js` & `aiops.service.js`:
     - Tích hợp `_getHardwareMetrics()` vào `FeatureCollector.getSample()`.
     - `getStatus()` fallback an toàn nạp `sample` ngay từ đầu, đảm bảo AIOps hiển thị thông số CPU/RAM máy thật ngay khi tải trang mà không cần đợi socket.
  4. `ServerHealthPanel.jsx`:
     - Bảo toàn `ramUsedMb`, `ramTotalMb`, `cpuCores` trong `handleMetricsStream`.
     - Nâng cấp `Gauge` hiển thị `(16 cores)` và dung lượng `(7.7 GB)` trực quan.
  5. `AIOpsPage.jsx`:
     - Signal Cards và Vector 4 hiển thị trực quan thông số CPU cores và RAM `used / total MB`.
- **Bộ Kiểm Thử 2 Tầng (2-Tier Testing Architecture):**
  - **Tầng 2 (Backend Real Host System Impact):** `tests/unit/system.hardware.monitor.test.js` (3/3 tests PASS 100%): kiểm tra cores match `os.cpus().length`, dung lượng RAM thực tế > 512MB, bảo toàn tính nhất quán toán học `totalMb ≈ usedMb + freeMb`, và tính delta ticks CPU.
  - **Tầng 1 (Admin-web UI & Realtime Socket Stream):** `src/tests/server.health.realtime.test.jsx` (3/3 tests PASS 100%): kiểm tra UI render đúng 16 CPU cores, 7,860 MB RAM, không bao giờ bị tụt về `0/100 MB` khi nhận socket stream.
  - Toàn bộ test suite Backend (281/281 tests PASS 100%) và Admin-web (18/18 test files PASS 100%).

### 17.9. Nâng Cấp Hệ Thống Bảo Trì 2 Loại Rõ Ràng & Bảng Lịch Sử Bảo Trì Lưu Trữ PostgreSQL Vĩnh Viễn (2026-10-11)
- **Bối cảnh & Yêu cầu của người dùng:**
  1. *Phân chia 2 loại bảo trì rõ ràng:*
     - **Bảo trì khẩn cấp (Emergency Maintenance):** Nút luôn màu ĐỎ (`bg-red-600`) ghi rõ "Bật Bảo Trì Khẩn Cấp" (khi tắt) và "Tắt Bảo Trì Khẩn Cấp" (khi bật). Luôn luôn cắt tải mọi người dùng di động (HTTP 503) và phát thông báo real-time qua Socket.IO tới Client-app. **Loại bỏ checkbox "Bảo trì khẩn cấp" vì bị thừa** (bảo trì tức thì luôn được hiểu là bảo trì khẩn cấp).
     - **Bảo trì theo lịch (Scheduled Maintenance):** Cho phép lên lịch hẹn thời điểm bắt đầu và thời điểm kết thúc dự kiến kèm phát thông báo tự động.
  2. *Bảng xem danh sách lịch sử bảo trì:* Lưu trữ trực tiếp và vĩnh viễn tại CSDL PostgreSQL (`maintenance_history`), ngoài các thông tin phiên bảo trì (loại, lý do, thời điểm bắt đầu/kết thúc, thời lượng, trạng thái), **bắt buộc phải có cột Người kích hoạt bảo trì (`activated_by`)**.
- **Giải pháp triển khai kỹ thuật toàn diện:**
  1. **Cơ sở dữ liệu PostgreSQL Supabase (Tuân thủ Rule 10 DB Guard):**
     - Tạo file DDL `src/Backend/database/25_create_maintenance_history_table.sql`:
       + Bảng `maintenance_history`: `id` (SERIAL PRIMARY KEY), `type` (EMERGENCY / SCHEDULED), `reason` (TEXT), `activated_by` (VARCHAR(100) NOT NULL), `started_at` (TIMESTAMPTZ), `ended_at` (TIMESTAMPTZ), `status` (ONGOING / COMPLETED / CANCELLED), `created_at` (TIMESTAMPTZ).
       + 3 Index tối ưu hóa truy vấn: `idx_maintenance_history_started_at`, `idx_maintenance_history_type`, `idx_maintenance_history_status`.
     - Thực thi an toàn qua `sync_to_supabase.js` mà không chạy `prisma migrate dev` làm hỏng Partial Indexes.
  2. **Backend Repository & Engine (`maintenance.repository.js` & `maintenance.manager.js`):**
     - `MaintenanceRepository`: Quản lý truy vấn đọc/ghi CSDL PostgreSQL, hỗ trợ in-memory fallback thông minh nếu xảy ra gián đoạn mạng CSDL.
     - `MaintenanceManager`:
       + `setMaintenance(active, reason, isEmergency, activatedBy)`: Mặc định `isEmergency = true`. Khi active: ghi nhận phiên mới vào CSDL với trạng thái `ONGOING`, tự động hủy mọi lịch hẹn trước đó. Khi deactivate: tự động cập nhật `ended_at = NOW()` và `status = 'COMPLETED'`.
       + `scheduleMaintenance(...)`: Lưu lịch hẹn; khi timer đếm ngược tới giờ hẹn, tự động kích hoạt phiên loại `SCHEDULED`.
       + `cancelScheduledMaintenance(...)`: Khi hủy lịch hẹn, cập nhật bản ghi thành `CANCELLED`.
     - API Endpoint: `GET /api/admin/system/maintenance/history` hỗ trợ phân trang (`page`, `limit`) và bộ lọc (`type`, `status`).
  3. **Admin-web UI (`BroadcastPage.jsx` & i18n):**
     - Đã loại bỏ hoàn toàn checkbox thừa `instantEmergency`.
     - Nút kích hoạt luôn có màu đỏ rực rỡ (`bg-red-600 hover:bg-red-700`) "Bật Bảo Trì Khẩn Cấp".
     - Bổ sung **Bảng Lịch Sử Các Phiên Bảo Trì Hệ Thống** ở cuối Tab 1 với đầy đủ các cột: Mã (#), Loại bảo trì (Badge Khẩn cấp / Theo lịch), Người kích hoạt (`activated_by`), Lý do / Thông điệp, Bắt đầu, Kết thúc, Thời lượng (tính toán động: "X phút", "Y giờ Z phút"), và Trạng thái.
     - Hỗ trợ bộ lọc Loại (Tất cả / Khẩn cấp / Theo lịch), bộ lọc Trạng thái (Tất cả / Đang diễn ra / Đã hoàn thành / Đã hủy), và nút Làm mới dữ liệu.
     - Đồng bộ đa ngôn ngữ 100% trong `src/Admin-web/src/locales/vi.js` và `en.js`.
- **Kiểm thử 2 Tầng (2-Tier Testing Architecture):**
  - **Tầng 1 (UI Interaction & Rendering):** `src/tests/broadcast.maintenance.history.test.jsx` (3/3 tests PASS 100%) và `src/tests/broadcast.page.test.jsx` (10/10 tests PASS 100%): Kiểm tra không còn checkbox thừa, nút bấm luôn đỏ, render đúng các cột và dữ liệu từ API CSDL PostgreSQL.
  - **Tầng 2 (System Impact & Behavioral Verification):** `src/Backend/tests/unit/admin.maintenance.history.test.js` (3/3 tests PASS 100%): Kiểm tra `setMaintenance(true)` ghi nhận vào CSDL với `isEmergency = true` và `activated_by`, `setMaintenance(false)` tự động tính toán thời gian kết thúc, phân trang và bộ lọc hoạt động chính xác.

### 17.10. Khắc Phục Triệt Để Lỗi Real-Time & Mất Mát Dữ Liệu Thời Gian Trong Nhật Ký Kiểm Toán (Audit Log) (2026-10-12)
- **Bối cảnh & Nguyên nhân cốt lõi (Root Cause Analysis):**
  1. *Lệch chuẩn tên trường thời gian (`time_req` vs `timeReq`):* Socket event đẩy lên snake_case (`time_req`, `time_res`), nhưng component `AuditLogPage.jsx` lại đọc camelCase (`log.timeReq`, `log.timeRes`). Hàm `fmt(undefined)` lập tức trả về `'—'`, làm 100% bản ghi real-time bị mất dữ liệu thời gian.
  2. *Lỗi Deduplication & Phân mảnh ID:* REST API trả về trường `id`, socket handler gán `idlog`. Biểu thức `item.idlog !== newLog.idlog` luôn đúng với các bản ghi REST, làm vô hiệu cơ chế lọc trùng và dẫn đến trùng lặp dữ liệu.
  3. *Vứt bỏ sự kiện Real-time âm thầm khi phân trang hoặc lọc:* Điều kiện chèn khóa cứng `if (page === 1 && !search.trim() && !statusFilter && !dateFrom && !dateTo)`. Khi Admin chuyển sang `page > 1` hoặc lọc trạng thái `Rejected`, sự kiện socket bị vứt bỏ hoàn toàn trong im lặng mà không có bất kỳ thông báo nào.
  4. *Backend drop log khi thiếu `targetId`:* Middleware `audit-log.middleware.js` có điều kiện `if (!targetId) return;`, khiến các truy cập nặc danh (401), brute-force login sai tài khoản, hoặc request quét lỗ hổng không được phát hiện trên Dashboard thời gian thực.
  5. *Thứ tự Middleware:* `auditLogMiddleware` nằm sau Rate Limiting, Quarantine và Maintenance, khiến các request bị chặn bởi hệ thống phòng vệ (429, 403, 503) không bao giờ kích hoạt kiểm toán.
- **Giải pháp triển khai kỹ thuật toàn diện:**
  1. **Chuẩn hóa DTO lưỡng tính (Dual-compatible DTO):**
     - `admin.repository.js`: `queryAuditLogs` map và trả về song song cả `timeReq` + `time_req`, `timeRes` + `time_res`, `id` + `idlog`, `request` + `action`, `req_status` + `status`, cùng đối tượng `account.username`.
     - `auth.service.js`: `emitAuditActivity` phát socket chứa đầy đủ cả 2 định dạng chuẩn ISO thời gian và định danh.
     - `AuditLogPage.jsx`: Tạo `newLog` lưỡng tính, hàm render sử dụng fallback an toàn `fmt(log.timeReq || log.time_req)`, bộ lọc trùng deduplicate đa năng `(item.id || item.idlog) !== incomingId`.
  2. **Cơ chế Real-time New Logs Sticky Banner:**
     - Khi Admin ở `page === 1` và sự kiện mới khớp bộ lọc đang chọn: Tự động chèn lên đầu bảng và deduplicate an toàn.
     - Khi Admin ở `page > 1` hoặc đang lọc tiêu chí khác: Tự động tăng biến đếm `newLogsCount` và hiển thị **Sticky Alert Banner** *"Có {count} hoạt động mới vừa phát sinh [Xem ngay]"*. Khi click, hệ thống tự động reset về trang 1, làm mới danh sách và xóa thông báo.
     - Cập nhật đa ngôn ngữ trong `src/Admin-web/src/locales/vi.js` và `en.js`.
  3. **Tối ưu vị trí Middleware & Giám sát An ninh Nặc danh:**
     - Di chuyển `auditLogMiddleware` lên ngay sau `defaultAdminPriority` trong `app.js` để gắn `res.on('finish')` sớm nhất, bắt trọn mọi kết quả kể cả khi bị chặn bởi Quarantine, Maintenance, Load Shedding, hay Rate Limiter.
     - Khi `!targetId` (request chưa xác thực / tài khoản không tồn tại): Không ghi CSDL PostgreSQL (bảo toàn ràng buộc NOT NULL / FK và tuân thủ Rule 10 DB Guard), nhưng **vẫn phát Socket.IO real-time event lên Admin-web** với `idaccount: null`, `user: 'Anonymous / Guest'` để Admin giám sát tức thời mọi hành vi tấn công/bất thường.
- **Kiểm thử 2 Tầng (2-Tier Testing Architecture):**
  - **Tầng 1 (UI Render & Interaction):** `src/tests/audit.page.test.jsx` (8/8 tests PASS 100%): Kiểm tra thời gian hiển thị chuẩn xác (không bị `'—'`), lọc trùng an toàn giữa REST item và Socket item, hiển thị banner thông báo khi phân trang hoặc lọc.
  - **Tầng 2 (System Impact & Backend Integration):**
    + `src/Backend/tests/unit/admin.audit.query.test.js` (3/3 tests PASS 100%): Kiểm tra DTO lưỡng tính trả về từ Repository.
    + `src/Backend/tests/unit/audit.log.test.js` (7/7 tests PASS 100%): Kiểm tra middleware phát Socket event ngay cả khi request không có `targetId`.
  - **Hồi quy toàn diện:** 100% test suites Admin-web (19/19 files PASS) và Backend v2 (54/54 tests PASS).

### 17.11. Tinh Chỉnh Giao Diện AIOps Sentinel & Nâng Cấp Nghiệp Vụ Ma Trận Phong Tỏa (Quarantine Matrix) Đồng Bộ Cặp (IP, Tài Khoản) (2026-10-12)
- **Bối cảnh & Yêu cầu của người dùng:**
  1. *Tinh chỉnh giao diện AIOps (15 mục UI):*
     - Bỏ phụ đề Header và Scaler ("Học baseline...", "Admin cập nhật số lượng...", "(Target Concurrency Scaler)", "Mẫu chọn nhanh:").
     - Bỏ dòng "Quy mô đang áp dụng: 100 CCU" tại card Số người dùng đồng thời.
     - Các nút mẫu chọn nhanh chuẩn hóa thành "500 Người", "1.000 Người", "5.000 Người", "10.000 Người" (bỏ các chú thích trong ngoặc).
     - Đổi chú thích thang điểm Threat Score từ hàng ngang dàn trải sang lưới 2x2 badges trực quan ("0-59: An toàn", "60-79: Tăng cao", "80-89: Cảnh báo", "90+: Nguy cấp").
     - Bỏ text công thức tổng hợp và log "Phòng vệ Sentinel: ✅ HỆ THỐNG AN TOÀN...".
     - Sửa "Cửa sổ 10 giây" thành "Tần suất: {n} Giây". Bỏ 4 chú thích phụ dưới các chỉ số xâm nhập.
     - Sức chịu tải phần cứng: bỏ nhãn "Node.js Engine", "Trễ vòng lặp sự kiện", "Tải đa nhân xử lý". Bộ nhớ RAM đưa số % xuống dòng: hàng trên hiển thị `X / Y MB`, hàng dưới hiển thị `Nguy cơ Memory Leak: n%`.
     - 4 Vectơ Rủi Ro: bỏ subtitle mô tả cơ chế tính điểm, bỏ nhãn "4 Sub-scores độc lập", bỏ box trạng thái cạnh switch toggle ("Bình thường|Chỉ đo lường"), và xóa hoàn toàn 4 box log cơ chế phòng vệ nhằm bảo vệ bí mật công nghệ an ninh.
     - Active Quarantine Blacklist: bỏ subtitle mô tả các nguồn IP tấn công.
  2. *Nâng cấp nghiệp vụ Ma trận Phong tỏa (Quarantine Matrix) - Mục 16:*
     - Khi phát hiện tấn công, hệ thống khóa tạm thời cả IP vi phạm và tài khoản liên quan (`(IP, Tài khoản)`).
     - Hỗ trợ quan hệ 1-N (1 IP tấn công nhiều tài khoản hoặc 1 tài khoản bị khai thác trên nhiều IP).
     - Phân định 2 cột thao tác độc lập:
       + **Thao tác IP:** Nút "Mở khóa IP" (gỡ chặn tạm thời) & nút "Khóa IP" (khóa vĩnh viễn IP).
       + **Thao tác Tài khoản:** Nút "Mở khóa TK" (kích hoạt lại tài khoản trong CSDL) & nút "Khóa TK" (vô hiệu hóa `status = 'Locked'` vĩnh viễn trong CSDL).
     - *Tính đồng bộ dữ liệu đa dòng:* Khi admin mở khóa hoặc khóa vĩnh viễn IP $X$, toàn bộ các dòng ma trận có cùng IP $X$ được đồng bộ tức thì. Khi thao tác với Tài khoản $U$, toàn bộ các dòng có cùng $U$ được đồng bộ và cập nhật trạng thái bảng `account` trong CSDL PostgreSQL.
- **Giải pháp triển khai kỹ thuật toàn diện:**
  1. **Backend Engine (`aiops.quarantine.js`, `aiops.controller.js`, `admin.routes.js`, `feature.collector.js`):**
     - Quản lý cấu trúc `_pairs` map theo khóa tổ hợp `ipHash:username` hoặc `ipHash:idaccount`.
     - `quarantinePair({ ip, maskedIp, ipHash, username, idaccount, reason, durationMinutes })`: Tự động khóa tạm cả IP lẫn tài khoản, gọi Prisma cập nhật `account.status = 'Locked'`.
     - `unblockIp({ ipHash })` & `permanentBanIp({ ipHash })`: Cập nhật toàn bộ các pairs có cùng `ipHash`.
     - `unblockAccount({ username, idaccount })`: Cập nhật các pairs và ghi CSDL `account.status = 'Active'`.
     - `permanentBanAccount({ username, idaccount })`: Cập nhật các pairs thành permanent ban và ghi CSDL `account.status = 'Locked'`.
     - Đăng ký 4 REST endpoints trong `admin.routes.js` có phân quyền admin nghiêm ngặt.
  2. **Admin-web UI (`AIOpsPage.jsx`, `aiops.api.js`, Locales):**
     - Tinh chỉnh 15 mục giao diện theo chuẩn thiết kế sạch, hiện đại và cân đối bố cục.
     - Bảng ma trận phong tỏa hiển thị rõ ràng 2 cột Thao tác IP và Thao tác Tài khoản với các badges trạng thái ("Tạm khóa", "Đã mở khóa", "Khóa vĩnh viễn").
     - Triển khai Optimistic Update cập nhật đa dòng đồng bộ tức thời khi Admin thực hiện thao tác.
     - Đầy đủ bản dịch trong `src/Admin-web/src/locales/vi.js` và `en.js`.
- **Kiểm thử 2 Tầng (2-Tier Testing Architecture):**
  - **Tầng 1 (Admin-web UI & Layout):** `src/tests/aiops.ui.fixes.matrix.test.jsx` (14/14 tests PASS 100%) và `src/tests/aiops.page.test.jsx` (24/24 tests PASS 100%).
  - **Tầng 2 (Backend Real System Impact & Quarantine Matrix):** `src/Backend/tests/unit/aiops.quarantine.matrix.test.js` (5/5 tests PASS 100%), `src/Backend/tests/unit/aiops.quarantine.test.js` (16/16 tests PASS 100%), và `src/Backend/tests/v2/aiops.multivector.test.js` (13/13 tests PASS 100%).
  - Tổng cộng **72/72 tests chuyên sâu cho AIOps PASS 100%**.

#### 🔄 2026-10-12 / 2026-10-13 — Hoàn Thiện & Nghiệm Thu AIOps Sentinel Theo Chuẩn PO (Bảng RCA & Nguồn Theo Dõi Đặc Biệt & Đồng Bộ CSDL)
- **Bối cảnh & Yêu cầu PO:**
  1. *Bảng "Tổng quan nguyên nhân bất thường" (RCA):*
     - Cột Đối tượng: Ghi rõ `Username` (dạng `TK: <username>`); đối với sự cố tài nguyên ghi rõ `TK: Hệ thống nội bộ`.
     - Cột IP: Ghi rõ ràng và che mờ nghiêm ngặt chuẩn `192.168.xxx.xxx`; đối với tài nguyên ghi `IP: Nội bộ hệ thống`. Tuyệt đối không bao giờ chặn IP/TK cho sự cố tài nguyên máy chủ.
     - Cột Tình trạng: Số lần lặp lại tính tổng hợp theo đối tượng & IP trong hệ thống (`actor_total_hits`). Hiển thị mốc sớm nhất (`first_detected_at`), sắp xếp log mới nhất (`last_seen_at DESC`) lên đầu.
  2. *Bảng "Nguồn theo dõi đặc biệt" (Đổi tên từ Active Quarantine Blacklist):*
     - Bỏ thống kê gộp "40 nguồn đang bị phong tỏa".
     - Cột Địa chỉ IP: Đổi tên header thành `Địa chỉ IP`, giữ dãy số IP, bỏ tick 'v', bỏ badge 'đã mở khóa' và bỏ button điều tra.
     - Cột Tài khoản: Bỏ icon hình người, bỏ badge 'đã mở khóa', giữ tên tài khoản sạch sẽ.
     - Cột Vector (Mới): Thêm ngay sau cột Tài khoản (`Xác thực`, `Lưu lượng`, `Khai thác`).
     - Cột Nguyên nhân phong tỏa: Tóm tắt súc tích, chi tiết dài đưa vào modal Hồ sơ điều tra an ninh.
     - Cột Thời gian còn lại: Phân tách độc lập 2 dòng `IP: X giờ Y phút` và `TK: X giờ Y phút`. Khi IP hoặc Tài khoản mở khóa (`unlocked`) hoặc phong tỏa vĩnh viễn (`permanent`), thời gian tương ứng triệt tiêu hiển thị `--` (`IP: --` hoặc `TK: --`), chỉ hiển thị thời gian còn lại khi ở trạng thái tạm khóa.
     - Cột Thao tác IP & Thao tác Tài khoản: Bỏ 2 dòng log phía sau button. Tạm khóa: hiển thị 2 nút `Phong tỏa` + `Mở khóa`. Hoạt động: hiển thị nút `Tạm khóa`. Phong tỏa vĩnh viễn: chỉ hiển thị text badge `Tài khoản đã bị phong tỏa` / `IP đã bị phong tỏa`, hoàn toàn không còn hiển thị nút bấm (không còn nút Mở khóa). Bỏ toàn bộ icon trong button (chỉ để chữ). Đổi màu CSS sang gam màu phấn dịu nhẹ (`rose-50`/`rose-700`, `amber-50`/`amber-700`, `emerald-50`/`emerald-700`), màu nền badge nhạt hơn chữ.
     - Cột Thao tác (Mới): Thêm ở cuối bảng với icon con mắt màu xanh (`visibility`) mở modal Hồ sơ điều tra an ninh.
     - Tích hợp bộ phân trang `Pagination` chuyên dụng cho bảng Nguồn theo dõi đặc biệt.
  3. *Đồng bộ CSDL Toàn Diện (Không chỉ sửa cục bộ tại UI):*
     - CSDL PostgreSQL cho 3 bảng ma trận phong tỏa (`aiops_ip_quarantine`, `aiops_account_quarantine`, `aiops_quarantine_incident_link`) và bảng `account` (Prisma):
       + Khi IP/TK mở khóa (`UNLOCKED`) hoặc phong tỏa vĩnh viễn (`PERMANENT`): CSDL bắt buộc gán `"expires_at" = NULL` (triệt tiêu timestamp cũ).
       + Khi IP/TK tạm khóa (`TEMPORARY`): CSDL ghi đè timestamp hết hạn mới (`expires_at = $expiresAt`).
       + Tự động cập nhật bảng `account` sang `status: 'Locked'` khi có lệnh cách ly, tạm khóa, hoặc phong tỏa vĩnh viễn tài khoản.
       + Tự động cập nhật bảng `account` sang `status: 'Active', reason_inactive: null` khi Admin mở khóa hoặc khi tạm khóa tự động hết hạn (`auto-expire`).
- **Kết quả Kiểm thử (2-Tier Testing):**
  - Backend Unit: **264/264 tests PASS 100%** (bao gồm `aiops.quarantine.repository.test.js` 9/9 PASS, `aiops.quarantine.matrix.test.js` 7/7 PASS, `aiops.quarantine.test.js` 16/16 PASS, `aiops.quarantine.controller.test.js` 4/4 PASS).
#### 🔄 2026-10-13 — Tự Động Mở Khóa IP & Tài Khoản Khi Thời Gian Còn Lại Đếm Ngược Hoàn Thành (Auto-Expire & Real-Time Auto-Unblock)
- **Bối cảnh & Yêu cầu:**
  - Khi thời gian còn lại đếm ngược hoàn thành (về 0 / hết hạn), hệ thống phải **tự động mở khóa** đối tượng tương ứng (IP / Tài khoản).
  - Loại bỏ hoàn toàn tình trạng các bản ghi từ quá khứ (hôm qua hoặc nửa đêm) vẫn hiển thị "IP: 4 giờ / TK: 4 giờ".
- **Kiến trúc & Triển khai 3 Tầng:**
  1. **Frontend UI (Admin-web - Real-Time Dynamic Ticker):**
     - Bổ sung state `currentClientTime` và ticker 5 giây (`setInterval(..., 5000)`) để tính toán thời gian thực.
     - Khi `diffMs <= 0` hoặc `effectiveMin <= 0`:
       + Tự động kích hoạt cờ `isIpExpired = true` / `isAccountExpired = true`.
       + `isIpUnlocked = item.ipStatus === 'unlocked' || isIpExpired`.
       + `isAccountUnlocked = item.accountStatus === 'unlocked' || isAccountExpired`.
       + Cột Thời gian còn lại tự động triệt tiêu và hiển thị nhãn `--` (`IP: --` / `TK: --`).
       + Cột Thao tác tự động chuyển sang nút `Tạm khóa IP` / `Tạm khóa TK` (ẩn hoàn toàn các nút `Phong tỏa` và `Mở khóa`).
  2. **Backend Engine (`aiops.quarantine.js`):**
     - Tích hợp bộ quét định kỳ ngầm `startAutoExpireTimer(15000)` chạy mỗi 15 giây.
     - Phương thức `sweepExpiredQuarantines()` rà soát đồng bộ:
       + IP hết hạn: chuyển `ipStatus = 'unlocked'`, `ipExpiresAt = null`, gỡ khỏi bộ nhớ chặn `_map` & `_byHash`, cập nhật CSDL `aiops_ip_quarantine` sang `UNLOCKED`.
       + Tài khoản hết hạn: chuyển `accountStatus = 'unlocked'`, `accountExpiresAt = null`, cập nhật CSDL `aiops_account_quarantine` sang `UNLOCKED`, đồng bộ bảng `account` Prisma về `status: 'Active', reason_inactive: null`.
       + Phát sự kiện Socket.io `admin.quarantine_updated` tới phòng `admin_room` để Admin-web nhận diện và tự đồng bộ tức thì.
     - Sửa phương thức `hydrateFromDatabase()`: Chỉ gán trạng thái `temporary` nếu `expires_at > nowTs`; nếu hết hạn hoặc không có bản ghi thì chuẩn hóa thành `unlocked` với `expiresAt = null`, triệt tiêu hoàn toàn bug gán nhầm `temporary` cho các bản ghi cũ từ hôm qua.
  3. **Database Repository (`aiops.quarantine.repository.js`):**
     - Bổ sung phương thức `autoExpireInDatabase()` chạy lệnh SQL tham số hóa giải phóng:
       `UPDATE "aiops_ip_quarantine" SET "status" = 'UNLOCKED', "expires_at" = NULL, "unblocked_at" = NOW(), "unblocked_by" = 'AIOps Auto-Expire' WHERE "status" = 'TEMPORARY' AND "expires_at" <= NOW()` (tương tự cho `aiops_account_quarantine`).
     - Tích hợp vào `loadActiveQuarantines()` chạy giải phóng trước khi nạp dữ liệu.
- **Kiểm thử 2 Tầng (2-Tier Testing Architecture):**
  - Backend Unit: `tests/unit/aiops.quarantine.repository.test.js` (10/10 PASS), `tests/unit/aiops.quarantine.matrix.test.js` (8/8 PASS), `tests/unit/aiops.quarantine.test.js` (15/15 PASS), `tests/unit/aiops.quarantine.controller.test.js` (3/3 PASS). Toàn bộ Backend npm test: **321/321 PASS 100%**.
  - Admin-web Vitest: `src/tests/aiops.ui.fixes.matrix.test.jsx` (18/18 PASS 100%, bao gồm test 16.9 tự động mở khóa trên UI khi thời gian đếm ngược về 0).

#### 🔄 2026-10-13 — Tối Ưu Hệ Số Đe Dọa Theo Giá Trị Thực Tế & Điều Chỉnh Bố Cục Trang AIOps
- **Yêu cầu & Triển khai:**
  1. *Hệ số đe dọa (Threat Score) lấy theo giá trị thực được tính toán, không mặc định là 5:*
     - `src/Backend/modules/aiops/anomaly.detector.js`: Bỏ kẹp sàn `Math.max(5, ...)` và fallback 5, chuyển thành `rawMax = activeScores.length > 0 ? Math.max(...activeScores) : 0` và `threatScore = Math.min(100, Math.max(0, Math.round(rawMax + corroborationBonus)))`. Khi toàn bộ các vectơ an toàn (0 hoặc < 5), Threat Score hiển thị chính xác giá trị thực tế đo lường được (VD: 0 hoặc 1).
     - `src/Backend/modules/aiops/aiops.service.js`: Khởi tạo `_currentStatus.threatScore = 0` (thay vì 5).
     - `src/Admin-web/src/pages/system/AIOpsPage.jsx`: Cập nhật các fallback điểm rủi ro `threatScore ?? 0` (thay vì 5).
  2. *Dời bảng "Nguồn theo dõi đặc biệt" xuống dưới cùng trang:*
     - Thay đổi thứ tự layout trong `AIOpsPage.jsx`:
       * Khối 1: Bảng điều khiển & Ma trận 4 Vectơ Rủi ro
       * Khối 2: Biểu Đồ SVG Xu Hướng 4 Vectơ Rủi Ro
       * Khối 3: Bảng Tổng Quan Nguyên Nhân Bất Thường (RCA)
       * Khối 4: Bảng Nguồn Theo Dõi Đặc Biệt (Đặt ở dưới cùng trang)
- **Kiểm thử 2 Tầng (2-Tier Testing Architecture):**
  - Backend Unit: `tests/unit/aiops.detector.test.js` (12/12 PASS, bao gồm test 10 kiểm tra Threat Score giá trị thực), `tests/unit/aiops.service.test.js` (9/9 PASS). Toàn bộ Backend npm test: **322/322 PASS 100%**.
  - Admin-web Vitest: `src/tests/aiops.ui.fixes.matrix.test.jsx` (18/18 PASS), `src/tests/aiops.page.test.jsx` (24/24 PASS), `src/tests/aiops.trend.chart.and.rca.fixes.test.jsx` (9/9 PASS), `src/tests/aiops.quarantine.forensics.ui.test.jsx` (2/2 PASS).

#### 🔄 2026-10-13 — Tối Ưu Empty State Bảng RCA & Nâng Cấp Quản Trị Bảo Trì Hệ Thống (BroadcastPage & Backend)
- **Bối cảnh & Yêu cầu:**
  1. *Thông báo của Bảng tổng quan nguyên nhân bất thường (RCA):*
     - Khi không có dữ liệu (theo bộ lọc hoặc trong CSDL), chỉ cần ghi nhận súc tích `"Không tìm thấy sự cố"`. Loại bỏ icon tick lớn, nút bấm xóa bộ lọc và các mô tả dài dòng không cần thiết.
  2. *Quản trị Bảo trì (BroadcastPage & Backend):*
     - Bỏ các ghi chú, quy tắc không cần thiết: Xóa khối ghi chú màu đỏ (Nguyên tắc bảo trì khẩn cấp, tác động thời gian thực) bên form Kích hoạt khẩn cấp và khối quy tắc màu vàng (PO Policy) bên form Lên lịch.
     - Bổ sung bộ phân trang chuẩn (`Pagination.jsx`) cho bảng Lịch sử các phiên bảo trì (hỗ trợ chọn 5, 10, 20, 50 phiên/trang, hiển thị item range, chuyển trang).
     - Khi hệ thống bắt đầu và kết thúc bảo trì:
       * Tự động phát thông báo đa kênh: Khi bắt đầu bảo trì phát Broadcast khẩn cấp (`⚠️ BẢO TRÌ HỆ THỐNG KHẨN CẤP`) và Socket.IO; khi kết thúc bảo trì tự động phát Broadcast khôi phục (`✅ HỆ THỐNG ĐÃ KẾT THÚC BẢO TRÌ`) qua NotificationService và Socket.IO.
       * Admin-web (`AppLayout`): Hiển thị Global Maintenance Mode Banner khi hệ thống đang bảo trì và hiển thị Toast xanh khi kết thúc bảo trì.
       * Ngăn chặn thao tác ảnh hưởng hệ thống: Chặn 100% request người dùng Client-app (HTTP 503 `MAINTENANCE_MODE`); trên Admin-web, vô hiệu hóa form và nút submit lên lịch bảo trì mới để triệt tiêu nguy cơ xung đột lịch trình.
- **Kiểm thử 2 Tầng (2-Tier Testing Architecture):**
  - Backend Unit: `src/Backend/tests/unit/admin.priority.maintenance.test.js` (22/22 tests PASS, bao gồm test 21 kiểm tra phát broadcast khi kết thúc bảo trì). Toàn bộ Backend npm test: **323/323 PASS 100%**.
  - Admin-web Vitest: `src/tests/broadcast.maintenance.history.test.jsx` (7/7 PASS), `src/tests/broadcast.page.test.jsx` (10/10 PASS), `src/tests/aiops.trend.chart.and.rca.fixes.test.jsx` (10/10 PASS, bao gồm test 2.13 kiểm tra Empty state rút gọn). Toàn bộ test suite Admin-web PASS 100%. Build production bundle: **169 modules transformed, 0 errors**.

#### 🔄 2026-10-13 — Tinh Chỉnh Giao Diện & Khắc Phục Triệt Để Phân Trang Trang Bảo Trì & Thông Báo (BroadcastPage)
- **Bối cảnh & Yêu cầu:**
  1. *Loại bỏ phụ đề trang:* Bỏ text `"Quản trị chế độ bảo trì 2 tầng (Bình thường / Khẩn cấp) & Phát tin nhắn toàn hệ thống tới Client-app"`.
  2. *Bỏ box "HỆ THỐNG ĐANG HOẠT ĐỘNG BÌNH THƯỜNG":* Khi hệ thống ở trạng thái bình thường (`active === false`), ẩn hoàn toàn banner xanh để tiết kiệm không gian màn hình; chỉ hiển thị banner cảnh báo khi hệ thống thực sự đang kích hoạt bảo trì.
  3. *Rút gọn checkbox hẹn giờ:* Bỏ đoạn mô tả dài dòng phía dưới và vế sau, chỉ giữ lại duy nhất nhãn `"Tự động phát thông báo"`.
  4. *Sắp xếp lại cụm nút điều khiển:* Sửa thành `"Lên lịch bảo trì"` và `"Làm mới"`. Nút `"Làm mới"` được tích hợp ngay bên phải nút `"Lên lịch bảo trì"` trong cùng form, loại bỏ thanh footer riêng biệt bên dưới.
  5. *Thu nhỏ card Kích hoạt bảo trì khẩn cấp:* Thêm `items-start` vào grid 2 cột và loại bỏ `justify-between` trên card bên trái, giúp nút bấm nằm gọn gàng ngay dưới ô nhập lý do, triệt tiêu toàn bộ khoảng trống trắng thừa.
  6. *Bỏ mô tả CSDL PostgreSQL:* Xóa dòng phụ đề `"Nhật ký vĩnh viễn lưu trữ tại CSDL PostgreSQL, theo dõi người kích hoạt, thời lượng và trạng thái"` trên bảng lịch sử.
  7. *Khắc phục lỗi đè icon dropdown bộ lọc:* Bổ sung padding-right `pr-8` cho cả 2 thẻ select Loại bảo trì và Trạng thái, chừa khoảng trống an toàn cho mũi tên trỏ xuống.
  8. *Bỏ badge "Tổng: 5 phiên":* Loại bỏ badge đếm phiên thừa ở tiêu đề bảng lịch sử (thông tin số phiên đã được hiển thị chuẩn hóa ở thanh phân trang bên dưới).
  9. *Khắc phục triệt để lỗi phân trang (Pagination):*
     - Chuẩn hóa việc bóc tách payload từ API `adminApi.getMaintenanceHistory`: Đọc chính xác `data.data` (mảng dòng) và `data.pagination` (object phân trang), không bị mất `total` và `totalPages` khi `res.data.data` là một mảng.
     - Triệt tiêu lỗi Race Condition trong `Pagination.jsx`: Thay vì gọi đồng thời cả `onPageSizeChange` và `onPageChange` gây ra 2 request bất đồng bộ đè lên nhau, chỉ gọi `onPageSizeChange(newSize)` để component cha xử lý việc reset trang và tải lại dữ liệu với `limit` mới.
     - Bảo toàn `limit` đã chọn: Khi người dùng đổi bộ lọc Type/Status hoặc bấm nút Làm mới, `limit` hiện tại được giữ nguyên, không bị reset về 10.
- **Kiểm thử 2 Tầng (2-Tier Testing Architecture):**
  - Vitest Unit & Integration: `src/tests/broadcast.maintenance.history.test.jsx` (9/9 PASS, bao gồm test 8 kiểm tra giao diện và test 9 kiểm tra phân trang & tác động hệ thống), `src/tests/broadcast.page.test.jsx` (10/10 PASS). Toàn bộ 19/19 tests bảo trì & thông báo PASS 100%.
  - Production Build: `vite build` PASS (169 modules, 0 errors).


#### 🔄 2026-10-14 — Chuẩn Hóa Bảng RCA (Bỏ Dòng "Gần nhất", Username & Real Masked IP) & Cột Địa Chỉ IP Bảng Nguồn Theo Dõi Đặc Biệt
- **Yêu cầu & Bối cảnh Nghiệp vụ (PO Specification):**
  1. *Bảng "Tổng quan nguyên nhân bất thường" (RCA Persistent Journal):*
     - **Cột Tình trạng:** Loại bỏ hoàn toàn dòng chữ phụ `Gần nhất: ...`, chỉ giữ lại thời điểm phát hiện lần đầu, nhãn trạng thái (`ĐANG DIỄN RA` / `ĐÃ GIẢM THIỂU`), và số lần lặp lại (`Lặp lại X lần` / `Phát hiện lần 1`).
- **Yêu cầu & Bối cảnh Nghiệp vụ (PO Specification):**
  1. *Bảng "Tổng quan nguyên nhân bất thường" (RCA Persistent Journal) > Cột Đối tượng:*
     - `TK:`: Ghi nhận `username` tài khoản thật (tự động tra cứu từ bảng `account` trong CSDL khi có `userId`, ưu tiên tên đăng nhập thực tế của đối tượng vi phạm, chỉ dùng fallback `Khách vãng lai / Ẩn danh` khi là khách vãng lai, hoặc `Hệ thống nội bộ` khi là sự cố phần cứng máy chủ).
     - `IP:`: Ghi nhận IP thực tế đã được che mờ theo mẫu **`192.168.xxx.xxx`** hoặc **`a.b.xxx.xxx`** (giữ 2 octet mạng đầu của IP thật, che 2 octet sau bằng `xxx.xxx`, loopback chuẩn hóa `127.0.xxx.xxx`). Tuyệt đối loại bỏ toàn bộ chuỗi mockup tiếng Việt (`1 địa chỉ IP tập trung`, `Nhiều nguồn IP phân tán`, `Nguồn thăm dò lỗ hổng`) và các chuỗi placeholder (`traffic_cluster_ip`, `xx.xx.xx.xx`, `xx.xx.xxx.xxx`).
  2. *Bảng "Nguồn theo dõi đặc biệt" (Quarantine Table) > Cột Địa chỉ IP:*
     - Ghi nhận IP thực tế đã che mờ mẫu chuẩn **`192.168.xxx.xxx`** hoặc **`a.b.xxx.xxx`** (bảo toàn 2 octet đầu của IP nguồn, ví dụ: `113.161.xxx.xxx`).
     - Tuyệt đối không hiển thị toàn bộ dấu x (`xx.xx.xxx.xxx` hoặc `xx.xx.xx.xx`).
- **Thực thi Kỹ thuật:**
  1. *Backend Data Engine & Anomaly Detection:*
     - `src/Backend/modules/aiops/feature.collector.js`: Nâng cấp `_maskIp(rawIp)` tạo định dạng `${p[0]}.${p[1]}.xxx.xxx`, quét `_ipStats` tìm IP nguồn có request cao nhất, failed logins cao nhất, probe lỗ hổng cao nhất để gán vào `topTrafficActor`, `topAuthActor`, `topExploitActor`.
     - `src/Backend/modules/aiops/anomaly.detector.js`: Xóa bỏ 100% các chuỗi mockup tiếng Việt và `traffic_cluster_ip`, sử dụng IP thực tế từ collector hoặc fallback `192.168.xxx.xxx`.
     - `src/Backend/modules/aiops/aiops.quarantine.js`: Cập nhật `maskIp()` tuân thủ chuẩn 3 chữ x (`xxx.xxx`), tự động sanitize các bản ghi cũ từ RAM/DB khi hydrate.
     - `src/Backend/modules/aiops/aiops.quarantine.repository.js`: Đặt default `maskedIp = '192.168.xxx.xxx'`, bổ sung SQL update tự động các row `masked_ip LIKE '%xx.xx%'` trong `aiops_ip_quarantine` và `actor_identity` trong `aiops_incident` sang `192.168.xxx.xxx`.
     - `src/Backend/modules/aiops/aiops.repository.js`: Trong `upsertIncident()`, tự động tra cứu `username` từ bảng `account` theo `userId` nếu chưa có username.
  2. *Frontend Admin-web:*
     - `src/Admin-web/src/pages/system/AIOpsPage.jsx`: Nâng cấp `formatMaskedIp()` nhận diện và giữ 2 octet đầu chuẩn (`a.b.xxx.xxx`), loopback (`127.0.xxx.xxx`), tự động khử sạch các placeholder `xx.xx.xx.xx`, `xx.xx.xxx.xxx` và text mockup tiếng Việt về `192.168.xxx.xxx`.
     - Cập nhật Cột Đối tượng trong bảng RCA hiển thị `TK: <username>` và `IP: <formatMaskedIp>`.
     - Cập nhật Cột Địa chỉ IP trong bảng Quarantine hiển thị `formatMaskedIp`.
- **Kiểm thử 2 Tầng (Rule 11 Verification):**
  - **Tầng 1 (Giao diện & Thao tác):** Tạo test suite 2 tầng `src/Admin-web/src/tests/aiops.object.and.ip.masking.test.jsx`:
    + Test 1.1: Bảng RCA > Cột Đối tượng hiển thị đúng username tài khoản thật (`TK: attacker_victim_real`).
    + Test 1.2: Bảng RCA > Cột Đối tượng hiển thị IP thực đã che mờ dạng `a.b.xxx.xxx` (`113.161.xxx.xxx`).
    + Test 1.3: Bảng RCA > Loại bỏ hoàn toàn mockup `1 địa chỉ IP tập trung`, tự động chuẩn hóa về `192.168.xxx.xxx`.
    + Test 1.4: Bảng RCA > Sự cố tài nguyên hệ thống nội bộ hiển thị `Hệ thống nội bộ` và `Nội bộ hệ thống`.
    + Test 1.5: Bảng Quarantine > Cột Địa chỉ IP tuyệt đối không hiển thị `xx.xx.xxx.xxx`, tự động chuẩn hóa `192.168.xxx.xxx` và `113.161.xxx.xxx`.
  - **Tầng 2 (Tác động Hệ thống Thực tế):**
    + Test 2.1: Thao tác Phong Tỏa IP từ RCA Modal mở dialog phong tỏa chứa chính xác IP thực đã che mờ (`113.161.xxx.xxx`), không chứa `xx.xx.xx.xx`, gọi API `quarantineActor` với hash và vector thực tế của sự cố.
  - Kết quả kiểm thử: **6/6 tests PASS 100%**. Toàn bộ test suite Admin-web (183/183 tests) và Backend (324/324 tests) PASS 100%. Build production bundle: **169 modules transformed, 0 errors**.

### 7.15 Quản Lý Xóa Mềm & Duy Trì Hiển Thị Bản Ghi Đã Xóa (User & Category Soft-Delete Visibility) (🆕 2026-10-14)
- **Bối cảnh & Yêu cầu từ PO:**
  - Trang Quản lý người dùng (`/users`) và Quản lý danh mục (`/categories`), khi xóa thì chỉ xóa mềm (Soft Delete, cập nhật `delete_at`), không xóa cứng.
  - Danh mục và tài khoản đã xóa **vẫn phải tiếp tục hiển thị lên màn hình danh sách** kèm trạng thái "Đã xóa", không được phép biến mất khỏi giao diện khi vừa bấm xóa hay khi reload lại trang.
- **Thực thi Kỹ thuật Backend:**
  - `src/Backend/modules/admin/admin.repository.js`: Trong `getAllCategories`, loại bỏ mệnh đề lọc cứng `delete_at: null` đối với Admin; bổ sung trường `delete_at` vào mệnh đề `select`. Giữ nguyên ràng buộc bảo mật `is_default: true` để bảo vệ quyền riêng tư người dùng (không trả về danh mục cá nhân).
  - `src/Backend/modules/admin/admin.service.js`: Trong `getCategories`, bổ sung mapping `status: c.delete_at ? 'deleted' : 'active'` và `delete_at: c.delete_at || null`. Chặn các thao tác chỉnh sửa hoặc xóa tiếp trên danh mục đã bị xóa mềm.
- **Thực thi Kỹ thuật Frontend (Admin-web):**
  - `src/Admin-web/src/pages/users/UserListPage.jsx`:
    + Trong hàm `confirmDelete`: Thay vì `filter` loại trừ xóa mất user khỏi mảng state, cập nhật trực tiếp user đó sang trạng thái `status: 'deleted'` và `delete_at: new Date().toISOString()`. Đồng thời mở rộng bộ lọc nếu đang ở tab khác để người dùng nhìn thấy ngay dòng đã xóa.
    + Thống kê & Quick Pill Tabs: Bổ sung Tab `Đã Xóa` (`id: 'deleted'`, icon: `delete_sweep`) hiển thị số lượng tài khoản đã xóa mềm theo thời gian thực.
  - `src/Admin-web/src/pages/categories/CategoryPage.jsx`:
    + `fetchCategories`: Nhận diện `status: c.status || (c.delete_at ? 'deleted' : 'active')` và `delete_at: c.delete_at`.
    + Cột Tên danh mục: Hiển thị badge màu đỏ pastel `Đã xóa` (`bg-rose-50 text-rose-700 border border-rose-200/80`) bên cạnh tên danh mục khi bị xóa mềm.
    + Cột Hành động: Với danh mục đã xóa mềm, thay thế cụm nút Sửa/Xóa bằng nhãn text màu đỏ `Đã xóa` (italic), ngăn chặn thao tác trùng lặp.
    + Trong hàm `confirmDelete`: Cập nhật trực tiếp item sang `status: 'deleted'` trên state, đồng thời gọi `fetchCategories()` đồng bộ lại với Backend.
  - Đa ngôn ngữ (i18n): Bổ sung đầy đủ nhãn `users.tabs.deleted` và `categories.table.deleted` trong cả hai từ điển `vi.js` và `en.js`.
- **Kiểm thử 2 Tầng (Rule 11 Verification):**
  - Backend: Thêm 2 tests trong `src/Backend/tests/v2/admin.operations.test.js`:
    + Test 1.4: `getCategories` trả về đầy đủ các danh mục bao gồm cả danh mục hệ thống đã bị xóa mềm, gán đúng `status: 'deleted'`.
    + Test 1.5: Repository `getAllCategories` không lọc bỏ `delete_at: null` đối với Admin.
  - Admin-web Users: Thêm Test 3.8 trong `src/Admin-web/src/tests/users.page.test.jsx` kiểm thử 2 tầng: sau khi xóa mềm, hàng người dùng không biến mất khỏi giao diện, hiển thị đồng thời badge đỏ và nhãn hành động "Đã xóa"; API `adminApi.deleteUser` được gọi chính xác.
  - Admin-web Categories: Thêm Test 2.6 trong `src/Admin-web/src/tests/categories.page.test.jsx` kiểm thử 2 tầng: sau khi xóa mềm, danh mục không bị mất khỏi bảng, hiển thị nhãn "Đã xóa"; API `adminApi.deleteCategory` được kích hoạt.
  - Kết quả kiểm thử: **100% tests PASS**. Backend: 326/326 tests PASS. Admin-web: 184/184 tests PASS. Build production: Thành công không có cảnh báo lỗi.

### 7.16 Khảo Sát Toàn Diện & Thiết Lập Hợp Đồng Sự Kiện - Thông Báo Từ Admin-Web & Backend Tới Client-App (🆕 2026-10-14)
- **Bối cảnh & Yêu cầu từ PO:**
  - Tiến hành khảo sát toàn diện mã nguồn Backend (`src/Backend`) và Admin-web (`src/Admin-web`), nhận diện 100% các sự kiện, thông báo và chốt chặn an ninh/vận hành phát sinh từ quản trị có ảnh hưởng tới Client-app.
  - Lập tài liệu hợp đồng giao tiếp chính thức tại [docs/Admin-web/Event-Notification-to-ClientApp.md](docs/Admin-web/Event-Notification-to-ClientApp.md) làm căn cứ kỹ thuật cho thành viên xây dựng ứng dụng di động Flutter.
- **Quy mô Danh mục 19 Sự kiện & Tín hiệu (Đã được PO phê duyệt):**
  1. *Kênh Thời Gian Thực (11 Socket.IO Events):* `account.force_logout` (cưỡng chế đăng xuất khi khóa/xóa), `system.maintenance_changed` (thay đổi trạng thái bảo trì), `system.broadcast` (thông báo toàn hệ thống), `account.permissions_updated` (cập nhật ma trận phân quyền 17 tính năng), `account.upgraded` (kích hoạt Premium thành công), `account.downgraded` (hạ cấp về Basic khi hết hạn gói lúc 00:00), `account.countdown` (cảnh báo đếm ngược xóa tài khoản 30 ngày), `sync.completed` (kích hoạt Delta Pull im lặng), `ocr.completed` (bóc tách hóa đơn xong), `ocr.duplicate` (cảnh báo hóa đơn trùng lặp), `user.notification` (tin nhắn thông báo trực tiếp).
  2. *Kênh Chốt Chặn HTTP/API (8 Mã Lỗi & Signals):* HTTP 503 `MAINTENANCE_MODE` (màn hình bảo trì khẩn cấp), HTTP 503 `SERVER_OVERLOADED` (cắt tải Load Shedding), HTTP 429 `RETRY_LIMIT_EXCEEDED` (chống bão retry lặp), HTTP 403 `AIOPS_QUARANTINED` (tường lửa Sentinel phong tỏa IP), HTTP 403 `FEATURE_DISABLED` (chặn tính năng gói Basic), HTTP 401 `ACCOUNT_INACTIVE` (tài khoản bị khóa), HTTP 401 `ACCOUNT_DELETED` (tài khoản đã bị xóa mềm), Socket Handshake Error (từ chối kết nối khi mở app).
- **Hiện trạng & Kế hoạch Thực thi Phía Client-App:**
  - Đã xử lý tốt: `ocr.completed`, `ocr.duplicate`, `sync.completed`, `account.upgraded`, `account.permissions_updated`, `account.force_logout`, HTTP 401 (`ACCOUNT_INACTIVE`, `ACCOUNT_DELETED`).
  - Bổ sung theo hợp đồng: `system.maintenance_changed`, `system.broadcast`, `account.downgraded`, `account.countdown`, HTTP 503 (`MAINTENANCE_MODE`, `SERVER_OVERLOADED`), HTTP 429 (`RETRY_LIMIT_EXCEEDED`), HTTP 403 (`AIOPS_QUARANTINED`, `FEATURE_DISABLED`).
- **Nguồn sự thật:** Toàn văn đặc tả kỹ thuật và checklist code Flutter lưu tại [docs/Admin-web/Event-Notification-to-ClientApp.md](docs/Admin-web/Event-Notification-to-ClientApp.md).

### 7.17 Quản Lý Lịch Sử Thanh Toán Gói Cước Dành Cho Admin (🆕 2026-10-15)
- **Bối cảnh & Yêu cầu từ PO:**
  - Admin cần có cơ chế quản lý và theo dõi lịch sử thanh toán của các tài khoản khi nâng cấp gói cước dịch vụ (Premium 1 tháng, 6 tháng, 1 năm).
  - Tối ưu hóa hiệu năng, xây dựng các nội dung cốt lõi, hạn chế các ghi chú rườm rà.
- **Tận dụng CSDL & Tuân thủ DB Guard:**
  - Tận dụng 100% hai bảng CSDL đã có sẵn trên Supabase Tokyo: `payment_order` (đơn hàng thanh toán) và `payment_transaction` (nhật ký webhook đối soát giao dịch ngân hàng PayOS).
  - Không chạy migration, không sửa DDL, bảo toàn toàn bộ triggers và partial indexes theo Rule 10.
- **Thực thi Kỹ thuật Backend:**
  - `src/Backend/modules/payment/payment.repository.js`:
    + `findOrdersForAdmin`: Hỗ trợ tìm kiếm theo mã đơn (`order_code`), tên đăng nhập (`username`), email hoặc họ tên; lọc theo trạng thái (`status`), loại gói (`package_type`), khoảng thời gian (`fromDate`, `toDate`); join bảng `account` và `User` (`fullname`); phân trang và tự động chuyển đổi an toàn `BigInt` sang `Number`.
    + `getPaymentSummaryStats`: Tổng hợp 4 chỉ số KPI gồm Doanh thu thực nhận (tổng amount của các đơn `PAID`), Tổng số đơn hàng, Số đơn thanh toán thành công, Tỷ lệ thành công (%).
    + `getOrderDetailForAdmin`: Lấy chi tiết đơn hàng kèm danh sách giao dịch đối soát webhook từ bảng `payment_transaction`.
  - `src/Backend/modules/payment/payment.service.js` & `payment.controller.js`: Cung cấp các phương thức điều hướng và xử lý phản hồi chuẩn RESTful.
  - `src/Backend/api/admin.routes.js`: Đăng ký 3 routes bảo vệ bởi `authenticate` và `authorize('admin')`:
    + `GET /api/admin/payments/orders`: Lấy danh sách đơn hàng có phân trang và bộ lọc.
    + `GET /api/admin/payments/stats`: Lấy thống kê KPI doanh thu và đơn hàng.
    + `GET /api/admin/payments/orders/:id`: Lấy chi tiết đơn và nhật ký đối soát ngân hàng.
- **Thực thi Kỹ thuật Frontend (Admin-web):**
  - `src/Admin-web/src/api/payment.api.js`: Module API client giao tiếp với các endpoints admin payments.
  - `src/Admin-web/src/components/layout/Sidebar.jsx`: Bổ sung mục điều hướng `Lịch sử thanh toán` (`/payments`, icon `receipt_long`).
  - `src/Admin-web/src/router/routes.jsx`: Khai báo route bảo vệ `/payments` trỏ tới `PaymentHistoryPage`.
  - `src/Admin-web/src/locales/vi.js` & `en.js`: Khai báo đầy đủ nhãn `nav.payments` và namespace `payments` hỗ trợ chuyển đổi đa ngôn ngữ.
  - `src/Admin-web/src/pages/payments/PaymentHistoryPage.jsx`:
    + **Header & Quick Refresh:** Nút làm mới dữ liệu thời gian thực kèm thông báo phản hồi.
    + **4 Thẻ KPI Tóm Tắt:** Doanh thu thực nhận (định dạng VNĐ), Tổng đơn hàng, Đơn thành công, Tỷ lệ thành công (%).
    + **Thanh Bộ Lọc Đa Năng:** Ô tìm kiếm (mã đơn, user, email), Dropdown trạng thái (`PAID`, `PENDING`, `CANCELLED`, `EXPIRED`), Dropdown gói cước (`PREMIUM_1_MONTH`, `PREMIUM_6_MONTHS`, `PREMIUM_1_YEAR`), Bộ lọc ngày (`fromDate`, `toDate`), Nút đặt lại bộ lọc.
    + **Bảng Dữ Liệu:** Hiển thị mã đơn hàng, khách hàng, gói cước, số tiền, trạng thái (badge màu chuẩn), ngày tạo, ngày thanh toán, nút xem chi tiết.
    + **Modal Đối Soát Giao Dịch:** Hiển thị chi tiết đơn hàng, liên kết PayOS và bảng nhật ký đối soát Webhook (`bank_code`, `payos_transaction_id`, thời gian giao dịch thực, trạng thái chữ ký `signature_verified`).
    + **Phân Trang:** Tích hợp `Pagination.jsx` với các tùy chọn 10, 20, 50, 100 bản ghi/trang.
- **Tích Hợp Kênh Thanh Toán Thật PayOS & VietQR (Cloud Architecture):**
  - `src/Backend/modules/payment/payment.repository.js`:
    + `getOrCreatePayosQr`: Tạo liên kết thanh toán và mã VietQR chuẩn Napas qua kênh PayOS (MB Bank `2512070399999`, NGUYEN PHU BAO). Hỗ trợ cờ `persistOrder: true` lưu đơn `PENDING` vào Supabase để sẵn sàng đối soát khi webhook từ PayOS Cloud trả về.
    + `findOrCreateOrderByCode`: Tự động khởi tạo đơn đối soát từ Webhook PayOS hợp lệ nếu đơn chưa có sẵn trong CSDL, đảm bảo không bao giờ thất thoát tiền đã thanh toán của người dùng.
    + `createSampleOrder`: Cho phép tạo đơn hàng mẫu để kiểm thử quy trình đối soát. API ẩn đơn mẫu hàng loạt (`deleteSampleOrders`, `DELETE /admin/payments/sample`) đã gỡ ngày 2026-11-15; ẩn đơn mẫu trên bảng dùng checkbox "Ẩn đơn mẫu" (`excludeTemplate`).
  - `src/Backend/modules/payment/payment.service.js`:
    + `handlePayOSWebhook`: Thẩm tra chữ ký HMAC-SHA256, kiểm tra idempotency, tự động fallback gọi `findOrCreateOrderByCode` khi nhận giao dịch hợp lệ, băm SHA-256 payload, cập nhật trạng thái `PAID` và ghi nhận nhật ký vào `payment_transaction`.
  - `src/Backend/api/admin.routes.js`:
    + `GET /api/admin/payments/payos-qr`: Cung cấp mã VietQR thật từ kênh PayOS (đã bỏ 2026-11-14, không màn hình nào gọi).
    + `POST /api/admin/payments/sample` & `DELETE /api/admin/payments/sample`: Quản trị đơn mẫu thử nghiệm.
  - `src/Admin-web/src/pages/payments/PaymentHistoryPage.jsx`:
    + **Modal Mã QR mẫu (Kênh PayOS):** Hiển thị mã VietQR thật với tài khoản MB Bank, các mức tiền kiểm thử (49k, 129k, 499k, 2k test), nút tạo đơn PENDING / PAID và dọn dẹp dữ liệu mẫu.
- **Kiểm thử 2 Tầng (Rule 11 Verification):**
  - **Backend:** Thêm bộ test `src/Backend/tests/unit/admin.payment.test.js` gồm 12 tests bao quát Tầng 1 (API HTTP contract) và Tầng 2 (Truy vấn CSDL, sinh QR PayOS, khởi tạo đơn đối soát, sanitize BigInt). Kết quả: **282/282 tests PASS (100%)**.
  - **Admin-web:** Thêm bộ test `src/Admin-web/src/tests/payment.page.test.jsx` gồm 11 tests bao quát Tầng 1 (Render đầy đủ controls, badges, Modal QR PayOS) và Tầng 2 (Tác động hệ thống: gọi API đúng filter params, refresh dữ liệu, chuyển đổi mức tiền kiểm thử). Kết quả: **11/11 tests PASS (100%)**, `vite build` thành công không lỗi.

### 7.18 Quy Trình Đối Soát Đơn Hàng Nâng Cấp Gói & Cơ Chế Hoàn Tiền Đa Nền Tảng (🆕 2026-10-15)
- **Bối cảnh & Quyết định Nghiệp Vụ từ PO:**
  - Quy trình thanh toán chuyển khoản ngân hàng qua kênh PayOS (MB Bank) phát sinh các tình huống khách hàng chuyển thừa, thiếu tiền hoặc ghi sai mã nội dung.
  - PO phê duyệt quy trình 6 bước chuẩn mực:
    1. Người dùng chọn gói Premium (49.000đ/tháng) và bấm thanh toán.
    2. Backend sinh đơn hàng với `order_code` duy nhất và sinh `recognition_code` gồm 6 ký tự ngẫu nhiên alphanumeric (`^[A-Z0-9]{6}$`). Backend gọi PayOS API tạo link thanh toán và mã VietQR có nội dung chuyển khoản chứa mã nhận diện.
    3. Cổng PayOS trả về `checkoutUrl` và mã QR động.
    4. Giao diện hiển thị VietQR, mã nhận diện 6 ký tự nổi bật có nút sao chép nhanh, đồng hồ đếm ngược 10 phút.
    5. Khách hàng quét mã chuyển tiền qua App Ngân hàng (MB Bank/Napas 247).
    6. PayOS gửi Webhook biến động số dư về Backend. Backend tách mã nhận diện, đối soát số tiền thực nhận (`amountReceived`):
       - **Trường hợp Đủ tiền (`amountReceived == amount`):** Tự động chuyển đơn thành `PAID`, kích hoạt gói Premium ngay lập tức, phát sự kiện realtime `account.upgraded` qua Socket.IO.
       - **Trường hợp 6.1: Thừa tiền (`amountReceived > amount`):** Chuyển trạng thái đơn sang `WAITING_CONFIRMATION`, KHÔNG tự động nâng cấp. Client-app/Admin Sandbox hiển thị hộp thoại hỏi ý kiến khách hàng:
         + *Đồng ý quy đổi ngày:* Nâng cấp Premium và cộng thêm số ngày tương ứng với số tiền thừa (`daysToAdd = Math.floor(excessAmount / dailyRate)`). Trạng thái đơn chuyển thành `PAID`.
         + *Từ chối quy đổi:* Chuyển đơn sang `REFUND_PENDING` để Admin thực hiện hoàn lại tiền thừa.
       - **Trường hợp 6.2: Thiếu tiền (`amountReceived < amount`):** Chuyển trạng thái đơn sang `REFUND_PENDING`, KHÔNG nâng cấp gói. Gửi cảnh báo về Client-app và chuyển cho Admin xử lý hoàn tiền toàn bộ.
- **Nâng Cấp CSDL Supabase (Migration 20 & DB Guard Tuân Thủ Rule 10):**
  - Script SQL: `src/Backend/database/20_add_payment_reconciliation_and_refund_fields.sql`.
  - Bổ sung 8 cột vào bảng `payment_order`:
    + `recognition_code` VARCHAR(6): Mã nhận diện 6 ký tự ngẫu nhiên.
    + `amount_received` DECIMAL(15,2): Số tiền thực nhận qua ngân hàng.
    + `fee` DECIMAL(15,2): Phí giao dịch đối tác.
    + `transfer_content` TEXT: Nội dung chuyển khoản thực tế.
    + `refunded_amount` DECIMAL(15,2): Số tiền hoàn trả.
    + `refunded_at` TIMESTAMPTZ: Thời điểm hoàn trả tiền.
    + `refund_reason` TEXT: Lý do hoàn trả.
    + `refund_proof` TEXT: Đường dẫn minh chứng hoàn tiền (UNC/biên lai chuyển khoản).
  - Đảm bảo Partial Indexes và Triggers an toàn 100% qua `rtk npm run db:verify-indexes`.
- **Thực thi Kỹ thuật Backend:**
  - `src/Backend/modules/payment/payment.service.js`:
    + Sinh mã nhận diện ngẫu nhiên `generateRecognitionCode()` (chữ in hoa và số).
    + Triển khai logic phân nhánh đối soát 6.1 vs 6.2 trong `handlePayOSWebhook()`.
    + Triển khai `confirmUpgrade(orderCode, accountId, accept)`: Xử lý chấp thuận bù ngày hoặc từ chối chuyển sang hoàn tiền.
    + Triển khai `processRefund(orderId, adminId, refundData)`: Ghi nhận hoàn tiền, lưu lý do và minh chứng.
    + Triển khai `simulateWebhook(orderCode, amountReceived)`: Phục vụ Sandbox kiểm thử nhanh.
  - Endpoints mới:
    + `POST /api/payment/confirm-upgrade` (User token)
    + `POST /api/admin/payments/simulate-webhook` (Internal/Sandbox, Admin token)
    + `PUT /api/admin/payments/orders/:id/refund` (Admin token)
- **Thực thi Kỹ thuật Admin-web:**
  - `src/Admin-web/src/pages/payments/PaymentHistoryPage.jsx`:
    + **Sandbox Giả Lập Client-app ("Thử nghiệm QR"):** Hiển thị mã nhận diện 6 ký tự, đồng hồ đếm ngược 10 phút, 3 nút kiểm thử biến động số dư giả lập (49k đủ tiền, 70k thừa tiền, 20k thiếu tiền). Lắng nghe Socket.IO thời gian thực khi đơn đổi trạng thái. Khi nhận thông báo thừa tiền, hiển thị hộp thoại xác nhận ngay tại Sandbox để Admin đóng vai người dùng xác nhận bù ngày hoặc yêu cầu hoàn tiền.
    + **Modal Xử Lý Hoàn Tiền (`RefundModal`):** Dành cho các đơn `REFUND_PENDING`. Cho phép Admin nhập số tiền hoàn trả, lý do và đính kèm đường link minh chứng biên lai hoàn tiền.
  - `src/Admin-web/src/api/payment.api.js`: Bổ sung `confirmUpgrade`, `processRefund`, `simulateWebhook`.
- **Thực thi Kỹ thuật Client-app (Flutter):**
  - Domain Model: Cập nhật `DonThanhToan` và `DongLichSu` với các thuộc tính `recognitionCode`, `qrUrl`, `transferContent`, `amountReceived`, `fee`, `refundedAmount`, `refundedAt`, `refundReason` và các trạng thái `WAITING_CONFIRMATION`, `REFUND_PENDING`, `REFUNDED`.
  - Màn hình `ChoThanhToanPage`:
    + Render mã nhận diện 6 ký tự đóng khung nổi bật kèm nút sao chép nhanh (`Clipboard.setData`).
    + Đếm ngược thời gian 10 phút.
    + Trạng thái `WAITING_CONFIRMATION`: Hiển thị thông báo thừa tiền kèm 2 lựa chọn (Đồng ý quy đổi ngày dùng Premium / Hoàn tiền thừa).
    + Trạng thái `REFUND_PENDING`: Hiển thị cảnh báo chuyển tiền chưa đủ hoặc yêu cầu hoàn tiền, cung cấp nút liên hệ Admin hỗ trợ.
    + Trạng thái `REFUNDED`: Hiển thị thông tin hoàn tiền thành công kèm lý do.
- **Thẩm Tra Kiểm Thử 2 Tầng (2-Tier Testing Architecture - Rule 11):**
  - **Backend:** `payment.reconciliation.test.js` (8/8 tests pass) kiểm thử đủ Tầng 1 (API status code, schema response) và Tầng 2 (Tác động CSDL thực tế: update trạng thái `PAID`/`WAITING_CONFIRMATION`/`REFUND_PENDING`/`REFUNDED`, bù hạn ngày dùng Premium, audit log). Toàn bộ 346/346 tests pass.
  - **Admin-web:** `payment.page.test.jsx` (13/13 tests pass) kiểm thử Tầng 1 (Render Sandbox modal, Countdown timer, 6-char code, Refund modal) và Tầng 2 (Tác động hệ thống: gọi API simulateWebhook, xác nhận quy đổi thừa tiền, thực hiện hoàn tiền).
  - **Client-app:** Bộ kiểm thử `test/features/premium/` (118/118 tests pass) bao gồm toàn bộ Tầng 1 (Giao diện hiển thị, mã nhận diện, nút sao chép) và Tầng 2 (Xử lý sự kiện realtime, gọi API xác nhận nâng cấp, chuyển trạng thái màn hình).

### 7.19 Đồng Bộ Trạng Thái Đơn Hàng & Cơ Chế Xóa Mã QR Khi Hoàn Tất Giao Dịch (2026-10-16)
- **Bối cảnh & Yêu cầu PO:**
  1. Trạng thái được ghi nhận bên ngoài danh sách bị lệch so với khi xem chi tiết modal (ví dụ khi quá hạn 10 phút, ngoài bảng hiện Đang chờ xử lý, trong modal hiện Đã hết hạn nhưng thông tin đơn hàng lại ghi PENDING). Phải đồng bộ 100% trạng thái 'Đã hết hạn' (EXPIRED) ở cả 2 nơi.
  2. Khi đơn hàng đã hoàn tất (không còn chờ xử lý như PAID, EXPIRED, REFUNDED, CANCELLED), tiến hành xóa QR tương ứng của đơn hàng đi, tránh người dùng chuyển khoản lại nhầm lẫn. Mã QR và thông tin liên quan phải được lưu bền vững tại CSDL Supabase (cột `qr_url` trong bảng `payment_order`), không lưu tại web tránh load lại mất và sai lệch dữ liệu.
- **Nâng Cấp CSDL Supabase (Migration 27 & DB Guard Rule 10):**
  - Script SQL: `src/Backend/database/27_add_qr_url_to_payment_order.sql`.
  - Cột mới: `qr_url TEXT NULL` trong bảng `payment_order`.
  - Thẩm tra toàn vẹn CSDL: Chạy `rtk npm run db:verify-indexes` xác nhận 100% partial indexes và triggers bảo vệ dữ liệu.
- **Thực thi Kỹ thuật Backend:**
  - `src/Backend/modules/payment/payment.repository.js`:
    - Thêm `autoExpirePendingOrders()`: Quét và cập nhật atomic các đơn PENDING có `expired_at <= now` thành `status = 'EXPIRED'`, gán `qr_url = null`, `checkout_url = null`.
    - Tích hợp `autoExpirePendingOrders()` trước mọi truy vấn danh sách, thống kê và chi tiết đơn hàng.
    - Cập nhật `sanitizeOrderData()` tự động ép `status = 'EXPIRED'` và xóa `qr_url`, `checkout_url` khi đơn quá hạn.
    - Cập nhật `activatePremiumSubscription()`, `updateOrderStatus()`, `updateOrderPaymentStatus()`, `processRefund()` tự động xóa `qr_url` và `checkout_url` khi đơn chuyển sang `PAID`, `REFUNDED` hoặc trạng thái hoàn tất khác.
    - Lưu trữ bền vững `qr_url` vào CSDL trong `getOrCreatePayosQr()`, `createPremiumOrder()`, và `createSampleOrder()`.
  - `src/Backend/modules/payment/payment.service.js`:
    - Thiết lập worker `initPaymentAutoExpiryJob()` định kỳ 30s tự động quét các đơn quá hạn, phát sự kiện socket `payment.order_expired` tới `admin_room`.
- **Thực thi Kỹ thuật Admin-web:**
  - `src/Admin-web/src/pages/payments/PaymentHistoryPage.jsx`:
    - Lắng nghe sự kiện `payment.order_expired`, tự động reload danh sách và thống kê.
    - Đồng bộ `effectiveStatus` ngoài bảng: tự động hiển thị badge `Đã hết hạn` (màu rose-700, icon `timer_off`) nếu đơn quá hạn hoặc trạng thái là `EXPIRED`.
    - Modal chi tiết: Khi đơn không còn `PENDING`, ẩn hoàn toàn ảnh QR và nút PayOS, thay bằng Banner an toàn giao dịch tương ứng (Xanh lá cho PAID, Đỏ cho EXPIRED, Tím cho REFUNDED, Xám cho CANCELLED).
    - Đồng bộ phần 'Thông tin đơn hàng' trong modal: hiển thị badge trạng thái chuẩn theo `STATUS_CONFIG` và `getStatusLabel(effStatus, t)` ('Đã hết hạn').
    - Chuẩn hóa nhãn `statusExpired: 'Đã hết hạn'` trong `vi.js`.
- **Kiểm định chất lượng 2 tầng (Rule 11):**
  - Backend Unit Tests: `tests/unit/admin.payment.test.js` (19/19 tests pass), toàn bộ backend 353/353 tests pass.
  - Admin-web Tests: `src/tests/payment.page.test.jsx` (16/16 tests pass), toàn bộ Admin-web test suite pass 100%.

### 4.9. Đợt Chuẩn Hóa & Vá Lỗi Kỹ Thuật Toàn Diện (Mục 41, 43, 44 CAN-LAM) (2026-10-16)
- **Mục 44 (A & D): Khử trùng số file migration & Nới rộng cột trạng thái:**
  - Đổi tên `20_add_payment_reconciliation_and_refund_fields.sql` $\rightarrow$ `28_add_payment_reconciliation_and_refund_fields.sql`.
  - Đổi tên `24_add_is_template_to_payment_order.sql` $\rightarrow$ `29_add_is_template_to_payment_order.sql`.
  - Khôi phục `src/Backend/scripts/apply_migration_20.js` trỏ đúng về `20_add_server_update_at_sync_tables.sql`.
  - Cập nhật `apply_migration_24.js` trỏ về `24_add_actor_role_to_aiops_incident.sql`.
  - Tạo mới `apply_migration_28.js` và `apply_migration_29.js`.
  - Thêm `ALTER TABLE "payment_order" ALTER COLUMN "status" TYPE VARCHAR(25);` vào migration 28.
- **Mục 44 (B, C, E) & Mục 43 (B): Siết an toàn quy trình thanh toán & Webhook:**
  - Sửa regex trích xuất mã nhận diện đơn hàng trong `payment.service.js`: Lấy token cuối cùng của chuỗi chuyển khoản (`description.trim().split(/\s+/).pop()`) để không bắt nhầm tiền tố `CSCYDE` do PayOS thêm vào.
  - Idempotency Webhook: Chặn ghi đè đối với các đơn đã ở trạng thái kết thúc (`PAID`, `REFUNDED`, `CANCELLED`).
  - Webhook an toàn: Bỏ việc tự động gán đơn hàng lạ cho tài khoản Admin, trả 2xx log warning.
  - Siết chặt kiểu boolean bắt buộc cho `accept` trong `confirmUpgrade` ở cả tầng Controller và Service.
- **Mục 43 (A & C): An toàn tài khoản & Trải nghiệm bảo trì hệ thống:**
  - AIOps phong tỏa tài khoản: Chuyển sang ghi `status = 'Inactive'` (thay vì `'Locked'`), tuân thủ CHECK constraint `ck_account_status`.
  - `middleware/auth.js`: Nguyên tắc an toàn mặc định `accountRejection` trả `ACCOUNT_INACTIVE` cho mọi trạng thái không phải `Deleted`, ngăn ngừa tuyệt đối việc Client-app tự động xóa CSDL SQLite cục bộ khi gặp trạng thái lạ.
  - `auth.controller.js`: Xử lý đăng nhập lúc bảo trì trả về HTTP 503 kèm header `Retry-After: 60` và `code: 'MAINTENANCE_MODE'`.
- **Mục 41: Chống trả tiền hai lần cho cùng một kỳ hóa đơn (Kỳ anh em):**
  - Mở rộng hàm `chanTraHaiLan` trong `src/Backend/modules/sync/sync.repository.js` kiểm tra các kỳ hóa đơn anh em cùng `previous_bill_id` và cùng `due_date`, ném mã lỗi riêng `BILL_PERIOD_ALREADY_PAID`.
  - `src/Backend/modules/sync/sync.service.js`: Ánh xạ mã lỗi `BILL_PERIOD_ALREADY_PAID` thành phản hồi chuẩn hóa `friendlyMessage` cho Client-app.
- **Kiểm định chất lượng 2 tầng (Rule 11):**
  - `src/Backend`: 377/377 unit tests pass 100% (bao gồm `payment.reconciliation.test.js`, `sync.brother_bill.test.js`, `auth.safety.and.maintenance.test.js`).
  - `src/Admin-web`: Vitest suite pass 100%.
  - `src/Client-app`: 159/159 Flutter tests pass 100%.

### 4.10. Tái Cấu Trúc Toàn Diện Phân Quyền Gói Cước 4 Trụ Cột (Backend & Admin-web Redesign) (2026-10-17)
- **Tài liệu Nguồn Sự Thật (SSOT):** [`docs/Functional-Mobile/4_TRU_COT.md`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/docs/Functional-Mobile/4_TRU_COT.md) đặc tả trọn vẹn 36 tính năng thuộc 13 phân hệ theo mô hình 4 Trụ Cột:
  1. *Trụ 1 — Truy cập (Access / `is_enabled`)*: Bật/tắt logic tính năng theo gói tài khoản (`Basic`, `Premium`).
  2. *Trụ 2 — Hạn mức (Quota / `limit_value`)*: Số lượng bản ghi tối đa (`NULL` là vô hạn, số nguyên $\ge 0$ cho các tính năng loại `LIMIT`).
  3. *Trụ 3 — Phạm vi hoạt động (Scope / `scope_config`)*: Cấu hình logic JSON giới hạn sâu (định dạng tệp xuất, số lượt AI/ngày, số thiết bị đăng nhập, v.v.).
  4. *Trụ 4 — Chính sách hạ cấp (Downgrade Policy / `downgrade_policy`)*: Quy định 5 chính sách khi hết hạn Premium (`BLOCK_CREATE`, `LOCK_FEATURE`, `READ_ONLY`, `GRACE_PERIOD_3D`, `FALLBACK_DEFAULT`).
- **Nâng Cấp CSDL Supabase (Migration 32 & DB Guard Rule 10):**
  - Script SQL: `src/Backend/database/32_seed_permissions_4_pillars_data.sql`.
  - Script thực thi an toàn trong Transaction: `src/Backend/scripts/apply_migration_32.js`.
  - Script thẩm tra: `src/Backend/scripts/verify_permissions_4_pillars.js` xác nhận 100% 36 features và 72 permissions đầy đủ 4 trụ cột.
- **Thực thi Kỹ thuật Backend:**
  - `src/Backend/modules/payment/permission.repository.js`: Mở rộng trả về `{ limits, features, scopes, policies }`, cập nhật trọn vẹn cả 4 trường trong CSDL.
  - `src/Backend/modules/admin/admin.service.js`: Bổ sung `resetPermissionsToDefault()`, xóa cache Redis `permissions:*` và phát sự kiện Socket.IO `account.permissions_updated`.
  - `src/Backend/modules/payment/payment.service.js`: Tương thích ngược tuyệt đối (Backward Compatible) cho Client-app trên endpoint `/payment/subscription-info` (vừa có `limits` và `features` cũ, vừa mở rộng `scopes` và `policies`).
  - `src/Backend/api/admin.routes.js` & `admin.controller.js`: Đăng ký `POST /admin/permissions/reset`.
- **Đập Đi Xây Lại Giao Diện Admin-web:**
  - `src/Admin-web/src/pages/system/PermissionManagementPage.jsx`: Loại bỏ hoàn toàn các Card to cồng kềnh, chuyển sang thiết kế phẳng tối giản chuẩn AIOps, hiển thị dữ liệu mật độ cao.
  - `src/Admin-web/src/pages/system/components/PermissionFilterToolbar.jsx`: Toolbar tinh gọn (Search slug/tên, Dropdown phân hệ, Filter dirty, chỉ số mini, nút Khôi phục mặc định và nút Lưu thay đổi).
  - `src/Admin-web/src/pages/system/components/PermissionGroupSection.jsx`: Bảng Ma Trận Compact Mật Độ Cao (Dense Matrix Table) phân nhóm theo 13 phân hệ (Collapsible), mỗi dòng gồm Tên/Slug/Badge LIMIT hoặc TOGGLE, Switch bật tắt, Input Quota và nút mở Drawer.
  - `src/Admin-web/src/pages/system/components/PermissionScopeDrawer.jsx`: Drawer Inspector trượt từ bên phải chỉnh sửa chuyên sâu Trụ 3 (Scope JSON editor) và Trụ 4 (Dropdown 5 chính sách hạ cấp).
  - Đa ngôn ngữ (i18n): Bổ sung từ điển đầy đủ cho 13 phân hệ và 4 trụ cột trong `src/Admin-web/src/locales/vi.js` và `en.js`.
- **Kiểm định chất lượng 2 tầng (Rule 11):**
  - Backend: Unit test `tests/unit/permission.4pillars.service.test.js` (5/5 tests pass), Integration test `tests/integration/admin.permission.api.test.js` (5/5 tests pass). Toàn bộ Backend: **389/389 tests PASS**.
  - Admin-web: Unit & Integration test 2 tầng `src/tests/permission.4pillars.page.test.jsx` (7/7 tests pass), `src/tests/permission.page.test.jsx` (5/5 tests pass), `src/tests/phase2.i18n.test.jsx` (5/5 tests pass). Toàn bộ Admin-web 27 file test PASS 100%.

### 4.11. Tính Năng Co Dãn Cột Kiểu Excel & Cắt Dài Văn Bản Dấu Ba Chấm Trên Tất Cả Các Bảng Admin-web (2026-10-19)
- **Tài liệu Thiết kế & Kế hoạch Thực thi:**
  - Thiết kế: [`docs/superpowers/specs/2026-10-19-excel-column-resize-design.md`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/docs/superpowers/specs/2026-10-19-excel-column-resize-design.md)
  - Kế hoạch: [`docs/superpowers/plans/2026-10-19-excel-column-resize-implementation-plan.md`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/docs/superpowers/plans/2026-10-19-excel-column-resize-implementation-plan.md)
- **Kiến Trúc Component & Hook Tái Sử Dụng:**
  - `src/Admin-web/src/hooks/useResizableColumns.js`: Custom hook quản lý state độ rộng cột (`widths`), lưu trữ và tự động đồng bộ LocalStorage theo khóa `admin_tbl_widths_<tableKey>`, giới hạn kích thước tối thiểu an toàn (`minWidth`), hỗ trợ kéo dãn chuột và nhấp đúp để khôi phục kích thước ban đầu (`resetColumn`).
  - `src/Admin-web/src/components/common/ResizableTh.jsx`: Thẻ header cột dạng chuẩn Excel có thanh vạch phân cách kéo dãn (`cursor-col-resize`), tuân thủ chuẩn ARIA (`role="separator"`, `aria-orientation="vertical"`), hỗ trợ kéo mượt mà trên toàn bộ cửa sổ (`window.mousemove`, `window.mouseup`) và double-click để reset.
  - `src/Admin-web/src/components/common/TruncateCell.jsx`: Component bọc dữ liệu ô bảng, áp dụng chuẩn CSS `truncate` (hiển thị dấu ba chấm `...` khi nội dung vượt quá kích thước cột) và tự động gắn thuộc tính tooltip native `title` hiển thị đầy đủ văn bản khi rê chuột.
- **Phạm Vi Triển Khai Toàn Diện (Toàn Bộ Bảng Admin-web):**
  1. `UserListPage.jsx`: Quản lý danh sách người dùng (`id`, `user`, `role`, `tier`, `status`, `createdAt`, `actions`).
  2. `AuditLogPage.jsx`: Nhật ký kiểm toán hệ thống (`user`, `role`, `action`, `reason`, `ip`, `time`, `reqStatus`).
  3. `PaymentHistoryPage.jsx`: Lịch sử giao dịch thanh toán Premium (`orderCode`, `user`, `package`, `amount`, `paymentMethod`, `status`, `createdAt`, `actions`).
  4. `CategoryPage.jsx`: Quản lý danh mục thu chi mặc định (`name`, `type`, `color`, `icon`, `status`, `actions`).
  5. `BroadcastPage.jsx`: Lịch sử bảo trì hệ thống và thông báo phát sóng (`status`, `reason`, `activatedBy`, `start`, `end`, `actions`).
  6. `AIOpsPage.jsx`: Bảng Ma Trận Phòng Vệ & Cách Ly Quarantine Matrix (`status`, `actor`, `vector`, `metric`, `rootCause`, `mitigation`, `defense`).
  7. `DashboardPage.jsx`: Bảng Hoạt Động Gần Đây / Realtime Audit Activities (`user`, `action`, `reason`, `status`, `time`).
- **Kiểm Định Chất Lượng 2 Tầng (Rule 11) & Khắc Phục Lỗi Co Dãn Phụ Thuộc:**
  - *Root Cause đã xử lý:* Trước đây thẻ `<table>` sử dụng class `w-full` (100% chiều rộng khung chứa). Theo đặc tả CSS `table-layout: fixed`, khi chiều rộng bảng bị cố định vào 100%, việc thay đổi độ rộng của một cột buộc trình duyệt phải tự động co dãn bù trừ các cột khác (đặc biệt là các cột phía trước).
  - *Giải pháp triệt để chuẩn Excel:*
    1. Loại bỏ hoàn toàn class `w-full` và `min-w-[...]` trên thẻ `<table>`.
    2. Hook `useResizableColumns` tính toán và cung cấp `totalWidth` chính xác bằng tổng độ rộng các cột (`sum(widths)`). Bảng được áp dụng trực tiếp `style={{ width: `${tableTotalWidth}px` }}`.
    3. Thẻ `ResizableTh` cố định nghiêm ngặt cả 3 thuộc tính `{ width, minWidth, maxWidth }` theo pixel hiện tại.
    4. Bổ sung test case 2.5 trong `src/tests/excel-column-resizing.e2e.test.jsx`: Khẳng định bất biến độc lập Excel — khi co dãn một cột bất kỳ, tất cả các cột phía trước và phía sau được bảo toàn 100% kích thước, không lệch dù chỉ 1 pixel.
  - Unit tests: `src/tests/use-resizable-columns.test.jsx` (4/4 tests pass), `src/tests/resizable-table-components.test.jsx` (3/3 tests pass).
  - E2E Integration test 2 tầng: `src/tests/excel-column-resizing.e2e.test.jsx` (8/8 tests pass).
  - Toàn bộ test suite các trang liên quan đều PASS 100%. Production build (`npm run build`) thành công sạch sẽ.

### 4.12. Hoàn Thiện & Khắc Phục Triệt Để 5 Nhóm Điểm Nghẽn PO Yêu Cầu (Admin PIN, Dọn Dẹp CSDL, User Filters, Categories Restore, Dynamic AIOps Baseline, Audit Log Dual Columns) (2026-10-19)
- **Tài liệu Kế hoạch Triển Khai & Báo cáo:** [`implementation_plan_po_review.md`](file:///C:/Users/Tieu%20Bao/.gemini/antigravity-ide/brain/73e72374-a447-47c7-8310-e2bc6c1be78b/implementation_plan_po_review.md).
- **Phạm vi & Chi Tiết Khắc Phục:**
  1. **Lưu Trữ & Băm Mật Mã Mã PIN Quản Trị Viên (Admin PIN Bcrypt):**
     - Đã thêm cột `pin_hash VARCHAR(255)` vào bảng `account` trong CSDL PostgreSQL Supabase (Migration 33).
     - Khởi tạo mã PIN băm bằng `bcryptjs` an toàn trong CSDL cho tài khoản Admin, thay thế hardcode biến môi trường.
     - Hàm `adminService.verifySecurityAction` xác thực so sánh trực tiếp với `account.pin_hash`.
     - Thêm endpoint `POST /api/admin/change-pin` (yêu cầu mật khẩu tài khoản và PIN mới 6 chữ số).
     - Bổ sung giao diện Quản lý Mã PIN trong `SettingsModal.jsx` (tab Bảo Mật & Thông Tin).
  2. **Làm Sạch CSDL & Kiểm Soát Dữ Liệu Kiểm Thử Toàn Hệ Thống:**
     - Đã dọn sạch 100% tài khoản test giả lập tích tụ từ trước (`user_ret_*`, `@anonymized.local`) bằng Migration 33 trong chế độ transaction an toàn (`session_replication_role = 'replica'`).
     - Đảm bảo các file test sử dụng mock repository hoặc cơ chế dọn dẹp teardown rollback (`payment.db.integration.test.js`), ngăn ngừa ghi rác dữ liệu vào DB thật.
  3. **Tối Ưu & Sửa Lỗi Trang Quản Lý Người Dùng (`UserListPage.jsx`):**
     - Bộ lọc trạng thái: Mặc định chọn 3 trạng thái "Đang hoạt động" + "Vô hiệu hóa" + "Chờ xóa" (bỏ `'deleted'`).
     - Bỏ lọc theo "Khu vực" và "Thời gian tham gia" thừa thãi.
     - Giữ lại và sửa lỗi lọc theo gói dịch vụ (Membership: Basic / Premium) đồng bộ với thuộc tính tài khoản `u.type` / `u.package`.
     - Loại bỏ cột checkbox thừa thãi trong bảng.
     - Sửa hành động icon con mắt (👁️): Tích hợp component `UserDetailModal.jsx` mở popup xem đầy đủ thông tin chi tiết người dùng và gói cước.
  4. **Logic Khôi Phục & Mở Lại Danh Mục Đã Xóa Mềm (`CategoryPage.jsx` & `admin.service.js`):**
     - Khi thêm mới danh mục nếu phát hiện cặp `(name, classify)` đã tồn tại nhưng đang bị xóa mềm (`delete_at IS NOT NULL`), hệ thống tự động khôi phục (`delete_at = null`), cập nhật từ khóa keyword mới và mở lại danh mục thành công thay vì chặn lỗi trùng.
     - Client validation trên `CategoryPage.jsx` chỉ cảnh báo chặn trùng nếu danh mục cùng tên + cùng loại đang còn hoạt động (`!c.isDeleted`).
  5. **Tái Hiệu Chuẩn Baseline AIOps Động Từ Đo Lường Máy Chủ Thực Tế:**
     - Sửa `anomaly.detector.js` và `aiops.service.js`: Hàm `calibrate()` nạp trực tiếp mẫu đo lường phần cứng thực tế hiện tại (`sample.cpuPercent`, `sample.ramPercent`, `sample.eventLoopLagMs`, `sample.requestsPerMin`) từ `hardwareCollector.getSample()`.
     - Ứng dụng thuật toán EWMA cập nhật động baseline theo tải thực tế của máy chủ, đánh giá lại Threat Score ngay tức thì và phát sóng socket `admin.metrics_stream`.
  6. **Phân Định 2 Cột Riêng Biệt (Action & API Request) Cho Nhật Ký Kiểm Toán & Dashboard:**
     - Thêm cột `"Action" VARCHAR(255)` vào bảng `audit_log` (Migration 33) phân định rõ:
       - `request`: Phương thức HTTP và endpoint API (ví dụ: `POST /api/auth/login`, `GET /api/sync/default-categories`).
       - `action`: Hành động thực tế người dùng/quản trị viên (ví dụ: `Đăng nhập hệ thống`, `Tạo danh mục hệ thống`, `Xác thực hành động chí mạng`).
     - Bảng Hoạt Động Gần Đây tại `DashboardPage.jsx`: Tách thành 6 cột chuẩn (`NGƯỜI DÙNG` | `HÀNH ĐỘNG` | `YÊU CẦU API` | `LÝ DO` | `TRẠNG THÁI` | `THỜI GIAN`), cột API hiển thị badge phương thức HTTP (GET/POST/PUT/DELETE) trực quan.
     - Bảng Nhật Ký Kiểm Toán tại `AuditLogPage.jsx`: Tách thành 8 cột riêng biệt có cả `Hành động` nghiệp vụ và `Yêu cầu API`.
- **Kiểm Định Chất Lượng 2 Tầng (Rule 11):**
  - Backend: **397/397 tests PASS 100%**.
  - Admin-web: **28 test suites / 28 test suites PASS 100%**, bao gồm bài test 2 tầng mới `src/tests/admin.pin.and.audit.columns.test.jsx` (8/8 tests pass).
  - Production build: `npm run build` hoàn tất thành công sạch sẽ.

### 4.13. Hoàn Thiện & Tinh Chỉnh Toàn Diện Dashboard Admin-web (Chuẩn SLA Phương Án 1 & Bảo Mật PIN) (2026-10-21)
- **Tài liệu Kế hoạch Nguồn Sự Thật:** [`docs/Admin-web/DASHBOARD_REFINEMENT_PLAN.md`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/docs/Admin-web/DASHBOARD_REFINEMENT_PLAN.md).
- **Phê duyệt bởi PO:** Phê duyệt toàn bộ kế hoạch và chọn **Phương án 1 (Chuẩn SLA Công nghiệp)** cho Thẻ Uptime Hệ thống.
- **Phạm vi & Chi Tiết Triển Khai:**
  1. **Header Dashboard:**
     - Loại bỏ hoàn toàn dòng phụ đề `{t('dashboard.subtitle')}` gây rối mắt.
     - Loại bỏ nút "Bảo trì khẩn cấp" ở hàng công cụ Header để quy tụ về Tab Sức khỏe hệ thống và Quản trị phát sóng `/broadcast`.
  2. **Thẻ & Tab Uptime Hệ thống (Chuẩn SLA Phương án 1):**
     - Backend `admin.service.js` & `maintenance.repository.js`: Bổ sung `getEmergencyDowntimeSeconds()`, tính toán thời gian chạy thực tế phục vụ người dùng `activeUptimeSec = max(0, processUptimeSec - emergencyDowntimeSec)`.
     - Sự cố khẩn cấp (Emergency Outage) bị khấu trừ vào thời gian phục hồi và % SLA; bảo trì định kỳ có kế hoạch trước (Scheduled Maintenance) không bị phạt SLA.
     - `index.js` luồng phát `admin.metrics_stream` đồng bộ công thức và hàm format với REST API `/admin/system/health`, đồng bộ tức thì Card Uptime và Widget Uptime trong `ServerHealthPanel`.
  3. **Bảng Hoạt Động Gần Đây (Recent Activities):**
     - Áp dụng `table-fixed` cho thẻ `<table>`, cố định tỷ lệ cột: `Người dùng (18%)`, `Hành động (12% - thu nhỏ 50%)`, `Yêu cầu API (30%)`, `Lý do (18%)`, `Trạng thái (11%)`, `Thời gian (11%)`.
     - Sử dụng `TruncateCell` kèm tooltip native `title` trên mọi ô dữ liệu để tự động ẩn `...` khi chuỗi dài và hiển thị đầy đủ khi rê chuột.
     - Tích hợp `RealtimeStatusBadge` góc phải bảng, phản ánh tức thì 3 trạng thái kết nối Socket.
  4. **Bảo Mật Kích Hoạt Bảo Trì Khẩn Cấp Bằng Mã PIN 6 Số:**
     - Trong `ServerHealthPanel.jsx`: Tích hợp `SecurityConfirmModal` bắt buộc xác thực mã PIN 6 số trước khi cho phép công tắc chuyển sang trạng thái BẬT bảo trì khẩn cấp.
     - Bắt buộc nhập lý do bảo trì, tự động ghi Audit Log khi bật/tắt.
  5. **Biểu Đồ Đăng Nhập & Lưu Lượng Request:**
     - Loại bỏ nhãn tĩnh `Live Mode` xanh nhấp nháy khỏi biểu đồ Request.
     - Đồng nhất bổ sung component `RealtimeStatusBadge` vào góc phải tiêu đề của cả Biểu đồ Đăng nhập và Biểu đồ Request.
- **Kiểm Định Chất Lượng 2 Tầng (Rule 11):**
  - Backend: **404/404 tests PASS 100%**.
  - Admin-web: **37 test suites / 37 test suites (272/272 tests) PASS 100%**, bao gồm bài test 2 tầng mới `src/tests/dashboard.refinement.2tier.test.jsx` (7/7 tests pass).
  - Production build: `npm run build` hoàn tất thành công sạch sẽ (0 lint/type errors).

### 4.14. Hoàn Thiện & Tinh Chỉnh Trang Quản Lý Người Dùng (i18n Gói Dịch Vụ & Khắc Phục Lỗi Lọc Premium) (2026-10-21)
- **Tài liệu Kế hoạch Nguồn Sự Thật:** [`docs/Admin-web/USERS_REFINEMENT_PLAN.md`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/docs/Admin-web/USERS_REFINEMENT_PLAN.md).
- **Phê duyệt bởi PO:** Phê duyệt toàn bộ kế hoạch khảo sát và sửa chữa.
- **Phạm vi & Chi Tiết Triển Khai:**
  1. **Header Trang Quản Lý Người Dùng:**
     - Loại bỏ icon `manage_accounts` trong khối hộp bo góc.
     - Loại bỏ nhãn nhấp nháy `Realtime Sync`.
     - Loại bỏ dòng ghi chú phụ đề dài về Nghị định 13/2023/NĐ-CP.
     - Header chỉ còn lại tiêu đề trang `Quản lý người dùng` và nút `Làm mới` (Refresh) tinh gọn, chuẩn Enterprise.
  2. **Chuẩn Hóa Đa Ngôn Ngữ (i18n) Cho Bộ Lọc Gói Cước:**
     - `src/Admin-web/src/locales/vi.js`: Bổ sung `packageLabel: 'Gói dịch vụ'`, `allPackages: 'Tất cả gói cước'`, `basicPackage: 'Gói Cơ bản (Basic)'`, `premiumPackage: 'Gói VIP (Premium)'`.
     - `src/Admin-web/src/locales/en.js`: Bổ sung `packageLabel: 'Membership'`, `allPackages: 'All Packages'`, `basicPackage: 'Basic Package'`, `premiumPackage: 'VIP (Premium) Package'`.
     - Khi chuyển đổi ngôn ngữ, nhãn dropdown tự động hiển thị chính xác (`Gói dịch vụ` khi dùng vi, `Membership` khi dùng en).
  3. **Khắc Phục Triệt Để Lỗi Lọc Gói Cước (Tài khoản BaoNP Premium):**
     - Sửa hàm `fetchUsers()` và `handleUserRegistered` trong `UserListPage.jsx`: Bổ sung nạp trường `type: u.type || 'Basic'`. Dữ liệu gói cước được lưu trữ ngầm trong state dữ liệu đối tượng người dùng (ẩn dưới giao diện như PO chỉ đạo, không thêm cột thừa thãi trên bảng).
     - Bộ lọc `filteredUsers` so sánh chính xác `filter.packageType` với `u.type` (case-insensitive). Khi lọc gói `VIP (Premium)`, hệ thống hiển thị chính xác tài khoản `BaoNP` (`phubao9as@gmail.com`) và các tài khoản Premium khác trong CSDL; các tài khoản Basic bị ẩn chuẩn xác.
- **Kiểm Định Chất Lượng 2 Tầng (Rule 11):**
  - Admin-web: **38 test suites / 38 test suites (279/279 tests) PASS 100%**, bao gồm bài test 2 tầng mới `src/tests/users.refinement.2tier.test.jsx` (7/7 tests pass).
  - Production build: `npm run build` hoàn tất thành công sạch sẽ trong 3.21s (0 lint/type errors).

### 4.15. Hoàn Thiện & Tinh Chỉnh Trang Quản Lý Danh Mục (Bản Nháp Staging, Đặt Lại Mặc Định & Xác Thực PIN) (2026-10-21)
- **Tài liệu Kế hoạch Nguồn Sự Thật:** [`docs/Admin-web/CATEGORIES_REFINEMENT_PLAN.md`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/docs/Admin-web/CATEGORIES_REFINEMENT_PLAN.md).
- **Phê duyệt bởi PO:** Phê duyệt toàn bộ kế hoạch khảo sát, thiết kế luồng bản nháp và nghiệm thu.
- **Phạm vi & Chi Tiết Triển Khai:**
  1. **Header Trang Quản Lý Danh Mục:**
     - Loại bỏ hoàn toàn khối icon `category` bo góc `w-12 h-12`.
     - Loại bỏ badge `NLP Keywords Ready`.
     - Loại bỏ dòng ghi chú phụ đề dài `{t('categories.subtitle')}`.
     - Giữ lại tiêu đề `Quản lý danh mục hệ thống` và 2 nút `Làm mới`, `Thêm danh mục mới` tinh gọn, thanh thoát.
  2. **Modal Thêm & Chỉnh Sửa Danh Mục:**
     - Cập nhật dòng gợi ý dưới ô nhập từ khóa (Keyword) trong `vi.js` thành: *"Nhập các từ khóa phân cách bởi dấu phẩy (,)."* (lược bỏ hoàn toàn vế sau về AI) và `en.js` thành: *"Enter comma-separated keywords (,)."*.
  3. **Modal Xác Nhận Xóa Danh Mục (Minimalist):**
     - Loại bỏ hoàn toàn khối ghi chú thông tin Xóa Mềm (Soft Delete) dài dòng.
     - Tối giản modal thành đúng 1 dòng câu hỏi xác nhận: `Bạn chắc chắn muốn xóa danh mục "<Tên danh mục>" ?` cùng 2 nút bấm: `Hủy` và `Xác nhận xóa`.
  4. **Cơ Chế Bản Nháp (Draft / Staging Mode) & Nút "Đặt Lại Mặc Định":**
     - Thêm state `originalCategories` (snapshot gốc từ CSDL) và `stagedChanges` (`added`, `updated`, `deleted`).
     - Khi Admin Thêm mới, Sửa hoặc Xóa danh mục, hệ thống lập tức cập nhật danh sách hiển thị trên bảng (kèm nhãn trạng thái `Bản nháp`, `Đã sửa (nháp)` hoặc `Đã xóa`) nhưng **chưa lưu vào CSDL** (chưa gọi API backend).
     - Bổ sung nút **"Đặt lại mặc định"** bên trái nút "Đồng bộ danh mục" ở thanh điều hướng chân bảng. Khi click, hiển thị popup xác nhận với 2 nút `Hủy` và `Xác nhận đặt lại`. Khi xác nhận, hệ thống khôi phục toàn bộ danh mục về đúng dữ liệu CSDL gốc, hủy bỏ 100% bản nháp.
  5. **Nút "Đồng Bộ Danh Mục" & Xác Thực Mã PIN Bảo Mật Quản Trị:**
     - Loại bỏ banner alert đồng bộ màu xanh dương cũ (`syncAlert` banner).
     - Khi click "Đồng bộ danh mục", hiển thị Popup bảo mật yêu cầu nhập mã PIN 6 số với 2 nút `Hủy` và `Xác nhận đồng bộ`.
     - Gọi `adminApi.verifySecurityAction({ pin, action: 'SYNC_CATEGORIES' })` xác thực mã PIN. Nhập sai mã PIN hệ thống chặn đứng, báo lỗi trực tiếp trên popup.
     - Khi mã PIN hợp lệ: Tiến hành lưu tuần tự các thay đổi trong bản nháp vào CSDL (`createCategory`, `updateCategory`, `deleteCategory`), phát socket real-time tới Client-app, tải lại snapshot dữ liệu mới và hiển thị Toast thành công.
- **Kiểm Định Chất Lượng 2 Tầng (Rule 11):**
  - Admin-web: **39 test suites / 39 test suites (287/287 tests) PASS 100%**, bao gồm bài test 2 tầng mới `src/tests/categories.refinement.2tier.test.jsx` (8/8 tests pass) và cập nhật `src/tests/categories.page.test.jsx` (6/6 tests pass).
  - Production build: `npm run build` hoàn tất thành công sạch sẽ trong 3.19s (0 lint/type errors).

### 4.16. Hoàn Thiện & Tinh Chỉnh Trang Nhật Ký Kiểm Toán (Audit Log) (2026-10-21)
- **Tài liệu Kế hoạch Nguồn Sự Thật:** [`docs/Admin-web/AUDIT_LOG_REFINEMENT_PLAN.md`](file:///d:/Tai_Lieu_IUH\Tailieu_Nam5_HK1\DoAnTotNghiep\Personal_Finance_Management\docs\Admin-web\AUDIT_LOG_REFINEMENT_PLAN.md).
- **Phê duyệt bởi PO:** Phê duyệt toàn bộ kế hoạch khảo sát, chuẩn hóa cột Hành động 100% tiếng Việt, tái cấu trúc Header và bộ lọc.
- **Phạm vi & Chi Tiết Triển Khai:**
  1. **Header Trang Nhật Ký Kiểm Toán:**
     - Loại bỏ hoàn toàn dòng ghi chú phụ đề dài: *"Audit Log — Lưu vết toàn bộ thao tác và request gửi về hệ thống (Append-only)"*.
     - Loại bỏ icon `fact_check` khỏi tiêu đề trang.
     - Di chuyển badge nhỏ **"Real-time"** (Socket connection status) sang nằm ngay bên cạnh tiêu đề **"Nhật Ký Hoạt Động"**.
     - Loại bỏ nút "Đặt lại" ở Header bên phải; cụm thao tác Header chỉ còn lại 2 nút: `Xuất CSV` và `Làm mới`.
  2. **Thanh Lọc Nhật Ký (Filter Toolbar):**
     - **Vị trí nút Đặt lại:** Bổ sung nút **"Đặt lại"** nằm ở góc phải ngoài cùng của thanh bộ lọc (`ml-auto shrink-0`, id `btn-reset-audit-filters`).
     - **Thanh tìm kiếm:** Giữ nguyên thanh tìm kiếm với độ rộng ưu tiên linh hoạt (`flex-1 min-w-[220px]`).
     - **LOV Trạng thái:** Thu nhỏ kích thước gọn gàng (`w-36 sm:w-44 shrink-0`), viền nhẹ nhàng.
     - **Khoảng ngày Từ ngày - Đến ngày:** Tái cấu trúc thành 1 container mềm mại duy nhất (`inline-flex items-center gap-1.5 px-3 py-1.5 bg-slate-50/70 border border-slate-200/80 rounded-lg`), icon lịch `calendar_month`, input Từ ngày, mũi tên `→`, input Đến ngày, và nút xóa nhanh (x). Loại bỏ hoàn toàn 2 khung viền hộp riêng biệt to dày gây rối mắt.
  3. **Chuẩn Hóa 100% Tiếng Việt Cho Cột Hành Động (Zero API Leak in Action column):**
     - Xây dựng **Smart Action Formatter** (`translateApiToActionName`) tại `src/Admin-web/src/utils/audit-tags.util.js` và đồng bộ trong `src/Backend/modules/auth/auth.service.js` (`formatActionName`).
     - Ánh xạ đầy đủ toàn bộ các nhóm API: Thanh toán & Gói cước (`/payments/*`), Quản trị hệ thống (`/admin/permissions`, `/admin/system/maintenance`, `/admin/change-pin`, `/admin/verify-security-action`), AIOps Sentinel, Giao dịch tài chính, Ví, Ngân sách...
     - Đảm bảo 100% các dòng trên Cột "Hành động" hiển thị câu tiếng Việt mô tả nghiệp vụ thân thiện (`Tạo đơn hàng thanh toán gói cước`, `Cập nhật phân quyền gói cước`, `Xác thực mã PIN bảo mật`...).
     - Tuyệt đối không để lộ chuỗi API thô trong cột Hành động. Cột "Yêu cầu API" bên cạnh đảm nhận vai trò hiển thị method badge (`POST`, `GET`, `PUT`, `DELETE`) và URL path kỹ thuật.
     - Giữ nguyên mã Tag chuẩn tiếng Anh quốc tế (`[PAYMENT]`, `[AUTH]`, `[USER]`, `[SYSTEM]`, `[AIOPS]`, `[CATEGORY]`, `[API]`) kèm tooltip tiếng Việt tương ứng.
     - Xuất CSV kế thừa câu mô tả tiếng Việt chuẩn hóa cho cột Hành động.
- **Kiểm Định Chất Lượng 2 Tầng (Rule 11):**
  - Admin-web: **40 test suites / 40 test suites (295/295 tests) PASS 100%**, bao gồm bài test 2 tầng mới `src/tests/audit.refinement.2tier.test.jsx` (8/8 tests pass) và `src/tests/audit.page.test.jsx` (9/9 tests pass).
  - Backend: **71 test suites / 71 test suites (404/404 tests) PASS 100%**.
  - Production build: `npm run build` hoàn tất thành công sạch sẽ trong 3.13s (0 lint/type errors).

### 4.17. Hoàn Thiện & Tinh Chỉnh Trang Quản Lý Lịch Sử Thanh Toán (Payment History) (2026-10-21)
- **Tài liệu Kế hoạch Nguồn Sự Thật:** [`docs/Admin-web/PAYMENT_REFINEMENT_PLAN.md`](docs/Admin-web/PAYMENT_REFINEMENT_PLAN.md).
- **Phê duyệt bởi PO:** Phê duyệt toàn bộ kế hoạch khảo sát, lược bỏ nút "Làm mới" dư thừa ở Header, đồng bộ gói cước theo CSDL (chỉ 2 gói Basic & Premium), và lưu vết sự kiện hết hạn gói hạ cấp về Basic vào CSDL PostgreSQL (`payment_order`).
- **Phạm vi & Chi Tiết Triển Khai:**
  1. **Header Trang Lịch Sử Thanh Toán:**
     - Loại bỏ hoàn toàn nút "Làm mới" (`<button onClick={handleRefresh}>`). Trang đã có Socket.io nhận diện biến động thanh toán PayOS thời gian thực và tự động cập nhật, đồng thời thanh bộ lọc đã có nút "Đặt lại", giúp Header tinh giản và thoáng mắt.
  2. **Bộ Lọc Gói Cước & Hiển Thị Bảng (Chuẩn hóa 2 gói: Basic & Premium):**
     - **CSDL:** Cập nhật 19 bản ghi đơn hàng cũ mang chuỗi legacy `PREMIUM_1_MONTH` và `PREMIUM_6_MONTHS` sang `'Premium'`. Toàn bộ CSDL chỉ còn 2 gói: `Basic` và `Premium`.
     - **Backend:** `createOrder`, `findOrCreateOrderByCode`, `getOrCreatePayosQr`, `createSampleOrder` chuẩn hóa lưu gói mặc định là `'Premium'`. Tự động nhận diện và tương thích ngược nếu Mobile Client gửi `PREMIUM_1_MONTH`. `findOrdersForAdmin` hỗ trợ lọc chính xác theo gói.
     - **Dropdown Bộ lọc:** Nạp trực tiếp từ API CSDL (`getPackageTypes`) hiển thị: `Tất cả các gói cước`, `Gói Basic (Mặc định)` và `Gói Premium` (đa ngôn ngữ vi/en).
     - **Bảng dữ liệu:**
       + Gói Basic: Badge màu trung tính/slate (`bg-slate-100 text-slate-700 border-slate-300`) kèm icon `inventory_2` và nhãn `Gói Basic`.
       + Gói Premium: Badge màu thương hiệu (`bg-primary/10 text-primary border-primary/20`) kèm icon `workspace_premium` và nhãn `Gói Premium`.
     - **Modal Sandbox QR:** Chuẩn hóa tạo đơn hàng gói `Premium`.
     - **Modal Chi tiết:** Hiển thị tên gói cước đã được format đa ngôn ngữ thân thiện.
  3. **Lưu Vết Lịch Sử Hết Hạn Gói Chuyển Về Gói Cơ Bản Vào CSDL (`payment_order`):**
     - Cập nhật hàm `downgradeExpiredPremiumAccounts` tại `src/Backend/modules/payment/payment.repository.js`: Khi phát hiện tài khoản Premium hết hạn, bên cạnh việc cập nhật `account.type = 'Basic'`, hệ thống lập tức **INSERT bản ghi vào bảng `payment_order`**:
       + `package_type`: `'Basic'`
       + `amount`: `0`, `amount_received`: `0`, `fee`: `0`
       + `status`: `'EXPIRED'`
       + `transfer_content`: `'Hết hạn gói Premium, chuyển về gói cơ bản'`
       + `recognition_code`: `'EXP'`
       + `created_at` & `expired_at`: thời điểm hết hạn
     - Tính Idempotent: Mỗi đợt hết hạn chỉ sinh duy nhất 1 bản ghi vào CSDL, không lặp lại.
     - Bảo toàn doanh thu: Doanh thu thực nhận (`getPaymentSummaryStats`) chỉ tính đơn `PAID` nên bản ghi hết hạn (`amount: 0`, `status: 'EXPIRED'`) không làm lệch doanh thu.
     - Tự động kích hoạt: `findOrdersForAdmin` gọi `await downgradeExpiredPremiumAccounts()` đảm bảo dữ liệu hiển thị tức thời ngay khi Admin truy cập trang.
- **Kiểm Định Chất Lượng 2 Tầng (Rule 11):**
  - **Backend:** 71/71 suites (405/405 tests pass), bổ sung unit test case 4 trong `tests/unit/payment.repository.test.js` xác nhận lưu vết `payment_order` khi hạ cấp tài khoản.
  - **Admin-web:** 41/41 suites (302/302 tests pass), bài test 2 tầng mới `src/tests/payment.refinement.2tier.test.jsx` (7/7 tests pass) và cập nhật `src/tests/payment.page.test.jsx` (16/16 tests pass).
  - **Production build:** `npm run build` hoàn tất thành công trong 3.18s (0 lỗi lint/type).

### 4.18. Tinh Chỉnh & Nâng Cấp Hệ Thống Bảo Trì & Phát Sóng Thông Báo (Maintenance & Broadcast Refinements) (2026-10-21)
- **Tài liệu Kế hoạch Nguồn Sự Thật:** [`docs/Admin-web/MAINTENANCE_BROADCAST_REFINEMENT_PLAN.md`](docs/Admin-web/MAINTENANCE_BROADCAST_REFINEMENT_PLAN.md).
- **Phê duyệt bởi PO:** Phê duyệt toàn bộ kế hoạch khảo sát thực tế trên môi trường production, thiết kế kiến trúc bảo trì độc lập chống ảnh hưởng chéo, loại bỏ icon cảm xúc thừa (`⚠️`, `🚨`), bổ sung bảng lưu vết CSDL và phân trang cho Broadcast, khóa toggle tại Dashboard khi đang bảo trì, và yêu cầu popup xác nhận trước khi tắt bảo trì.
- **Kiến Trúc Cô Lập Xử Lý Bảo Trì (Zero-Coupling Maintenance Architecture):**
  1. *Nguyên lý cô lập độc lập:* Module bảo trì được cấu trúc theo mô hình Out-of-Band Guard. Trạng thái bảo trì và logic kiểm tra kết nối nằm hoàn toàn tại `src/Backend/modules/admin/maintenance.repository.js` và `maintenance.middleware.js` (được gắn ngay tại đầu chuỗi Express pipeline, trước tất cả router nghiệp vụ).
  2. *Cập nhật các tính năng khác:* Khi phát triển, sửa đổi, refactor hoặc deploy các module tài chính (ví, giao dịch, ngân sách, hóa đơn, thanh toán...), tuyệt đối không thay đổi mã nguồn của `maintenance.middleware.js`. Nhờ đó, bảo trì hoàn toàn miễn nhiễm với mọi biến động hay lỗi từ các tính năng khác.
  3. *Quy trình cập nhật chính hệ thống bảo trì an toàn:*
     - Trạng thái phiên bảo trì được lưu trữ bền vững trong bảng PostgreSQL `system_maintenance` đồng thời cache bộ nhớ (In-memory Snapshot). Khi server backend restart hoặc redeploy (zero-downtime rolling update), middleware lập tức khôi phục trạng thái từ PostgreSQL mà không làm mất phiên bảo trì đang diễn ra.
     - Kiểm thử hồi quy 2 tầng (2-Tier Testing) bắt buộc với các kịch bản Socket realtime, toggle switch, và API fallback để đảm bảo cơ chế bảo trì luôn tin cậy trong mọi tình huống khẩn cấp.
- **Phạm vi & Chi Tiết Triển Khai:**
  1. **Tab Phát Thông Báo (`BroadcastTab` tại `BroadcastPage.jsx`):**
     - Loại bỏ hoàn toàn khối ghi chú quy tắc vận hành phát thanh (rules notes block) để giao diện sạch sẽ, tập trung vào tác vụ phát tin.
     - **CSDL Bền Vững:** Tạo repository `src/Backend/modules/notification/broadcast.repository.js` kết nối bảng PostgreSQL `broadcast_notification` (`id`, `title`, `message`, `level`, `sender_username`, `created_at`), kèm cơ chế `initTable()` an toàn và in-memory fallback tuân thủ 100% DB Guard Rule 10.
     - **Backend API:** Mở rộng `NotificationService.broadcast` tự động ghi nhận người gửi và lưu vết CSDL; bổ sung endpoint `GET /api/notifications/broadcast/history` hỗ trợ phân trang chuẩn (`page`, `limit`).
     - **Bảng Dữ Liệu Phát Sóng:** Thêm bảng lịch sử phát sóng phía dưới form phát tin, hiển thị 6 cột: `#`, `Mức độ` (Badge sắc màu Info/Warning/Critical), `Tiêu đề`, `Nội dung thông báo`, `Người phát sóng`, `Thời điểm phát sóng` (định dạng giờ Việt Nam GMT+7).
     - **Phân Trang:** Mặc định 5 dòng / trang (`limit = 5`), tích hợp dropdown chọn số dòng (5, 10, 20, 50) và các nút điều hướng chuyển trang mượt mà. Tự động nạp lại bảng ngay sau khi Admin phát sóng thông báo mới.
  2. **Tab Điều Hành Bảo Trì (`MaintenanceTab` tại `BroadcastPage.jsx`):**
     - Loại bỏ nút icon cong tròn (`refresh`) dư thừa tại tiêu đề bảng "Lịch Sử Các Phiên Bảo Trì Hệ Thống" do bảng đã được tự động đồng bộ thời gian thực qua kênh Socket.io `admin.maintenance_changed`.
  3. **Chế Độ Bảo Trì & Giao Diện Tổng Quan:**
     - **AppLayout Header Orange Banner:** Loại bỏ hoàn toàn icon `⚠️` ở tiêu đề banner; nút "Quản trị bảo trì" điều hướng trực tiếp tới `/broadcast`.
     - **Dashboard ServerHealthPanel:**
       + Phân biệt trực quan giữa Bảo trì khẩn cấp (nền đỏ rose, icon `crisis_alert`, badge `Khẩn cấp`) và Bảo trì thông thường (nền cam amber, icon `construction`, badge `Thông thường`).
       + Khóa công tắc `#btn-maintenance-toggle` (`disabled={true}`) khi đang có bảo trì hoạt động, chuyển trỏ chuột sang `cursor-not-allowed` kèm tooltip hướng dẫn sang trang `/broadcast`.
       + Nút liên kết "Quản trị & Lên lịch bảo trì →" sử dụng component an toàn `SafeMaintenanceLink` (hỗ trợ cả môi trường có Router lẫn độc lập không Router).
     - **Trang Bảo Trì & Thông Báo (`BroadcastPage.jsx`):**
       + Banner trạng thái bảo trì đang hoạt động được bố trí nổi bật ngay dưới tiêu đề trang, phân biệt màu sắc rõ ràng (Khẩn cấp vs Thông thường) và loại bỏ icon `🚨`.
       + **Popup Xác Nhận Tắt Bảo Trì:** Khi Admin nhấn "Tắt Bảo Trì", hệ thống không tắt ngay lập tức mà mở modal xác nhận an toàn (`showStopMaintenanceConfirmModal`), hiển thị thông điệp cảnh báo và hai nút "Xác Nhận Kết Thúc" / "Hủy Bỏ" chống thao tác nhầm lẫn.
     - **Đa Ngôn Ngữ (i18n):** Cập nhật đầy đủ file `vi.js` và `en.js`, bổ sung namespace `historyBroadcast` và `stopConfirm`.
- **Kiểm Định Chất Lượng 2 Tầng (Rule 11):**
  - **Backend:** 71/71 test suites (405/405 tests PASS 100%).
  - **Admin-web:** 42/42 test suites (313/313 tests PASS 100%), bao gồm bộ test 2 tầng mới `src/tests/broadcast.refinement.2tier.test.jsx` (11/11 tests pass), `src/tests/broadcast.page.test.jsx` (12/12 tests pass), `src/tests/broadcast.maintenance.history.test.jsx` (9/9 tests pass).
  - **Zero Regressions:** Toàn bộ test suite ở cả 2 module đều đạt chuẩn 100% pass, không có lỗi tiềm ẩn hay hồi quy logic.

### 4.19. Cơ Chế Đối Soát & Bù Dữ Liệu Bảo Trì Khi CSDL Sự Cố (Maintenance Failover & Reconciliation Engine) (2026-10-21)
- **Tài liệu Kế hoạch Nguồn Sự Thật:** [`docs/Admin-web/MAINTENANCE_FAILOVER_RECONCILIATION_PLAN.md`](docs/Admin-web/MAINTENANCE_FAILOVER_RECONCILIATION_PLAN.md).
- **Phê duyệt bởi PO:** Phê duyệt toàn bộ phương án kỹ thuật giải quyết bài toán "bảo trì ma" (Ghost Maintenance Bug) khi CSDL gặp sự cố (mất mạng/timeout), duy trì khả năng Bật/Tắt bảo trì 100% trên RAM/Redis và tự động bù dữ liệu (flush outbox) + triệt tiêu bản ghi mồ côi khi CSDL khôi phục.
- **Phạm vi & Chi Tiết Triển Khai:**
  1. **Nguồn Chân Lý Vận Hành (Operational Source of Truth):**
     - Đảm bảo trạng thái trên RAM và Redis (`system:maintenance_mode`) phản ánh ý chí vận hành trực tiếp mới nhất của Admin. CSDL cũ bị mất kết nối tuyệt đối không được quyền ghi đè ngược lại làm đảo lộn trạng thái sống.
  2. **Hàng Đợi Bù Giao Dịch (Outbox Write-Back Buffer):**
     - Bổ sung `_pendingDbSyncQueue` trong `src/Backend/modules/admin/maintenance.repository.js`. Khi các phương thức `createRecord`, `completeOngoingRecord`, `updateOngoingToEmergency` gặp sự cố CSDL (`catch(err)`), ngoài việc lưu vào `_inMemoryFallback`, tác vụ lập tức được xếp vào hàng đợi Outbox với cấu trúc `{ action, payload, queuedAt }`.
     - Tích hợp phương thức `hasPendingSync()` và `flushPendingQueue()` tự động duyệt hàng đợi, thực thi tuần tự các câu lệnh còn nợ vào PostgreSQL và dọn sạch hàng đợi an toàn.
  3. **Trình Giám Sát Tự Động Khôi Phục & Ghost Maintenance Killer (`reconcileWithDatabase`):**
     - Bổ sung phương thức `reconcileWithDatabase({ currentActiveState })` trong `MaintenanceRepository` và `reconcileStateWithDatabase()` trong `MaintenanceManager`:
       + **Ghost Maintenance Killer:** Nếu RAM/Redis hiện tại là `active === false` (Admin đã tắt bảo trì), worker tự động chạy `UPDATE "maintenance_history" SET "status" = 'COMPLETED', "ended_at" = COALESCE("ended_at", NOW()) WHERE "status" = 'ONGOING'`. Triệt tiêu 100% mọi bản ghi mồ côi `ONGOING` còn treo trong CSDL do CSDL sập lúc tắt.
       + **State Alignment:** Nếu RAM/Redis hiện tại là `active === true` (Admin đang bật bảo trì), tự động kiểm tra CSDL và tạo bản ghi `ONGOING` tương ứng nếu chưa có.
       + **Outbox Flush:** Tự động xả toàn bộ tác vụ còn nợ trong `_pendingDbSyncQueue` vào PostgreSQL.
  4. **Tích Hợp Khởi Động An Toàn & Nhịp Tim Định Kỳ (`src/Backend/index.js`):**
     - Khi Backend khởi động (`initTable()`), tự động kích hoạt `reconcileStateWithDatabase()` để dọn dẹp các phiên bảo trì ma mồ côi nếu server bị tắt đột ngột trước đó.
     - Trong vòng lặp `metricsInterval` (3s/lần), nếu phát hiện `hasPendingSync() === true`, tự động gọi `flushPendingQueue()` để bù dữ liệu ngay khi CSDL vừa thông luồng trở lại.
### 4.20. Chuẩn Hóa Logic Xóa Mềm & Khôi Phục Danh Mục Hệ Thống (Category Soft-Delete & Restore Lifecycle) (2026-10-22)
- **Tài liệu Kế hoạch Nguồn Sự Thật:** [`docs/Category/CATEGORY_SOFT_DELETE_AND_RESTORE_FIX_PLAN.md`](docs/Category/CATEGORY_SOFT_DELETE_AND_RESTORE_FIX_PLAN.md).
- **Phê duyệt bởi PO:** Phê duyệt toàn bộ phương án kỹ thuật chuẩn hóa logic xóa mềm và khôi phục danh mục hệ thống: bảo toàn 100% bộ từ khóa AI (`keyword`), icon, màu sắc và liên kết phân cấp cha - con (`idgroup`).
- **Phạm vi & Chi Tiết Triển Khai:**
  1. **Logic Xóa Mềm Backend (`admin.repository.js` & `admin.service.js`):**
     - Loại bỏ hoàn toàn câu lệnh hủy liên kết danh mục con (`idgroup: null`). Khi xóa mềm danh mục cha, các danh mục con vẫn giữ nguyên liên kết `idgroup` để phục vụ khôi phục toàn vẹn cấu trúc cây danh mục.
     - Cập nhật cờ xóa mềm: `delete_at = new Date()`, `update_at = new Date()`, `server_update_at = new Date()`, bảo toàn 100% trường `keyword`, `is_group`, `icon`, `color`.
  2. **Logic Khôi Phục Backend (`admin.service.js`, `admin.repository.js`, `admin.controller.js`, `admin.routes.js`):**
     - Trong `addCategory`: Khi phát hiện danh mục đã xóa mềm (`softDeleted`) cùng tên và cùng loại phân loại (`classify`), hệ thống tiến hành khôi phục (`delete_at = null`, `server_update_at = new Date()`). Nếu Admin không nhập từ khóa mới (`data.keyword` để trống hoặc rỗng), hệ thống **bắt buộc giữ nguyên `softDeleted.keyword` cũ**, tuyệt đối không ghi đè `null` làm hỏng bộ nhận diện AI/OCR.
     - Bổ sung endpoint chuyên biệt: `PATCH /api/admin/restorecategory/:id` và `POST /api/admin/restorecategory/:id` gọi qua `adminService.restoreCategory(id)` và `adminRepository.restoreCategory(id)` khôi phục danh mục theo ID an toàn, bảo vệ quyền riêng tư người dùng (chỉ khôi phục danh mục hệ thống `is_default: true`).
  3. **Nâng Cấp Giao Diện Quản Trị Danh Mục (`CategoryPage.jsx` & Locales):**
     - **Kế thừa bộ từ khóa:** Khi Admin thêm mới danh mục cùng tên với danh mục đã xóa mềm, form tự động kế thừa bộ từ khóa AI cũ của danh mục đó nếu ô từ khóa để trống.
     - **Nút Khôi phục trực tiếp:** Bổ sung nút "Khôi phục" (Icon `settings_backup_restore`) tại cột Thao tác trên hàng của danh mục đã xóa mềm. Khi click, danh mục chuyển sang trạng thái hoạt động với badge `Đã khôi phục (nháp)`, đưa vào Staged Changes (`stagedChanges.restored`) và đồng bộ an toàn qua mã PIN Quản trị viên.
     - **Đa ngôn ngữ (i18n):** Cập nhật `vi.js` và `en.js` cho các nhãn `restore`, `restoreTitle`, `restored`.
- **Kiểm Định Chất Lượng 2 Tầng (Rule 11):**
  - **Backend:** 76/76 test suites (**421/421 tests PASS 100%**), bao gồm các test cases mới trong `src/Backend/tests/v2/admin.operations.test.js` kiểm tra tác động CSDL: xóa mềm không unlink `idgroup` và khôi phục bảo toàn `keyword`.
  - **Admin-web:** 19/19 tests PASS 100% cho các module danh mục, bao gồm bộ test 2 tầng mới `src/Admin-web/src/tests/categories.softdelete.restore.2tier.test.jsx` (5/5 tests pass).
  - **Zero Regressions:** Toàn bộ hệ thống ổn định tuyệt đối, bảo vệ toàn vẹn CSDL và phân loại AI.

### 4.21. Tinh Chỉnh & Chuẩn Hóa Trang Phân Quyền Dịch Vụ (Service Permissions Refinement) (2026-10-22)
- **Tài liệu Kế hoạch Nguồn Sự Thật:** [`docs/Permissions/SERVICE_PERMISSIONS_REFINEMENT_PLAN.md`](docs/Permissions/SERVICE_PERMISSIONS_REFINEMENT_PLAN.md).
- **Phê duyệt bởi PO:** Phê duyệt toàn bộ các issue log tinh chỉnh giao diện trang Phân quyền: đổi tên "Phân Quyền Gói Cước" thành "Phân quyền dịch vụ", tinh giản Header (bỏ icon, bỏ subtitle, đổi nút tab "Tất cả", bỏ nút "Làm mới") và tinh gọn Cột 1 bảng ma trận (bỏ mã slug `f.id` và mô tả `f.description`).
- **Phạm vi & Chi Tiết Triển Khai:**
  1. **Menu Điều Hướng Sidebar:**
     - Đổi nhãn `nav.permissions` thành `"Phân quyền dịch vụ"` (Tiếng Anh: `"Service Permissions"`) trong cả hai file ngôn ngữ [`src/Admin-web/src/locales/vi.js`](src/Admin-web/src/locales/vi.js) và [`src/Admin-web/src/locales/en.js`](src/Admin-web/src/locales/en.js).
  2. **Header & Toolbar Phân Quyền (`PermissionFilterToolbar.jsx`):**
     - Bỏ khối icon `admin_panel_settings` tại đầu tiêu đề.
     - Đổi tiêu đề trang thành `"Phân quyền dịch vụ"` (Tiếng Anh: `"Service Permissions"`).
     - Bỏ dòng mô tả phụ subtitle dài dòng bên dưới tiêu đề trang.
     - Bộ lọc gói cước: Đổi nút tab đầu tiên từ `"Đối Chiếu 2 Gói"` thành `"Tất cả"` (Tiếng Anh: `"All Tiers"`).
     - Gỡ bỏ hoàn toàn nút `"Làm mới"` (`data-testid="btn-refresh"`), tối ưu hóa diện tích thanh điều khiển.
  3. **Bảng Ma Trận Phân Quyền (`PermissionMatrixTable.jsx`):**
     - Tại Cột 1 ("Tính Năng & Mã Định Danh"): Loại bỏ hoàn toàn mã slug `<code>{f.id}</code>` và dòng ghi chú mô tả `<span>{f.description}</span>` ở cả hai chế độ xem (đối chiếu gộp rowSpan=2 và xem đơn gói).
     - Cột chỉ hiển thị Tên tính năng (`f.name`) và badge loại chức năng (`LIMIT` / `TOGGLE`).
     - Bảo toàn cơ chế tìm kiếm ngầm: Người dùng nhập `anomaly` hay `wallets` vào ô tìm kiếm thì bảng vẫn lọc và hiển thị chính xác tính năng tương ứng.
  4. **Kiểm Định Chất Lượng 2 Tầng (Rule 11):**
     - Tạo bộ test 2 tầng mới [`src/Admin-web/src/tests/permission.refinement.service.2tier.test.jsx`](src/Admin-web/src/tests/permission.refinement.service.2tier.test.jsx) (6/6 tests PASS 100%):
       + *Tầng 1 (Giao diện & Thao tác):* Xác thực Menu Sidebar, Header không icon, không subtitle, tab "Tất cả", không nút refresh; Cột 1 không hiển thị `f.id` và `f.description`.
       + *Tầng 2 (Tác động hệ thống thực tế):* Kiểm tra tìm kiếm ngầm theo slug ẩn, chuyển tab xem ma trận gộp 2 gói, lưu thay đổi phân quyền gửi payload cập nhật API PUT an toàn.
     - Cập nhật và thẩm định 100% test suites liên quan: `permission.page.test.jsx` (5/5 tests PASS), `permission.4pillars.page.test.jsx` (11/11 tests PASS), `language.system.test.jsx` (11/11 tests PASS).
     - Tổng cộng: **25/25 tests PASS 100%**; Production Build (`npm run build`) hoàn tất không lỗi.

### 4.22. Tinh Chỉnh Toàn Diện Trang AIOps Sentinel (Giao Diện, Ngưỡng An Toàn Tùy Chỉnh & Snapshot CSDL Thực Tế) (2026-10-23)
- **Tài liệu Kế hoạch Nguồn Sự Thật:** [`docs/AIOps/AIOPS_SENTINEL_REFINEMENT_PLAN.md`](docs/AIOps/AIOPS_SENTINEL_REFINEMENT_PLAN.md).
- **Phê duyệt bởi PO:** Phê duyệt toàn bộ các issue log khảo sát thực tế trên môi trường production trang AIOps Sentinel (`src/Admin-web/src/pages/system/AIOpsPage.jsx` và `src/Backend/modules/aiops/`):
  1. *Header:* Bỏ icon `"security"`, đổi tiêu đề thành `"AIOps Sentinel — Giám Sát & Phòng Vệ Tự Động"` (bỏ chữ "Máy Học"), bỏ nút `"Làm Mới"` (trang đã real-time).
  2. *Modal Tái Hiệu Chuẩn Baseline:* Hiển thị thông số phần cứng thực tế server (CPU cores, RAM) + gợi ý tự động, tích hợp form cấu hình trực tiếp ngưỡng an toàn tùy chỉnh (Custom Thresholds) cho 4 Vector (`authFailureThreshold`, `trafficSpikeRps`, `exploitLimit`, `resourceCpuPercent`, `resourceMemoryPercent`, `eventLoopLagMs`) và lưu cứng vào CSDL `aiops_setting`.
  3. *Thông Báo:* Bỏ hoàn toàn banner thông báo phản hồi tĩnh `{feedback}` dưới header, chuyển 100% sang Global Floating Toast (`alert.success` / `alert.error`).
  4. *Box Tình Trạng Hệ Thống:* Xóa bỏ hoàn toàn box này khỏi DOM (lines 1429–1514) để tối ưu diện tích hiển thị.
  5. *Box Quy Mô Người Dùng & Chịu Tải:* Bỏ icon `"group"`, loại bỏ 3 dòng text công thức kỹ thuật thô (`500 × 10 RPM`, `3× Baseline...`, `20 + 50×log10(N)...`).
  6. *Box 4 Vectơ Rủi Ro:* Bỏ icon `"hub"`, tiêu đề đổi thành `"4 Vectơ Rủi Ro"`, bỏ cụm từ `"Chế độ chỉ đo lường — "` trong thông báo khi tắt vector (chỉ giữ `"Bỏ qua khỏi Threat Score"`).
  7. *Box Biểu Đồ Xu Hướng:* Bỏ icon `"show_chart"` và `"schedule"`. Chuẩn hóa bộ chọn thời gian và trục X theo từng khung: 10m (`[-10p...0p]`), 1h (`[-60p...0p]`), 24h (`[00:00...24:00]`), 7d (`[D-6...Hôm nay]`), 30d (`[Tuần 1...Hiện tại]`).
  8. *Lưu Trữ Snapshot CSDL (Backend Persistence):* Tạo bảng CSDL PostgreSQL `aiops_metric_snapshot` (`src/Backend/database/27b_create_aiops_metric_snapshot_table.sql`) và background worker lưu snapshot 5 phút/lần (`threatScore`, `vectorScores`, `requestsPerMin`, `cpuPercent`, `ramPercent`, `eventLoopLagMs`). API `getHistory` ưu tiên đọc dữ liệu snapshot thực tế từ PostgreSQL khi truy vấn khung 24h, 7d, 30d (cam kết 100% dữ liệu thực tế, không sinh dữ liệu ảo).
  9. *Box Tổng Quan Nguyên Nhân Bất Thường (RCA):* Bỏ icon `"troubleshoot"`. Đồng bộ bộ icon chuẩn 4 Vector (`badge`, `waves`, `bug_report`, `memory`) trên cả thanh lọc và bảng. Cột Đối tượng: Traffic hiển thị `"Hệ thống"` (TK) và `"Lưu lượng mạng"` (IP); các vector khác hiển thị `"TK: {username}"` và dòng dưới `"IP: {ip_hien_tai}"`.
  10. *Box Nguồn Theo Dõi Đặc Biệt:* Bỏ icon `"shield_with_heart"`, bỏ subtitle mô tả phụ, bỏ dòng text đếm `"Hiển thị ... đối tượng"`.
- **Kiểm Định Chất Lượng 2 Tầng (Rule 11):**
  - **Backend Unit & Integration Tests:** **88/88 tests PASS 100%** (bao gồm `aiops.service.test.js`, `aiops.quarantine.*`, `aiops.actor.identity.test.js`, `aiops.detector.test.js`, `aiops.collector.test.js`).
  - **Admin-web Frontend Tests:** **53/53 tests PASS 100%** trải rộng trên 5 test suites (`aiops.refinement.service.2tier.test.jsx`, `aiops.quarantine.forensics.ui.test.jsx`, `aiops.object.and.ip.masking.test.jsx`, `aiops.trend.chart.and.rca.fixes.test.jsx`, `aiops.page.test.jsx`).
  - **Production Build:** `npm run build` hoàn tất thành công trong 6.64s sạch sẽ (0 lint/type errors).
  - **Zero Regressions:** Bảo toàn tuyệt đối cơ chế Active Quarantine, Rate Limiting, Soft-delete và DB Guard.

### 4.23. Chuẩn Hóa Ghi Nhận Thời Lượng Bảo Trì & Tách Biệt Nâng Cấp Hệ Thống (System Upgrade Isolation & Duration Accuracy) (2026-10-23)
- **Tài liệu Kế hoạch Nguồn Sự Thật:** [`docs/Admin-web/MAINTENANCE_DURATION_AND_UPGRADE_PLAN.md`](docs/Admin-web/MAINTENANCE_DURATION_AND_UPGRADE_PLAN.md).
- **Phê duyệt bởi PO:** Phê duyệt toàn bộ kế hoạch khắc phục lỗi ghi nhận thời lượng bảo trì tại Admin-web (phiên Đã hủy bị hiện `"Đang diễn ra..."`), hiển thị Live Timer cho phiên Đang diễn ra, phân biệt thời lượng Hủy trước lịch (`0s`) vs Hủy ngang, và tách biệt hoàn toàn loại hình Nâng cấp hệ thống (`UPGRADE`) với bảo trì khẩn cấp (`EMERGENCY`).
- **Phạm vi & Chi Tiết Triển Khai:**
  1. **CSDL PostgreSQL & Migration 36:**
     - Tạo file DDL [`src/Backend/database/36_enhance_maintenance_history_duration_and_upgrade.sql`](src/Backend/database/36_enhance_maintenance_history_duration_and_upgrade.sql) bổ sung cột `actual_duration_seconds INTEGER NULL` vào bảng `maintenance_history`.
     - Áp dụng an toàn vào Supabase Cloud qua script [`src/Backend/scripts/apply_migration_36.js`](src/Backend/scripts/apply_migration_36.js) (tuân thủ Rule 10 DB Guard).
  2. **Backend Logic & Resilience Manager:**
     - [`src/Backend/modules/admin/maintenance.repository.js`](src/Backend/modules/admin/maintenance.repository.js): Cập nhật `createRecord` (hỗ trợ `actual_duration_seconds`, type `UPGRADE`), `completeOngoingRecord` (tính `actual_duration_seconds` chính xác khi kết thúc), `cancelScheduledRecord` (gán `actual_duration_seconds = 0` nếu hủy lịch chưa chạy; tính thời gian chạy nếu hủy ngang), `reconcileWithDatabase` (tính và lưu thời lượng cho ghost session).
     - [`src/Backend/core/resilience/maintenance.manager.js`](src/Backend/core/resilience/maintenance.manager.js): Hỗ trợ flag `isUpgrade: boolean`, `type: 'UPGRADE'`, phân biệt luồng broadcast nâng cấp (`🚀 NÂNG CẤP HỆ THỐNG`) với bảo trì sự cố.
     - [`src/Backend/modules/admin/admin.controller.js`](src/Backend/modules/admin/admin.controller.js): Cập nhật `setMaintenanceStatus` nhận diện và chuyển tiếp tham số `isUpgrade` và `type`.
  3. **Giao Diện Admin-web (`BroadcastPage.jsx`):**
     - Sửa hàm `formatDuration(row)`: Nhận cả object bản ghi, phân biệt 4 trạng thái (`CANCELLED`, `SCHEDULED`, `ONGOING`, `COMPLETED`).
     - Cột "Kết thúc": Với phiên `CANCELLED`, hiển thị ngày giờ hủy kèm nhãn `(Thời điểm hủy)`.
     - Cột "Loại": Bổ sung Badge tím và bộ lọc `Nâng cấp hệ thống` (`UPGRADE`).
     - Form Lên lịch: Bổ sung checkbox `Nâng cấp hệ thống (System Upgrade)`.
     - Live Timer: Tự động cập nhật thời gian trôi qua mỗi giây cho các phiên `ONGOING`.
  4. **Đồng bộ Tài liệu & Client-app:**
     - Cập nhật [`docs/Admin-web/Event-Notification-to-ClientApp.md`](docs/Admin-web/Event-Notification-to-ClientApp.md) mục 4.2 với payload `isUpgrade: true`, `type: "UPGRADE"`, hướng dẫn Client-app hiển thị giao diện nâng cấp tím và cho phép duyệt dữ liệu offline.
  5. **Kiểm Định Chất Lượng 2 Tầng (Rule 11):**
     - Backend: 7/7 unit tests trong [`src/Backend/tests/unit/admin.maintenance.history.test.js`](src/Backend/tests/unit/admin.maintenance.history.test.js) PASS 100%. Toàn bộ test suite backend (**372/372 tests PASS 100%**, 50 suites).
     - Admin-web: Production build (`npm run build`) thành công trong 3.92s sạch sẽ, 0 lỗi cú pháp.
     - Zero Regressions: Toàn bộ hệ thống ổn định tuyệt đối.

### 4.24. Hoàn Tất Thực Thi 9 Mục Khắc Phục Lỗi Tồn Đọng Theo Yêu Cầu Của Client-App (2026-10-26)
- **Tài liệu Kế hoạch Nguồn Sự Thật:** [`docs/superpowers/backend/DA-XONG/README.md`](docs/superpowers/backend/DA-XONG/README.md), [`docs/superpowers/backend/CAN-LAM/README.md`](docs/superpowers/backend/CAN-LAM/README.md).
- **Phê duyệt bởi PO:** Phê duyệt toàn bộ kế hoạch thực thi 9 mục yêu cầu tồn đọng từ Client-app (Mục 52, 51, 49, 48, 47, 46, 45, 44, 43), bảo lưu duy nhất Mục 50 ([`GIA_DINH_NEN_MONG.md`](docs/superpowers/backend/CAN-LAM/LICH-SU/GIA_DINH_NEN_MONG.md) - Tính năng Gia đình nền móng) để triển khai ở giai đoạn tiếp theo.
- **Phạm vi & Chi Tiết Triển Khai:**
  1. **Mục 52 (Hotfix Giải Mã An Ninh & Chống Ghi Đè Bản Mã):**
     - [`src/Backend/utils/crypto.util.js`](src/Backend/utils/crypto.util.js): Hàm `decrypt()` ném ngoại lệ `DECRYPT_FAILED` khi gặp ciphertext hỏng hoặc sai key (thay vì trả về bản mã thô `enc:...`).
     - [`src/Backend/modules/sync/sync.controller.js`](src/Backend/modules/sync/sync.controller.js): Bắt lỗi `DECRYPT_FAILED` trong `pull()` và trả về HTTP 500 `{ code: 'DECRYPT_FAILED' }`, ngăn client ghi đè dữ liệu.
     - [`src/Backend/utils/masking.util.js`](src/Backend/utils/masking.util.js): Bọc try-catch an toàn trong `maskPhone` và `maskAccountNumber`, trả về mask fallback `***-***-****` thay vì làm văng ngoại lệ API.
  2. **Mục 51 (Đồng Bộ Tài Liệu Xác Thực & Bảo Mật Mobile):**
     - [`docs/Functional-Mobile/01_XAC_THUC_VA_BAO_MAT.md`](docs/Functional-Mobile/01_XAC_THUC_VA_BAO_MAT.md): Cập nhật §2.2 và §2.3 loại bỏ SharedPreferences/offline_password_hash và local_auth; chuẩn hóa theo `FlutterSecureStorage` và Khóa app PIN 6 số / Vân tay `BiometricPrompt` gắn Android Keystore.
  3. **Mục 49 (Sửa Lỗi JIT Sync Nâng Gói PayOS, Migration Trùng & CORS):**
     - [`src/Backend/modules/payment/payment.service.js`](src/Backend/modules/payment/payment.service.js): Chuyển tham số gọi `paymentRepository.activatePremiumSubscription({ idaccount, orderId, paidAt })` thành đúng 1 object duy nhất, sửa dứt điểm lỗi tài khoản thanh toán thành công mà không lên Premium khi webhook bị miss.
     - Đổi tên migration trùng số: `src/Backend/database/27_create_aiops_metric_snapshot_table.sql` $\rightarrow$ `src/Backend/database/27b_create_aiops_metric_snapshot_table.sql`.
     - [`docs/Admin-web/Event-Notification-to-ClientApp.md`](docs/Admin-web/Event-Notification-to-ClientApp.md): Triệt tiêu toàn bộ yêu cầu xóa trắng SQLite khi `ACCOUNT_DELETED`, thay bằng bảo lưu SQLite trên máy và đăng xuất an toàn.
     - [`src/Backend/app.js`](src/Backend/app.js): Bổ sung `x-device-name` và `x-platform` vào CORS `allowedHeaders`.
  4. **Mục 48 (Dọn Dẹp Dữ Liệu Test & Sửa Script An Ninh):**
     - Thực hiện query CSDL soft-delete thành công ví `test-wallet-1789014227658` và 2 giao dịch test của tài khoản 18 (`quangdat`).
     - [`Test/test_data_security_encryption_and_masking.js`](Test/test_data_security_encryption_and_masking.js): Ca 11 tạo tài khoản test riêng bằng `crypto.randomUUID()` và soft-delete trong khối `finally`.
  5. **Mục 47 (Nâng Cấp Hạ Tầng Streaming SSE Chatbot AI & Tối Ưu Kết Nối):**
     - [`src/Backend/modules/ai/features/chatbot/chatbot.controller.js`](src/Backend/modules/ai/features/chatbot/chatbot.controller.js): Bổ sung timer `setInterval` 15s gửi `: ping\n\n` chống timeout 45s; dọn dẹp interval khi client hủy request.
     - [`src/Backend/modules/ai/features/chatbot/chatbot.service.js`](src/Backend/modules/ai/features/chatbot/chatbot.service.js): Nâng `maxOutputTokens: 4096`; lọc bỏ tin nhắn mở đầu nếu `role !== 'user'`; hủy gọn request Gemini khi client ngắt kết nối mà không mở circuit breaker.
  6. **Mục 46 (Chuẩn Hóa 30 Điểm Lệch Mã Thông Báo Client-App):**
     - [`docs/Notification/Notification_Client-app.md`](docs/Notification/Notification_Client-app.md): Sửa sạch 30 điểm lệch mã (đường dẫn `features/notification/`, 20 loại / 8 chip lọc, nhóm `bienDong`, `TheChoXoaTrangChu`, checklist `luonBao`, xóa cứng D1).
  7. **Mục 45 (Bảo Toàn Trạng Thái Tắt Nhắc Hóa Đơn Qua Đồng Bộ):**
     - [`src/Backend/modules/sync/sync.repository.js`](src/Backend/modules/sync/sync.repository.js): Giữ `null` khi map snake_case; dòng tạo và cập nhật dùng `!== undefined ? mapped.time_notification : ...` để bảo toàn giá trị `null` (tắt nhắc).
  8. **Mục 44 (Webhook PayOS Idempotency & Khử Trùng):**
     - [`src/Backend/modules/payment/payment.repository.js`](src/Backend/modules/payment/payment.repository.js): Kiểm tra trùng `payos_transaction_id` trước khi tạo mới.
     - [`src/Backend/modules/payment/payment.service.js`](src/Backend/modules/payment/payment.service.js): Siết chặn Idempotency trong Webhook PayOS, chỉ xử lý đơn khi ở `PENDING` hoặc `EXPIRED`.
  9. **Mục 43 (AIOps Trạng Thái Tài Khoản Chuẩn):**
     - [`src/Backend/modules/aiops/aiops.controller.js`](src/Backend/modules/aiops/aiops.controller.js): Đổi `status: 'Locked'` thành `status: 'Inactive'` cho cả 2 hàm khóa tài khoản.
- **Kiểm Định Chất Lượng 2 Tầng (Rule 11):**
  - **Backend Test Suite:** **438/438 tests PASS 100%** (79 suites, thời gian chạy ~7.3s).
  - **Data Security Suite:** **13/13 tests PASS 100%** (`test_data_security_encryption_and_masking.js`).
  - **Quản lý Tài liệu:** Di chuyển thành công 9 tài liệu hoàn tất sang `docs/superpowers/backend/DA-XONG/`. `CAN-LAM/` hiện chỉ còn Mục 50 ([`GIA_DINH_NEN_MONG.md`](docs/superpowers/backend/CAN-LAM/LICH-SU/GIA_DINH_NEN_MONG.md)) theo đúng phê duyệt của PO.
  - **Zero Regressions:** Bảo toàn 100% kiến trúc CSDL, tính năng thanh toán, đồng bộ dữ liệu và bảo mật thông tin.

### 4.25. Tinh Chỉnh & Khắc Phục Triệt Để Các Issue Tồn Đọng Tại Trang AIOps Sentinel (2026-10-26)
- **Tài liệu Kế hoạch Nguồn Sự Thật:** [`docs/Admin-web/09-aiops-sentinel-and-quarantine.md`](docs/Admin-web/09-aiops-sentinel-and-quarantine.md).
- **Phê duyệt bởi PO:** Phê duyệt toàn bộ định hướng và chỉ đạo tối cao:
  1. *Nút "Tái Hiệu Chuẩn Baseline":* Thẩm tra nguồn gốc chỉ số, cung cấp cơ sở lý thuyết khoa học máy tính chuẩn mực (Định luật Little, Đơn luồng Node.js & Amdahl, Co giãn Logarit) để trả lời Hội đồng Giảng viên. Khắc phục lệch số: Modal đọc `targetConcurrency` từ server, hiển thị trực quan quan hệ Baseline $N \times 10$ RPM & Safe Peak $N \times 30$ RPM $\leftrightarrow N / 2$ RPS; Backend hỗ trợ tiếp nhận tham số `trafficSpikeRps`.
  2. *Box Biểu đồ xu hướng 4 Vector rủi ro:* Loại bỏ hoàn toàn hàng "Bộ chọn thời gian chi tiết: từ ... đến ..." (input Từ, Đến, các nút Lọc, Làm mới, Xóa bộ lọc và banner ưu tiên), giữ lại thanh 5 Preset nhanh (10m, 1h, 24h, 7d, 30d).
  3. *Hệ số đe dọa (Threat Score):* Bỏ hoàn toàn phần thông số hệ số đe dọa tổng theo chỉ thị PO vì biểu đồ 4 vector đã đo lường từng vector độc lập và trực quan, loại bỏ rủi ro cộng dồn điểm gây báo động giả và bảo trì khẩn cấp oan khi máy chủ bình thường.
- **Phạm vi & Chi Tiết Triển Khai:**
  1. **Backend Engine (`anomaly.detector.js`):**
     - Bổ sung tiếp nhận cả 2 chuẩn tham số `customThresholds` (`trafficSpikeRps`, `authFailureThreshold`, `exploitLimit`, `resourceCpuPercent`, `resourceMemoryPercent`, `eventLoopLagMs`).
     - Quy đổi tức thời `trafficSpikeRps` sang `effectiveTrafficRatio = (trafficSpikeRps * 60) / expectedRpm` cho Vector 2 Traffic.
  2. **Giao Diện Admin-web (`AIOpsPage.jsx`):**
     - Bỏ hoàn toàn widget đồng hồ đo Threat Score Gauge (0-100) nửa vòng tròn.
     - Dàn trải Khối 1 thành lưới 2 cột cân xứng (`grid-cols-1 lg:grid-cols-2`): Cột 1 "Tín Hiệu Xâm Nhập & Tấn Công" (Vector 1 Xác thực & Vector 3 Khai thác), Cột 2 "Sức Chịu Tải & Phần Cứng" (Vector 2 Lưu lượng & Vector 4 Tài nguyên).
     - Biểu đồ xu hướng: Bỏ toàn bộ hàng bộ chọn ngày giờ chi tiết và banner ưu tiên; loại bỏ đường trần nét đứt Max composite tím (`#8b5cf6`), nhãn `"Trần Max"` trong Legend, và dòng `"Threat Score"` trong tooltip để tập trung 100% vào 4 Vector độc lập.
     - Modal Tái hiệu chuẩn Baseline: Hiển thị bảng quy đổi tương quan rõ ràng Baseline $N \times 10$ RPM & Safe Peak $N \times 30$ RPM $\leftrightarrow N / 2$ RPS; input `trafficSpikeRps` có chú thích req/phút tương đương.
### 4.26. Chuẩn Hóa Module SYNC, Đặc Tả Thu Thập Thiết Bị & IP, Và Cập Nhật Toàn Diện Tài Liệu Admin-Web (2026-10-26)
- **Tài liệu Kế hoạch Nguồn Sự Thật:** [`docs/superpowers/plans/2026-10-26-sync-device-tracking-and-admin-docs-alignment.md`](docs/superpowers/plans/2026-10-26-sync-device-tracking-and-admin-docs-alignment.md).
- **Phê duyệt bởi PO:** Phê duyệt toàn diện 4 trụ cột nghiệp vụ:
  1. *CSDL & Module SYNC:* Chuẩn hóa trường đồng bộ của 6 thực thể (Wallets: 13, Categories: 12, Goals: 22, Bills: 21, Budgets: 17, Transactions: 13) khớp 100% với `sync_payload_contract_test.dart`. Cập nhật Backend Module SYNC hỗ trợ `is_deleted` (snake_case) bên cạnh `isDeleted` (camelCase). Ghi nhận chi tiết vào [`docs/superpowers/sync/SYNC_DOCUMENTATION.md`](docs/superpowers/sync/SYNC_DOCUMENTATION.md) kèm Mục V checklist cho Client-app.
  2. *Đặc tả Thu thập Thông tin Thiết bị & IP:* Ghi nhận cơ chế Diff Check (Đổi IP hoặc Device Name thì INSERT dòng mới không ghi đè; Trùng thì UPDATE `last_active_at`). Thẩm định CSDL Migration 35 (`account_device_history`): Zero constraint conflicts, hoàn toàn an toàn. Hướng dẫn Client-app gửi header `x-device-name` qua Dio Interceptor, Backend tự động bóc tách và che bớt IP (`113.161.xx.xx`) theo Nghị định 13/2023/NĐ-CP. Ghi nhận tại [`docs/Admin-web/IP-Device-ClientApp.md`](docs/Admin-web/IP-Device-ClientApp.md).
  3. *Hợp đồng Sự kiện & Thông báo:* Ghi nhận 18 sự kiện Socket.io và 9 mã chốt chặn HTTP tại [`docs/Admin-web/Event-Notification-to-ClientApp.md`](docs/Admin-web/Event-Notification-to-ClientApp.md) kèm ma trận hiện trạng và checklist dành cho Client-app.
  4. *Cập nhật Toàn Diện Thư Mục Tài Liệu Admin-web:* Cập nhật chuẩn hóa 11 tài liệu chức năng từ `01-authentication-and-authorization.md` đến `11-full-realtime-architecture.md` và `README.md` trong `docs/Admin-web/`.
- **Phạm vi & Chi Tiết Triển Khai:**
  1. **Backend Module SYNC (`src/Backend/modules/sync/sync.repository.js`):**
     - Bổ sung kiểm tra `if (m.is_deleted !== undefined) { m.delete_at = m.is_deleted ? new Date() : null; delete m.is_deleted; }` trong `mapEntityFields` cho cả 6 entity (`wallet`, `category`, `goal`, `bill`, `budget`, `transaction` [với `deleted_at`]).
  2. **Đồng Bộ Tài Liệu SYNC (`docs/superpowers/sync/SYNC_DOCUMENTATION.md`):**
     - Bảo toàn 100% các ghi chú lịch sử phát triển quý giá (G28, G34, G37, G67, G85).
     - Chuẩn hóa số trường: Wallets: 13, Categories: 12, Goals: 22, Bills: 21, Budgets: 17, Transactions: 13.
     - Bổ sung **Mục V: Công Việc Phía Client-App Cần Làm & Điều Chỉnh Đồng Bộ** (Xóa mềm `is_deleted`, Tắt nhắc hóa đơn `time_notification: null`, Trạng thái hóa đơn `pay_status: 'Skipped'`, Trạng thái lưu trữ ví `status: 'Active'/'Inactive'`, Tự động giải mã `note` qua HTTPS, Gửi header `x-device-name`).
  3. **Đặc Tả Thiết Bị & IP (`docs/Admin-web/IP-Device-ClientApp.md`):**
     - Phân tích ràng buộc CSDL (Không có Unique constraint, Zero conflicts).
     - Chi tiết cơ chế Diff-Check, Throttle 60s, Nghị định 13/2023/NĐ-CP, hướng dẫn Flutter Dio Interceptor, 2-Tier Testing, và Golden Rules.
  4. **Hợp Đồng Sự Kiện & Thông Báo (`docs/Admin-web/Event-Notification-to-ClientApp.md`):**
     - Chuẩn hóa 18 sự kiện thời gian thực Socket.io và 9 mã chốt chặn HTTP/API.
     - Ma trận đối chiếu hiện trạng và checklist thực thi cho Dev Client-App.
  5. **Cập Nhật 11 Tài Liệu Chức Năng & README.md Tại `docs/Admin-web/`:**
     - Phản ánh toàn bộ các nâng cấp mới nhất: `is_first_login`, `created_by_admin_id`, mã PIN cấp 2, Uptime thực tế, bảng rộng x2, CPU/RAM delta ticks, thiết bị & IP `account_device_history`, khôi phục danh mục kèm keyword AI, Migration 36 (`actual_duration_seconds`), Live timer, AIOps tối giản 4 vector độc lập (bỏ Threat Score), SSE Ping 15s.
### 4.27. Triển Khai Xây Dựng Tính Năng Gia Đình (Household) Phạm Vi Backend (2026-10-27)
- **Tài liệu Kế hoạch Nguồn Sự Thật:** [`family_backend_implementation_plan.md`](file:///C:/Users/Tieu%20Bao/.gemini/antigravity-ide/brain/82524dab-6eff-43af-821f-b333ff7a31ed/family_backend_implementation_plan.md) & [`docs/superpowers/backend/CAN-LAM/LICH-SU/GIA_DINH_NEN_MONG.md`](docs/superpowers/backend/CAN-LAM/LICH-SU/GIA_DINH_NEN_MONG.md).
- **Phê duyệt bởi PO:** Phê duyệt toàn diện kế hoạch xây dựng nền móng chức năng Gia đình tại phạm vi Backend (Client-app do thành viên khác đảm nhận):
  1. *Việc A — Vá an ninh `NOT_OWNER` trong `/sync/push`:* Chặn đứng tình trạng tài khoản khác sửa/xóa bản ghi riêng tư (`idaccount` khác và `idhousehold` là null) ở cả 6 thực thể (`wallet`, `transaction`, `budget`, `bill`, `goal`, `category`). Ném mã lỗi `NOT_OWNER`.
  2. *Việc B — CSDL Migration 40 & Partial Unique Indexes:* Tạo 3 bảng mới (`household`, `household_member`, `household_invite`), bổ sung cột `Idhousehold` vào 5 bảng thực thể (`wallet`, `transaction`, `budget`, `goal`, `category`). Tạo Partial Unique Indexes bảo vệ Soft-delete, tránh xung đột tên ví/danh mục cá nhân vs ví/danh mục chung của nhà.
  3. *Việc C — Xây dựng Module `household`:* Hiện thực trọn vẹn 16 Endpoints RESTful (`/api/households`) với mã HTTP chuẩn mực (200, 201, 202, 400, 403, 404, 409, 429), cơ chế Rate Limiting 20 email/24h, mã mời 8 ký tự hạn 48h, chống timing attack dò email (`POST /invites/email` luôn trả `202 Accepted`).
  4. *Việc D — Chuẩn hóa Sync Engine 2 Chiều & Ma Trận Phân Quyền:*
     - `/sync/pull`: Lọc bản ghi cá nhân (`idaccount = reqUser AND idhousehold IS NULL`) + bản ghi gia đình mà người dùng đang tham gia (`idhousehold = activeHouseholdId`).
     - `/sync/push`: Thi hành ma trận phân quyền Vai trò $\times$ Thực thể (`enforceHouseholdPermission` ném `HOUSEHOLD_ROLE_FORBIDDEN` khi Member tạo ví chung/ngân sách chung hoặc sửa giao dịch do người khác ghi; ném `HOUSEHOLD_READ_ONLY` khi nhà bị chuyển sang ReadOnly do hết hạn gói cước; ném `HOUSEHOLD_SCOPE_MISMATCH` khi giao dịch riêng trỏ vào ví chung).
  5. *Việc E — Phân quyền Gói cước (Premium):* Chỉ tài khoản có quyền `household` (gói Premium) mới được phép tạo nhà mới. Tự động chuyển trạng thái nhà sang `ReadOnly` khi hết hạn.
  6. *Việc F — Tích hợp Realtime Socket.io:* Phát sóng các sự kiện `household.changed`, `household.invited`, và `sync.completed` tới phòng `household_{id}` và tới từng thành viên.
  7. *Việc G — Nhân bản 13 Danh mục Mặc định:* Khi tạo nhà mới, hệ thống tự động clone 13 danh mục hệ thống thành danh mục của nhà (`cloneDefaultCategoriesForHousehold`).
- **Kiểm Định Chất Lượng 2 Tầng (Rule 11):**
  - **Tầng 1 (API Contract):** `household.api.test.js` — **18/18 tests PASS 100%**.
  - **Tầng 2 (System Impact & Security):** `household.system_impact.test.js` — **9/9 tests PASS 100%** (chặn NOT_OWNER, ma trận quyền Vai trò $\times$ Thực thể, ReadOnly, Scope Mismatch, Clone 13 danh mục).
  - **Toàn bộ Test Suite Backend:** **492/492 tests PASS 100%** (79 suites), Zero Regressions.
  - **DB Guard & Verify Indexes:** 100% Partial Unique Indexes và Triggers CSDL PostgreSQL Supabase Cloud an toàn tuyệt đối.
### 4.28. Hoàn Tất Toàn Diện Các Yêu Cầu Từ Client-App (Tất Cả 4 Phase) (2026-10-28)
- **Tài liệu Kế hoạch Nguồn Sự Thật:** [`ke_hoach_chi_tiet_backend_all_phases.md`](file:///c:/Users/Tieu%20Bao/.gemini/antigravity/brain/af9b8099-b035-4051-a5ae-c68d01273413/ke_hoach_chi_tiet_backend_all_phases.md) & [`docs/superpowers/backend/CAN-LAM/VIEC_BACKEND_CON_LAI.md`](docs/superpowers/backend/CAN-LAM/VIEC_BACKEND_CON_LAI.md).
- **Phê duyệt bởi PO:** Phê duyệt toàn diện kế hoạch 4 giai đoạn xử lý triệt để tất cả các việc còn lại từ client-app:
  1. *Phase 1 — Critical Blocking (An ninh & Quyền hạn):*
     - 56.1, 56.2, 56.3, 56.4, 56.5: Chặn lộ thông tin mã mời/danh sách thành viên cho người ngoài nhà; Owner tự động nhận quyền owner; chỉ Owner mới có quyền sửa cấu hình nhà; kick/rời nhà an toàn; giải tán nhà yêu cầu mã PIN và giải phóng tài nguyên.
     - 43.A3: Đồng bộ 2 lối hết hạn đơn hàng JIT và worker background, hủy đơn và ném `ORDER_EXPIRED` an toàn.
  2. *Phase 2 — Household & Subscription Contract:*
     - 56.6: Chặn tạo ví chia sẻ vượt trần `max_shared_wallets` (`HOUSEHOLD_WALLET_LIMIT`).
     - 56.7: Tự động chuyển đổi `household.status` (`Active` / `ReadOnly`) theo hiệu lực Premium của Chủ hộ (Owner) trên tất cả các luồng: scheduler hạ cấp, payment kích hoạt/gia hạn, transfer owner.
     - 56.8: Phát Socket `household.changed` và `emitSyncCompleted` tới mọi phòng cá nhân của thành viên gia đình sau khi có push dữ liệu.
     - 56.9: Giữ nguyên cây phân cấp cha - con (`idgroup` map sang UUID mới) và sao chép đầy đủ từ khóa `keyword` khi nhân bản 13 danh mục mẫu cho gia đình.
     - 55.A1, 55.A2, 55.A3: Trả về `premiumFeatures` (31 keys) và `premiumLimits` (5 keys) cho tài khoản Basic; Trụ 1 công tắc `is_enabled = false` của 5 mã LIMIT hạ trần `limit = 0`; thống nhất tài khoản Premium không có hạn chót là dữ liệu không hợp lệ và rơi về Basic.
  3. *Phase 3 — DB Migrations & At-Rest Crypto:*
     - Áp dụng các migration lên Supabase Cloud: 38 (`uq_payment_transaction_payos_id`), 39 (`ck_no_permanent_ip_ban`), 41 (seed household permissions), 42 (`ck_account_status`), 43 (soft-delete dọn dẹp các hàng mồ côi).
     - 43.A6: Tự động `emitForceLogout` và xóa cache Redis khi AIOps Sentinel phong tỏa tài khoản.
     - 49.D: Định nghĩa `ACCOUNT_AUTH_SELECT` với cột tường minh, thay thế `include` trên 6 phương thức của `auth.repository.js`, chống bẫy lỗi Prisma P2022.
     - 52.1 – 52.5: `decrypt` nhận ngữ cảnh `{ table, recordId }`, log truy vết; loại bỏ nuốt lỗi giải mã tại `maskTransactionDescription` và `dedup.repository.js`; quét CSDL Supabase với key Render đạt 0 bản ghi lỗi.
  4. *Phase 4 — Test Isolation, Docs Alignment & Section 10 Matrix:*
     - 48.1 – 48.3: Sửa các script test tự sinh tài khoản ngẫu nhiên theo timestamp `test_user_${Date.now()}` và dọn dẹp an toàn qua soft-delete trong `finally`.
     - T1, T2, T3, T4, T5: Đồng bộ toàn bộ tài liệu nguồn sự thật (`Event-Notification-to-ClientApp.md`, `IP-Device-ClientApp.md`, `04-user-management-and-lifecycle.md`, `4_TRU_COT.md`, `SYNC_DOCUMENTATION.md`); điền đầy đủ bảng ma trận phản hồi tại Mục 10 của `VIEC_BACKEND_CON_LAI.md`.
- **Kiểm định Chất Lượng Toàn Diện:**
  - Full test suite: **510/510 tests PASS 100% (79 test suites)**.
  - DB Verify Indexes: **100% Partial Unique Indexes & Triggers an toàn tuyệt đối**.


### 4.29. Hoàn Tất 6 Việc Mức Cao Từ Client-App & Quản Lý Phân Quyền Gia Đình 4 Trụ Cột (2026-10-31)
- **Phê duyệt bởi PO:** Phê duyệt toàn diện kế hoạch xử lý 6 việc mức cao từ Client-app (58.1, 58.5, 57.1, 57.2, 57.3, 57.4) và yêu cầu bổ sung phân quyền tính năng gia đình tại Admin-web theo 4 Trụ cột (`ke_hoach_chi_tiet_6_viec_cao_va_phan_quyen_gia_dinh.md`).
- **Nội dung thực thi chi tiết:**
  1. *Phân quyền Gia đình 4 Trụ cột trên Admin-web & Supabase Cloud:*
     - Migration 44 (`44_expand_household_4_pillars_permissions.sql`): Khởi tạo 4 quyền chuẩn: `household` (TOGGLE), `household_join` (TOGGLE), `household_members` (LIMIT: 6), `household_wallets` (LIMIT: 10).
     - Backend API: Gắn middleware `requireFeature('household')` cho tạo nhà, `requireFeature('household_join')` cho gia nhập nhà. Fallback đầy đủ trong `permission.repository.js`.
     - Admin-web: Cập nhật Ma trận phân quyền `PermissionManagementPage.jsx`, hỗ trợ nhóm `Gia đình` (Family), đa ngôn ngữ Việt - Anh, cấu hình tối ưu chunk bundle `vite.config.js`.
  2. *Giải quyết 6 Việc Mức Cao từ Client-app:*
     - **58.1 & 58.2:** Sync Engine bắt cả `create` lẫn upsert `!existingRecord`. Chặn triệt để Member tạo/sửa transaction transfer giữa 2 ví chung (`HOUSEHOLD_ROLE_FORBIDDEN`). Áp dụng giới hạn ví chung `HOUSEHOLD_WALLET_LIMIT`.
     - **57.4:** Sync Engine chấp nhận record gia đình khi `idaccount` trong payload là người tạo gốc (`existingRecord.idaccount`), bỏ qua check lệch token sở hữu cá nhân và ủy quyền toàn bộ cho `enforceHouseholdPermission`.
     - **57.1:** Chuẩn hóa 5 endpoint (`createHousehold`, `getMyHousehold`, `joinByCode`, `transferOwner`, `acceptEmailInvite`) về chuẩn Single State Shape `{ household: {...}, myRole, members, formerMembers }` (bảo vệ Data_Security: ẩn email nhạy cảm của người khác trong danh sách members).
     - **57.2:** Thêm helper `getCallerEmail` tra cứu email thực từ Postgres do JWT không chứa claim email. Chặn đứng việc xem trước/tham gia mã mời gửi đích danh email khác (`HOUSEHOLD_INVITE_WRONG_ACCOUNT`). Cập nhật `getMyInvitations`, `acceptEmailInvite`, `declineEmailInvite`.
     - **57.3:** Kết nối `emailService.sendMail` (Brevo API REST / Nodemailer SMTP) trong `sendInviteEmailAsync` gửi email mời thật không gây nghẽn client (non-blocking).
     - **58.5:** AIOps Sentinel Auto-Unlock sau 15 phút. Gắn tiền tố `[AIOPS_AUTO_QUARANTINE]`, cơ chế quét định kỳ và lazy check tự động khôi phục `Active` trong CSDL PostgreSQL, đồng thời bảo vệ tuyệt đối không mở khóa các tài khoản do Admin khóa thủ công.
     - **58.4, 55.A3, 58.6:** Tối ưu phát socket sau sync, xử lý tài khoản Premium không có hạn chót và để lỗi DB văng tự nhiên.
- **Kiểm định Chất Lượng Toàn Diện:**
  - Full test suite: **516/516 tests PASS 100% (79 test suites)**.
  - Test 2 Tầng mới: `household_and_aiops_v2.test.js` — **6/6 tests PASS 100%**.
  - DB Verify Indexes: **100% Partial Unique Indexes & Triggers an toàn tuyệt đối**.
  - Admin-web build: **Vite build thành công trong 2.65s, sạch 100% cảnh báo**.


### 4.30. Hoàn Tất Toàn Bộ Các Nội Dung Chưa Làm Của Nhóm 1 (Gia Đình / Household) (2026-10-31)
- **Phê duyệt bởi PO:** Phê duyệt toàn diện kế hoạch xử lý dứt điểm các nội dung còn lại của Nhóm 1 (`ke_hoach_chi_tiet_xu_ly_nhom_1_gia_dinh.md`): bao gồm 57.6, 58.3, 57.7, 57.8.
- **Nội dung thực thi chi tiết:**
  1. *Task 57.6 — Giải tán gia đình & Xóa mềm toàn vẹn 5 bảng thực thể chung:*
     - Triển khai trong `householdRepository.dissolveHousehold` bọc toàn bộ trong single `prisma.$transaction`.
     - Cập nhật `household.status = 'Dissolved'`, `delete_at = now`.
     - Đặt `left_at = now` cho toàn bộ thành viên đang hoạt động trong `household_member`.
     - Thu hồi toàn bộ mã mời đang pending: `household_invite.revoked_at = now` (nơi `used_at = null, revoked_at = null, declined_at = null`).
     - Xóa mềm đồng loạt 5 bảng thực thể chung (`wallet`, `transaction`, `budget`, `goal`, `category`) bằng cách gán `delete_at = now, update_at = now` theo `idhousehold`, sinh tombstone chuẩn cho Sync Engine client.
  2. *Task 58.3 — Socket HOUSEHOLD_DISSOLVED phát tới tất cả thành viên qua phòng tài khoản:*
     - Trong `householdService.dissolveHousehold`, gọi `findActiveMembersByHousehold` để trích xuất danh sách `idaccount` của toàn bộ thành viên TRƯỚC KHI cập nhật `left_at`.
     - Truyền mảng `memberAccountIds` vào `extraRecipients` của `emitHouseholdChanged`, bảo đảm phát thông báo giải tán tới đúng từng phòng `account_<id>` của cả Owner và các Member.
  3. *Task 57.7 — Chuẩn hóa mã lỗi API theo docs/Family/01 mục 2.5:*
     - Cập nhật `previewInvite`, `joinByCode`, `declineEmailInvite` ném đúng chuẩn mã lỗi RESTful:
       + 410 `HOUSEHOLD_INVITE_EXPIRED`: Mã mời đã quá hạn 48 giờ.
       + 409 `HOUSEHOLD_INVITE_DECLINED`: Mã mời đã bị từ chối trước đó.
       + 409 `HOUSEHOLD_INVITE_USED`: Mã mời đã được sử dụng trước đó.
       + 404 `HOUSEHOLD_INVITE_INVALID`: Mã mời không tồn tại hoặc đã bị thu hồi.
  4. *Task 57.8 — Xử lý triệt để 4 ca biên & phòng thủ an ninh:*
     - **#1:** Trong `createEmailInvite`, đảo thứ tự kiểm tra `alreadyMember` lên trước kiểm tra trần quota `HOUSEHOLD_FULL`. Nếu đã là thành viên thì trả HTTP 202 ngay mà không chiếm quota hoặc quăng lỗi 409.
     - **#3:** Phòng chống Race-condition trong `joinByCode` bằng cơ chế Atomic Update: dùng `tx.household_invite.updateMany({ where: { code, used_at: null, revoked_at: null, declined_at: null } })`. Nếu 2 request đồng thời, chỉ 1 request có `count === 1`, request còn lại có `count === 0` bị rollback và ném 409 `HOUSEHOLD_INVITE_USED`.
     - **#4:** Tích hợp middleware `householdInviteLimiter` (30 requests / 15 phút) vào các endpoint nhạy cảm `GET /api/households/invites/:code` và `POST /api/households/join` trong `households.routes.js`.
     - **#7:** Bổ sung ràng buộc độ dài email <= 100 ký tự tại controller và service (`INVALID_EMAIL`, HTTP 400), chống lỗi tràn cột CSDL hoặc nuốt lỗi 500.
- **Kiểm định Chất Lượng Toàn Diện:**
  - Test 2 Tầng mới: `household_group1_completion.test.js` — **7/7 tests PASS 100%**.
  - Full test suite Backend: **523/523 tests PASS 100% (79 test suites)**.
  - DB Verify Indexes & Triggers: **100% Partial Unique Indexes & Triggers an toàn tuyệt đối**.


### 4.31. Hoàn Tất Toàn Bộ Các Nội Dung Của Nhóm 2 (AIOps Sentinel & Trạng Thái Tài Khoản) (2026-10-31)
- **Phê duyệt bởi PO:** Phê duyệt toàn diện kế hoạch xử lý Nhóm 2 (`ke_hoach_chi_tiet_nhom_2_aiops_account_status.md`): bao gồm 58.5, 58.6 vế AIOps và Đơn 43 (A1).
- **Nội dung thực thi chi tiết:**
  1. *Task 58.6 #1 — Khắc phục phát force_logout khi updateMany khớp 0 hàng:*
     - Trong `_syncAccountStatusToDatabase` (`aiops.quarantine.js`), kiểm tra chặt chẽ `updateResult.count > 0` trước khi gọi `emitForceLogout` và `invalidateAccountCache`.
     - Bảo vệ toàn diện tài khoản ở trạng thái `PendingDelete`: khi AIOps kích hoạt cách ly, điều kiện `{ status: { not: 'PendingDelete' } }` khiến `updateMany` trả về `count = 0`, hệ thống tuyệt đối không đổi trạng thái CSDL và không phát socket `force_logout` gây kick văng người dùng vô cớ.
  2. *Task 58.6 #2 — Phân biệt chính xác giữa username toàn chữ số và idaccount:*
     - Loại bỏ việc suy đoán `isNum` gán nhầm sang `targetId` trong `force_logout`.
     - Phân tách tường minh: khi truyền `idaccount` (number), tìm theo `{ idaccount }`; khi truyền `username` (string), truy vấn CSDL tìm đúng tài khoản mang username đó để trích xuất `idaccount` chính xác.
     - Loại bỏ hoàn toàn nguy cơ User A có username toàn chữ số (ví dụ `"123456"`) làm khóa nhầm hoặc kick nhầm User B có `idaccount = 123456`.
  3. *Đơn 43 A1 — Dọn dẹp khối updateMany trùng lặp trong Controller:*
     - Loại bỏ khối `prisma.account.updateMany` độc lập tại `unblockAccount` (`aiops.controller.js`), giao quyền quản lý cập nhật CSDL tập trung cho `_syncAccountStatusToDatabase` trong service, ngăn ngừa nguy cơ ghi đè trạng thái `PendingDelete`.
  4. *Task 58.5 — Bảo toàn 3 lối tự động mở khóa 15 phút:*
     - Quét định kỳ RAM/DB, lazy auto-unlock khi request và danh sách cách ly đều sử dụng tiền tố chuẩn `[AIOPS_AUTO_QUARANTINE]` và bảo vệ an toàn tài khoản do Admin khóa thủ công.
- **Kiểm định Chất Lượng Toàn Diện:**
  - Test 2 Tầng mới: `aiops_group2_completion.test.js` — **6/6 tests PASS 100%**.
  - Full test suite Backend: **529/529 tests PASS 100% (79 test suites)**.
  - DB Verify Indexes & Triggers: **100% Partial Unique Indexes & Triggers an toàn tuyệt đối**.


### 4.32. Hoàn Tất Toàn Bộ Các Nội Dung Của Nhóm 3 (Rà Soát Chuyên Sâu PayOS & Idempotency — Đơn 44) (2026-10-31)
- **Phê duyệt bởi PO:** Phê duyệt toàn diện kế hoạch kiểm thử và rà soát chuyên sâu PayOS (`ke_hoach_chi_tiet_nhom_3_payos_don_44.md`): bao gồm audit cơ chế xử lý chuyển khoản lần 2, idempotency, ma trận trạng thái tài chính 6.1 / 6.2a / 6.2b, và JIT Sync.
- **Nội dung thực thi & Rà soát chi tiết:**
  1. *Cơ chế Chuyển khoản lần 2 (Đúng nội dung/mã nhận diện cũ) & Idempotency:*
     - Khảo sát chính sách PayOS: VietQR động nhận tiền từ hệ thống liên ngân hàng NAPAS không thể từ chối ở tầng mạng lưới ngân hàng; nếu người dùng chuyển lần 2 với cùng mã VietQR/nội dung, PayOS tự động ghi nhận và phát Webhook mới với mã tham chiếu giao dịch (`reference`) mới.
     - Xử lý Backend:
       + Kiểm tra trạng thái đơn: Nếu đơn đã ở trạng thái `PAID`, `payment.service.js` ghi nhận giao dịch mới vào bảng `payment_transaction` phục vụ đối soát/hoàn tiền kế toán và phản hồi HTTP 200 mà TUYỆT ĐỐI KHÔNG kích hoạt/cộng dồn Premium hai lần.
       + Idempotency tầng CSDL: Bổ sung ràng buộc Partial Unique Index `uq_payment_transaction_payos_id` trên cột `payos_transaction_id` (WHERE `payos_transaction_id IS NOT NULL`). Khi Webhook trùng lặp được phát lại, Prisma bắt mã lỗi `P2002` / PostgreSQL `23505` và trả HTTP 200 an toàn mà không sinh trùng lặp giao dịch.
  2. *Thẩm định Ma trận Trạng thái Tài chính 2 Tầng (Flow 6.1, 6.2a, 6.2b):*
     - **Flow 6.1 (Khớp đúng tiền 49k):** Chuyển trạng thái đơn sang `PAID`, cộng dồn thời hạn 30 ngày (nếu đã có hạn dùng tương lai thì dồn từ mốc tương lai; nếu chưa có thì tính từ thời điểm thanh toán), xóa `qr_url` / `checkout_url`, đồng bộ trạng thái `Active` cho hộ gia đình nếu là chủ hộ, phát socket `account.upgraded` tới tài khoản.
     - **Flow 6.2a (Chuyển thừa tiền > 49k):** Đơn chuyển sang `WAITING_CONFIRMATION`, giữ nguyên gói Basic, phát socket cảnh báo người dùng xác nhận (`confirmUpgrade`).
     - **Flow 6.2b (Chuyển thiếu tiền < 49k):** Đơn chuyển sang `REFUND_PENDING`, lưu lý do hoàn tiền `refundReason = 'Số tiền thanh toán không hợp lệ'`, phát socket cảnh báo thiếu tiền kèm số tiền còn thiếu.
     - **Xác nhận `confirmUpgrade`:** Hỗ trợ `accept: true` (kích hoạt `PAID` và nâng cấp Premium) hoặc `accept: false` (chuyển sang `REFUND_PENDING` để hoàn tiền).
  3. *Trích xuất Mã Nhận diện VietQR Bất Bại:*
     - Khắc phục triệt để trường hợp ứng dụng ngân hàng tự động chèn tiền tố chuyển tiền (ví dụ `CSCYDEZ2N10 9X7K2A`): Regex bóc tách chính xác 6 ký tự nhận diện cuối cùng để tra cứu đơn hàng dự phòng khi `orderCode` không khớp.
  4. *Đơn hàng Thử nghiệm (`is_template = true`):*
     - Đơn mẫu của Admin khi nhận Webhook đối soát được xác nhận `PAID` trên CSDL nhưng TUYỆT ĐỐI KHÔNG kích hoạt hay gia hạn gói cước Premium cho tài khoản Admin.
  5. *Cơ chế JIT Sync (Just-in-Time Sync) & Vá Lỗi BigInt Logger:*
     - Khi người dùng gọi `GET /api/payment/order-status/:orderCode`, nếu đơn vẫn ở trạng thái `PENDING` (do Webhook từ cổng thanh toán bị trễ hoặc rớt mạng), hệ thống chủ động gọi PayOS REST API kiểm tra và kích hoạt bù trừ tức thì.
     - Vá lỗi `TypeError: Do not know how to serialize a BigInt` bằng cách ép kiểu `Number(order.order_code)` trước khi truyền vào metadata Winston JSON logger.
  6. *Hàng Rào Bảo Vệ CSDL (DB Guard):*
     - Bổ sung định nghĩa `uq_payment_transaction_payos_id` vào `requiredIndexes` trong `src/Backend/scripts/verify-db-indexes.js`.
     - Chạy script kiểm tra thực tế: 100% partial indexes và triggers trên Supabase Cloud được xác nhận an toàn.
- **Kiểm định Chất Lượng Toàn Diện:**
  - Test 2 Tầng mới: `src/Backend/tests/unit/payos_group3_comprehensive_audit.test.js` — **10/10 tests PASS 100%**.
  - Full test suite Backend: **539/539 tests PASS 100% (79 test suites)**.
  - DB Verify Indexes & Triggers: **100% Partial Unique Indexes & Triggers an toàn tuyệt đối**.



### 4.33. Hoàn Tất Toàn Bộ Các Nội Dung Của Nhóm 4 (Mã Hoá Dữ Liệu & Giải Mã Hỏng — Đơn 52) (2026-10-31)
- **Phê duyệt bởi PO:** Phê duyệt toàn diện kế hoạch xử lý Nhóm 4 (`ke_hoach_chi_tiet_nhom_4_ma_hoa_du_lieu_don_52.md`): bao gồm 52.1, 52.3, 52.4, 52.5, vá đường đi vòng `isEncrypted`, script di trú re-encryption và công cụ thẩm tra `db:verify-encryption`.
- **Nội dung thực thi & Rà soát chi tiết:**
  1. *Task 52.1 — Bổ sung Context (Bảng + Khóa chính) cho 100% các vị trí gọi `decrypt`:*
     - `src/Backend/modules/sync/sync.repository.js`: Cập nhật `restoreSafeNote(note, context, isDeleted)` nhận `context` `{ table, id }`. Truyền context đầy đủ tại `getTransactionsByAccount` (`{ table: 'transaction', id: item.idtran }`), `getBudgetsByAccount` (`{ table: 'budget', id: item.idbudget }`), `getBillsByAccount` (`{ table: 'bill', id: item.idbill }`), `getGoalsByAccount` (`{ table: 'goal', id: item.idgoal }`).
     - `src/Backend/modules/auth/auth.repository.js`: `formatUser` truyền `{ table: 'user', id: user.iduser || user.idaccount, field: 'phone'/'address' }`.
     - `src/Backend/modules/auth/auth.service.js`: `register`, `login`, `verifyOtp`, `getProfile`, `updateProfile` truyền context rõ ràng tới `decrypt`.
     - `src/Backend/modules/bank/bank.repository.js`: `getUnapprovedTransactions` truyền `{ table: 'transaction', id: tx.idtran || tx.id }`.
     - `src/Backend/utils/masking.util.js`: `maskPhone`, `maskAccountNumber`, `maskAddress` chuyển tiếp `context` vào `decrypt`.
  2. *Phòng vệ Sync Pull với hàng đã xóa mềm (Graceful Tombstone):*
     - Trong `restoreSafeNote`: Nếu bản ghi đã soft-deleted (`isDeleted = true`) gặp lỗi giải mã, hệ thống ghi log warning chứa `{ table, recordId, error }` nhưng trả về chuỗi rỗng `''` thay vì quăng lỗi HTTP 500 làm tê liệt cả batch pull của người dùng. Đối với bản ghi active (`isDeleted = false`), tiếp tục ném `DECRYPT_FAILED` chuẩn theo hợp đồng để bảo vệ dữ liệu.
  3. *Task 52.3 - 52.5 — Di Trú và Mã Hóa Lại Dữ Liệu Dev Cũ (Re-encryption Migration):*
     - Viết và chạy script `src/Backend/scripts/migrate_reencrypt_legacy_dev_data.js`: Quét sạch 19 hàng `transaction.note` và 3 hàng `user.phone` được mã hóa bằng khóa dev mặc định cũ (`0123456789abcdef...`), giải mã bản rõ và mã hóa lại bằng khóa `.env` chính thức (`encrypt(...)`).
     - Kết quả: 100% bản ghi mã hóa trên Supabase Cloud (25 transactions, 3 users) đều giải mã thành công bằng khóa `.env`. Tỷ lệ bản ghi hỏng đạt **0%**.
  4. *Task THẤP — Loại bỏ hoàn toàn đường đi vòng `isEncrypted ? x : encrypt(x)`:*
     - Cập nhật `auth.repository.js:94-95` và `admin.repository.js:482-483`: Gọi trực tiếp `encrypt(...)`. Nếu người dùng hoặc kẻ tấn công cố tình nhập chuỗi giả mạo `enc:1:2:3`, hệ thống sẽ mã hóa thành bản mã AES-256-GCM hợp lệ thay vì lưu thô gây crash 500 tại `/auth/profile`.
  5. *Tự động nạp `.env` an toàn trong `crypto.util.js`:*
     - Bổ sung cơ chế auto-load `.env` nếu `process.env.DATA_ENCRYPTION_KEY` chưa có tại thời điểm load module, triệt tiêu hoàn toàn race-condition khi chạy test suite độc lập hoặc qua npm runner.
  6. *Công cụ Thẩm định Định kỳ `npm run db:verify-encryption`:*
     - Tạo script `src/Backend/scripts/verify_encryption_health.js` và tích hợp vào `package.json`.
     - Quét toàn bộ CSDL (`transaction`, `user`, `bank_account`, `bill`, `budget`, `goal`), tự động cảnh báo đỏ nếu phát hiện bản ghi hỏng giải mã.
- **Kiểm định Chất Lượng Toàn Diện:**
  - Script thẩm tra CSDL: `npm run db:verify-encryption` — **28/28 trường mã hóa hợp lệ 100%, 0 lỗi**.
  - Test 2 Tầng mới: `src/Backend/tests/unit/data_encryption_group4_audit.test.js` — **9/9 tests PASS 100%**.
  - DB Verify Indexes & Triggers: `npm run db:verify-indexes` — **100% Partial Indexes & Triggers an toàn**.
  - Full test suite Backend: **548/548 tests PASS 100% (79 test suites), 0 lỗi hồi quy (Zero Regressions)**.

### 4.34. Khắc Phục Lỗi Real-Time Socket Quay Vòng & Tự Động Đo Lường Thông Số Máy Chủ Theo Phần Cứng/Container (2026-10-31)
- **Phản hồi từ PO:** PO phát hiện khi truy cập Admin-web lần đầu, badge Real-time luôn quay vòng vòng ở trạng thái "Đang kết nối...", đồng thời thông số CPU máy chủ (chuẩn 0.15 vCPU trên Render Free Container) lại hiển thị thành 8 cores và CPU % báo đỏ 99%. Yêu cầu hệ thống phải **tự động đọc thông số phần cứng từ máy chủ/container qua mã nguồn** (Linux cgroups v1/v2, OS quota, process usage) mà không bắt admin phải can thiệp cấu hình thủ công hay hardcode danh sách gói cước mạng.
- **Nguyên nhân cốt lõi (Root Cause):**
  1. *Lỗi CPU Cores & RAM Quota:*
     - Tại `src/Backend/modules/admin/admin.service.js:761`, hàm `getSystemHealth()` đã gán cứng `cpu: { cores: cpus.length, percent: cpuPercent }` từ `os.cpus().length` (trả về 8 cores của máy chủ vật lý Render) thay vì đọc `hwMetrics.cpu.cores`. Đồng thời hoàn toàn bỏ sót trường `environment` trong đối tượng trả về.
     - Phía `ServerHealthPanel.jsx`: Do thiếu `health.environment`, cờ `isCloud = env?.mode === 'cloud'` bị `false`, dẫn tới việc hiển thị `(8 cores)` và `(512 MB Host)` thay vì `(0.15 vCPU)` và `(512 MB Quota)`.
  2. *Lỗi CPU 99% Load:*
     - Trong môi trường container chia sẻ (shared host), `os.cpus()` đọc `/proc/stat` đo lường tổng tải CPU của toàn bộ máy chủ vật lý chứa hàng chục container khác. `SystemHardwareMonitor` do đó phản ánh 99% tải của host thay vì mức tải thực của tiến trình container.
  3. *Lỗi Real-Time Socket Quay Vòng:*
     - Tại `src/Admin-web/src/store/socket.context.jsx:31`, toán tử Nullish Coalescing `false ?? true` trả về `false` (vì `false` không phải `null/undefined`). Khi `AuthProvider` khởi tạo, `isAuthenticated` là `false` khiến socket bị ngắt và tái tạo khi `authApi.getMe()` hoàn tất.
     - Cấu hình `transports: ['websocket', 'polling']` thử nghiệm WebSocket trước khiến kết nối bị treo trên Render/Cloudflare proxy.
     - Tại `RealtimeStatusBadge.jsx`, trạng thái khởi tạo khi chưa có socket trả về `'connecting'` thay vì `'disconnected'`, kèm việc thiếu timeout guard khiến spinner quay vô tận.
- **Giải Pháp Thực Thi & Chuẩn Hóa:**
  1. *Auto-detection Tài Nguyên Máy Chủ Động (`runtime-environment.js`):*
     - Hỗ trợ đầy đủ cgroups v2 (`cpu.max`, `cpu.weight`, `memory.max`, nested cgroup paths từ `/proc/self/cgroup`) và cgroups v1 (`cpu.cfs_quota_us`, `cpu.cfs_period_us`, `cpu.shares`, `memory.limit_in_bytes`).
     - Tự động tính toán số core phân số chính xác (ví dụ: `15000 / 100000 = 0.15` vCPU hoặc `154 / 1024 = 0.15` vCPU) và dung lượng RAM quota (512 MB) từ nhân Linux mà không phụ thuộc gói cước tĩnh.
     - Tự động nhận diện Container khi có file container hoặc giới hạn cgroup hoạt động.
  2. *Đo Lường CPU % Theo Tiến Trình Container (`system-hardware-monitor.js`):*
     - Khi chạy trong container, sử dụng `process.cpuUsage()` so với ngân sách CPU quota được cấp (`elapsedMs * 1000 * cores`) để đo lường mức tải CPU chuẩn xác của ứng dụng (trả về giá trị thực tế 5-10% thay vì 99% của host).
  3. *Bổ Sung `environment` & Cập Nhật `admin.service.js`:*
     - `getSystemHealth()` trả về đầy đủ `environment: { mode, provider, isContainer, source }` và `cpu: { cores: cpuCores, percent: cpuPercent }`.
  4. *Ổn Định Kết Nối Socket Admin-web (`socket.context.jsx` & `RealtimeStatusBadge.jsx`):*
     - Sửa biểu thức logic `isAuthenticated = Boolean(authContext?.isAuthenticated || tokenInStorage)`.
     - Sử dụng `transports: ['polling', 'websocket']` theo chuẩn Socket.IO: bắt tay HTTP polling siêu tốc (<50ms) rồi tự động nâng cấp mượt mà lên WebSocket.
     - Chống tái tạo socket lặp lại khi token không thay đổi (`socketRef.current.auth?.token === token`).
     - Bổ sung Timeout Guard 8s tại `RealtimeStatusBadge.jsx`: tự động chuyển sang `disconnected` nếu quá 8 giây chưa hoàn tất kết nối, chấm dứt hoàn toàn tình trạng quay vô tận.
- **Kiểm Định Chất Lượng Toàn Diện:**
  - Backend Unit Tests: **493/493 tests PASS 100% (50 test suites)**, bao gồm `admin.health.test.js` và `runtime.environment.test.js`.
  - Admin-web Vitest: **41/41 test files PASS 100% (360+ tests)**, bao gồm `socket.context.test.jsx` và `server-health-environment.test.jsx`.
  - Admin-web Build: `vite build` biên dịch production thành công trong 2.97s, 0 cảnh báo.
  - Zero Regressions trên toàn bộ hệ thống.

### 4.35. Khắc Phục Lỗ Hổng Thanh Toán PayOS, Bảo Vệ Dữ Liệu Socket OCR & Đạt Chuẩn Nghiệm Thu PR #174/#175 (2026-11-01)
- **Bối cảnh & Chỉ đạo:** Tiếp nhận kết quả bàn giao từ đợt pull PR #174 và PR #175, Lead PO và Lead Kỹ thuật đã rà soát 12 công việc tồn đọng tại `docs/superpowers/backend/CAN-LAM/VIEC_BACKEND_CON_LAI.md`. Kế hoạch khắc phục đã được PO Cấp cao chính thức ký duyệt.
- **Các Hạng Mục Khắc Phục Trọng Tâm:**
  1. *Vá Lỗi Sập Webhook PayOS (Mã 60.4 & T6):*
     - Tại `payment.repository.js`, đưa `const logger = require('../../core/logger');` lên đầu tệp, xóa bỏ require cục bộ ở cuối tệp. Chấm dứt hoàn toàn lỗi `ReferenceError: logger is not defined` khi nhiều webhook PayOS gửi về đồng thời.
     - Chuẩn hóa ghi giao dịch qua `prisma.payment_transaction.createMany({ skipDuplicates: true })`.
  2. *Bảo Vệ Dữ Liệu Tài Chính Socket OCR (Mã T1):*
     - Bổ sung hàm `maskAccountFields` tại `masking.util.js`. Che mờ số tài khoản ngân hàng trong payload sự kiện socket `ocr.completed` (chỉ giữ lại 4 số cuối), tuân thủ Nghị định 13/2023/NĐ-CP và `Data_Security.md`.
     - Cập nhật tài liệu `Event-Notification-to-ClientApp.md` khớp 100% với hành vi ứng dụng thực tế.
  3. *Chuẩn Hóa Phân Quyền 4 Trụ Cột & Khôi Phục Endpoint (Mã T3):*
     - Cập nhật `4_TRU_COT.md` phản ánh đúng năng lực thi hành thực tế của Client-app; phục hồi route `/export-report`.
  4. *Kiểm Thử Biên Tài Khoản Premium Không Thời Hạn (Mã 55.A3):*
     - Bổ sung suite test `premium_effective.test.js`, bảo đảm tài khoản Premium có `premium_expires_at = null` được xử lý an toàn như Basic.
  5. *Rào Chắn DB Guard & Giữ Sạch Cây Mã Nguồn (Mã 60.1 & 60.2):*
     - Thêm regex `/supabase\.(com|co)/i` vào các script test trong thư mục `Test/`, ngăn ngừa hoàn toàn nguy cơ vô tình kết nối đến Supabase Cloud.
     - Chuyển file kết quả của `verify_household_contract.js` sang thư mục tạm `os.tmpdir()`.
  6. *Chuẩn Hóa Mock Test Gia Đình (Mã 60.3):*
     - Sửa mock `findActiveMemberByAccount = async () => null` trong `tests/unit/household_and_aiops_v2.test.js` ca 2, cô lập test khỏi dữ liệu cũ.
- **Kiểm Định Chất Lượng Toàn Diện:**
  - Kịch bản nghiệm thu PR #174: `chay_kiem_pr174.js` đạt **24/24 ca PASS 100%** (nâng từ 10/24 ca).
  - Kịch bản hợp đồng Gia đình: `verify:household` đạt **50/50 ca PASS 100%**.
  - Backend Unit Tests: **496/496 tests PASS 100% (50 test suites)**.
  - Admin-web Vitest: **383/383 tests PASS 100% (52 test files)**.
  - Thẩm tra mã hóa CSDL: `npm run db:verify-encryption` đạt **28/28 trường mã hóa an toàn 100% (0 lỗi)**, vân tay khóa dev `98e9e026`.
  - Zero Regressions trên toàn bộ hệ thống.
