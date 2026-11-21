# FlowMoney — Tài liệu dự án (Project Context)

> **Mục đích**: Tài liệu này giúp AI assistant (Claude, v.v.) hiểu toàn bộ dự án, kiến trúc, trạng thái hiện tại và các vấn đề đã xử lý. Đọc kỹ trước khi bắt đầu làm việc.

---

## 1. Tổng quan dự án

| Thông tin | Giá trị |
|-----------|---------|
| **Tên dự án** | FlowMoney (Quản lý tài chính cá nhân) |
| **Loại** | Đồ án tốt nghiệp (KLTN) |
| **Repo path** | `d:\test_kltn\ManagementFinance` |
| **Tên app** | FlowMoney |
| **Tên backend API** | WealthCommand API |

### Mô tả
Ứng dụng quản lý tài chính cá nhân với:
- Theo dõi thu/chi, ngân sách, hóa đơn, mục tiêu tiết kiệm
- Đồng bộ dữ liệu giữa client (SQLite local) ↔ backend (PostgreSQL)
- Hỗ trợ offline-first: dùng được khi không có mạng, sync khi online
- Tích hợp AI chat
- ⚠️ **Kết nối ngân hàng đã BỎ khỏi sản phẩm ngày 2026-09-18** (quyết định của nhóm). Backend vẫn còn module `bank/` cùng tích hợp SePay (thay Casso từ 2026-09-07) và CSDL vẫn còn các cột `Id_casso_account`/`Id_bank_casso`, nhưng **client đã gỡ toàn bộ phần của mình** — xem khối "🏦 Gỡ phần client của liên kết ngân hàng" ở mục 14

---

## 2. Cấu trúc thư mục

```
ManagementFinance/
├── src/
│   ├── Backend/          ← Node.js + Express + Prisma + PostgreSQL + Redis (WealthCommand API)
│   ├── Admin-web/        ← React + Vite + Tailwind CSS (Admin Operations & Command Center)
│   └── Client-app/       ← Flutter (Web/Mobile, Dart, SQLite Drift, Offline-First)
├── docs/
│   ├── Admin-web/        ← 13 tài liệu đặc tả chức năng trung tâm điều hành Admin-web
│   ├── Payment/          ← Đặc tả thanh toán PayOS, VietQR, JIT Sync và đối soát sai lệch tiền
│   ├── Rule_Project/     ← Nguồn sự thật CSDL, Data Security, DB Guard, 2-Tier Testing
│   ├── Notification/     ← Tài liệu Hub điều phối thông báo đa kênh & Realtime Socket.IO
│   ├── AI/               ← Tài liệu kiến trúc AI (Edge SLM On-device & Cloud RAG Copilot)
│   ├── Bank/             ← Tài liệu tích hợp SePay/Casso — chỉ còn là lịch sử: nhóm bỏ liên kết ngân hàng 2026-09-18, client đã gỡ phần của mình
│   ├── Deploy/           ← Quy trình triển khai Cloud, phân luồng Fast-Lane và SLA
│   ├── bill/             ← Tài liệu chi tiết module Hóa đơn
│   └── progress/         ← Báo cáo tiến độ hoàn thiện thực tế của Backend và Client-app
└── Project.md            ← Tài liệu nguồn sự thật tổng thể của dự án
```

---

## 3. Tech Stack

### Backend (`src/Backend/`)
| Thành phần | Công nghệ |
|-----------|-----------|
| Runtime | Node.js |
| Framework | Express.js |
| ORM | Prisma (v6.x) |
| Database | PostgreSQL (`PersonFinance` DB) |
| Auth | JWT (access token + refresh token) |
| Rate limiting | express-rate-limit |
| Logging | morgan + custom logger |
| Deploy | localhost:3000 (dev) |

**Khởi động Backend:**
```bash
cd src/Backend
npm run dev   # nodemon, hot-reload
```

**Prisma:**
```bash
npx prisma studio          # GUI xem DB (port 5555)
npx prisma migrate status  # kiểm tra migration
npx prisma generate        # tái sinh Prisma Client
# ⚠️ KHÔNG `npx prisma migrate dev` / `prisma db push`: `src/Backend/scripts/db-guard.js` chặn (xoá & tạo lại index).
# Đổi lược đồ = tệp `src/Backend/database/N_*.sql` áp tay theo `docs/Rule_Project/Rule_project.md` §3.2
# (client không áp — quy tắc 1 `CLAUDE.md`). Đính chính 2026-11-16 theo đơn client-app mục 15.
```

### Client App (`src/Client-app/`)
| Thành phần | Công nghệ |
|-----------|-----------|
| Framework | Flutter (Dart) |
| State management | BLoC + Cubit (flutter_bloc) |
| Local DB | Drift (SQLite, code-gen) |
| HTTP | Dio |
| DI | get_it |
| Navigation | go_router |
| Auth storage | flutter_secure_storage |

**Khởi động Client:**
```bash
cd src/Client-app
flutter run -d chrome --web-port 9090   # web
flutter run -d <device>                  # mobile
```

**Drift (SQLite code-gen):**
```bash
dart run build_runner build --delete-conflicting-outputs
# Hoặc watch:
dart run build_runner watch --delete-conflicting-outputs
```

---

## 4. Database Schema (PostgreSQL)

> Schema chuẩn xem tại: `docs/Rule_Project/New_Database.md`
> Prisma schema: `src/Backend/prisma/schema.prisma`

### Bảng chính

| Bảng | Mô tả | PK type |
|------|-------|---------|
| `role` | Vai trò (Admin/User) | INT autoincrement |
| `account` | Tài khoản đăng nhập | INT autoincrement |
| `user` | Thông tin cá nhân | INT autoincrement |
| `category` | Danh mục thu/chi | String UUID (VarChar 36) |
| `wallet` | Ví tiền | String UUID |
| `transaction` | Giao dịch | String UUID |
| `budget` | Ngân sách | String UUID |
| `bill` | Hóa đơn định kỳ | String UUID |
| `goal` | Mục tiêu tiết kiệm | String UUID |
| `bank_account` | Tài khoản ngân hàng (SePay — cột vẫn tên `Id_casso_account`) | String UUID |
| `refreshtoken` | JWT refresh tokens | INT autoincrement |
| `otp_code` | Mã OTP | INT autoincrement |
| `auditlog` | Nhật ký request | INT autoincrement |

### FK quan trọng
- `transaction.Idcategory` → `category.Idcategory` (NULLABLE, `fk_transaction_category`)
- `transaction.Idwallet` → `wallet.Idwallet` (NOT NULL, CASCADE)
- `category.Create_by` → `account.Idaccount` (NOT NULL)
  - Default categories: `Create_by = 1` (admin account)
  - User categories: `Create_by = idaccount` của user
- `budget.Idcategory` → `category.Idcategory` (NULLABLE, ON DELETE SET NULL)
- `bill.Idcategory` → `category.Idcategory` (NOT NULL, RESTRICT)

### Category: 2 loại
1. **Default/Admin categories** (`is_default = true`, `create_by = 1`): Danh mục hệ thống do admin tạo (Ăn uống, Di chuyển, v.v.)
   - **Backend PostgreSQL**: `create_by = 1` (idaccount của tài khoản admin là **1**)
   - **Client SQLite**: lưu với `idaccount = 0` (quy ước nội bộ = "global, không thuộc user nào")
2. **User categories** (`is_default = false`, `create_by = idaccount`): Danh mục tự tạo của người dùng

### Quy tắc trùng tên danh mục

> **Lý do** buộc phải thay đổi, bằng chứng đo được và các phương án đã cân nhắc rồi loại bỏ: `docs/CATEGORY_RATIONALE.md`. Đọc file đó trước khi định "dọn dẹp" vùng này.

**Quy tắc nghiệp vụ (chốt 2026-09-03).** Trong phạm vi **một tài khoản**, tên danh mục là **duy nhất**:

| Yếu tố | Có nằm trong khoá không |
|---|---|
| Chủ sở hữu (`Create_by` / `idaccount`) | **có** — hai tài khoản khác nhau được trùng tên |
| Tên danh mục (đã chuẩn hoá) | **có** |
| `Classify` | **không** — một tài khoản không được có "Ăn uống" cả Thu lẫn Chi |
| Nhóm cha (`Idgroup` / `parentId`) | **không** — hai nhóm không phải hai không gian tên riêng |
| `Is_group` | **không** — nhóm và danh mục con dùng chung không gian tên |

Thêm hai điều:

- **Danh mục mặc định dùng chung không gian tên với danh mục người dùng.** Vì nó là hàng dùng chung, tên của nó chiếm chỗ với **mọi** tài khoản.
  - ⚠️ **Từ 2026-09-07 chúng không còn HIỂN THỊ nữa** (mỗi tài khoản có bản sao riêng), nhưng vẫn **chiếm chỗ tên**: `getNamesInUse` cố ý còn đếm chúng, và hai unique index của PostgreSQL vẫn tính chúng. Ẩn khỏi danh sách **không phải** là ra khỏi quy tắc trùng tên — nhầm hai điều này là cho người dùng tạo một danh mục mà đẩy lên sẽ hỏng.
- **Hàng đã xoá mềm không giữ chỗ.** Phép so tên đi qua **bốn bước, theo đúng thứ tự**: gộp Unicode về dạng NFC → chữ thường → cắt khoảng trắng hai đầu → gom khoảng trắng ở giữa. Định nghĩa **duy nhất** nằm ở `lib/core/category/category_name.dart` (`normalizeCategoryName`); mọi nơi so tên đều phải gọi hàm đó.
  - Bước NFC không phải tuỳ chọn: "Cà phê" gõ từ hai bàn phím khác nhau có thể ra hai chuỗi khác byte (6 và 8 ký tự) mà mắt thường không phân biệt được.
  - Vì sao chốt đủ bốn bước ngay: **nới lỏng về sau là miễn phí, siết chặt về sau thì phải dọn dữ liệu** — bỏ bớt một bước bây giờ nghĩa là mai kia thêm lại sẽ có sẵn dữ liệu vi phạm và `CREATE UNIQUE INDEX` phía PostgreSQL sẽ thất bại.

**Nơi thi hành — chỉ có client:**

`CategoryManagementRepositoryImpl._hasDuplicateName()` quét qua `CategoryDao.getNamesInUse(accountId)`. Cố ý **không** dùng `getCategoryRows`: hàm đó lọc sẵn theo `classify` và còn khử trùng lặp theo tên trước khi trả về, tức chính những hàng cần đối chiếu lại bị nó loại đi.

Phép kiểm tra **chỉ chạy khi tên thật sự đổi**. Bản client trước 2026-09-03 loại danh mục mặc định khỏi phép kiểm tra, nên máy người dùng có thể đang giữ một danh mục riêng trùng tên với danh mục mặc định; chặn tuyệt đối sẽ khiến họ không sửa nổi danh mục đó nữa, kể cả chỉ đổi icon.

> ✅ **CSDL nay thi hành ĐÚNG quy tắc này — từ 2026-09-07.** PostgreSQL giữ:
>
> ```sql
> UNIQUE (Create_by, lower(NFC(NameCategory)))  WHERE Is_default = FALSE AND Delete_at IS NULL
>                                               -- uq_category_owner_name
> UNIQUE (lower(NFC(NameCategory)))             WHERE Is_default = TRUE  AND Delete_at IS NULL
>                                               -- uq_category_default_name
> ```
>
> Khớp cả ba điểm từng lệch: bỏ `Classify` khỏi khoá, so tên đã chuẩn hoá NFC và
> không phân biệt hoa/thường, và **hàng đã xoá mềm không còn giữ chỗ tên**. Vế
> "chặt hơn" — xoá một danh mục rồi tạo lại cùng tên bị CSDL từ chối trong khi
> client cho qua — vì thế đã hết. Trigger kiểm chéo "người dùng không được trùng
> tên với mặc định" cũng đã DROP, đúng như mô hình bản sao cần.
>
> Đo thẳng trên `localhost:5432/PersonFinance` ngày 2026-09-07, không đọc tài liệu.
>
> ⚠️ **Lớp cầm máu phía client giữ nguyên, đừng gỡ.** `_classifyFailure` vẫn xếp
> vi phạm UNIQUE vào `permanent`: 23505 còn xảy ra được vì những lý do khác, và
> không có nó thì bản ghi hỏng quay lại bị đẩy ở mọi chu kỳ. Từ cùng ngày, phép
> phân loại đi theo `code` của backend (`UNIQUE_VIOLATION`,
> `CATEGORY_NAME_DUPLICATE`) chứ không dò chuỗi nữa.
>
> Hồ sơ của chặng cũ: `docs/superpowers/backend/DA-XONG/CATEGORY_NAME_UNIQUENESS.md`
> và **G16** trong `docs/CLIENT_APP_KNOWN_GAPS.md`.

---

## 5. Backend API Routes

Base URL: `http://localhost:3000/api`

| Route | Mô tả |
|-------|-------|
| `GET /health` | Health check |
| `POST /api/auth/register` | Đăng ký |
| `POST /api/auth/login` | Đăng nhập → access token + refresh token |
| `POST /api/auth/refresh` | Làm mới access token |
| `POST /api/auth/logout` | Đăng xuất |
| `POST /api/sync/push` | Client push dữ liệu lên backend |
| `GET /api/sync/pull` | Client pull dữ liệu từ backend |
| `GET /api/admin/*` | Các route admin |
| `POST /api/ai/*` | AI chat |
| `GET/POST /api/bank/*` | Tích hợp ngân hàng SePay (thay Casso từ 2026-09-07). ⚠️ **Client không gọi route nào trong nhóm này** — nhóm bỏ liên kết ngân hàng ngày 2026-09-18 |

### Sync API — quan trọng nhất

**POST `/api/sync/push`**
```json
{
  "clientId": "flutter-client-app",
  "pushedAt": "ISO timestamp",
  "operations": [
    {
      "localId": "uuid hoặc local-id",
      "entity": "category|wallet|transaction|budget|bill|goal",
      "operation": "create|update|delete",
      "payload": { ...fields }
    }
  ]
}
```

Response:
```json
{
  "results": [
    { "localId": "...", "status": "synced|failed|conflict", "reason": "..." }
  ]
}
```

**GET `/api/sync/pull?since=ISO_DATE&idaccount=N`**
- Trả về tất cả entities được cập nhật sau `since`
- Nếu không có `since` → full pull

---

## 6. Sync Engine (Client-side)

**File chính**: `src/Client-app/lib/core/sync/sync_engine.dart` (vòng đời, giãn cách, `_runSync` — mọi cam kết thứ tự) cùng ba lớp cộng tác do nó dựng (từ 2026-10-19, khối ♻️ mục 14): `thu_gom_day.dart` (`ThuGomThaoTacDay.collectPendingOps`), `gui_lo_dong_bo.dart` (`GuiLoDongBo`: `sendBatch`, `_permanentCodes`, phân loại lỗi), `ap_du_lieu_keo_ve.dart` (`ApDuLieuKeoVe`: `pullFromBackend`, mốc kéo về; sáu hàm dựng companion từng thực thể ở `anh_xa_keo_ve.dart` từ 2026-10-20, khối ✂️ mục 14)
**Phụ trợ**: `sync_models.dart`, `sync_checkpoint_store.dart`, `sync_payload_normalizer.dart`, hàm thuần `uuid_dong_bo.dart` · `moc_keo_ve.dart` · `bieu_tuong_danh_muc_mac_dinh.dart` · `gieo_tu_khoa.dart`

> Phần này đã được kiểm chứng lại bằng cách đọc mã nguồn ngày 2026-09-02. Việc còn dang dở: xem `docs/CLIENT_APP_KNOWN_GAPS.md`.

### Nguồn kích hoạt đồng bộ (4 nguồn)

| Nguồn | Nơi cài đặt |
|---|---|
| Ngay khi `start()` được gọi | `SyncEngine.start()` (`sync_engine.dart`) — `await syncNow()` |
| Mạng phục hồi | listener `onConnectivityChanged` trong `start()` |
| Định kỳ **15 phút** | `Timer.periodic` trong `start()`, hằng số `_periodicSyncMinutes = 15` |
| Sau mỗi lần ghi dữ liệu | `scheduleSync()` — debounce **2 giây**, được gọi từ **19 vị trí** trong tầng feature |

`start()` luôn huỷ listener/timer cũ trước khi cài mới nên gọi nhiều lần không nhân đôi trigger.
`start(idaccount:)` được gọi từ **2** nơi, đều trong `AuthBloc`: lúc khôi phục phiên và sau đăng nhập (từ 2026-10-10: `PhienDieuPhoiThat` là chủ sở hữu duy nhất). Chỗ thứ ba — `HomePage.build()` — **gỡ 2026-09-12**: nó chạy lại ở mỗi rebuild và mỗi lần xoá giãn cách lùi + thêm một chu kỳ đồng bộ; `test/core/sync/sync_engine_start_owner_test.dart` quét `lib/` để không ai gắn lại.

### Kiến trúc

```
SyncEngine._runSync()
├── Chốt vào: _disposed? / _currentIdaccount null hoặc <= 0 → BỎ QUA
│   (danh tính CHỈ đến từ phiên đăng nhập — không bao giờ suy ra từ SQLite)
├── Đang có chu kỳ chạy? → GHI NỢ (_noMotLanChay = true) rồi return
│   (không chạy chồng, nhưng KHÔNG nuốt yêu cầu — xem `finally` ở cuối)
├── Trong giãn cách sau các chu kỳ hỏng? → _scheduleBackoffRetry + return
├── PUSH
│   ├── ThuGomThaoTacDay.collectPendingOps(accountId)   [thu_gom_day.dart]
│   │   ├── 1.  Categories pending — getSyncableCategories() (loại isLocalOnly)
│   │   │       sắp NHÓM trước CON vì backend có FK fk_category_parent
│   │   ├── 2.  Wallets pending
│   │   ├── 1b. Categories được pending transaction tham chiếu (lazy push)
│   │   ├── 3.  Transactions (resolveCategoryId trước → defer nếu null)
│   │   └── 4-6. Budgets → Bills → Goals
│   └── GuiLoDongBo.sendBatch(ops) → SyncResult   [gui_lo_dong_bo.dart]
│       ├── SyncPayloadNormalizer chuẩn hoá tên trường
│       └── Phân loại từng thất bại: transient | permanent | sessionInvalid
├── Nếu có sessionInvalid → phát sessionInvalidStream, DỪNG (không pull, không retry)
├── PULL  (ApDuLieuKeoVe.pullFromBackend [ap_du_lieu_keo_ve.dart]; since = mốc đã lưu; SQLite rỗng thì ép full pull)
│   ├── Upsert: Wallets → Transactions → Categories → Budgets → Bills → Goals
│   │   (mọi DAO dùng insertAllOnConflictUpdate — chỉ ghi cột có trong companion)
│   ├── repairPendingTransactionsCategoryId()  ← PHẢI chạy TRƯỚC dedup
│   ├── removeDuplicateLocalSeedCategories()   ← xoá cat_food khi đã có bản UUID
│   └── Lưu mốc mới = update_at LỚN NHẤT nhận được (không dùng giờ client)
├── Retry MỘT lần — chỉ khi có thất bại loại transient
└── finally: nếu đang nợ một lần chạy → chạy bù NGAY (dù chu kỳ này hỏng)
```

⚠️ **Hai chốt "không chạy bây giờ" đều phải HẸN LẠI, không được chỉ `return`.**
Nhánh giãn cách vốn đã đúng; nhánh "đang chạy" thì **chỉ `return`** cho tới
2026-09-13 — yêu cầu đến giữa chu kỳ **biến mất**, và thay đổi vừa ghi nằm chờ
timer 15 phút, đổi mạng, hoặc lần mở app sau. Cửa sổ ấy không hiếm: hai nguồn
dày nhất (`scheduleSync()` sau mỗi lần ghi, và `sync.completed` của socket đánh
thức `syncNow()`) đều hay rơi đúng vào lúc một chu kỳ đang chạy. Hỏng **im
lặng** — không lỗi, không log. Nay ghi nợ bằng `_noMotLanChay` và trả nợ trong
`finally`; là `bool` chứ không phải bộ đếm vì `collectPendingOps` gom toàn bộ
bản ghi `pending`, nên nhiều yêu cầu dồn lại vẫn chỉ đáng **một** lần chạy bù.
Có test canh cả hai vế: `test/core/sync/sync_yeu_cau_giua_chu_ky_test.dart`.

### Phân loại lỗi đẩy dữ liệu

| Loại | Nhận diện | Xử lý |
|---|---|---|
| `sessionInvalid` | `results[i].code == 'ACCOUNT_NOT_FOUND'` (**ưu tiên**), hoặc HTTP **401** cho cả batch; dự phòng: khớp `fk_*_account` trong thông báo Prisma | Phát `sessionInvalidStream` → AuthBloc hỏi lại server → đăng xuất nếu server phủ nhận. Không thử lại. |
| `transient` | khoá ngoại khác, lỗi chưa rõ, hoặc cả batch không tới nơi (`transportFailed`) | Thử lại 1 lần sau khi Pull — trừ khi `transportFailed`, khi đó để giãn cách luỹ tiến lo |
| ↳ quá tải (2026-10-26) | cả batch 503 `SERVER_OVERLOADED` / `DB_POOL_OVERLOADED` (`kMaQuaTai`, `core/network/trang_thai_may_chu.dart`) → `SyncResult.quaTaiThuLaiLuc` | Vẫn `transient` + `transportFailed`, nhưng `SyncEngine` **không** tính lượt hỏng: hẹn theo `Retry-After` (sàn 30 s), kết thúc `pending` (không thông báo *"Đồng bộ hỏng"*), không dòng nhắc — chỉ `SyncEngine.soLanQuaTaiKhongTinh` = 3 chu kỳ liên tiếp, quá thì tính như lỗi thường. Ca canh `sync_may_chu_chan_test.dart` |
| `permanent` | `code` thuộc danh sách **trắng** `GuiLoDongBo._permanentCodes` (`UNIQUE_VIOLATION`, `CATEGORY_NAME_DUPLICATE`, `CONSTRAINT_VIOLATION`, `FORBIDDEN_SYSTEM_DEFAULT`, `WALLET_NAME_DUPLICATE`, `WALLET_DEFAULT_DUPLICATE`, `BILL_ALREADY_PAID`, `BILL_PERIOD_ALREADY_PAID`, và từ 2026-10-26 `NOT_OWNER` + bốn mã `HOUSEHOLD_*` của gia đình); dự phòng khớp chuỗi `Ownership mismatch` / 23514 / 23505 | Không thử lại, **không** đăng xuất. Bản ghi bị chặn theo thời gian qua `syncBlockedUntil`. Mã chưa có tên ở đây rơi về `transient` — gửi lại mãi, im lặng (G31 / G14) |

Từ 2026-09-03 backend gắn mã lỗi ổn định `ACCOUNT_NOT_FOUND` vào từng phần tử `results[]` và trả **HTTP 401** khi *toàn bộ* thao tác trong batch hỏng vì lý do đó. Client ưu tiên hai tín hiệu này; nhánh khớp chuỗi tên constraint chỉ còn là **dự phòng** cho backend chưa cập nhật (nó vỡ khi đổi tên constraint hoặc nâng version Prisma, mà không báo lỗi gì).

Dù nhận diện bằng cách nào, đó cũng chỉ là **tín hiệu**; quyết định đăng xuất do server đưa ra qua `verifySession()`.

### Mốc đồng bộ (checkpoint)

Lưu bền vững qua `flutter_secure_storage`, khoá theo từng `idaccount` (`sync_checkpoint_store.dart`). Mốc mới lấy theo `update_at` lớn nhất trong dữ liệu nhận được — **không** dùng `DateTime.now()` của client, vì backend lọc `update_at > since` bằng đồng hồ của nó. ⚠️ **Đổi từ G67 (2026-10-08):** server (migration 20 + 21) lọc theo giờ-server `Server_update_at` và trả `maxSince` từng bảng; mốc nay là `mocTuMaxSince` (`core/sync/moc_keo_ve.dart`) — **lớn nhất** giữa các bảng, kẹp về `pulledAt − 2 phút` khi còn nóng, +1 ms khi đã nguội (giờ-server lưu µs, JSON mang ms). `update_at` lớn nhất chỉ còn là đường lùi khi phản hồi không có khoá `maxSince`. Khoá lưu đổi sang `sync_last_pull_v2_<id>` để mỗi máy kéo lại toàn bộ đúng một lần (hàng G67 từng bỏ sót nằm dưới mốc cũ).

### `resolveCategoryId(db, categoryId)` — logic quan trọng (`core/sync/uuid_dong_bo.dart`, từ 2026-10-19; trước đó `SyncEngine._resolveCategoryId`)
```
- Category NON-DEFAULT → chỉ cần UUID format hợp lệ
- Category DEFAULT với UUID hợp lệ → trả về luôn (KHÔNG tìm UUID khác)
- Category DEFAULT với ID dạng 'cat_food' → tìm UUID cùng tên trong DB
- Nếu không tìm được → null → transaction bị defer
```

### Entity priority (backend sort)
Backend sort operations theo ENTITY_PRIORITY trước khi process:
```
category = 10, wallet = 20, transaction = 40, budget = 50, bill = 60, goal = 70
```

### LWW (Last Write Wins)
- Backend so sánh `update_at` của payload với `update_at` của record hiện có
- Nếu payload mới hơn → update; nếu cũ hơn → bỏ qua (không error)

### Ownership check
- Backend kiểm tra `payload.idaccount === token.idaccount`
- Default categories (`idaccount=0`) → KHÔNG push lên backend (backend đã có sẵn)
- Chỉ push USER categories (idaccount == currentAccount)

---

## 7. Client-side Database (Drift/SQLite)

**File**: `src/Client-app/lib/core/database/app_database.dart`

### Tables (DAOs)
| Table | DAO file | Mô tả |
|-------|----------|-------|
| `categories` | `category_dao.dart` | Danh mục (local seed + UUID từ backend) |
| `wallets` | `wallet_dao.dart` | Ví tiền |
| `transactions` | `transaction_dao.dart` | Giao dịch |
| `budgets` | `budget_dao.dart` | Ngân sách |
| `bills` | `bill_dao.dart` | Hóa đơn |
| `goals` | `goal_dao.dart` | Mục tiêu |

### syncStatus field
Mỗi entity trong SQLite có `syncStatus`:
- `'pending'` → chờ push lên backend
- `'synced'` → đã sync thành công
- `'failed'` → push thất bại

### Default categories (local seed)
Khi app khởi động lần đầu, DB được seed các category mặc định:
```
ID dạng 'cat_food', 'cat_transport', ... (NON-UUID)
idaccount = 0  ← quy ước nội bộ client: "global, không thuộc user nào"
               ← (khác với backend: admin có create_by = 1)
isDefault = true
syncStatus = 'synced' (không cần push)
```

> ⚠️ **Quan trọng**: `idaccount = 0` chỉ tồn tại trong SQLite client. Trên backend PostgreSQL, admin categories có `create_by = 1`. Khi pull categories từ backend, client lưu chúng với `idaccount = 0` (vì `create_by = 1` ≠ idaccount của user hiện tại). Đây là mapping có chủ đích.

Sau khi pull từ backend → UUID categories thay thế → `removeDuplicateLocalSeedCategories()` xóa các local seed đã có UUID tương ứng.

**Bộ seed khớp đúng 13 danh mục mặc định của backend** (từ 2026-09-03). Trước đó client seed 18 mục còn backend có 13, và **chỉ 10 mục khớp tên** — mà danh mục mặc định lại được ánh xạ sang UUID backend **bằng cách so tên**, nên 8 mục lệch kia không tìm được bản nào, `resolveCategoryId` trả `null`, và mọi giao dịch dùng chúng bị hoãn đẩy **vĩnh viễn** mà không có lỗi nào báo ra.

Tám mục lệch được xử lý làm hai nhóm khác nhau:

| Nhóm | Mục | Cách xử lý |
|---|---|---|
| Chỉ khác **nhãn** | `Sức khoẻ`→`Y tế`, `Nhà ở`→`Nhà cửa`, `Hoá đơn & Dịch vụ`→`Hóa đơn` | Đổi tên seed cho khớp backend. Migration v9→v10 đổi tên cho máy đã cài. **Không xoá hàng** — xoá hàng seed trước khi giao dịch được repoint chính là lỗi 11.6. |
| Backend **không có** | `Chi khác`, `Thu khác`, `Làm thêm`, `Trả nợ`, `Thu nợ` | Chuyển thành **danh mục riêng của tài khoản** (`PersonalDefaultCategories.ensureForAccount()`, chạy lúc đăng nhập **và** khi khôi phục phiên). Danh mục người dùng thì đồng bộ được, nên chúng đẩy lên bình thường — backend không phải thêm gì. |

> ⚠️ Năm mục cá nhân đó phải mang **id UUID**, không phải id dạng `cat_*`: `resolveCategoryId` chỉ chấp nhận danh mục người dùng có UUID hợp lệ, id dạng slug sẽ bị trả `null` và giao dịch lại kẹt y như cũ.
>
> Dữ liệu cũ trỏ vào hàng `cat_*` được **repoint trước, xoá mềm sau** — ở cả ba bảng có `categoryId` (transactions, budgets, bills).

### Category dedup logic (trong watchCategoryRows / getCategoryRows)
- Nếu có 2 category cùng tên: ưu tiên UUID version (từ backend) thay vì `cat_food` version
- Kết quả: user luôn thấy UUID version khi chọn danh mục

---

## 8. Field Mapping: Client ↔ Backend

### SyncPayloadNormalizer (`sync_payload_normalizer.dart`)
Chuẩn hóa field names trước khi gửi:

| Client (SQLite) | → | Payload (gửi lên) | Backend mapper | DB column |
|-----------------|---|-------------------|----------------|-----------|
| `t.id` | → | `id` | `idtran` | `Idtran` |
| `t.walletId` | → | `walletId` | `idwallet` | `Idwallet` |
| `t.categoryId` (resolved; `null` với khoản chuyển) | → | `categoryId` | `idcategory` | `Idcategory` |
| `t.type` (`chi`/`thu`/`transfer`) | → | `type` (`Transaction`/`Transfer`) + **dấu** của `amount` | `type` | `Type` |
| `t.walletTransfer` (ví đích, chỉ khoản chuyển) | → | `idwallet_transfer` | `idwallet_transfer` | `Idwallet_transfer` |
| `t.updatedAt` | → | `update_at` | `update_at` | `Update_at` |
| `cat.id` | → | `id` | `idcategory` | `Idcategory` |
| `cat.idaccount` | → | `idaccount` | `create_by` | `Create_by` |

### mapEntityFields (sync.repository.js)
Backend `mapEntityFields()` chuyển từ camelCase payload → DB field names:
- `categoryId` → `idcategory`
- `walletId` → `idwallet`
- `idaccount` → (giữ nguyên cho wallet/transaction) hoặc `create_by` (cho category)

---

## 9. Flutter App Structure

> **Tài liệu kiến trúc đầy đủ: `docs/KIEN_TRUC_CLIENT_APP.md`** (2026-10-10 — cây có số tệp, ba tầng, tám luồng, ba
> chữ ký, bảng test quét, **luật vị trí tệp**). Mục này chỉ giữ bản tóm tắt; số đếm 2026-10-10.

### Features (14 mảng, 402 tệp)
```
features/
├── auth/           ← Đăng nhập / đăng ký; AuthBloc CHỈ giữ trạng thái + thứ tự emit
├── home/           ← Dashboard (tổng quan tài chính)
├── transaction/    ← Thêm/sửa/xóa giao dịch; presentation/widgets/them_giao_dich/ (7 khối của trang Thêm giao dịch)
├── wallet/         ← Quản lý ví; application/ (gop_vi_service, vi_trung_ten_resolver, dieu_chinh_so_du_service, default_account_data_initializer), `so_du_vi_service` + `tha_vi_bi_giu` ở data/
├── budget/         ← Ngân sách
├── bill/           ← Hóa đơn định kỳ; application/ (bill_auto_pay_runner, bill_payment_conflict_resolver)
├── goal/           ← Mục tiêu tiết kiệm; application/goal_auto_deposit_runner.dart; presentation/widgets/them_muc_tieu/ (7 tệp) · widgets/chi_tiet_muc_tieu/ (7 tệp)
├── category/       ← Quản lý danh mục; application/ (default_category_seeder, personal_default_categories) · domain/category_suggestion_engine.dart; data/gan_danh_muc_nguon.dart (lớp GanDanhMucNguon cho màn Gắn danh mục)
├── analytics/      ← Báo cáo & thống kê; presentation/widgets/phan_tich/ (14 tệp khối của trang Phân tích) · widgets/xem_truoc_bao_cao/ (10 tệp khối của Xem trước báo cáo)
├── ai_edge/        ← AI trên máy: luật + gói số, tool, SLM runtime, lớp chắn
├── ai_chat/        ← Màn Trợ lý AI (+ spike/ — mã đo sau cờ dart-define)
├── notification/   ← Mảng thông báo đủ ba tầng + application/ (từ 2026-10-15, dời từ core/notification): domain/ (20 luật, deeplink, tuỳ chọn) · data/ (NotificationEntity, ThongBaoRepository, OsNotifier, nhật ký) · application/ (bộ quét, nhắc, bộ nhập D1 / biên lai / phiên ngân hàng); presentation/widgets/cai_dat_thong_bao/ (6 tệp)
├── premium/        ← Gói, quyền theo gói, thanh toán PayOS
└── profile/        ← Hồ sơ người dùng
```

`core/` (92 tệp, đếm 2026-10-15; 15 chủ đề) là hạ tầng + **điểm ghép**: `core/di/injection_container.dart`, `core/router/app_router.dart`,
`core/nen/chay_nen.dart`, và từ 2026-10-10 `core/auth/phien_dieu_phoi.dart` + `phien_dieu_phoi_that.dart` (vòng đời
phiên, nhận hook hàm cho mọi mảng khác; chỉ import bộ quét thông báo — điểm ghép thứ tư, quét 25). `features/notification/data/repositories/thong_bao_repository.dart` (trước là `ThongBaoNguon` ở `core/notification`) là cổng đọc / ghi bảng
thông báo cho tầng giao diện. Tầng `presentation/` **không** cầm `AppDatabase` / DAO (test quét 22), tệp ≤ 1.200 dòng
(quét 23; `mienTru` rỗng từ 2026-10-13, cơ chế giữ cho tệp dài sau này).

### DI (GetIt)
File: `core/di/injection_container.dart`

Các singleton quan trọng:
- `AppDatabase` — Drift SQLite instance
- `DioClient` — HTTP client với auto-refresh token
- `SyncEngine` — Offline-first sync engine

### Auth flow
1. Login → nhận `accessToken` + `refreshToken` → lưu vào `FlutterSecureStorage`
2. `DioClient` tự động đính kèm `Authorization: Bearer <token>` vào mọi request
3. Khi token hết hạn → auto-refresh qua `/api/auth/refresh` (⚠️ 2026-09-11: theo mã backend sau gộp `main` @ `cc65f4f`, endpoint này từ chối mọi tài khoản nên người dùng bị đăng xuất khi access token hết hạn — CAN-LAM 17 A; ✅ backend sửa, gộp `cbbeeb4` 2026-09-12 — đo đầu-cuối chiều cùng ngày: 200 kèm token mới; sau khi khoá tài khoản thử → 401 + `code: ACCOUNT_INACTIVE` ở cấp gốc)
4. `AuthBloc` quản lý trạng thái đăng nhập; từ 2026-10-10 mọi thứ sống theo phiên (dọn tài khoản khác, bộ quét thông
   báo, socket, đồng bộ, seed) đi qua `PhienDieuPhoi` — `moPhienCucBo` trước `AuthSuccess`, rồi `batThoiGianThuc` · kiểm
   `_vanLaPhien` · `batDongBo`; `dongPhien` khi đăng xuất (`xoaDuLieu` gỡ 2026-10-20, G89). `auth_bloc.dart` không gọi service locator (quét 24).

---

## 10. Backend Module Structure

```
src/Backend/
├── api/              ← Route definitions
│   ├── auth.routes.js
│   ├── sync.routes.js
│   ├── admin.routes.js
│   ├── ai.routes.js
│   └── bank.routes.js
├── modules/
│   ├── auth/         ← Auth controller + service
│   ├── sync/
│   │   ├── sync.controller.js   ← Xử lý /sync/push và /sync/pull
│   │   ├── sync.service.js      ← Business logic sync (ENTITY_PRIORITY, processPush)
│   │   └── sync.repository.js   ← Prisma queries
│   ├── admin/
│   ├── ai/
│   └── bank/         ← SePay integration (`sepay/`; thay Casso từ 2026-09-07)
├── middleware/
│   ├── auth.middleware.js    ← JWT verify
│   ├── rate-limiter.js
│   ├── audit-log.middleware.js
│   └── error-handler.js
├── config/
│   └── db.js         ← Prisma client + pg pool
└── prisma/
    ├── schema.prisma ← DB schema (nguồn sự thật Prisma)
    └── migrations/   ← SQL migration history
```

---

## 11. Các vấn đề đã giải quyết (ghi nhớ để tránh lặp lại)

> ♻️ Tên hàm `SyncEngine._collectPendingOps` · `_sendBatch` · `_pullFromBackend` · `_resolveCategoryId` · `_classifyFailure` ở các mục dưới là của **trước 2026-10-19**; nay ở `ThuGomThaoTacDay.collectPendingOps` · `GuiLoDongBo` · `ApDuLieuKeoVe.pullFromBackend` · `resolveCategoryId` (`uuid_dong_bo.dart`) — mục 6 ở trên và khối ♻️ mục 14. Từ 2026-10-20 phần dựng companion của nhánh kéo về ở `anh_xa_keo_ve.dart` (khối ✂️ mục 14).

### 11.1 FK violation `fk_transaction_category`
**Nguyên nhân**: Transaction bị push lên backend trước khi category của nó tồn tại trên backend.

**Giải pháp**:
1. **Batch ordering**: Categories → Wallets → Transactions (ENTITY_PRIORITY đã đúng phía backend)
2. **Step 1b**: Proactively thêm USER categories mà pending transactions tham chiếu vào batch
3. **`_resolveCategoryId`**: Nếu category chưa có UUID matching → defer transaction (không push)

### 11.2 Ownership mismatch: `payload.idaccount does not match token`
**Nguyên nhân**: Default/global categories (`idaccount=0`) bị push lên backend với `idaccount` sai.

**Giải pháp**: Step 1b chỉ thêm category có `idaccount == currentAccount`. BỎ QUA hoàn toàn `idaccount != currentAccount`.

### 11.3 Category UUID lookup trả về sai UUID
**Nguyên nhân**: `_resolveCategoryId` cho DEFAULT category đã có UUID hợp lệ vẫn tìm UUID khác theo tên.

**Giải pháp**: Short-circuit: nếu `categoryId` đã là UUID format hợp lệ VÀ category là default → trả về luôn.

### 11.4 Transactions bị defer mãi (categoryId = 'cat_food' sau khi cat_food bị xóa)
**Nguyên nhân**: `removeDuplicateLocalSeedCategories()` xóa `cat_food`, transaction vẫn lưu `categoryId='cat_food'`.

**Giải pháp**: `repairPendingTransactionsCategoryId()` — sau khi pull, scan pending transactions có non-UUID categoryId → resolve sang UUID → update trong SQLite.

### 11.5 Category trùng lặp trong UI
**Giải pháp**:
1. `watchCategoryRows` dedup theo tên, ưu tiên UUID version
2. `removeDuplicateLocalSeedCategories()` xóa seed versions sau khi UUID được pull về

### 11.6 Giao dịch kẹt vĩnh viễn vì `cat_food` bị xoá TRƯỚC khi được sửa
**Nguyên nhân**: trong `_pullFromBackend`, `removeDuplicateLocalSeedCategories()` chạy **trước** `repairPendingTransactionsCategoryId()`. Hàm repair cần đọc hàng `cat_food` (để lấy tên rồi tìm UUID cùng tên), nhưng hàng đó vừa bị xoá → `getById('cat_food')` trả `null` → repair luôn thất bại.

**Giải pháp**: đảo thứ tự — repair TRƯỚC, dedup SAU. **Đừng đảo lại.**

### 11.7 Nhóm danh mục không bao giờ lên backend
**Nguyên nhân**: payload push danh mục không gửi `isGroup` và `parentId`. Backend vốn đã hỗ trợ đầy đủ (`Is_group`/`Idgroup` trong schema, `mapEntityFields` nhận đúng hai key camelCase này, `upsertCategory` ghi cả hai, `getCategoriesByAccount` select cả hai) — chỉ client là không gửi.

**Giải pháp**: gửi `isGroup` + `parentId` khi push, đọc `is_group` + `idgroup` khi pull, và sắp nhóm đứng trước danh mục con trong batch vì backend có FK `fk_category_parent`.

### 11.8 Pull xoá sạch dữ liệu chỉ có ở client
**Nguyên nhân**: cả 6 DAO dùng `InsertMode.insertOrReplace` — chế độ này thay **cả hàng**, nên mọi cột không được gán trong companion đều bị đưa về giá trị mặc định. Mỗi lần pull là `parentId`, `isGroup`, `syncStatus`, `walletTransfer`, `bankTranId`, `status`, `provider`… bị xoá.

**Giải pháp**: dùng `insertAllOnConflictUpdate` (INSERT … ON CONFLICT DO UPDATE) — chỉ ghi cột có mặt trong companion. **Đừng đổi ngược lại.**

### 11.9 Phiên đăng nhập trỏ tới tài khoản đã bị xoá
**Nguyên nhân**: CSDL bị reset, tài khoản đăng ký lại nhận id mới, nhưng thiết bị vẫn giữ JWT của tài khoản cũ. Backend chỉ `jwt.verify` chữ ký + hạn, không kiểm tài khoản còn tồn tại, nên request đi lọt tới tận CSDL rồi vỡ khoá ngoại `fk_*_account` — lặp vô hạn, không có thông báo nào.

**Giải pháp**: `verifySession()` lúc mở app + tín hiệu `sessionInvalidStream` khi đang chạy. Chi tiết ở mục 14.

### 11.10 Tạo danh mục mới luôn thất bại khi không chọn nhóm cha
**Nguyên nhân**: guard `if (draft.parentId == draft.id)` — khi tạo mới, cả hai đều `null` nên `null == null` là `true`, chặn nhầm với thông báo vô nghĩa "Danh mục không thể là nhóm của chính nó".

**Giải pháp**: chỉ áp dụng guard khi đang SỬA (`draft.id != null`).

### 11.11 Tab Chuyển khoản của màn thêm giao dịch chưa bao giờ đồng bộ được
**Nguyên nhân** (phát hiện 2026-09-05, khi chuyển sang mô hình hai loại giao dịch): `AddTransactionPage` gán `categoryId = 'cat_transfer'` — một id **chưa từng được seed** — cho mọi khoản chuyển. `_resolveCategoryId` trả `null`, `_collectPendingOps` hoãn "chờ danh mục về" **vĩnh viễn**, không báo lỗi, trong khi số dư hai ví vẫn lên server. Cùng lúc `TransactionEntity` không có trường `walletTransfer` nên ví đích không xuống SQLite, và đường xoá không hoàn tiền ví đích. Dữ liệu thật xác nhận: 13 hàng `Transfer` trên server đều đến từ Goal, tab này chưa từng tạo được hàng nào.

**Giải pháp**: khoản chuyển có `categoryId = null` + `walletTransfer` = ví đích (cùng quy ước với Goal); `_collectPendingOps` **không** hoãn khoản chuyển vì danh mục (giải kẹt cả hàng cũ mang `'cat_transfer'`); `TransactionRepositoryImpl` đọc ví đích từ entity ở cả thêm lẫn xoá. Test canh: `test/features/transaction/presentation/add_transaction_page_test.dart`, `test/features/transaction/data/repositories/transaction_repository_test.dart`, và ca "transfer mang categoryId không phân giải được vẫn được đẩy" trong `sync_payload_contract_test.dart`.

### 11.12 Mốc `Update_at` ở tương lai, và lỗi múi giờ do chính cách sửa tay
**Lỗi gốc** (phát hiện 2026-09-05, commit `a677c0f`): 15 hàng của tài khoản 10 trên PostgreSQL (2 ví, 10 giao dịch, 1 mục tiêu, 2 hoá đơn) mang `Update_at` ở **tương lai**, xa nhất 10/11/2026. `_newestUpdateAt()` lấy `update_at` **lớn nhất** trong payload làm mốc pull, mốc chỉ tiến không lùi, nên một hàng hỏng là đủ đẩy mốc vọt lên; backend lọc `update_at > since` trả rỗng → máy ấy **không nhận dữ liệu mới nào trong hai tháng, hoàn toàn im lặng**. Đã chữa ở client **hai đầu** với ngữ nghĩa khác nhau có chủ ý: đường **ghi** *kẹp* mốc về hiện tại (vừa nhận xong, không có khoảng nào bị bỏ lỡ), đường **đọc** *vứt* mốc tương lai và full pull (mốc hỏng che đúng khoảng đã bỏ lỡ, kẹp là mất). Gộp hai hàm là hỏng một trong hai. Test: `test/core/sync/sync_checkpoint_test.dart`.

**Lỗi thứ hai, do cách sửa dữ liệu**: 15 hàng ấy được kẹp về `NOW()` bằng SQL thô trong một phiên PostgreSQL có `TimeZone = Asia/Bangkok`. Cột `Update_at` là timestamp **không múi giờ**, nên nhận **giờ địa phương** (`22:23:04` ngày 05/09), trong khi Prisma ghi/đọc cột ấy như **UTC**. Hệ quả: 13 hàng "mới hơn" mọi thay đổi của client **~7 giờ**; backend LWW so `new Date(mapped.update_at) > existing.update_at` → từ chối mọi **cập nhật** ví/mục tiêu/hoá đơn/giao dịch của tài khoản 10 (conflict, G9 "server thắng"), lần pull kế tiếp ghi đè lại giá trị cũ lên máy, **phần chênh lệch mất luôn** (ví dụ số dư ví sau khi người dùng xoá giao dịch). Chỉ *cập nhật* bị ảnh hưởng; tạo mới và xoá mềm vẫn đi vì không so mốc. Người dùng chọn **chờ** tới khi UTC thật vượt `22:23:04Z` (05:23 sáng 06/09 giờ VN) thay vì chạy thêm một lệnh `UPDATE`.

**Đã kiểm 09:44 ngày 06/09** (Prisma, chỉ đọc): cả bốn bảng `wallet`, `transaction`, `goal`, `bill` trả **0 hàng** `"Idaccount" = 10 AND "Update_at" > (NOW() AT TIME ZONE 'UTC')` → lỗi đã tự hết. Số dư hai ví Tiết kiệm/Tiền mặt của tài khoản 10 vẫn là giá trị **trước** các lần xoá bị vứt (2.100.000 / 6.800.081), chưa chỉnh.

**Ba quy tắc rút ra khi đụng PostgreSQL bằng tay:**
- Sửa cột timestamp không múi giờ thì ghi `NOW() AT TIME ZONE 'UTC'`, **không** ghi `NOW()`.
- `WHERE "Update_at" > NOW()` trả **0 hàng** kể cả khi có hàng tương lai, vì PostgreSQL đổi cột không tz theo múi giờ **phiên** trước khi so — phải so với `NOW() AT TIME ZONE 'UTC'`.
- Trước khi tin bất kỳ phép so mốc nào: `SELECT current_setting('TimeZone'), NOW(), NOW() AT TIME ZONE 'UTC'`.

---

## 12. Quy tắc phát triển (bắt buộc tuân theo)

1. **KHÔNG dùng DELETE vật lý** với dữ liệu user — dùng soft delete (`delete_at`, `is_deleted`)
2. **Chỉ sửa Client-app** trừ khi user yêu cầu rõ ràng được phép sửa Backend
3. **Sau khi sửa Drift tables/DAOs** → chạy `dart run build_runner build` để tái sinh `.g.dart`
4. **Đổi lược đồ backend** → tệp `src/Backend/database/N_*.sql` áp tay theo `docs/Rule_Project/Rule_project.md` §3.2, rồi `npx prisma generate`; **không** `npx prisma migrate dev` / `prisma db push` (`scripts/db-guard.js` chặn). Client không tự áp migration (quy tắc 1 `CLAUDE.md`). Đính chính 2026-11-16, đơn client-app mục 15.
5. **Category default** (`idaccount=0`) → KHÔNG push lên backend
6. **`idaccount` CHỈ đến từ phiên đăng nhập** — tuyệt đối không suy ra từ dữ liệu trong SQLite, và không bao giờ mặc định về `1` (đó là tài khoản admin thật)
7. **Pull dùng `insertAllOnConflictUpdate`, KHÔNG dùng `insertOrReplace`** — xem mục 11.8
8. **Thêm trường mới cho sync** → cập nhật `test/core/sync/sync_payload_contract_test.dart` cùng lúc. Tên trường đi qua ba nơi định nghĩa độc lập (client dựng tay → `SyncPayloadNormalizer` → `mapEntityFields` phía backend); một tên sai **không gây lỗi, chỉ lặng lẽ bị bỏ qua**
9. **Tên danh mục là duy nhất trong phạm vi tài khoản** — không tính `classify`, không tính nhóm cha, và tính CẢ danh mục mặc định. Xem mục 4. Hiện chỉ client thi hành; CSDL vẫn giữ ràng buộc cũ nên vi phạm lọt qua sẽ hỏng âm thầm ở bước đẩy dữ liệu.

---

## 13. File quan trọng cần đọc khi làm việc

| File | Mục đích |
|------|----------|
| `src/Client-app/lib/core/sync/sync_engine.dart` | Vòng đời + thứ tự `_runSync` của sync offline-first |
| `src/Client-app/lib/core/sync/thu_gom_day.dart` · `gui_lo_dong_bo.dart` · `ap_du_lieu_keo_ve.dart` | Gom thao tác chờ · đẩy lô + phân loại lỗi · kéo về + mốc (tách khỏi engine 2026-10-19) |
| `src/Client-app/lib/core/database/daos/category_dao.dart` | Dedup + repair categories |
| `src/Client-app/lib/core/database/daos/transaction_dao.dart` | Transaction queries + repair |
| `src/Client-app/lib/core/sync/sync_payload_normalizer.dart` | Field name mapping |
| `src/Client-app/lib/core/realtime/realtime_channel.dart` | Kênh thời gian thực: bắt tay JWT, backoff nối lại, nghe cả `onConnectivityChanged` |
| `src/Client-app/lib/core/realtime/realtime_event.dart` | **Sáu** giá trị enum (đếm 2026-10-20; ba đầu — `ocr.completed`, `ocr.duplicate`, `sync.completed` từ 2026-09-12, im lặng, `loiNhan == null` — rồi `taiKhoanNangCap`, `taiKhoanHaCap` từ G89, `donThanhToanDoi`) — và **lý do client không đọc payload**. ⚠️ `bank_transaction.incoming` **cố ý không nằm ở đây** từ 2026-09-18: backend vẫn phát, client bỏ qua như mọi tên lạ |
| `src/Backend/modules/sync/sync.repository.js` | Prisma queries cho sync |
| `src/Backend/modules/sync/sync.service.js` | Business logic sync |
| `src/Backend/prisma/schema.prisma` | DB schema (Prisma) |
| `docs/Rule_Project/New_Database.md` | DB schema chuẩn (nguồn sự thật) |

---

## 14. Trạng thái hiện tại (cập nhật cuối 2026-11-21)

### 🔑 Mật khẩu mới ở màn Đổi mật khẩu phải đủ bốn điều kiện (2026-11-21 phiên 59, `f7029f52`, mã xong, chưa đo máy)

Người dùng mở chốt mã cho riêng việc này: ô mật khẩu mới chỉ đòi 6 ký tự trong khi màn in sẵn bốn điều kiện (8 ký tự, hoa + thường,
chữ số, ký tự đặc biệt) luôn "đạt" và thanh "Mật khẩu mạnh" cố định. Nay một định nghĩa `features/auth/domain/dieu_kien_mat_khau.dart`
(`DieuKienMatKhau`, `dieuKienDat`, `loiMatKhauMoi`, `mucManh`) cho phép kiểm khi bấm Cập nhật, danh sách điều kiện và thanh độ mạnh — cả
hai đổi theo từng ký tự gõ (Yếu đỏ · Trung bình cam · Mạnh xanh, "Mạnh" ⇔ đủ bốn). Đếm ký tự theo code point, chữ hoa / thường xét cả chữ
Việt có dấu, ký tự đặc biệt = không chữ, không số, không khoảng trắng. **Mật khẩu HIỆN TẠI vẫn nhận ≥ 6** (tài khoản cũ). Server
(`auth.validation.js`) vẫn ≥ 6 — app siết hơn là an toàn. ⚠️ Màn **Đăng ký** (không kiểm độ dài, server chặn < 6) và **Đặt lại mật khẩu**
(chỉ ≥ 8) CHƯA theo luật này — người dùng chốt *"chưa cần"*. `flutter test` 9669 / 11 skip, analyze 20.

### 💎 Trần ví tính cả ví lưu trữ (2026-11-17, mã xong, ✅ đo máy ảo đạt)

Người dùng mở chốt mã cho riêng việc này: giới hạn ví theo thiết lập admin đếm cả ví đã lưu trữ (`DemDangHoatDong` đọc `walletDao.getAll`; câu chặn kèm *"(tính cả ví đã lưu trữ)"*). Chi tiết + bảng đo: mục 8.12 `PREMIUM_FEATURE.md`. `flutter test` 9636 / 11 skip, analyze 20. Chỉ thi hành ở client — việc backend (nếu cần) chờ người dùng quyết.

### 📜 Điều khoản sử dụng + Chính sách bảo mật viết cứng (2026-11-16 phiên 49, `0f838a05..fe20fea4`, mã xong, ✅ đo máy ảo đạt)

Đơn `client-app/CAN-LAM/CHINH_SACH_BAO_MAT.md` (README mục 12 = đơn 51) **đổi hướng** ở `origin/main` `d6a17999` (NPBao): chính sách viết
cứng phía app, KHÔNG gọi `/api/policy/*`, KHÔNG nghe `system.policy_updated`, backend không bật `403 POLICY_NOT_ACCEPTED`. Spec
`docs/superpowers/specs/2026-11-16-dieu-khoan-chinh-sach-viet-cung-design.md` (mục 7 = chỗ mã khác spec); văn bản người dùng duyệt
`docs/superpowers/specs/2026-11-16-van-ban-dieu-khoan-chinh-sach.md` (Điều khoản theo khuôn YNAB; Chính sách dựng lại từ
`docs/Rule_Project/Chinh_sach_bao_mat_v1.md` + sửa chỗ lệch app: AI trên máy, đọc biến động số dư, không "đồng ý lại"; CHƯA qua luật sư).

- **Đăng ký:** ô tick bắt buộc trên nút Đăng ký (`ODongYDieuKhoan`, `features/chinh_sach/presentation/widgets/`); chưa tick → dòng lỗi,
  không gửi `RegisterSendOtpRequested`. Hai liên kết → `/chinh-sach/dieu-khoan`, `/chinh-sach/bao-mat`.
- **Router:** loại route thứ ba `laRouteMoChoCaHai` (`/chinh-sach`, `/chinh-sach/…`) — `authRedirect` trả `null` ở mọi trạng thái;
  KHÔNG trong `_publicRoutes` nên lớp khoá ứng dụng vẫn che khi đã đăng nhập.
- **Cài đặt:** thẻ CÀI ĐẶT tab Cá nhân, dòng "Điều khoản & chính sách" → `/chinh-sach` (Stitch `8b53d373…`).
- **Không** lưu trạng thái đồng ý, không màn chặn, tài khoản cũ không bị hỏi (người dùng chốt).
- Test `flutter test` **9627 / 11 skip**, analyze **20**. Hai ca cũ `register_otp_flow_test` phải tick trước khi bấm Đăng ký (thiếu là
  TREO ở `await otpSent`, không đỏ). Ca 320 dp trang Đăng ký nạp font thật — Ahem báo tràn giả 162 px ở trang gốc.
- Đo máy ảo đạt (spec mục 7 vế 6). Còn: hai màn Stitch báo `timeout` chưa xác nhận.

### 📦 Bản sao dữ liệu cá nhân — trang "Dữ liệu của tôi" (2026-11-16 phiên 49, `2a7a2afd..8cdfe74c`, mã xong, ✅ đo máy ảo + backend local ĐẠT)

Đơn `client-app/CAN-LAM/BAN_SAO_DU_LIEU.md` (README mục 13 = đơn 52). Spec `docs/superpowers/specs/2026-11-16-ban-sao-du-lieu-ca-nhan-design.md`
(mục 8 = 7 chỗ mã khác spec). Thi công inline theo kế hoạch 8 task.

- **Lối vào:** dòng thứ tư thẻ "BẢO MẬT & TÙY CHỌN" (dưới Khoá ứng dụng) → `/settings/du-lieu-cua-toi`. Basic + Premium đều dùng. Không
  khôi phục / nhập ngược (người dùng chốt) — trang nói thẳng tệp chỉ để giữ / xem.
- **Mảng `features/ban_sao_du_lieu/`:** `domain/trang_thai_ban_sao.dart` (năm trạng thái, chuỗi lạ → *Lỗi*; `chuChoYeuCauLai` làm tròn
  LÊN theo phút) · `domain/loi_ban_sao.dart` (Dart thuần — cubit đặt lỗi trong datasource là đỏ quét 31) ·
  `data/datasources/ban_sao_du_lieu_api.dart` (ba API qua `sl<DioClient>().dio`, `loiBanSaoTu` đọc 429 `Retry-After` / 410 / 409 / 404 /
  mất mạng, tên tệp từ `Content-Disposition` chỉ nhận `[A-Za-z0-9._-]` + đúng đuôi) · `data/luu_tep_ban_sao.dart` (Tải về qua
  `LuuTepPlatform` của Xuất báo cáo, không được thì tệp tạm + `SharePlus`) · repository · `DuLieuCuaToiCubit` (chặn `POST` khi đang tạo
  và khi bấm đôi) · trang. Không SQLite, không đồng bộ.
- **Socket:** `account.data_export_ready` → `RealtimeEvent.banSaoDuLieuSanSang` (im, không kéo đồng bộ, không đọc payload); trang đang mở
  đọc lại `GET …/latest`; quay lại app (`AppLifecycleListener.onResume`) cũng đọc lại.
- **Test:** `flutter test` **9610 / 11 skip** (+34), analyze **20** (= mức nền), đo 2026-11-16. Ca 320 dp thử bản sai (bỏ `Expanded`) thấy đỏ.
- **Stitch:** `generate_screen_from_text` trả `timeout`, không gọi lại; `list_screens` vẫn 170 màn — chưa có màn để đối chiếu.
- **Đo máy ảo `FlowMoney_16G` + backend local (2026-11-16, ĐẠT):** người dùng: dữ liệu Render đã xoá, chỉ kiểm thử local. Lượt đầu hỏng
  do mình: APK debug dựng KHÔNG `--dart-define=API_BASE_URL` → mặc định Render (bẫy PR #180) → tài khoản 10 bị từ chối → app đăng xuất
  (SQLite giữ, đăng nhập lại `dat` = tài khoản 10 thấy dữ liệu cũ). Chuẩn bị (người dùng cho phép đích danh): sao lưu
  `D:\FlowMoney-saoluu\PersonFinance-truoc-47-54-2026-11-16.dump` (chụp sau khi đã áp 50), áp `database/47`–`54` lên `PersonFinance`
  (53 xoá 0 hàng mẫu; dò mọi model Prisma sau đó: 0 lệch), `prisma generate` trong worktree, backend worktree chạy
  `DOTENV_CONFIG_PATH=<.env thư mục chính> node -r dotenv/config index.js` + ghi đè `DATABASE_URL` / `DIRECT_URL` / `DATA_ENCRYPTION_KEY`
  dev / `STORAGE_DRIVER=local` (log `PostgreSQL connected {"database":"PersonFinance"…}`), APK `--dart-define=API_BASE_URL=http://10.0.2.2:3000/api`.
  Kết quả: dòng thứ tư hiện ở Cá nhân · trang *Chưa yêu cầu* · bấm → 202 + toast *"Đã gửi tới email ta***@gmail.com…"* · socket
  `account.data_export_ready` tự chuyển trang sang *Sẵn sàng* (*"Tải được tới 18:59 17/11"*, đúng +24 giờ) · email thật gửi qua Brevo
  (người dùng chọn giữ) · tải CSV → *"Đã lưu Tải về/flowmoney-giao-dich-20261116.csv"*, JSON cũng vào Tải về, cỡ tệp khớp byte phản hồi
  (13.638 / 687.487), CSV giữ BOM + `sep=;`, JSON hợp lệ (meta · account · profile · wallets · transactions · budgets · bills · goals ·
  categories · households…), 0 chuỗi `enc:` · Back về Cá nhân. Chưa đo bằng giao diện: 429 (nút yêu cầu ẩn khi đang *Sẵn sàng*), 410 hết
  hạn, đường chia sẻ khi máy không có `MediaStore` — đều có ca test.
- Cùng phiên: hộp xác nhận đăng xuất thôi hứa *"đăng nhập offline"* → *"Đăng nhập lại cần có kết nối mạng."* (`5ef9bce1`, người dùng báo).

### 🏠 Ví chung chọn được ở form Thêm giao dịch thường + khoản nhà ở Trang chủ / Sổ (2026-11-16, `fa72e860..`, mã xong, CHƯA đo máy thật)

Người dùng mở lại chốt mã cho việc này (*"đừng bắt user vào mục gia đình mới thanh toán được"*). Spec
`docs/superpowers/specs/2026-11-16-vi-chung-trong-form-giao-dich-design.md` (bảy quyết định người dùng chọn ở mục 1). **Đảo quyết định
#5** của `docs/Family/02A` mục 4 (đã sửa tài liệu).

- **Form `/add`:** bộ chọn ví có nhóm *"VÍ CHUNG · tên nhà"* (chỉ Chủ / Thành viên, nhà hoạt động, form tạo mới thường, không ở đoạn
  Chuyển khoản). Chọn ví chung → form đổi TẠI CHỖ sang chế độ nhà (`ThemGiaoDichState.nhaDangGhi`, nguồn `ThemGiaoDichNguonNha`,
  danh mục ghép theo tên — `ghepDanhMucTheoTen`, bộ chọn danh mục `/add/nha-category`); chọn lại ví riêng là về như cũ; chạm Chuyển
  khoản là về ví riêng chọn sẵn. Ví chung ở danh sách RIÊNG (`viChung`), không vào `state.vi` → Nhập nhanh / giọng nói / ví chọn sẵn
  không chọn trúng. Lưu mang `idhousehold`; mất quyền lúc Lưu thì báo, không ghi, GIỮ form (chỉ `/nha/khoan` mới đóng). Cổng
  `ViChungChoFormNguon` (`transaction/data`) + hàm thật `napNhomViChung` (`household/application`), nối DI. Cubit 1.199 / trần 1.200
  — phép dựng state ở `doi_che_do_nha.dart`.
- **Trang chủ / Sổ:** danh sách đọc `watchAllKemNha` / `watchKhoangKemNha` (riêng + khoản nhà TÔI ghi, bỏ nửa NHÀ của cặp góp / rút);
  dòng nhà có viên `NhanNhaNho`, tên ví / danh mục tra qua cổng `KhoanNhaChoSoNguon`. **Không cộng vào tổng**: `summarizeTransactions`
  bỏ hàng có `idhousehold`; thu chi tháng Trang chủ, Phân tích, Ngân sách vẫn chỉ riêng (người dùng chọn sau ví dụ đếm trùng: góp quỹ
  đã là khoản chi riêng). Bấm dòng nhà ở Sổ: được sửa → `/nha/khoan`, không → sheet chỉ xem (`cauKhoa`); xoá (sheet lẫn vuốt) đi
  đường của nhà sau kiểm vai, không bao giờ `DeleteTransactionEvent`.
- Quét 37: hai hàm `*KemNha` qua được nhờ vế `idhousehold.isNull() | …` — ghi rõ ở docstring quét là chỗ CỐ Ý mở.
- `flutter test` **9576 / 11 skip** (đo sau `fc32773e`; mốc trước đợt trên nhánh này: 9520 / 11), `flutter analyze` 20 issue / 0 error.
- Chốt thêm sau lượt soát (`fc32773e`): ở chế độ nhà `dienKetQua` bỏ qua (câu nói về muộn là ví / danh mục RIÊNG), trang huỷ micro
  khi vào nhà.
- Giao diện dựng theo mô tả gửi Stitch (hai lượt `generate_screen_from_text` báo timeout, chưa thấy màn) — người dùng chọn làm trước,
  chỉnh sau khi màn hiện. **Chưa đo trên Realme** (cần tài khoản trong nhà có ví chung, backend Render).

### 🧪 Đo trên Render: thanh toán thật + gia đình hai máy (2026-11-02 phiên 37, `a80d779c`, 0 tệp mã đổi)

Bản thử `.thu` trỏ Render trên Realme (tài khoản 95, Chủ nhà) và máy ảo (tài khoản 96, Basic, Thành viên); đối chiếu Supabase chỉ đọc. Hai bản thử ký debug, không phát được.

| Việc | Kết quả |
|---|---|
| Chuyển thật 49.000 đ (người dùng tự làm) | ✅ Đơn `PAID`, `amount_received` đủ, mã ngân hàng `FT263063…`, `signature_verified`; hash webhook 64 ký tự, không phải `JIT_SYNC_DIRECT_API`, nên đúng đường webhook thật PayOS → Render; tiền vào 18:15:00, ghi 18:15:09; Premium hạn 02/12/2026 |
| Tạo nhà, tạo ví chung | ✅ Supabase có 1 nhà, 1 thành viên, ví mang `Idhousehold = 1`; kéo lại toàn bộ sau khi vào nhà |
| Basic mở Nhà mình | ✅ Nút Tạo nhà có nhãn Premium, vẫn thấy Tham gia bằng mã |
| Mời qua email | ✅ Hàng lời mời đúng `Invitee_idaccount`, hạn 7 ngày; máy nhận có thông báo loại 22 cùng giây, thẻ trên màn đang mở tự hiện sau 4–10 s |
| Thư mời tới hộp thư | ✅ Người dùng xác nhận nhận đủ 2 thư (bước 5.3) |
| Từ chối, mời lại | ✅ `Declined_at` có, thẻ biến mất; mời lại tạo hàng mới |
| Chấp nhận | ✅ `Used_by = 96`, hai máy đều thấy 2 thành viên; máy nhận kéo về 48 danh mục = 16 khuôn + 16 của mình + 16 của nhà, không lẫn danh mục riêng của chủ nhà |
| Góp 50.000, rút 20.000 từ máy thành viên | ✅ Mỗi lần một cặp cùng `Idfund_pair`; máy chủ nhà chỉ nhận nửa thuộc nhà, số dư 30.000 đ, Bảng góp đúng |

Hạn chế đã biết, **người dùng chốt không sửa** (hết hạn viết chương trình, 2026-11-02):
- **Góp từ ví riêng 0 đ không chặn, không hỏi lúc bấm.** Ví về −50.000 đ, cảnh báo *"Số dư ví đang âm"* chỉ tới sau. Form chọn sẵn ví Tiết kiệm 0 đ.
- **Trung tâm thông báo giữ *"Lời mời vào nhà"* sau khi đã từ chối hoặc chấp nhận** (hai dòng cũ còn đó). Chạm vào chỉ mở `/nha`.
- **Chậm trên Render:** lô 3 thao tác từ lúc bắt đầu đẩy tới hàng cuối trên máy chủ ~12 s; dữ liệu sang máy kia ~15–20 s.
- `raw_webhook_hash` không đủ để nhận đơn mẫu: `payment.repository.js:995` ghi hash của mã đơn với `signature_verified: true`.

⚠️ Bật máy ảo về ảnh cũ thì app `dat` **tự mở lại**, không cần ai bấm. Lần này nó chỉ gặp `Connection refused` vì không có `adb reverse`, nên không xoay token; đã `force-stop` ngay. Đừng đặt `adb reverse` trên máy ảo trước khi dừng app ấy.

### 🚀 Gia đình sẵn sàng đưa ra thật: phần không cần backend đã xong (2026-11-02, nhánh `TranQuangDat-backend`, đã push)

Backend còn 6 bước cần quyền Render, Supabase: `CAN-LAM/VIEC_BACKEND_CON_LAI.md` (so khoá, áp `database/45`, `46`, gộp PR, deploy, kiểm, gỡ log). APK phát hành chờ các bước ấy.

- **Backend làm trên nhánh này:** route admin xác nhận đơn chuyển thừa (66.1), `formerMembers` chỉ gồm người đã rời (64.1), chỉ mục mục tiêu trong `verify-db-indexes.js` (65.1 phần mã), hai ca phạm vi danh mục (63.2; câu đếm trên Supabase ra 0 hàng), ca 7 không gọi PayOS (66.3), hai chỗ tài liệu (66.2).
- **Kịch bản trên `flowmoney_kiem_thu`:** gia đình 2 **36 / 36**, gia đình phần 1 **50 / 50**, PR174 **24 / 24**, 66 **9 / 9**, 61 **6 / 6**, 62 **14 / 14**; unit thanh toán **81 / 81** khi khoá PayOS rỗng, unit gia đình **55 / 55**. Vitest thanh toán Admin-web 23 / 23, ESLint sạch (đo trên bản sao `1c8a77c8` đã vá). `verify-db-indexes.js` đòi SSL nên chưa chạy được trên CSDL cục bộ.
- **Soát độc lập `925c950c`:** 0 Critical, 0 Important, 6 Minor, không chặn phát hành (G122 mục *Soát 925c950c*).
- **Trên Supabase (đo chỉ đọc):** 0 nhà, 7 tài khoản (2 Premium, 5 Basic); thiếu `Idfund_pair`, `idx_transaction_fund_pair`, `uq_goal_household_wallet_active`; 0 mục tiêu trùng; quyền `household` Premium bật, Basic tắt; `household_join` Basic bật.

**Đo bản RELEASE** (229,0 MB, build `--release` qua R8, ký khoá debug vì máy chưa có `key.properties`; backend cổng 3001 trỏ `PersonFinance`, chưa nạp 64.1 và 66.1; máy ảo tài khoản 30 Chủ + Realme `dat` Thành viên, nhà thử 11, đã giải tán; 0 `ClassNotFoundException` / `NoClassDefFound` / `FATAL EXCEPTION` trên cả hai máy):

| # | Kịch bản | Kết quả |
|---|---|---|
| 1 | Cài release đè bản debug trên Realme | ✅ Giữ phiên và dữ liệu `dat`, không phải đăng nhập lại |
| 2 | Tạo nhà, tạo ví chung có mục tiêu 4.000 đ và hạn, tạo mã mời (máy ảo) | ✅ Đẩy 2 / 2 |
| 3 | Vào nhà bằng mã, có xem trước (Realme) | ✅ Trong 5 s kéo từ 1970, thấy ví chung, mục tiêu, 2 / 6 thành viên |
| 4 | Góp 1.000 đ *Tiền mặt trao tay* (Realme) | ✅ Máy ảo thấy 1.000 đ, 25 %, dòng ở Hoạt động |
| 5 | Thông báo mốc | ✅ Máy Chủ: *"Quy1 đã được 25% mục tiêu"* |
| 6 | Chi 500 đ từ ví chung, chọn danh mục nhà (máy ảo) | ✅ Realme thấy *"Thu Gia Dinh chi · Ăn uống"*, quỹ 500 đ |
| 7 | Góp 300 đ từ ví riêng, rút 200 đ về ví riêng (máy ảo) | ✅ Ví riêng −300 đ rồi −100 đ, quỹ 800 đ rồi 600 đ, đẩy 3 / 3 |
| 8 | Bảng góp, Chi tiết ví | ✅ *Còn thiếu · Còn lại · Cần góp* đúng; người đã rời hiện *"Đạt (đã rời)"*, giữ 1.000 đ |
| 9 | Rời nhà (Realme) | ✅ Dữ liệu nhà gỡ khỏi máy, Tổng số dư về **−3.518.000 đ**, 0 hàng nhà, 0 hàng chờ đẩy |
| 10 | Giải tán, gõ tên nhà xác nhận (máy ảo) | ✅ `/households/me` trả `null` |

Chưa đo: hai máy thật (máy ảo x64 thay máy thứ hai), rút tiền trên Realme (cộng vào ví riêng của `dat`, chưa có phép), thư mời trên Render, trạng thái thật trên Render + Supabase. Realme đã trả về bản debug, sao lưu trước đo ở `D:\FlowMoney-saoluu\realme-truoc-release-2026-11-02\`.

### 🔧 Vào nhà không còn chờ giãn cách — G121 dòng 16 đóng (2026-11-02, nhánh `TranQuangDat-backend`, đã push)

`76e20c8d`: `keoLaiToanBo` nhận `boGianCach`, chỉ `DieuPhoiDoiNha` bật; `dayVaCho` dùng chung `_boGianCachMotLuot`. `flutter test` **9491 pass / 10 skip** (mốc trước 9487 / 10), analyze **20**, schema v33. Thử bản sai: DI bỏ tham số, và luôn bỏ giãn cách cho mọi chỗ gọi, cả hai đều đỏ.

**Đo máy ảo** (bản debug `76e20c8d`, tài khoản thử 31 vào nhà thử 10 của tài khoản 30 qua mã mời, backend cổng 3001 trỏ `PersonFinance`, proxy làm `/sync/push` trả 500; không đo Realme vì đăng nhập tài khoản thử ở đó sẽ dọn dữ liệu của `dat`):

| Kịch bản | Kết quả đo |
|---|---|
| Đang giãn cách tới 11:09:41 sau 3 chu kỳ đẩy hỏng, bấm Tham gia lúc 11:05:40 | ✅ Trong 1 s: lượt `pull since=1970`; Nhà mình hiện ví chung và 2/6 thành viên |
| Lượt thường ngay sau đó (bật tắt mạng), đẩy vẫn hỏng | ✅ Bị chặn, không gửi `/sync/push`; 4 chu kỳ hỏng, hoãn tới 11:20:37 (bậc kế) |
| Hết hỏng, mở lại app | ✅ Khoản chờ lên server, không còn hàng `pending` |

Một chu kỳ hỏng không tự hẹn lượt sau, chỉ lượt bị chặn mới hẹn: đo chuỗi hỏng phải tự kích từng chu kỳ (bật tắt mạng). Khe còn lại: G121 dòng 16. Sao lưu CSDL máy ảo trước đo: `D:\FlowMoney-saoluu\mayao-truoc-g121-2026-11-02\`.

### 🏠 Gia đình ĐỢT 2 — mục tiêu chung trên ví chung: mã xong + soát toàn nhánh, ĐO máy ảo + Realme đạt (2026-11-02, bảng ở cuối khối)

Kế hoạch `docs/superpowers/plans/2026-11-02-gia-dinh-dot-2-muc-tieu-chung.md` (gitignore), `docs/Family/03_MUC_TIEU_CHUNG.md`, spec `specs/2026-11-01-gia-dinh-2a-toi-3-design.md` (**mục 17 = chỗ mã khác spec và `03`**). Trên nhánh dự phòng `TranQuangDat-backend`, **chưa lên `origin`, chưa áp Supabase (đơn 63.1, 65.1), người dùng thật chưa dùng được**.

- **Phạm vi:** 7 task thi công + đo; 15 commit `4caa9cb5..925c950c`; `src/Client-app/lib` 25 tệp +1.092 / −33, `test` 22 tệp +1.824 / −7, `src/Backend` 1 tệp (`database/46`) (đếm `git diff --stat`, 2026-11-02). Cách làm: Fable preflight (0 Critical · 3 Important · 14 Minor) → Sonnet viết + Opus soát từng task → Opus soát toàn nhánh qua Pull thật trên hai SQLite (*With fixes*: 0 Critical, 1 Important) → đợt sửa cuối → soát lại. Soát lại vòng sửa của Task 2, 3, 4 chạy Sonnet, lệch nếp Opus; đã ghi `Ruling:` ở sổ đợt.
- **Chức năng:** công tắc *Đặt mục tiêu* + *Số tiền mục tiêu*, *Hạn* trong form Tạo / Sửa ví chung (`KhoiMucTieuVi`); thanh tiến độ ở dòng ví Nhà mình (`TienDoGon`); khối MỤC TIÊU ở thẻ số dư Chi tiết ví (`KhoiMucTieuChiTiet`): *Còn thiếu · Còn lại · Cần góp*, nhãn *Đã đạt mục tiêu*, *Quá hạn*. Hai loại thông báo `nhaMucTieuMoc`, `nhaMucTieuDat` (enum **26**, mục 5p `NOTIFICATION_FEATURE.md`). Stitch `74ebe178…`, `7b5f0f89…`.
- **Dữ liệu:** hàng `goal` có `idhousehold` + `walletId`; tiến độ chiếu số dư ví qua `GoalEntity.progress`, không đọc `currentAmount` (`household/domain/muc_tieu_chung.dart`). Schema giữ **v33**, payload giữ 23 khoá. `GoalDao.getAll` / `watchAll` vẫn lọc `idhousehold IS NULL`.
- **Backend:** `database/46_add_goal_household_wallet_unique.sql` đã áp `flowmoney_kiem_thu`, `PersonFinance` (phép đích danh, sao lưu `D:\FlowMoney-saoluu\PersonFinance-truoc-46-2026-11-02.dump`, 0 hàng trùng trước khi áp); **chưa Supabase**. Kịch bản `chay_kiem_gia_dinh_2.js` **32 / 32**, `chay_kiem.js` **50 / 50**.
- ⚠️ **Bốn chốt hỏng im lặng (spec 17):** (1) tắt rồi bật lại khi lệnh xoá còn `pending` phải **hồi sinh** hàng: server chạy lệnh tạo trước lệnh xoá nên hàng mới vướng chỉ mục; (2) `purgeOlderThan` phải truyền `giuLoai` hai loại mục tiêu, thiếu là *"đã đạt"* báo lại mỗi 90 ngày; (3) `loadMucTieuNha` trả rỗng lúc `syncing`, thiếu là người mới vào nhận mốc cũ; (4) lượt kéo không đè hàng mục tiêu của nhà đang `pending` (`GoalDao.upsertKeoVe`) và `conflict` trên hàng ấy phải xin kéo toàn bộ.
- **Số đo (phiên chính, Head `925c950c`):** `flutter test` **9487 pass / 10 skip, 0 fail** (mốc trước đợt 9358 / 10); `flutter analyze` **20**; schema **v33**. Mô phỏng hai máy qua Pull thật: 19 xanh, 1 đỏ đúng khe G122 dòng 2. ⚠️ Commit cuối `925c950c` (resolver xin kéo toàn bộ khi `conflict` trên mục tiêu của nhà) **chưa qua soát độc lập**, chỉ có test + mô phỏng; soát hẹp trước khi push.
- **Nợ:** **G122** mới (khe đồng bộ, chưa tái hiện trên máy); G121 dòng 12 đóng; G120 dòng 5 hẹp lại còn ngân sách. Đơn mới **65** (`CAN-LAM/VIEC_BACKEND_CON_LAI.md`).
- **Đo (2026-11-02, bản debug, backend worktree cổng 3001 trỏ `PersonFinance`, máy ảo tài khoản 30 Chủ nhà + Realme `dat` Thành viên, nhà thử 9, đã giải tán; APK `b3f69109`, các mục đánh dấu ² đo lại trên `7a7bf1b1`; APK cuối cài lên hai máy là `925c950c`, SHA-1 `5fd9865b…`, chỉ khác ở resolver và test):**

| # | Kịch bản | Kết quả đo |
|---|---|---|
| 1 | Chủ bật mục tiêu 1.000.000 đ | Đạt: 0 % hai máy, hàng lên server đúng `Idhousehold`, `Idwallet` |
| 2 | Thành viên góp 300.000 đ (tiền mặt trao tay) | Đạt: 30 % hai máy, cả hai nhận *"QuyDo đã được 25% mục tiêu"* |
| 3 | Thành viên chi 100.000 đ | Đạt: lùi 20 %, không báo lại |
| 4 | Góp +600.000 rồi +200.000 đ | Đạt: 80 % chỉ báo *75%*; đủ thì *"đã đạt mục tiêu"* hai máy, thanh đầy, nhãn |
| 5 | Quá hạn (đẩy đồng hồ máy ảo +25 giờ) | Đạt: nhãn ở dòng ví, *MỤC TIÊU (QUÁ HẠN)*, thanh cam, không *Cần góp* |
| 6 | Chủ tắt | Đạt: hộp đúng câu, tiền giữ, `Delete_at` trên server, thẻ mất hai máy |
| 7 | Bật lại sau khi đã đồng bộ | Đạt: id mới, 33 %, mốc 25 đã vượt không báo |
| 8 | Mất backend (gỡ `adb reverse`), tắt + bật lại, nối lại | Đạt: 2/2 đẩy, cùng id, 0 `UNIQUE_VIOLATION`, Realme thấy số mới. **Chỉ phủ lô chưa gửi** |
| 9 | Người mới vào khi 83 % (tài khoản thử 31) | Đạt: thẻ đúng, trung tâm *"Chưa có thông báo nào"*, 0 lần bắn |
| 10 | Xoá ví còn mục tiêu | Đạt: từ chối đúng câu; tắt rồi xoá được |
| 11² | 360 dp, a và b đều 13 chữ số | Đạt: Realme dòng ví, Chi tiết một dòng, không sọc |
| 12 | Tắt nhóm *Gia đình* | Đạt: 0 hàng khi tắt; bật lại báo một lần *"đã đạt"* (spec 17.2) |
| 13 | Chủ đổi số tiền | Đạt: hai máy đổi, 50 % không báo lại |
| 14 | Thành viên mở Chi tiết ví | Đạt: có khối, không nút sửa |
| 15 | Sửa mục tiêu đã quá hạn, chỉ đổi số tiền | Đạt |
| Thêm² | Ô tiền không viền, ví lưu trữ không *Cần góp*, biểu tượng heo, mô tả nhóm hai dòng ở 360 dp | Đạt |
| Thêm | `/goals` của tài khoản thành viên | Đạt: 0 mục tiêu |

Dữ liệu `dat`: khoản góp đo bằng tiền mặt trao tay, không đụng ví riêng; Tổng số dư giữ **−3.518.000 đ**; sao lưu `D:\FlowMoney-saoluu\realme-truoc-dot-2-2026-11-02\`. **Chưa đo:** máy thật thứ hai, bản release, Q2 (hai máy Chủ), khe G122, câu xoá ví khi công tắc đã tắt chưa Lưu (chỉ test).
- **Giữ số (đếm lại 2026-11-02):** lỗ hổng kế tiếp **G123**, test quét kế tiếp **43**, đơn kế tiếp **66**.

### 🏠 Gia đình ĐỢT 1B — màn hình cho ví chung, góp / rút, hoạt động, danh mục của nhà: mã xong + soát toàn nhánh, ĐO máy ảo + Realme đạt (2026-11-02, bảng ở cuối khối)

Kế hoạch `docs/superpowers/plans/2026-11-01-gia-dinh-dot-1b-man-hinh.md` (gitignore), spec `specs/2026-11-01-gia-dinh-2a-toi-3-design.md` (**mục 16 = chỗ mã 1B khác spec**, kèm bảng *Quyết định về Stitch* và mọi `Ruling:`). Trên nhánh dự phòng `TranQuangDat-backend` (client + backend). **Trạng thái đúng chữ: mã xong, Opus soát toàn nhánh (0 Critical, 3 Important đã sửa, soát lại đạt); Task 13 đo máy ảo + một máy thật (Realme, 360 dp) bản debug đạt 2026-11-02, bảng ở cuối khối. Chưa lên `origin`, chưa áp Supabase, nên người dùng thật chưa dùng được.**

- **Phạm vi:** 12 task thi công + Task 13 đo; 28 commit `503fc9d5..9f4e5e97` (đếm `git rev-list --count`, 2026-11-02) gồm 1 commit backend `6684cc6c` và 1 commit chỉ sửa `CLAUDE.md`; `src/Client-app/lib` 67 tệp +5.125 / −158, `test` 56 tệp +6.182 / −14 (`git diff --stat`, 2026-11-02). Cách làm: Fable preflight (0 Critical · 7 Important · 21 Minor, đã vào kế hoạch) → Sonnet viết + Opus soát từng task → Opus review toàn nhánh (*With fixes*) → đợt sửa cuối 9 commit `da8084be..9f4e5e97` → soát lại (mục 1–8 đạt, mục 9 chỉ còn phần sheet 13 chữ số, park).
- **Màn mới (mười trang `household/presentation/pages/`, route gốc ngoài shell):** khối **Ví chung** ở Nhà mình (tổng quỹ + danh sách + lối vào Hoạt động / Danh mục; giữ bố cục lát 2 đã đo) · Tạo / Sửa ví chung · **Chi tiết ví chung** (tab Giao dịch · Bảng góp; nút Chi / Thu / Góp / Rút theo vai) · **Góp vào quỹ / Rút về ví riêng** (một trang hai chế độ) · **Hoạt động** (lọc người, ví; chạm mở sheet sửa / xoá) · **Danh mục của nhà** (ba tab, thêm / sửa, không xoá) · hộp **hỏi lại khi Rời nhà / Giải tán còn hàng chưa đẩy** (điều kiện chặn phát hành của 1A đã đóng). Form **Thêm giao dịch chế độ nhà** (`CheDoNhaForm`) dùng lại `AddTransactionPage`. 12 màn Stitch (8 của 2026-11-01 + 4 thêm phiên 32), bảng xử lý ở spec 16.1.
- **Số liệu cá nhân:** nhãn ảo *"Góp quỹ gia đình"* / *"Rút quỹ gia đình"* ở các khối gom theo danh mục (`nhanAoQuy`, chỉ tầng gom); `thuNhapCua` không gồm nửa rút (`laRutQuy`, `ANALYTICS_FEATURE.md` 3.24); mở nửa riêng từ Sổ giao dịch / Chi tiết ngân sách thì sửa / xoá đi theo **cả cặp**; `laGhiChuMay` nhận thêm hai tiền tố góp / rút.
- **Quyền:** `MaQuyen.walletBalanceAdjustment` áp cho ví chung (`PREMIUM_FEATURE.md` 8.2); kiểm lại vai lúc Lưu bằng **một** helper `household/application/quyen_hien_tai.dart` cho bốn form.
- **Backend (nhánh dự phòng):** `validateEntityScope` từ chối khoản trỏ danh mục sai phạm vi (`HOUSEHOLD_SCOPE_MISMATCH`, `6684cc6c`); kịch bản `chay_kiem_gia_dinh_2.js` **24 / 24** và `chay_kiem.js` **50 / 50** trên `flowmoney_kiem_thu` (đo trong đợt). Đơn **63.2** cập nhật theo bản vá này; đơn mới **64** (`formerMembers` chứa người đang ở / một người nhiều lần — `addMember` luôn tạo hàng mới; client đã khử trùng khi đọc `/me`, `658edf45`).
- **Số đo (phiên chính, 2026-11-02, Head `9f4e5e97`):** `flutter test` **9358 pass / 10 skip, 0 fail** (mốc trước đợt 9007 / 10); `flutter analyze` **20** (mức nền); schema **v33** (đợt không đổi bảng Drift). Toàn bộ chạy ở `da8084be` cho ra +9331 ~10 (5:45); sau đợt sửa cuối thêm ca nên số cuối là 9358.
- **Nợ mới:** **G121** (nợ còn lại của đợt, mười bảy dòng, hai dòng cuối do đo lộ ra) và **G119** ca 7; **G120** dòng 3, 6, 12, 16, 17 cập nhật — `CLIENT_APP_KNOWN_GAPS.md`. Nợ bắt buộc xét ở Đợt 2 (`03`): `xoaViChung` chưa chặn mục tiêu của nhà trỏ ví.
- **Đo Task 13 (2026-11-02, APK `9f4e5e97` SHA-1 `ef8b718a…`, backend worktree cổng 3001 trỏ `PersonFinance`, máy ảo tài khoản 30 Chủ nhà + Realme `dat` Thành viên, nhà thử 8, đã giải tán):**

| Kịch bản | Kết quả đo |
|---|---|
| 1. Chủ tạo hai ví chung, neo | Đạt: số dư và tổng quỹ 1.500.000 đ khớp hai máy |
| 2. Thành viên góp từ ví riêng | Đạt: khoản nhỏ 10.000 đ, Chủ thấy sau vài giây, hai nửa cùng `Idfund_pair` trên server |
| 3. Thành viên chi | Đạt: số dư, Bảng góp, Hoạt động đúng hai máy |
| 4. Chủ sửa khoản của Thành viên | Đạt: server giữ `Idaccount` = 10, Realme nhận |
| 5. Chủ xoá khoản góp | Đạt: Chủ chỉ có nút Xoá; hai nửa xoá trên server; ví riêng trả đúng; thông báo *"Khoản góp đã bị xoá"* |
| 6. Thành viên sửa danh mục nhà | Đạt: `Create_by` giữ 30, `Idhousehold` giữ |
| 7. Offline góp rồi bị mời ra | Đạt: thông báo *"Chưa góp được vào quỹ"*, ví riêng đúng số (mất mạng giả bằng proxy) |
| 8. Rời nhà còn hàng chưa đẩy | Đạt: hộp nêu *1 khoản của nhà, 1 khoản góp* + câu trả tiền; Vẫn rời: tiền về ví, hai hàng không lên server (proxy chặn `/sync/push`) |
| 9. Thống kê cá nhân | Đạt: nhãn Góp / Rút quỹ ở thác nước và chip, không có khoản chi của nhà ở Trang chủ, Phân tích. Con số *Thu nhập* của `thuNhapCua` trên máy chưa đọc riêng: phủ bằng ca test |
| 10. Quyền | Đạt: Chỉ xem không nút, Sổ chặn Sửa / Xoá + vuốt; nhà chỉ xem đo bằng proxy đổi trạng thái `/me` (đường server thật từ Premium hết hạn chưa đo). Trần 10 ví không chạm trên máy, có ca test |
| 11. 360 dp | Đạt: 14 chữ số, 13 chữ số, tên dài ở Nhà mình, Chi tiết ví. Sheet Hoạt động 13 chữ số và bản release chưa nhìn |
| Thêm | Đạt: chuyển giữa ví, đối soát, từ chối xoá ví còn giao dịch, lưu trữ ví, sửa / xoá cặp từ Sổ, form thường khoá chiều với nửa đã rời, vào lại nhà không trùng ở bảng lọc, giải tán hai bước. Log `HOUSEHOLD_SCOPE_MISMATCH`: 0 dòng |

Dữ liệu `dat` trên Realme: khoản thử đã xoá qua hộp cặp, Tổng số dư về đúng −3.518.000 đ như trước đo; sao lưu `D:\FlowMoney-saoluu\realme-truoc-1b-2026-11-02\`. Chưa đo: máy thật thứ hai, G120 #17 (`/me` trễ so Premium). Lỗi đo lộ ra: G121 dòng 16, 17.
- **Giữ số (đếm lại 2026-11-02):** lỗ hổng kế tiếp **G122**, test quét kế tiếp **43**, đơn kế tiếp **65**. Tài liệu đã cập nhật: spec mục 4, 6, 7, 8, 15–16, `Family/02A`, `Family/04`, `SYNC_DOCUMENTATION.md` (đợt 1B), `KIEN_TRUC_CLIENT_APP.md` (mục 3), `ANALYTICS_FEATURE.md` 3.24, `PREMIUM_FEATURE.md` 8.2, `CAN-LAM/VIEC_BACKEND_CON_LAI.md` (63.2, 64.1).

### 🏠 Gia đình ĐỢT 1A — nền dữ liệu cho ví chung và góp quỹ: mã xong, chưa có màn, chưa đo máy thật (2026-11-01)

Kế hoạch `docs/superpowers/plans/2026-11-01-gia-dinh-dot-1a-nen-du-lieu.md` (gitignore), spec `specs/2026-11-01-gia-dinh-2a-toi-3-design.md` (mục 15 = chỗ mã khác spec). Đợt này chỉ làm tầng dưới: **không màn hình mới, không chỗ nào trong giao diện gọi `GopQuyService`**; đường ghi vào nhà từ UI là việc đợt 1B.

- **Phạm vi:** 11 task, dải `2c18bf77..1b7306ce` = **40 commit** (đếm `git rev-list --count`, 2026-11-01), 39 commit tới `9cfca7bd` + 1 commit sửa hồi quy (`1b7306ce`, khối 1b bỏ giao dịch đang bị chặn). Cách làm: Fable preflight → Sonnet thi công + Opus soát từng task → Opus review toàn nhánh (*With fixes*: 2 Important, 5 Minor mới, 21 Minor cũ) → đợt sửa 16 commit (`d8f67972..9cfca7bd`) → soát lại: mọi finding đã xử lý, thêm 1 Important mới do chính đợt sửa (vòng nóng khối 1b) → sửa một dòng + một ca.
- **Dữ liệu:** Drift **v33** — cột `transactions.fund_pair_id`, **đi qua đồng bộ** (khoá payload `idfund_pair`; không phải cột cục bộ, quét 15 không áp). Payload giao dịch nay **15** khoá (đếm 2026-11-01 từ `sync_payload_contract_test.dart`).
- **Backend (nhánh dự phòng, `TranQuangDat-backend`):** `database/45_add_transaction_fund_pair.sql`, `schema.prisma`, `sync.repository.js` (**server không bao giờ gỡ mã cặp**), `sync.service.js` (mã cặp trên `Transfer` ⇒ `HOUSEHOLD_SCOPE_MISMATCH`; khoản có mã cặp chỉ người ghi sửa, Chủ nhà chỉ xoá; `laXoa = operation === 'delete'`; sửa `isNewTx`). Kịch bản `KIEM-THU/chay_kiem_gia_dinh_2.js` 21 / 21, hồi quy `chay_kiem.js` 50 / 50 (đo trong đợt, CSDL `flowmoney_kiem_thu`).
- **Migration 45:** **đã áp `PersonFinance`** (phép đích danh của người dùng), sao lưu trước ở `D:\FlowMoney-saoluu\PersonFinance-truoc-45-2026-11-01.dump` (267 KB, 30 bảng; bảng `transaction` 253 hàng trước = sau). **CHƯA áp Supabase** — đơn **63.1** (`CAN-LAM/VIEC_BACKEND_CON_LAI.md`): phải áp TRƯỚC khi gộp / triển khai nhánh này, vì `schema.prisma` có `idfund_pair` và `npm install` tự `prisma generate`, thiếu cột là `P2022`. Đơn **63.2**: server chưa kiểm phạm vi danh mục của khoản nhà (suy từ mã, chưa đo).
- **Client (mảng `household` + chạm các mảng khác):**
  - `domain/`: `loai_khoan_nha` (phân loại khoản qua `fundPairId`, một định nghĩa), `so_lieu_nha` (tiền vào quỹ / chi của nhà), `bang_gop`; `quyen_nha` tách `quanLyViChung` / `ghiKhoan` / `chuyenGiuaViChung` / `suaDanhMuc` + `duocSuaKhoanNha` / `duocXoaKhoanNha` (có `laChuyen`) — đóng G113 nợ 6. (`ghi_chu_gop_quy` — tiền tố ghi chú nửa riêng — nằm ở `transaction/domain/`, **không** ở `household/domain/`; sửa 2026-11-02.)
  - `application/`: `GopQuyService` (hai nửa trong **một** giao tác Drift), `GopQuyConflictResolver` (nghe `pushResultStream`; gỡ cả hai nửa khi nửa nhà bị từ chối; `ROLE_FORBIDDEN` ⇒ trả bản server + `keoLaiToanBo`; bộ gỡ khi Chủ nhà xoá; `traVeKhiBoNha`), `DieuPhoiDoiNha` thêm `NhaDaDoc` + `truocKhiDon`.
  - `data/`: `DuLieuNhaRepository(Impl)` (ví chung, khoản của nhà, `suaViChung` giữ số dư hiện tại trong một giao tác), `them_giao_dich_nguon_nha` (nguồn form đọc danh mục của nhà). Danh mục của nhà: sửa giữ `idhousehold`, không chuyển phạm vi, không sống lại hàng đã xoá (đóng G113 nợ 3).
  - `core/sync`: `nhaPhien` thu gom hàng của nhà do người khác ghi (đóng G113 nợ 4); năm mã `HOUSEHOLD_*` không tính chu kỳ hỏng; `SyncEngine.dayVaCho`; Pull giữ lệnh xoá chưa đẩy của giao dịch (`upsertKeoVe`). `core/auth/don_tai_khoan_khac.dart`: dọn nhà cũ, trả tiền, tính lại ví nhà (đóng G113 nợ 2: `pending` của nhà không bị xoá khi kho nhà vắng).
  - `notification`: 2 loại mới `gopQuyBiTraVe` · `gopQuyBiXoa` (enum nay **24** giá trị, đếm 2026-11-01), cả hai `luonBao`; mục 5o `NOTIFICATION_FEATURE.md`.
  - Chạm mảng khác: `khoaNhomCua` (hoá đơn lặp) và `xetGan` bỏ khoản có mã cặp; `SoDuViService` đặt neo cùng giao tác với `taoViChung`.
- **Số đo:** `flutter test` **9007 pass / 10 skip**, `flutter analyze` **20** (mức nền) — đo 2026-11-01 trên `1a28d9fe` (nhánh này; `TranQuangDat` vẫn 8737 / 10 skip, schema v32). Test mới đáng đọc như tài liệu: `test/features/household/application/gia_dinh_vong_doi_test.dart` (hai máy giả + server giả bám `sync.service.js`: góp → sửa → xoá → bị mời ra → từ chối), `test/core/sync/thu_gom_day_hang_nha_test.dart`.
- **Chưa làm / điều kiện cho 1B** (ảnh chụp cuối 1A; các mục (1), (3), (4), (5), (6) đã làm ở 1B — khối 1B ở trên, spec mục 16): (1) **không có màn nào**; (2) **chưa đo trên máy thật** — chỉ test và hai máy giả, đừng ghi "đạt trên máy"; (3) điều kiện chặn phát hành: hộp hỏi lại khi `LoiNha(hangChuaDay)` phải nêu rõ hàng nào mất rồi gọi `boQuaHangChuaDay: true` (nếu không, người có hàng bị từ chối không rời được nhà); (4) bộ chọn danh mục `/add/category` đọc danh mục **cá nhân** — 1B cần màn chọn riêng hoặc tham số phạm vi; (5) `DieuChinhSoDuService` ghi `idaccount` của ví, không `idhousehold` — mở đối soát ví chung phải đi theo phiên + nhà; (6) chặn trần ví ở nút Tạo ví chung; không dùng `WalletRepository.setArchived` / `deleteWallet` cho ví chung. Các dòng `ghi cho 1B` còn lại nằm trong bàn giao phiên 31 và sổ đợt đã chép ra `C:/Users/tadd1/AppData/Local/Temp/flowmoney-phien31-so-dot-1a/` (`progress.md`, `review-toan-nhanh.md`).
- **Nợ mới:** **G119** (lệch hai nửa khoản góp khi sửa / xoá bị từ chối, đẩy mất phản hồi, `markSynced` đè lệnh xoá) và **G120** (các nợ còn lại của đợt, mỗi nợ một dòng) — `CLIENT_APP_KNOWN_GAPS.md`. G113 nợ 2, 3, 4, 6 đóng.
- **Giữ số:** lỗ hổng kế tiếp **G121**, test quét kế tiếp **43**, đơn kế tiếp **64**. Tài liệu đã cập nhật: `SYNC_DOCUMENTATION.md` (4.2, 4.7, 2.4, 2.6, 3.3), `NOTIFICATION_FEATURE.md` (5o), `Family/02A`, `Family/04`, spec mục 15.

### 🔀 Gộp `main` @ `1c8a77c8` (2026-11-02, PR #178, commit gộp `bb895d12`, đã push): backend báo xong đơn 61, 62; client soát

Vào cả `TranQuangDat` lẫn `TranQuangDat-backend` (nhánh phụ gộp `TranQuangDat`, mã 61, 62 đã trùng từ trước; chỉ thêm Admin-web, dòng log `index.js`, tài liệu; backend đang chạy không cần khởi động lại). Cây `src/Client-app` không đổi hash nên không chạy lại `flutter test`; check-ignore không khớp; không migration.

| Việc | Kết quả client đo | Kết luận |
|---|---|---|
| 61.1–61.4 | Mã trùng từng dòng với `ban_sua_61.patch`; `chay_kiem_61.js` 6 / 6 | Đạt |
| 61.5 | Đọc Supabase: 0 / 0 / 0 / 0 / 0; bảng `household` trên đó chưa có hàng nào. `PersonFinance` chưa dọn (dev) | Đạt |
| 62.1–62.5 | Mã trùng từng dòng với `ban_sua_62.patch`; `chay_kiem_62.js` 14 / 14; `grep` đúng phạm vi 0 dòng; `OVERPAID-CONFIRMED-*` 0 dòng | Đạt |
| 62.1 phần tay | Admin-web, locale, ba tài liệu đã sửa; còn `PAYMENT_WORKFLOW_SPEC.md:173` | Gần đạt → 66.2 |
| 62.6 | Bốn câu có trả lời; câu 4 *"vẫn có thể gửi"* là suy đoán, không đo, nhưng 62.3 chịu được cả hai trường hợp | Đạt |
| 52.4 | Mới có dòng log, chưa deploy, chưa đọc Render | **Chưa** |
| 60.3 | Backend ghi chưa làm | Chưa (tuỳ chọn) |

**Lỗi mới:** 66.1 nút Đồng ý / Từ chối ở Admin-web luôn 404 với đơn của khách (token admin mang `idaccount` của admin, chạy thật qua `confirmUpgrade` với repository giả); 66.2 `Project.md` mất mục (12); 66.3 ca 7 `admin.payment` gọi PayOS thật, thiếu sót của bản vá client. Đã giao kèm `KIEM-THU/ban_sua_66.patch` + `chay_kiem_66.js` (thử trên bản sao `1c8a77c8`: 3 / 9 → 9 / 9; 61 đạt 6 / 6, 62 đạt 14 / 14; vitest payment 23 / 23, ESLint sạch; unit không `.env` chỉ còn ca 4, 11, 12 cần CSDL). Tệp việc chọn hướng admin xử lý hộ đơn chuyển thừa (client đề xuất, PO chưa trả lời); 60.3 tuỳ chọn đã bỏ khỏi tệp việc (người dùng: chỉ việc cần làm mới vào tài liệu). `ban_sua_61`, `ban_sua_62` đã xoá vì đã áp.

**Chưa chạy:** `chay_kiem_pr174.js`, `verify:household` (cần mật khẩu postgres cho `flowmoney_kiem_thu`; PR chỉ đổi một dòng `household.controller.js`); unit `payment` chỉ chạy không `.env` (76 / 81: ca 4, 11, 12 cần CSDL, ca 7 cần PayOS, cộng ca cha), cố ý không chạy với `.env` vì chạm Supabase và PayOS thật; vitest, ESLint Admin-web chạy được trên bản sao đã vá (dòng trên), chưa chạy riêng trên mã PR.

⚠️ **Ảnh hưởng G94 (62.6):** webhook của kênh trỏ về Render, tài khoản nhận là tài khoản cá nhân thật, không có Sandbox. Đơn tạo từ backend dev nằm ở CSDL dev, nên webhook tới Render chỉ nhận *"Đơn hàng không tồn tại"* (200, không làm gì). Đo tiền thật trên dev chỉ đi được đường JIT (đọc mã, chưa đo). Đo trọn webhook phải đi app → Render → Supabase.

### 🌿 Nhánh dự phòng `TranQuangDat-backend` (2026-11-01 phiên 30)

Người dùng yêu cầu: worktree `.superpowers/backend-worktree`, nhánh `TranQuangDat-backend`, để client tự sửa backend cho xong phần gia đình; backend chưa xong thì **lấy nhánh này làm nhánh chính**. Sửa backend CHỈ trong đó; `src/Backend` của `TranQuangDat` vẫn theo quy tắc 1. Worktree cố ý không có `.env`: chạy bằng biến môi trường trỏ CSDL cục bộ. Đã áp bản vá đơn 61 + 62, chưa push. Migration vẫn xin phép đích danh theo từng CSDL (`PersonFinance` đã được phép cho `Idfund_pair`; Supabase thì không).

### 💳 PayOS (G94 + Premium Task 16) — đo đạt bằng webhook tự ký, chưa có giao dịch ngân hàng thật (2026-11-01 phiên 30)

**Đo trên:** máy ảo (tài khoản thử 30, debug + release) + Realme (`dat`, 360 dp), backend `13fddd09` trên `PersonFinance`; 14 liên kết thật trên kênh PayOS, không ai chuyển tiền. Bảng đủ ở `PREMIUM_FEATURE.md` mục 6. 0 tệp `src/` đổi.

- **Đạt:** QR + lưu ảnh (cả release) · MB Bank *Quét từ ảnh* (người dùng đọc) · đủ tiền, gia hạn cộng từ hạn cũ · chuyển thừa *Đồng ý* / *Từ chối* · chuyển thiếu · admin hoàn tiền, màn tự đổi · hết hạn · đồng hồ không tự chuyển màn khi mất mạng · huỷ trên PayOS thật · mất mạng giữa chừng · sai chữ ký · phát lại · trả muộn · hạ cấp theo giờ máy.
- **Chưa đo:** đoạn ngân hàng → PayOS → webhook · nhánh `PAID` của JIT · hoàn tiền ngân hàng · OnePlus · máy thứ hai · Trợ lý AI có mô hình khi vừa nâng cấp.
- ⚠️ **Kênh trong `.env` trả tài khoản MB tên NGUYEN PHU BAO** (trùng tên người làm backend, chưa ai xác nhận), không có dấu hiệu là kênh thử: đừng chuyển thử vào QR này nếu không chủ ý.
- **Đơn 62** (`CAN-LAM/VIEC_BACKEND_CON_LAI.md`, kèm `KIEM-THU/ban_sua_62.patch`, `chay_kiem_62.js`, `webhook_tu_ky.js`; thử trên bản sao: 4 / 14 → 14 / 14, 78 ca unit thanh toán pass): 62.1 **CAO** dự phòng tài khoản cá nhân khi PayOS không trả thông tin nhận tiền · 62.2 JIT bỏ qua số tiền (chạy bằng PayOS giả, chưa có phản hồi thật) · 62.3 webhook tới đơn đã huỷ · 62.4 hai dòng giao dịch · 62.5 múi giờ `paid_at` · 62.6 xác nhận kênh + URL webhook, cần để đóng G94. Sau khi backend áp: chạy lại `chay_kiem_62.js`, `src/Backend` client không sửa. **G118** mới (client, mức thấp).

### 🏠 Gia đình LÁT 2 — đo Realme + máy ảo: đạt, hai lỗi đã sửa (2026-11-01 phiên 29)

**Đo trên:** Realme (`dat`, Premium, bản debug, màn 360 dp) + máy ảo `FlowMoney_16G` (tài khoản thử 30 Basic, 31), backend `13fddd09` trên `PersonFinance`. ⚠️ **Một máy thật + một máy ảo**: spec đòi hai máy thật, OnePlus không có mặt. Socket giữa hai thiết bị là thật. Kiểm mã hoá 52.3 trước khi bật: `localhost`, 197 trường, 0 lỗi. Di trú v31 → v32 trên dữ liệu thật của Realme: giữ đủ hàng, tổng −3.518.000 đ trước và sau buổi đo, cuối buổi 0 hàng ví `pending`.

| Đường | Kết quả |
|---|---|
| Tạo nhà · Basic bị chặn tạo (nhãn PREMIUM, sang Nâng cấp) | ✅ |
| Mã mời · xem trước · tham gia (chữ thường tự thành hoa, kéo lại từ 1970) | ✅ |
| Đổi vai · máy kia nhận vai mới | ✅ |
| Chuyển chủ cho Basic → *chỉ xem*, nút Mời khoá · chuyển về → hoạt động lại | ✅ Realme tự đúng khi hết cửa sổ giãn cách 30 s |
| Mời ra · rời nhà (dữ liệu nhà gỡ sạch, ví riêng giữ) | ✅ cả hai máy |
| Thẻ lời mời + thông báo khay (cả ColorOS) · chạm thông báo về `/nha` · từ chối · chấp nhận | ✅ tới trong 5 s; G117: khay giữ dòng cũ |
| Thẻ khi đang là Chủ: khoá kèm *"Chuyển quyền chủ nhà hoặc giải tán trước."* | ✅ chữ nút cụt → G116 |
| Giải tán hai bước, gõ tên (máy kia tự về sau 3 s) | ✅ 58.3 hết khi chạy thật |
| Ví chung qua API về máy kia, không lẫn Trang chủ · Sổ · Quản lý ví | ✅ ≤ 8 s |
| Đổi tài khoản A → B → A (chạy trên máy ảo để không xoá dữ liệu cục bộ của Realme) | ✅ |
| G114: lượt kéo đầu của A bị chặn → lượt sau vẫn từ 1970, về đủ | ✅ |
| Ví seed trùng tên: dòng nhắc → *Gộp* hai ví | ✅ |
| Telex ở ô mã mời (`ddaasseess` ra `DDAASSEE`) | ✅ Realme |
| Màn Nhà · Quản lý · Mời ở 320 dp (máy ảo), 360 dp (Realme) | ✅ 0 điểm tràn |
| Ô Email khi gõ Telex | ❌ → G116 đã sửa, đo lại đạt |
| Thư thật | ✅ Brevo gửi tới `tadd1632004(+flowmoney)@gmail.com`, người dùng xác nhận đã nhận cả ba |

Người dùng xác nhận không chạm Realme trong 12:13–12:50, nên các bước đạt trên là do adb. **Sau đo:** `flutter test` **8737 pass / 10 skip / 0 fail**, `flutter analyze` **20**. **Chưa đo:** máy thật thứ hai · TalkBack · bản release · cỡ chữ lớn trên Realme. Chi tiết: G116, G117 `CLIENT_APP_KNOWN_GAPS.md`.

**Soát backend sau buổi đo (đo thật chat stream, đơn 61):** Dừng nay tới server và `: ping` có thật (G96 hai vế xong). Lộ thêm: Gemini quá 60 s thì luồng treo không có `done` (**61.2 CAO**, app chờ hết trần 120 s), Dừng bị đếm là lỗi LLM (61.3), cửa sổ cầu dao không reset (61.4), email có dấu (61.1), hàng sót của nhà giải tán trước 57.6 (61.5; 2 ví, 2 giao dịch, 26 danh mục trên `PersonFinance`, Supabase chưa đọc được). Bản vá đã thử + kịch bản 6 ca ở `CAN-LAM/KIEM-THU/`. Vế *câu dài cụt* của G96 (`maxOutputTokens` nay 4096) chưa đo lại vì Gemini 503 suốt buổi.

### 🏠 Gia đình LÁT 2 (tám màn) + G113 nợ 1, 5, 7, 8, 9, 11 + G114 — mã xong, máy ảo đạt (2026-11-01 phiên 28; đo máy thật: khối trên)

✅ **40 commit** `a2c58234..cbe89339` (đếm `git rev-list --count a2c58234..HEAD`, 2026-11-01; 101 tệp `src/` đổi, `git diff --stat`), nhánh `TranQuangDat`, đã push 2026-11-01 (phiên 29). Thi công kiểu agent con (Fable soát kế hoạch, Opus soát từng task + review toàn nhánh, Sonnet thi công); hai kế hoạch `plans/2026-10-31-gia-dinh-lat-2-man-hinh.md` + `…-g113-no-1-9.md` (gitignore), sổ ở `.superpowers/sdd/2026-10-31-*`. **Số đo 2026-11-01:** `flutter test` **8732 pass / 10 skip / 0 fail** (+223 so với 8509 đầu đợt), `flutter analyze` **20** (mức nền); mốc giữa đợt 8713 ở `a102173a`.

- **Màn hình** (mảng `household/presentation/`, **23 tệp** đếm 2026-11-01: `bloc/` 3 cubit · `pages/` 5 trang · `widgets/`): Nhà mình (ba trạng thái: chưa có nhà · Chủ · Thành viên / Chỉ xem, thẻ *Lời mời đang chờ*) · Tạo nhà · Mời thành viên (mã, chia sẻ, email, huỷ, chip vai) · Tham gia bằng mã (nhận nguyên tin chia sẻ) · Quản lý thành viên (đổi vai, chuyển chủ, mời ra, giải tán hai bước). Năm hộp xác nhận `hop_xac_nhan_nha.dart`. **Drawer tám mục** (*Nhà mình* thứ năm), route gốc `/nha*` ngoài shell. Mảng nay có 7 tệp `domain/` · 7 `data/` · 1 `application/` · 23 `presentation/` · 29 tệp test (đếm 2026-11-01).
- **Quyền:** `MaQuyen` 22 → **24** (`giaDinh` đóng khi thiếu khoá, `thamGiaNha` mở khi thiếu khoá, không vào đặc quyền Premium); `PREMIUM_FEATURE.md` 8.11. **Thông báo:** loại thứ **22** `loiMoiNha`, nhóm thứ **tám** `giaDinh` (`NOTIFICATION_FEATURE.md` 5n); bộ quét chốt phiên (`quetKhiRanh`, `stop()` xoá lượt bù). Quét **42** `household/divider_co_mau_test.dart`; số kế tiếp **43**.
- **G113 / G114 / G115:** nợ 1 (neo ví nhà mang `idhousehold`, chỉ máy tạo ví đặt neo), 5, 7, 8, 9 (số dư ví nhà là cache cục bộ), 11 + lỗ hổng 1 vế (c) (dấu bền *đã xử lý tới nhà X*) + lỗ hổng 3 (phép dọn xoá cả hàng trỏ ví sắp xoá) đóng; **G114** (đổi tài khoản mà lượt kéo đầu hỏng) mở và đóng cùng ngày `a5ef5111`; **G115 mới, mở** (`scan` đang chạy lúc `stop()`). Còn mở: lỗ hổng 1 vế (a), (b); nợ 2, 3, 4, 6, 10, 12, 13, 14, 15; các dòng triage `N` ở thân G113.
- **Máy ảo 411 dp** (`FlowMoney_16G`, backend `8e3b4e48` trên CSDL tạm, báo cáo `.superpowers/may-ao-lat-2/bao_cao.md` + `bao_cao_lan2.md`): bảng 18 dòng — **16 đạt trọn · 2 đạt một phần** (8: `am start` không có deeplink URL, `force-stop` xoá khay, đo bằng `kill -9`; 17: neo ví nhà chưa có đường tạo) · 0 lỗi chức năng. Lần đo giao diện thứ hai bắt thêm chip *Thành viên* cắt chữ ở cỡ chữ lớn, nút giải tán tràn 320 dp, gợi ý ô Email đen — sửa ở `cbe89339`, **chưa đo lại trên máy** (có ca đo trực tiếp + ảnh thăm dò). Cỡ chữ 2,0 + bàn phím thật ở Tạo / Mời / Tham gia / Quản lý / hộp gõ tên: 0 điểm vàng.
- **Chưa đo:** **hai máy thật** (Realme + máy thứ hai, `PersonFinance`; cần người dùng cắm máy, mật khẩu postgres cục bộ và mật khẩu tài khoản `dat`; chạy `scripts/verify_encryption_health.js` trước, 52.3), thư lời mời thật, neo ví nhà trên máy thật, đường A → B → A với lượt kéo đầu bị chặn trên Realme (G114), TalkBack, bản release, 320 dp cho Mời / Tạo / Tham gia. Lỗi hẹp đã biết và hoãn: G115, G113 nợ 13.
- **Chỗ mã khác bản duyệt:** spec `2026-10-23-gia-dinh-nen-mong-design.md` mục 12.2–12.4 (quyền tắt thắng đang-ở-nhà, `nhaDu` bỏ thẻ, trích mã từ tin chia sẻ, đánh thức theo tập mã, Chủ đứng đầu, Chủ nhà thấy *"Chuyển quyền chủ nhà hoặc giải tán trước."*); hợp đồng `docs/Family/04` mục 2b (một hình dạng lồng, `household.changed` không phát từ đường đồng bộ, #11 thân `{household: null}`). Client chỉ đọc **một** hình dạng `/me` từ `9396cd25`.

### 🔀 Gộp `main` @ `13fddd09` (2026-11-01 phiên 28, fast-forward, chưa push) — PR #176; client soát: **còn 52.4 + 60.3 tuỳ chọn**

- PR #176 (NPBao, `60dede0a` + `7e7fd8ef`): 24 tệp, **0 tệp `src/Client-app`** (cây giữ hash `b7fcb406`, không chạy lại `flutter test`); `git check-ignore --no-index -v src/Client-app/test/x_test.dart` không khớp. Diff không có `schema.prisma`, `database/`, `package.json`, `.gitignore`, `SYNC_DOCUMENTATION.md`, nên không cần `npm install`, `prisma generate` hay migration. Phần Admin-web và đo phần cứng container (`runtime-environment.js`) không đụng client.
- **Chạy thật trên bản sao + CSDL tạm** (cổng 55432, đã tắt và xoá): `chay_kiem_pr174.js` **24 / 24** (trước PR 10 / 24), `chay_kiem.js` **50 / 50**, `tests/unit` **494 / 496** (hai dòng là ca 5 của `data_encryption_group4_audit`, cần khoá `.env`, và bộ test cha; backend báo 496 / 496 trên máy có `.env`). Bản vá `ban_sua_pr174.patch` áp nguyên văn: `git apply -R --check` đạt, nên client xoá nó và tệp kết quả đối chiếu khỏi `KIEM-THU/`.
- **Đóng:** 60.4, T1, T3, T6, 55.A3 (phần backend), 60.1, 60.2, 48.1 (*"không truy được"*, đúng điều kiện đóng). **52.5** đóng dù thiếu thời điểm di trú: đã có CSDL và vân tay, và phép đo dưới đây cho thấy dữ liệu đọc được, nên thời điểm không đổi kết luận nào.
- ⚠️ **52.4 (CAO) vẫn mở, dù bảng trả lời có điền:** backend so khoá dev với Supabase, không phải khoá trên Render; không có log Render, không có `/sync/pull` trên `onrender.com`. Client đo lại phần đã làm (chỉ đọc, 2026-11-01): `db:verify-encryption` trên Supabase 28 trường (25 giao dịch + 3 người dùng), 0 lỗi; vân tay khoá `.env` là `98e9e026`.
- **52.3 đổi chủ:** đơn cũ của client xin backend chạy trên `PersonFinance`, mà CSDL ấy chỉ có ở máy client. Phép kiểm chuyển sang client, chạy lúc chuẩn bị đo hai máy (cùng lúc người dùng đưa mật khẩu postgres cục bộ).
- **60.3:** ca 2 đã sửa; ca 3, 4, 5 còn lại, tuỳ chọn.
- `VIEC_BACKEND_CON_LAI.md` và `README.md` viết lại chỉ còn hai việc ấy. Vẫn còn việc phía client chưa xếp lịch: **55.A3** (app coi Premium không hạn là Premium; khối dưới).

### 🔀 Gộp `main` @ `8e3b4e48` (2026-10-31 phiên 27, commit gộp `9a607156`, chưa push) — PR #174; client soát: **mã gia đình phần 1 đạt, hết chặn lát 2**

- `98022778` (NPBao, PR #174): 41 tệp, **0 tệp `src/Client-app`** (cây giữ hash `b7fcb406`, không chạy lại `flutter test`); `git check-ignore --no-index -v src/Client-app/test/x_test.dart` không khớp; `schema.prisma`, `SYNC_DOCUMENTATION.md`, `docs/Family`, `CAN-LAM/README.md` không đổi; `package.json` chỉ thêm script, không cần `npm install` / `prisma generate`. Backend áp đúng bản vá client giao ở phiên 25.
- **Chạy thật trên bản sao + CSDL tạm** (cổng 55432, đã tắt và xoá): `chay_kiem.js` **50 / 50**; `tests/unit` **486 / 488** (hai dòng là ca 5 của `data_encryption_group4_audit`, cần khoá `.env`, và bộ test cha).
- **Soát phần tay** (một agent chỉ đọc, báo cáo gitignore `.superpowers/soat-pr174/ket_qua_phan_tay.md`): tính cả phần kịch bản đã chứng minh, **15 đạt · 7 một phần · 1 chưa**. `VIEC_BACKEND_CON_LAI.md` viết lại chỉ còn việc phải làm (người dùng chốt 2026-10-31: xoá phần đã xong, cả ở README `CAN-LAM/`; lịch sử ở git): T1, T3, T6, 52.3, 52.4, 52.5, 55.A3, 48.1 + **đơn 60** (bốn việc). Rủi ro còn mở đáng nhớ: **52.4** khoá trên Render chưa so.
- **Giao backend** (`CAN-LAM/KIEM-THU/`): `ban_sua_pr174.patch` (12 tệp, phủ 60.4, T1, T3, 55.A3, T6, 60.1, 60.2) + kịch bản `chay_kiem_pr174.js`. Đo trên bản sao + CSDL tạm: mã hiện tại **10 / 24**, sau bản vá **24 / 24**; `chay_kiem.js` giữ 50 / 50; `tests/unit` **489 / 491** (hai dòng là ca cần khoá `.env`). Kịch bản bắt lỗi mới **60.4**: `payment.repository.js` không `require` logger, `recordTransaction` ném `ReferenceError` khi webhook đua nhau; ca mock của PR không chạm được nên không thấy. Việc tay còn lại: 52.3, 52.4, 52.5, 48.1.
- **Hợp đồng hiện hành:** `docs/Family/04` **mục 2b** (hình dạng lồng, bảng mã chốt 57.7, trần lấy từ cột từng nhà). Ba câu trả lời 57.8 đã ghi vào `docs/Family/01` mục 2.2, 2.4. Spec lát 2 mục 12.5 đổi: bỏ *chờ*, đo thật.
- **Phía client:** danh sách *"sau khi backend gộp"* của phiên 25 nay vào kế hoạch lát 2 (`docs/superpowers/plans/2026-10-31-gia-dinh-lat-2-man-hinh.md`, Task 1 và 12). ⚠️ **Việc riêng chưa xếp lịch: 55.A3** — backend đã ghi hợp đồng *Premium không có hạn coi là Basic*, app còn coi là Premium (`trang_thai_goi.dart` `laPremium`, `tran_goi.dart` `bangDungDuoc`). Chỗ đổi đề xuất là `trangThaiTuJson` đọc `isPremium` / `isExpired`; đừng đổi thẳng `laPremium` vì `hetHan == null` còn nghĩa hợp lệ *"chỉ biết `type` của phiên"*. Supabase đo 2026-10-31: 0 tài khoản như vậy.

### 🔀 Gộp `main` @ `5ff06db4` (2026-10-31 phiên 25, fast-forward nên không có commit gộp, đã push) — backend báo xong 24 việc (PR #172); client soát: **chưa xong**

- `d7fcaf07` · `cf876e10` · `23b3685e` (NPBao, PR #172): 42 tệp, **0 tệp `src/Client-app`** (cây giữ hash `b7fcb406`, không chạy lại `flutter test`); `git check-ignore --no-index -v src/Client-app/test/x_test.dart` không khớp; `schema.prisma`, `SYNC_DOCUMENTATION.md`, `docs/Family` không đổi. Migration **44** (`household_join`, `household_wallets`) đã áp Supabase (đo chỉ đọc), chưa `PersonFinance` (không chặn gì: khoá vắng dùng mặc định trong mã). `crypto.util.js` tự nạp `.env` khi chưa có khoá, không `override` ⇒ lệnh chạy `PersonFinance` ở `CLAUDE.md` vẫn đúng. `package.json` chỉ thêm script: không cần `npm install`.
- **Soát** (bốn agent Opus chỉ đọc + phiên chính kiểm lại mọi lỗi CAO; báo cáo gitignore ở `.superpowers/soat-pr172/`), chấm theo thân việc + *Kiểm lại*: **5 đạt** (57.4, 57.5, 58.1, 58.2, 49.F(1)) · **15 một phần** (57.1, 57.2, 57.3, 57.7, 57.8, 58.3, 58.4, 58.5, 58.6, 52.1, 52.5, 55.A3, T1, T2, T3) · **4 chưa** (57.6, 52.3, 52.4, 48.1). **Đơn 59** mới: 59.1 (CAO), 59.2, 59.3.
- 🛑 **Hồi quy CAO do PR #172, đã chạy xác nhận:** `POST /dissolve` luôn 500 (`transaction.delete_at`, ca test khẳng định đúng cột sai) · `GET /invitations`, `…/accept`, `…/decline` 500 (`householdService.getCallerEmail` không tồn tại; app gọi `/invitations` mỗi lần đăng nhập và mỗi `resumed` sau 5 phút, lỗi bị nuốt, kho lời mời luôn trống — chưa màn nào đọc nên người dùng chưa thấy) · hàng mới mang `idhousehold` không kiểm `idaccount` ⇒ ghi được hoá đơn vào tài khoản người khác · admin khoá rồi AIOps ghi đè ⇒ tự mở sau hạn.
- **Chạy thật lần đầu trên CSDL tạm** (cụm PostgreSQL riêng ở cổng 55432 trong scratchpad, `prisma db push` từ bản sao không có `.env`, đã tắt): kịch bản 50 ca payload như app — mã hiện tại **23 / 50**, sau bản vá thử **50 / 50**; `tests/unit` **481 / 486** trước và sau (3 ca cần `.env` / dữ liệu thật). Chính bộ test backend bắt một lỗi của bản vá thử (`isPremium` bị xoá) trước khi gửi đi.
- **Người dùng yêu cầu "hướng dẫn chi tiết cách sửa để bên backend thực hiện theo"** ⇒ `CAN-LAM/VIEC_BACKEND_CON_LAI.md` viết lại: mục *Cách làm* + *Cách sửa* từng việc, thư mục `CAN-LAM/KIEM-THU/` (`ban_sua_pr172.patch`, `chay_kiem.js`, kết quả mốc). Client **không** sửa `src/Backend`.
- **Phía client sau khi backend gộp + đo lại (chưa làm, chưa cần sửa mã hôm nay):** gỡ nhánh phẳng / thô `nha_cua_toi.dart` + nhóm test; bản giả `400` của `_EXPIRED` ở `household_api_test.dart:105-106` đổi 410; chú thích lạc hậu `realtime_event.dart:66-72`, `nha_repository_impl.dart:17-20`, `household_api.dart:10-14`, `loi_moi.dart:49-50`; đọc thêm `HOUSEHOLD_INVITE_ATTEMPT_LIMIT`; đừng hiện `memberCount` tới khi 57.8 #6 đóng; `docs/Family/01` mục 2.2, 2.4 ghi theo câu trả lời 57.8 #5, #7. Lát 2: **Stitch chưa có màn gia đình nào** (lọc 148 màn, 2026-10-31).

### 🔀 Gộp `main` @ `e3248955` (2026-10-30 phiên 24, commit gộp `ba5cd3c5`, chưa push) — backend báo xong đơn 43 · 44 · 48 · 49 · 52 · 55 · 56 + T1–T5 (PR #170)

- `5be3b4c0` (NPBao, PR #170 — một commit backend): migration **41** (seed khoá `household` / `household_members`), **42** (`ck_account_status`), **43** (xoá mềm hàng mồ côi) — **đã áp Supabase**
  (đo chỉ `SELECT` 2026-10-30; `PersonFinance` **chưa** áp 41); `/sync/push` thi hành ma trận vai (`findMember`, `Dissolved` / `ReadOnly`, phạm vi đọc đúng khoá, `SCOPE_MISMATCH` khi đổi
  `Idhousehold`, `NOT_OWNER` chỉ hàng riêng); `updateHouseholdStatusByOwner` (`household.service.js:694`, việc 56.7 — client xin tên `capNhatTrangThaiNhaTheoChu`); `household.changed` / `sync.completed` tới `account_<id>` từng thành viên; AIOps khoá phát `account.force_logout`;
  `getSubscriptionInfo` gửi `premiumFeatures` + `premiumLimits` khi Basic; `decrypt(cipherText, context)`; `auth.repository.js` `select` tường minh.
- **43 tệp** đổi (`git diff --stat ba5cd3c5^1 ba5cd3c5`), **0 tệp `src/Client-app`**; `git check-ignore --no-index -v src/Client-app/test/x_test.dart` **không khớp** (exit 1; `.gitignore:17`
  vẫn `/Test/`, `:104` thêm `NCKH/*`). Hai xung đột CAN-LAM: `README.md` (lấy hàng 52 · 55 · 56 của `main` — chỉ khác cột trạng thái; giữ hàng 57 của nhánh) và `VIEC_BACKEND_CON_LAI.md` mục 10
  (giữ dòng trả lời của backend nguyên văn, chèn lại tám dòng 57.x trống).
- **Soát** (hai agent chỉ đọc + đọc lại bằng mã, chấm theo **câu hỏi gốc**, không theo bảng Trả lời mục 10 — bảng ấy nhắc `getHouseholds`, `updateHousehold`, `deleteHousehold`, `NOT_A_MEMBER`,
  `household_permission`: grep 0 dòng): **56** 6 đạt (56.1, 56.3–56.7) · 3 một phần (56.2, 56.8, 56.9); **57** 0 / 8 (chưa làm); **43** 3 / 3; **44** 1 / 1; **48** 2 đạt · 1 một phần; **49** 1 · 1;
  **52** 1 đạt · 1 một phần · 2 không đạt · 1 không kiểm được; **55** 2 đạt · 1 một phần; **T1–T5** 2 đạt (T4, T5) · 3 một phần. Bộ test backend (`household.system_impact.test.js`) không đi payload thật
  (không `idaccount`; `operation: 'create'` trong khi app luôn gửi `update`) nên che 57.4 và lỗi 58.1.
- ✉️ **Đơn 58** (`VIEC_BACKEND_CON_LAI.md` mục 1, *Đơn 58*; số kế tiếp **59**) — lỗi do PR đưa vào: **58.1 CAO** Member tạo được `Transfer` giữa hai ví chung (chốt chỉ ở `create`); **58.5 CAO** khoá tự động
  của AIOps không bao giờ tự mở + `force_logout` ⇒ ai biết username khoá được tài khoản vô thời hạn; 58.2 `HOUSEHOLD_WALLET_LIMIT` chết với app; 58.3 `HOUSEHOLD_DISSOLVED` không tới ai; 58.4 `household.changed`
  phát theo `payload.idhousehold` chưa kiểm; 58.6 gom lỗi nhỏ.
- ⚠️ **52.4 / 52.5**: `transaction.Note` Supabase có 25 hàng `enc:` của **hai khoá** (khoá `.env` hỏng 19, khoá dev hỏng 6) ⇒ `/sync/pull` 500 `DECRYPT_FAILED` cả lượt, vĩnh viễn với mọi lượt kéo **toàn bộ** của
  3 tài khoản Active trên Supabase (tính theo khoá `.env`; nếu Render dùng khoá dev: 2); client không mất dữ liệu (500 → `keoVeBiTuChoi` → dòng nhắc, không ghi mốc).
- **Client đổi một chỗ — giãn cách `nhaDoi`** (commit `1227d8a2`, G113 nợ 12): `NhaRepositoryImpl` giữ cửa sổ `kGianCachNhaDoi` = 30 s giữa hai lượt `lamMoi()` do `household.changed`, một lượt chạy bù cuối cửa sổ;
  `loiMoiNha` và thao tác của chính máy không qua bộ giãn; huỷ ở `_doiPhien` và `dispose()`. `flutter test test/features/household` **89 pass**, `flutter analyze` 20 (mức nền); chưa chạy lại toàn bộ
  `flutter test` sau commit này. Vẫn chờ 58.4 phía server.
- **Client KHÔNG đổi:** 55.A3 (Premium không hạn — backend chưa về một nghĩa: `chuConPremium` mới coi là Premium, ba nơi khác coi Basic; Supabase 0 tài khoản như vậy; đổi `trangThaiTuJson` chờ backend — ghi ở G113 nợ lát 2 số 15, không mở G riêng);
  `nha_cua_toi.dart` vẫn đọc ba hình dạng (57.1 chưa làm); `_permanentCodes` đủ.
- **Thứ tự bắt buộc:** 57.4 phải đóng **trước** khi client sửa G113 nợ 4 (đẩy hàng nhà do người khác ghi) — làm ngược là *"Ownership mismatch"* vĩnh viễn, mất dữ liệu im lặng. Lối thay thế "gửi `idaccount` của phiên
  cho hàng nhà khi sửa" đảo quyết định cũ (57.4) — **cần người dùng chốt, chưa làm**.

### 📱 G110 + G111 trên Realme · G112 · G105 phần hai (2026-10-28 phiên 22)

- **Backend dev → `PersonFinance`** sau hai phép đích danh của người dùng: áp `database/40` (một giao tác: 3 bảng gia đình + cột
  `Idhousehold` ở 5 bảng) rồi `npx prisma generate`; chạy với `DATABASE_URL` / `DIRECT_URL` / `DATA_ENCRYPTION_KEY` dev (không sửa `.env`).
  Realme cài bản debug `4bd0b14d…` (HEAD `52cee782`) trỏ `127.0.0.1` + `adb reverse`, tài khoản 10; CSDL máy sao lưu ở
  `D:\FlowMoney-saoluu\realme-2026-10-28-phien22\`.
- **G110 đạt trên máy** (khuôn *"Thử đổi tên"* xoá mềm 27/10 trên `PersonFinance` đã có sẵn — không xoá khuôn nào): mục *"Đang tạm ngừng
  (1)"*, dải nhắc form Sửa, vòng đổi tên → hiện lại → trả tên. **G111 đạt** ở cả năm loại công tắc (tắt mã ở cột Premium qua API admin,
  trả ma trận bằng ảnh chụp 72 ô). Lặp lại Task 13 bước 0 · 1 · 2 · 4 đạt; chip *Nhắc trước* khoá — vế chưa đo của phiên 19 — đạt; nhắc
  trước hạn không đo được (tài khoản 10 không có hoá đơn trong khoảng nhắc). `PREMIUM_FEATURE.md` 8.10.
- **G112** (lộ trong lượt ấy, mã + test): vuốt cuộn trang Mục tiêu từ một thẻ là kéo đổi ưu tiên (`ReorderableDragStartListener`) — nay
  `ReorderableDelayedDragStartListener`; thứ tự trên Realme trả lại (MuaXe 50 · MuaDT 100); nhìn lại trên máy: cú vuốt cũ nay cuộn
  trang. Mục 3.22 `GOAL_FEATURE.md`.
- **G105 đóng** (người dùng chọn làm phần còn lại bằng mã + test): tờ `N01c` vào bộ chữ thật; khối ≥ 2 dòng Latin ở đầu nhường dòng
  viết hoa có dấu ngay sau; 35 tờ cũ không đổi; còn hở biết trước ghi ở chốt 12 `QUET_ANH_FEATURE.md`. Chưa chụp lại trên máy.
- Mốc: `flutter test` **8382 / 10 skip**, `flutter analyze` **20**.

### 🗂️ G110 — mục "Đang tạm ngừng" ở màn Danh mục (2026-10-28 phiên 21)

- Người dùng duyệt thiết kế (khối thu gọn cuối màn Danh mục + dải nhắc ở form Sửa) rồi duyệt màn Stitch `2dd819da…` *"Danh mục - Mục
  Đang tạm ngừng"* (lượt tạo `timeout`, màn hiện sau ~1 giờ). Cửa `hangChonVaAn` tách *chọn được / đang ẩn* từ cùng truy vấn →
  `CategoryTree.dangTamNgung` → `MucDangTamNgung` (`category/presentation/widgets/muc_dang_tam_ngung.dart`); bút mở
  `/categories/child/:id/edit?tamNgung=1` → `DaiNhacTamNgung`. ⚠️ Form Sửa phải đọc cả `tree.dangTamNgung` (thiếu là form trống).
  10 ca test mới. ~~Chưa nhìn trên máy~~ — ✅ nhìn Realme phiên 22 (khối 📱 trên). Chi tiết: G110 `CLIENT_APP_KNOWN_GAPS.md`.

### 🏠 Gia đình LÁT 1 — mã xong (lõi + dữ liệu + trạng thái nhà + lời mời), 2026-10-28 phiên 23

✅ 26 commit (đếm `git rev-list --count`, 2026-10-30) `95d33ecc..91663b71` — 18 commit thi công 13 task (`..24f8a258`) + tài liệu Task 13 +
lượt sửa sau **review toàn nhánh (Opus, 2026-10-30 phiên 24: With fixes → 18 / 18 mục đã sửa, soát lại sạch)** (kế hoạch `plans/2026-10-24-gia-dinh-nen-mong-lat-1.md`, gitignore; spec `specs/2026-10-23-gia-dinh-nen-mong-design.md`
mục 11 = **#1–#16** chỗ khác thân). ~~Chưa màn nào — lát 2 chờ Stitch 6 màn~~ → lát 2 mã xong 2026-11-01 (khối 🏠 đầu mục 14). `flutter test` **8503 pass / 10 skip** (trước đợt 8382; đo
2026-10-30 sau lượt sửa review toàn nhánh), `flutter analyze` 20 (mức nền). Phần client của đơn 50 / `docs/Family/` mà **không** chờ đơn 56 / 57 (người dùng chốt).

- **Dữ liệu:** Drift **v32** — cột `idhousehold` cho năm bảng đồng bộ (ví · giao dịch · ngân sách · mục tiêu · danh mục; hoá đơn không có); mọi
  truy vấn cá nhân thêm `isNull()`; quét **37** `core/database/du_lieu_nha_khong_lot_vao_ca_nhan_test.dart` (thấy cả `db.select(db.wallets)` có tiền
  tố `db.` — năm câu ngoài DAO: danh sách ví Phân tích `watchKy` / Báo cáo `layBaoCao`, `saveGroup` ×2, `deleteGroup`). Bẫy di trú (Task 1):
  `alterTable(TableMigration(budgets))` ở bước v11 / v12 dựng lại bảng theo lược đồ HIỆN TẠI ⇒ thêm cột vào `budgets` phải khai `newColumns` ở hai
  bước ấy, và bước v32 chỉ `addColumn` khi `PRAGMA table_info` chưa có cột. `purgeDataForOtherAccounts(…, nhaGiu)` + `xoaHangCuaNha` (hai đường dọn).
- **Đồng bộ:** năm payload gửi `idhousehold` (hàng riêng `null`); kéo về đọc, `null` tường minh = *chưa biết* (`Value.absent()`); bảy mã đẩy vĩnh viễn
  (đã có từ 2026-10-26/27); `SyncEngine.keoLaiToanBo` (thế hệ yêu cầu: lượt đang chạy không ghi mốc, lượt hỏng giữ yêu cầu; chỉ xoá kho không đủ vì
  mốc nằm RAM); `RealtimeEvent` **tám** giá trị (+ `nhaDoi` ← `household.changed`, `loiMoiNha` ← `household.invited`; 🔎 2026-10-30: `household.changed` nay tới phòng `account_<id>` của từng thành viên (56.8 đạt phần chính — gộp `e3248955`) và `sync.completed` tới thành viên khác sau mỗi `/sync/push` chạm hàng nhà, nên dữ liệu nhà về gần thời gian thực (`dongBoXong` → `syncNow()`); client giãn cách `nhaDoi` 30 s (`kGianCachNhaDoi`, `1227d8a2`, G113 nợ 12); còn thiếu `HOUSEHOLD_DISSOLVED` (58.3) và nhà lấy từ `payload` chưa kiểm (58.4); trước gộp 2026-10-28 `nhaDoi` chưa tới máy nào; đưa app từ nền lên KHÔNG kéo, mã không có `resumed → syncNow` — đúng ở cả hai thời điểm).
- **Mảng `household`** (đếm 2026-10-28, 11 tệp): `domain/` 4 (`vai_nha` · `quyen_nha` · `ma_moi` · `cau_loi_nha`, `LoaiLoiNha` 21 giá trị) ·
  `data/` 6 (`household_api` 16 endpoint kể cả mời email · `nha_cua_toi` + `loi_moi` · `nha_store` · `nha_repository` + `_impl`) · `application/` 1
  (`dieu_phoi_doi_nha`: rời nhà ⇒ `xoaHangCuaNha`, vào nhà ⇒ `keoLaiToanBo`; dọn hỏng vẫn kéo lại toàn bộ của cùng sự kiện rồi ném lại lỗi). Bộ đọc
  `nhaCuaToiTuJson` nhận **một hình dạng lồng** (lúc lát 1 là ba: lồng · `/me` phẳng · `POST /` thô — hai nhánh sau đã gỡ ở `9396cd25`, 2026-11-01, khi 57.1 đóng); thân #8 / #10 / #12 không phải trạng
  thái nhà ⇒ `lamMoi()`. `FEATURE_DISABLED` → `tinhNangKhongMo` (không phân biệt Basic bị tắt với Premium tạm ngừng — lát 2 chọn câu theo
  `trangThaiQuyen`). `NhaRepository`: bộ đếm thế hệ + cờ chạy bù, đổi tài khoản gỡ lượt cũ, làm mới lời mời sau mỗi thao tác 13–16.
  Nối dây: DI + `main.dart` (`batDauNghe`) + hook dọn đọc KHO nhà thẳng (không thêm hook `datNha` — spec #3).
- **Lỗ hổng đã biết:** **G113** (`CLIENT_APP_KNOWN_GAPS.md`) — lịch sử nhà mới có thể vắng, yêu cầu kéo toàn bộ xoá mốc kho ngay (chết tiến trình trước lượt kế thì lượt kéo toàn bộ VẪN chạy, chỉ bỏ so từ khoá khuôn), dọn hỏng ⇒ hàng nhà
  cũ nằm lại và **neo "Số dư ban đầu" `idhousehold` NULL trỏ ví nhà làm purge vỡ khoá ngoại ⇒ có thể khoá người dùng ở cửa đăng nhập — lát 2 PHẢI sửa
  neo trước khi mở lối tạo ví chung**. Nợ lát 2 gom ở thân G113.

**Nghiệm thu máy thật (người dùng chốt: không chờ đơn 56 / 57) — đo được / không đo được** (backend dev trỏ `PersonFinance`; tài khoản 10 Realme,
29 máy ảo). Lát 1 chưa có màn nên bảng này chỉ chứng minh **đường dữ liệu**:

| Đo được trên máy thật (đường dữ liệu) | KHÔNG đo được — chờ backend | Vì sao |
|---|---|---|
| Tạo nhà (`POST /`) → `/me` phẳng đọc ra nhà; danh mục nhà (13 bản sao) về máy, **không** lọt danh sách danh mục cá nhân; `DoiNha(null → id)` → `keoLaiToanBo` | ~~Basic bị chặn tạo nhà~~ → 🔎 **đo được từ 2026-10-30 (theo mã)**: `requireFeature` đã gắn (`households.routes.js:11`), Basic 403 `FEATURE_DISABLED` — Supabase đã áp migration 41; **`PersonFinance` chưa áp 41–43** (chưa có phép đích danh; chưa đo; Basic vẫn 403 nhờ `DEFAULT_PERMISSIONS`, Premium còn hạn vẫn tạo được) | 56.4 đạt; còn chưa chạy trên máy thật |
| Tạo mã → tham gia trên máy kia → `/me` của cả hai đúng vai; ví / giao dịch nhà kéo về mang `idhousehold`, không hiện ở Trang chủ / Sổ / Phân tích | 🔎 **2026-10-30 (theo mã, chưa chạy trên máy):** Member / Viewer / người ngoài bị `/sync/push` từ chối, `HOUSEHOLD_READ_ONLY` khi nhà `ReadOnly` (56.1, 56.2 phần đạt, 56.7 đạt). **Vẫn không đo được:** Member tạo `Transfer` giữa ví chung bị chặn (58.1), Chủ nhà sửa khoản của Member (57.4 — ca 10, 12, 13) | 58.1: chốt chỉ ở `create`, app luôn gửi `update`; 57.4 chốt *Ownership mismatch* chạy trước ma trận |
| Mời email tới tài khoản đã có → `household.invited` tới máy kia → `/invitations` có lời mời → chấp nhận / từ chối | Thư tới hộp thư; xem trước mã email (`GET /invites/:code` luôn 403); người **đăng ký sau** khi được mời thấy lời mời | 57.3 (`mail.service` không tồn tại), 57.2 (`req.user` không có `email`) |
| Đổi vai / mời ra / chuyển chủ / rời / giải tán trên máy A → máy A đúng (`lamMoi` sau thao tác); máy B đúng **sau** `resumed` 5 phút hoặc đăng nhập lại | 🔎 **2026-10-30 (theo mã):** máy B đổi qua `household.changed` (`RealtimeEvent.nhaDoi`) — nay tới phòng `account_<id>` của từng thành viên (56.8), client giãn cách 30 s; **vẫn không đo được** `HOUSEHOLD_DISSOLVED` (58.3) | 58.3: `Left_at` đặt trước khi phát nên người nhận rỗng |
| — | 🔎 **2026-10-30 (theo mã):** máy B nhận ví / giao dịch của nhà gần thời gian thực — `sync.completed` nay tới thành viên khác sau mỗi `/sync/push` (`sync.service.js:475-506`) → `dongBoXong` → `syncNow()` | 56.8 đạt phần chính; chưa chạy trên hai máy (CSDL 0 nhà) |
| Rời / bị mời ra / giải tán → máy mình chạy `xoaHangCuaNha` (dữ liệu nhà biến mất, dữ liệu riêng còn) | Máy khác nhận tombstone của hàng nhà khi giải tán | 57.6 — giải tán không xoá mềm 5 bảng (client dọn theo `/me`, không chờ cờ xoá) |
| Chủ nhà sửa khoản của thành viên (app gửi `idaccount` người ghi) | — được chấp nhận | 57.4 — chốt *Ownership mismatch* chạy trước ma trận vai; lát 1 chưa có màn ghi vào nhà nên chưa gặp |

> Bảng này là **kế hoạch đo**; kết quả từng dòng trên máy ghi ở tệp bàn giao, không ở đây.
> ✅ **Đo 2026-10-30 phiên 24** (máy ảo `FlowMoney_16G` tài khoản 10 + API cho tài khoản Basic thử 30; backend `e3248955` trên `PersonFinance`,
> CHƯA áp 41–43; APK debug `5bcb2392…`) — bàn giao phiên 24 mục 4c: **đạt** tạo nhà → `/me` phẳng → kéo từ 1970 → 13 danh mục nhà, danh
> mục cá nhân giữ 30 (tạo nhà không phát sự kiện — máy biết khi mở lại app) · vào nhà bằng mã → `household.changed` tới `account_10` → `/me` ngay ·
> ví + khoản chi của thành viên về máy < 1 s (56.8), mang `idhousehold`, **Trang chủ không đổi** (tổng −3.518.000, chi 310.000) · Viewer đẩy →
> `HOUSEHOLD_READ_ONLY` (56.1) · Basic tạo nhà → 403 `FEATURE_DISABLED` (56.4, dù chưa áp 41) · giãn cách `nhaDoi` trên máy (sự kiện 16:37:30 →
> `/me` ngay, 16:37:32 gom, bù 16:38:00) · giải tán → **không sự kiện nào** (58.3) → mở lại app → dọn sạch hàng nhà, dữ liệu riêng y nguyên.
> Thấy thêm: lượt đẩy BỊ TỪ CHỐI vẫn phát `household.changed` (58.4); ví chung thành `pending` sau tính lại số dư (G113 nợ 9). Chưa đo: hai máy
> thật (Realme), mời qua email (57.2 / 57.3).
> 🔎 **2026-10-30:** các ô đánh dấu 🔎 là kết quả đọc mã sau gộp `e3248955` (PR #170), **chưa** chạy trên máy thật; trên `PersonFinance` chưa áp migration 41–43 (chưa có phép đích danh; chưa đo). Cột *không đo được* còn nguyên cho 57.x và các vế một phần.

### 🏠 Gia đình — đối chiếu hợp đồng phần 1 với mã (2026-10-28 phiên 21)

- Soát (agent con chỉ đọc + tự kiểm lại ba vế CAO) 16 endpoint `/api/households` + migration 40 + đơn backend viết cho client với
  `docs/Family/01` và đơn 50 C. Kết quả: **đơn 57** trong `CAN-LAM/VIEC_BACKEND_CON_LAI.md` (mục 1, *Đơn 57*; 8 việc, 3 CAO — một hình dạng
  trạng thái nhà, `req.user` không có `email` nên mọi đường mời email hỏng, thư mời không gửi; không trùng 56) và ảnh chụp hợp đồng như mã
  cho lát 1 client ở **`docs/Family/04_HOP_DONG_PHAN_1_NHU_MA.md`**.
- Người dùng chốt: model trạng thái nhà theo `docs/Family/01` mục 4 (xin backend sửa — 57.1, không theo `/me` phẳng hiện nay). Theo
  `docs/Family/01` mục 3: Chủ nhà sửa khoản của thành viên thì app vẫn gửi `idaccount` người ghi; backend bỏ chốt *"Ownership mismatch"*
  cho hàng của nhà (57.4). Số đơn kế tiếp **58**.

### 🔒 G111 — công tắc khoá theo quyền vẽ mờ + ổ khoá (2026-10-28 phiên 21)

- Đối chiếu Stitch `02c0d881…` (biến thể *Đang tạm ngừng*, tải HTML): **khớp** — dòng khoá tạm ngừng vàng (khối 2), băng công tắc tạm
  ngừng xám (khối 3); khối 4 (nút ghi nhanh, Trang chủ) Stitch chỉ vẽ bản Premium, người dùng chốt **giữ** bản tạm ngừng hiện có.
  Ghi chép ở `PREMIUM_FEATURE.md` 8.6.
- **G111** (ghi nhận phiên 19): bảy công tắc khoá theo quyền (tự trả hoá đơn ×2, tính vào tổng ví ×2, trích tự động mục tiêu, D1, nhắc
  ghi chép) vẽ y hệt công tắc mở — `Switch(onChanged: null)` kèm màu đặt cứng; màu đặt cứng thắng màu khoá mặc định của Material 3 (đo
  bằng widget test). Nay qua **`CongTacTheoQuyen`** (`premium/presentation/widgets/the_khoa_quyen.dart`): mờ 50 %, ổ khoá trong núm,
  giữ màu của chỗ gọi — Stitch `68593384…`. Helper `test/helpers/cong_tac_khoa.dart`, **test quét 41**
  `test/features/premium/cong_tac_khoa_mot_noi_test.dart`; bảy ca khoá sẵn có đỏ trên mã cũ. Chi tiết: G111 `CLIENT_APP_KNOWN_GAPS.md`,
  bẫy 8.5 (16) `PREMIUM_FEATURE.md`.

### 🔀 Gộp `main` @ `7b56d822` (2026-10-28 phiên 20, commit gộp `a630c4c8`, chưa push) — backend báo xong đơn 50 (gia đình nền móng) và 54

- `177dd0e1` (NPBao, PR #168): module `household` (16 endpoint `/api/households`); migration **40** (ba bảng `household*`, cột
  `Idhousehold` ở `wallet` · `transaction` · `goal` · `budget` · `category`, dựng lại `uq_wallet_account_name_active` /
  `uq_wallet_default_active` / `uq_category_owner_name` kèm `"Idhousehold" IS NULL`) — **đã áp Supabase** (đo chỉ `SELECT`: 3 bảng, 5 cột,
  định nghĩa chỉ mục khớp tệp; 0 nhà, 0 hàng mang `Idhousehold`); `/sync/push` kiểm chủ sở hữu (`NOT_OWNER`) + ma trận vai; `/sync/pull`
  lọc theo `idhousehold`; `admin.service.js` kiểm trùng tên khuôn danh mục theo tên chuẩn hoá, 409.
- Không tệp `src/Client-app` nào đổi (hash cây `a90688b8…` trước = sau → không chạy lại `flutter test`, mốc giữ **8361 / 10 skip**);
  `check-ignore` không khớp; `SYNC_DOCUMENTATION.md` · `app_constants.dart` · `.gitignore` · `package.json` không đổi; một xung đột (đầu
  `CAN-LAM/README.md` — tiêu đề giữ bản client có đơn 55, banner backend giữ nguyên văn, dán lại banner client 2026-10-27 bị xoá).
- **Soát:** **54 đạt trọn → `DA-XONG/`** (mục lục 4k, banner 🔎 đầu tệp; C2 đứng nhờ trigger `trg_set_server_update_at_category`, không nhờ
  mã repository). **50 ở lại `CAN-LAM/`** — đạt `NOT_OWNER` cho hàng riêng tư + phạm vi kéo về (tài khoản không ở nhà nào kéo về y như
  trước); còn **bảy vế, ba CAO**: `/sync/push` gọi `householdRepository.findMember` **không tồn tại** (lỗi bị nuốt → vai lẫn `ReadOnly`
  không bao giờ xét), Viewer và người ngoài nhà ghi được vào nhà, kiểm Premium khi tạo nhà đọc trường JWT không có → Basic tạo được nhà;
  thêm không gì đặt `ReadOnly`, phòng `household_<id>` không ai `join`, kiểm phạm vi đọc `idwallet` trong khi client gửi `walletId` —
  banner 🔎 đầu tệp, có `tệp:dòng`. **55** không được đụng. Bốn mã đẩy backend phát (`NOT_OWNER`, `HOUSEHOLD_ROLE_FORBIDDEN` / `_READ_ONLY`
  / `_SCOPE_MISMATCH`) đã nằm trong `_permanentCodes` (`gui_lo_dong_bo.dart:326-338`); `HOUSEHOLD_NOT_MEMBER` / `_CLOSED` / `_WALLET_LIMIT`
  client có, backend chưa phát. Đơn cho client `docs/superpowers/client-app/CAN-LAM/GIA_DINH_NEN_MONG.md` và 16 endpoint **chưa** đối chiếu
  `docs/Family/` — việc của lượt client bắt đầu gia đình.
- ✉️ **Đơn 56** `CAN-LAM/LICH-SU/SOAT_SAU_GOP_7B56D822.md` (người dùng bảo viết việc backend vào `CAN-LAM/`): 9 việc (5 CAO) kèm cách sửa, SQL seed
  `database/41` cho khoá quyền `household` / `household_members` (ma trận Supabase 36 mã, không có hai khoá ấy — `requireFeature` chỉ chặn
  khi đọc được đúng `false`), 17 ca kiểm qua `processPush`, bảng trả lời. Viết đơn lộ thêm ba chỗ: đổi `Idhousehold` của hàng đã có qua
  `/sync/push`; `upsertCategory` từ chối bằng `Error` trơn → `DB_ERROR` → client gửi lại mãi (Member sửa danh mục của nhà); bảng quyền
  lệch đơn 50 Việc D (mục tiêu chung Member sửa được, danh mục nhà Member không sửa được, chuyển khoản giữa ví chung không chặn). Đóng 56
  là đóng 50. Đơn dẫn đơn 50 bằng **tên mục**, không bằng số dòng (banner client đầu đơn 50 làm số dòng trôi).
- 🗂️ **Gộp mọi việc backend vào MỘT tệp** `CAN-LAM/VIEC_BACKEND_CON_LAI.md` (người dùng yêu cầu cùng ngày, chọn *dời tệp gốc vào thư mục
  con*): soát lại 8 đơn trên mã HEAD + Supabase (chỉ `SELECT`) — **không đơn nào xong trọn**; tệp gộp có bảng việc theo mức (mã giữ số
  đơn: `56.1`, `43.A3`…), phần tài liệu backend **gom theo tệp** (`Event-Notification-to-ClientApp.md` gộp 43 D · 44 F · 49 H1), vế đã
  đạt, một bảng trả lời. Đo thêm cho tệp gộp: `account` chỉ `Active` 8 / `Deleted` 4 (CHECK 43.A5 áp thẳng được), 0 nhóm
  `payos_transaction_id` trùng (migration 38 áp được), 10 ví · 13 giao dịch · 1 danh mục mồ côi (49.F). Tám tệp gốc → `CAN-LAM/LICH-SU/`
  (dòng 🗂️ đầu mỗi tệp, không cập nhật nữa); đường dẫn trong tài liệu client đã đổi theo; `Project.md` và `database/40` (của backend) còn
  dẫn chỗ cũ, cùng `client-app/CAN-LAM/GIA_DINH_NEN_MONG.md:8` (đơn backend viết cho client). Đơn mới về sau thêm mục vào tệp gộp,
  số kế tiếp **57**.
- ⚠️ **Bật backend dev sau lượt gộp này** (backend đang tắt): Prisma Client trên máy (sinh 2026-10-24) chưa có `household` / `idhousehold`
  → `/sync/pull` vỡ với **mọi** tài khoản cho tới khi `npx prisma generate` (phép đích danh, quy tắc 1; `package.json` không đổi nên không
  cần `npm install`). Backend cho Realme trỏ **`PersonFinance`** — tệp `database/40` mới, chưa lượt nào áp lên CSDL ấy (chưa đo — cần mật
  khẩu postgres) → phải áp `database/40` **trước** `generate`, không thì `P2022` ở mọi truy vấn Prisma vào 5 bảng mang cột mới (kéo về,
  đẩy, mọi API dữ liệu). Đăng nhập thì không vỡ theo: `model account` chỉ thêm **quan hệ**, không thêm cột, và `modules/auth` không truy vấn
  5 bảng ấy (đo bằng `grep` 2026-10-28 — khác vấp 2026-10-06, khi cột mới nằm ngay trên `account`). Hai phép, hỏi đích danh từng phép.

### 💎 B1 — Phân quyền theo gói: cột Premium và 22 công tắc (2026-10-27/28)

Spec `docs/superpowers/specs/2026-10-27-phan-quyen-cot-premium-va-cong-tac-design.md` (chỗ mã khác bản viết = mục 13), tài liệu
`PREMIUM_FEATURE.md` mục 8 (8.1 chốt 6–7, 8.2 bảng 22 mã, 8.5 bẫy 7–13, 8.6 Stitch `02c0d881…`, 8.8 trạng thái), G109 ở
`CLIENT_APP_KNOWN_GAPS.md`, thông báo `NOTIFICATION_FEATURE.md` 5m, đơn backend **CAN-LAM 55** (hợp đồng + đính chính `4_TRU_COT.md`).
✅ **Mã xong Task 1–11 + đợt sửa cuối sau review toàn nhánh** bằng agent con (Fable preflight, Sonnet thực thi, Opus soát); ✅ **nghiệm thu máy thật đạt** (Task 13, 2026-10-28
phiên 19 — Realme + máy ảo, backend trỏ `PersonFinance` cục bộ, ma trận đổi qua API admin; `PREMIUM_FEATURE.md` 8.9); schema vẫn **v31**, 0 migration. **Chưa push.**

- **Phạm vi:** Premium cũng theo bảng quyền (`trangThaiQuyen` ba trạng thái `mo` / `canPremium` / `tamNgung`; `duocDung` là vế `bool`);
  admin tắt ở cột Premium → *"Đang tạm ngừng"*, không nút Nâng cấp; trần Premium cũng áp (màn Nâng cấp *"Gói Premium hiện cho tạo tối đa N
  ví."*); `MaQuyen` 11 → **22** mã (nút ghi nhanh, Tổng tài sản, ba loại nhắc, số dư ví, loại ví khỏi tổng, nạp / rút mục tiêu, gắn danh mục
  hàng loạt, từ khoá danh mục, phép tính bàn phím số); `tranHieuLuc` là cửa đọc trần duy nhất (**G109** ✅ mở và đóng).
- **Commit** (Task 1–11, dải `e5251822..6cbff979` = **18** commit đếm bằng `git log 2f70e202..HEAD`, kể cả vòng sửa và Task 8b): Task 1 `e5251822` +
  `6f21005d` · Task 2 `222d55bf` · Task 3 `f4d35331` · Task 4 `93d6ac70` + `b80d94b4` · Task 6 `97357a0b` + `d885e16d` · Task 7 `519ed78c` +
  `a282ae6c` · Task 8 `3b85811b` + `85de7df0` · Task 8b `ae816d42` · Task 9 `38989037` + `47f54c30` · Task 10 `ccb564bb` · Task 11 `f68d8738` +
  `6cbff979`; Task 5 = hỏi người dùng (không mã), Task 12 `8772a902` (tài liệu); **đợt sửa cuối** sau review toàn nhánh + soát Task 12: `457381c6`
  (mã) + commit tài liệu này.
- **Tám câu chốt phiên 17** (mục *Đã chốt* của kế hoạch — tệp kế hoạch gitignore): (1) Premium không hạn giữ hành vi trước B1 tới B4 — spec mục 13
  (1) · (2) quyền nhắc đổi → `resync` thường, không `datLai` — 13 (2) · (3) bỏ `Vuot.laPremium` — 13 (3) · (4) hai băng khoá AI tạm ngừng trong phạm
  vi B1 (Task 11) — 13 (6) · (5) công tắc *"Bật nhắc nhở thông báo đẩy"* form hoá đơn để mở, chỉ khoá chip *Nhắc trước* — 13 (7) · (6) che chip *Tổng
  số dư* ở Nhận xét Trang chủ khi `net_worth_overview` khoá (Task 8b) — 13 (9) · (7) ma trận cột Premium đang chạy có ô `false` nào trong 22 mã →
  **Task 13 Bước 0**, trả lời trước khi phát hành — spec mục 10 bước 0 · (8) tổng tài sản còn ở Trợ lý AI + Nhận xét Quản lý ví, chỉ che Trang chủ —
  spec mục 8. Người dùng chốt thêm: spec mục 1 hàng 10–12 (phiên 17: *"Tới N ví"*, giữ tên 11 mã, hai bước nghiệm thu) · Task 5 phiên 18 (Stitch
  `02c0d881…` đủ sáu khối, bảng *Câu chữ chốt* duyệt nguyên bảng).
- **Số đo (2026-10-28, sau đợt sửa cuối):** `flutter test` **8354 pass / 10 skip** (+97 so với mốc 8257; sau Task 11 là 8349), `flutter analyze` **20**.
  Giữ số: G109 đã dùng, G110 đã mở, kế tiếp **G111**; quét kế tiếp **41**; đơn kế tiếp **56**.
- **Đợt sửa cuối (`457381c6`):** `dacQuyenPremium(goi, now)` — người xem Premium còn hạn thấy cột Premium (*"Tới 10 ví"*, quyền tạm ngừng không kể;
  spec mục 13 (18)); `trangThaiQuyenDoc` thay `try` / `catch` ở hai getter tạm ngừng, gỡ `cauTamNgung`, câu khoá chi bất thường vào `cau_quyen.dart`
  (13 (17)); hộp *"Bắt đầu vòng mới?"* không khuyên *"Rút khỏi mục tiêu"* khi `goal_deposit_withdraw` khoá; khối Nhận xét Trang chủ đọc quyền
  trong `Builder` riêng (hết dựng lại cả `HomePage` + tạo lại stream Drift mỗi lần `GoiCubit` phát).
- **I2 / I3 (phiên 19, 2026-10-28 — người dùng trả lời bằng câu hỏi chọn được):** **I2** màn Nâng cấp đến từ quyền tạm ngừng (`?quyen=`, không
  `?tran=`) **ẩn giá + nút Thanh toán / Gia hạn** (`anNutMua`, `nang_cap_page.dart`; một chỗ phủ cửa route, nút Quét / Nói, deeplink) — spec
  mục 13 (19); **I3** công tắc *"Tính vào tổng tài sản"* chỉ chặn **loại mới**: `doiDuocTinhVaoTong(coQuyen:, daLuuTinhVaoTong:)`
  (`wallet/domain/cong_tac_tinh_vao_tong.dart`), neo giá trị **đã lưu** — ví đã loại bật lại được (và tắt lại trước Lưu), màn Thêm như cũ — spec
  mục 13 (20). Bẫy `PREMIUM_FEATURE.md` 8.5 (14) (15). Số đo: `flutter test` **8361 pass / 10 skip** (+7: 1 ca màn Nâng cấp kèm mở rộng 3 ca
  cũ, 3 ca domain, 1 ca Sửa ví, 2 ca Thêm ví — mỗi ca canh thử bằng bản sai), `flutter analyze` **20**.
- **Task 13 Bước 0 trên Supabase dùng chung (chỉ đọc, 2026-10-28 phiên 19):** cột Premium **0 ô `false`** trong 22 mã; đủ 5 hàng LIMIT (đều
  `limit_value = null` = không giới hạn) → **go**. Cột Basic tắt 9 mã (ba AI, `anomaly_spending_insights`, `bill_auto_pay`, `cashflow_forecast`,
  `export_reports`, `goal_auto_deposit`, `smart_budget_rebalancing`); trần Basic 3 / 3 / 3 / 3 / 5. `PersonFinance` cục bộ đo cùng ngày: **trùng
  từng dòng**.
- **Task 13 nghiệm thu (2026-10-28 phiên 19, backend `PersonFinance`) — ✅ đạt mọi bước** (bảng `PREMIUM_FEATURE.md` 8.9). Realme, tài khoản 10
  Premium: bước 1 (Xuất báo cáo tạm ngừng qua drawer + `/analytics/export`, không giá / nút mua) · I2 qua nút Quét · I3 (ví *test* bật lại được, Lưu
  rồi khoá) · mọi khối tạm ngừng hiện qua socket ≤ 3 s · bước 2 (*"tối đa 6 ví"*, *"Tới 6 ví"*) · bước 4 (3 lịch nhắc ghi chép huỷ / về) · bước 6
  G109 (người dùng cho phép đích danh `UPDATE premium_expires_at`; offline quá hạn → *"Bạn đã dùng 3/3 ví của gói Basic."*; hạn trả nguyên).
  Máy ảo, tài khoản Basic mới **29** `thub1t13`: bước 3 (*"… dành cho Premium"* + Nâng cấp; màn Nâng cấp có giá + Thanh toán — đối chứng I2) ·
  bước 5 (lịch nhắc hoá đơn 01/11 huỷ / về). Bước 7: ma trận trả qua API, khớp mốc Bước 0. Chưa nhìn: *quá hạn vẫn báo*, chip *Nhắc trước* khoá.
- **Giới hạn / việc mở:** ⚠️ **Task 13 Bước 0 (go / no-go trước phát hành, chỉ đọc)** — cột Premium của ma trận đang chạy (`PersonFinance` và Supabase
  dùng chung) có ô `false` nào trong 22 mã (có → mọi người Premium thấy mã ấy *"Đang tạm ngừng"*: dừng, hỏi người dùng) và đủ 5 hàng LIMIT (spec mục
  10 bước 0 — ✅ đo 2026-10-28: go); nghiệm thu máy thật Task 13 ✅ đạt (8.9); A1 / A2 / A3 chờ backend (chưa có `premiumFeatures` thì Basic thấy khoá *cần Premium*); (P-N5)
  `noiKhiQuyenDoi` kích `resync` song song lượt khôi phục của scanner (nhật ký B5a có thể hai dòng `dat_lich`) + cuộc đua lúc đăng xuất (review M1 —
  `resync` lịch của tài khoản vừa đăng xuất; không cờ "đang chạy" công khai, không sửa bằng mã — spec mục 8); gói số bậc 1 Trợ lý AI + gói Ví vẫn mang
  tổng tài sản khi `net_worth_overview` khoá; lệch Stitch có chủ ý ở `PREMIUM_FEATURE.md` 8.6 (đối chiếu bằng mắt ở Task 13).
- `main` PR #168 (`7b56d822`) vẫn **chưa gộp**.

### 🗂️ Danh mục mặc định theo thao tác Admin-web (2026-10-27)

Spec `docs/superpowers/specs/2026-10-27-danh-muc-mac-dinh-theo-thao-tac-admin-design.md` (✅ mã xong, chờ nghiệm thu máy thật),
lý do ở `CATEGORY_RATIONALE.md` mục 5h, G108 ở `CLIENT_APP_KNOWN_GAPS.md`, cổng `sauKeoVe` ở `SYNC_DOCUMENTATION.md` mục 3.3.
Thi công bằng agent con (Sonnet thực thi, Opus soát), Task 1–8 mã + Task 9 tài liệu; schema vẫn **v31**, 0 đơn backend.

- **Tóm tắt:** khuôn danh mục hệ thống bị admin xoá mềm (từ `kMocAnTheoKhuon`) → bản sao cùng tên + loại **ẩn** khỏi mọi danh sách
  CHỌN (luật `dangAnTheoKhuon`, cửa duy nhất `category/data/danh_sach_chon_danh_muc.dart`, test quét 40; bảng tra tên giữ; form
  sửa hoá đơn / ngân sách giữ danh mục đang gắn); admin đổi tên / biểu tượng / thêm từ khoá → kéo về ghi `ThayDoiKhuon` → cổng
  `sauKeoVe` chạy `LanTruyenKhuon` rồi bộ tạo bản sao; bộ tạo bản sao so theo **tên** (G108); trần Premium *danh mục riêng* so
  mọi khuôn kể cả đã xoá.
- **Commit** (từ cũ tới mới): `81bab141` (Task 1, luật ẩn) · `37991827` + `a95da3e9` (Task 2+3, cửa danh sách chọn) ·
  `59fdf5c1` (Task 4, form sửa giữ danh mục ẩn) · `8e5357c6` (Task 5, trần danh mục riêng) · `ca2a0364` (Task 6, G108) ·
  `48f720de` + `78afc043` (Task 7, `ThayDoiKhuon` + cổng `sauKeoVe`) · `55b7c39e` (Task 8, `LanTruyenKhuon`) + commit tài liệu
  Task 9. **Chưa push.**
- **Số đo (2026-10-27, sau Task 8 = trước tài liệu Task 9):** `flutter test` **8246 pass / 10 skip** (từ 8202 đầu kế hoạch),
  `flutter analyze` **20**, schema v31. Giữ số: **G108** đã dùng, quét kế tiếp **41**, đơn kế tiếp **56**.
- **Đợt sửa sau review toàn nhánh (2026-10-27, phiên 17):** review kết luận *"gộp được sau khi sửa"*; sửa gồm `saveGroup` không gỡ nhóm
  của bản sao đang ẩn · khuôn về đã xoá vẫn lan truyền tên / biểu tượng (người dùng chốt) · luật ẩn bước 3 so chỉ **tên**
  (người dùng chốt) · một `ThayDoiKhuon` hỏng không mất cả lượt · bộ tạo bản sao nạp tên vừa tạo · `BudgetCubit` không vỡ form
  khi đọc danh mục gắn ném · chú thích chỉ mục `uq_category_owner_name` cho đúng · mẻ test bổ sung · mở **G110**. Commit
  `1585c30d` · `857687c8` · `0cba3d70` · `c8921faf` · `6d1bdcd8` · `6fa1884d`; soát lại phạm vi hẹp: đạt (0 Critical / Important).
  Số đo: `flutter test` **8257 pass / 10 skip** (+11 so với 8246), analyze **20**. Giữ số: G108, **G109** (B1), **G110** dùng,
  quét kế tiếp 41, đơn kế tiếp 56.
- ✅ **Task 10 — nghiệm thu Realme 2026-10-27 tối ĐẠT** (spec mục 9.1): tạo khuôn → bản sao; xoá → mất ở mọi bộ chọn, form sửa
  giữ, tên vẫn tra được, câu *"đang tạm ngừng"*; khôi phục → hiện lại, không bản thứ hai; đổi tên + biểu tượng + từ khoá → bản
  sao theo; dọn bằng xoá mềm. Thao tác admin qua API backend (Admin-web chưa cài `node_modules`), backend của nhánh (TRƯỚC PR #168).
  Chưa đo: hai máy cùng tài khoản. `PersonFinance` đo 2026-10-27: 13 khuôn sống + 5 xoá mềm trước lượt (+1 khuôn thử *Thử đổi tên*
  xoá mềm sau lượt; bản sao ẩn của nó ở lại tài khoản 10). ⚠️ Đừng tạo / xoá khuôn thử trên Supabase dùng chung.

### 🧭 Phiên 17 (2026-10-27 khuya) — danh mục theo Admin-web Task 7–9 + review toàn nhánh (agent con); B1: spec duyệt + kế hoạch

- **Danh mục theo Admin-web:** Task 7 (`48f720de` + `78afc043` — lượt kéo toàn bộ bỏ so từ khoá khuôn, vì đổi tài khoản trên
  cùng máy), Task 8 (`55b7c39e`), Task 9 tài liệu (`2c5eb48a` `1f0e2b33` `42469cba` `3bb95de2`), review toàn nhánh (Opus) →
  một đợt sửa (`1585c30d..6fa1884d`) → soát lại đạt; chốt tài liệu `3fe6163e`. Người dùng chốt ba luật mới (khối 🗂️ ở trên).
  **Xong mã + tài liệu + nghiệm thu Realme (Task 10, spec mục 9.1 — đạt; chưa đo hai máy)**; người dùng chọn đo trước khi gộp
  `main` PR #168. Mốc **8257 pass / 10 skip**, analyze 20.
- **B1 (phân quyền theo gói — cột Premium + 22 công tắc):** người dùng duyệt bản viết spec (`aec5cea4`: *"Tới N ví"*, giữ tên 11
  mã, nghiệm thu thêm bước nhắc trước hạn hoá đơn + hết hạn lúc offline G109). Kế hoạch `docs/superpowers/plans/2026-10-27-phan-quyen-cot-premium-va-cong-tac.md`
  (gitignore, Task 0–13 + 8b, mục *Đã chốt* 8 điểm — trong đó **che chip "Tổng số dư"** ở Nhận xét Trang chủ khi
  `net_worth_overview` khoá, Trợ lý AI + Quản lý ví không đụng). Chưa preflight, chưa gửi Stitch (Task 0), chưa thi công.
- **B1 bắt đầu thi công (agent con, cuối phiên):** Task 0 gửi yêu cầu Stitch biến thể *"Đang tạm ngừng"* (trả `timeout`, không
  gửi lại — Task 5 hỏi người dùng); workspace SDD `.superpowers/sdd/2026-10-27-phan-quyen-cot-premium-va-cong-tac/`; preflight
  Fable **0 Chặn · 0 Sai im lặng · 12 Nhỏ** (chạy thử nguyên văn Task 1–4 xanh, ca G109 đỏ trên mã cũ), phán quyết ở sổ.
  **Dừng trước Task 1** theo yêu cầu người dùng.
- `main` có PR #168 (`7b56d822`) **chưa gộp** (gia đình nền móng + đơn 54; README `CAN-LAM/` sẽ xung đột). Chưa push.
- Giữ số: **G109** (B1), **G110** đã mở, kế tiếp **G111**; quét kế tiếp **41**; đơn kế tiếp **56**.

### 🧭 Phiên 16 (2026-10-27 tối) — thi công danh mục theo Admin-web Task 1–6 (agent con), Premium: trần 0 + spec B1 + đơn 55

Mốc `flutter test` **8232 pass / 10 skip** (đầu phiên 8202), analyze **20**, schema v31. **Chưa push** (10 commit).

- 🗂️ **Kế hoạch danh mục theo Admin-web** (spec + kế hoạch phiên 15) — người dùng chọn **agent con** (Fable preflight → Sonnet
  thực thi → Opus soát). Preflight Fable chạy thử nguyên văn Task 1–8 trên worktree tạm: 0 chặn · 1 sai im lặng (bước thử bản sai
  Task 7 không đỏ) · 7 nhỏ. Xong **Task 1–6**: `81bab141` luật ẩn `dangAnTheoKhuon` + `CategoryEntity.deletedAt` +
  `kemDanhMucDangGan` · `37991827` + `a95da3e9` (Task 2+3 gộp) cửa duy nhất `category/data/danh_sach_chon_danh_muc.dart`, DAO
  `getCategoryRows` / `watchCategoryRows` trả `(rows, khuon)`, `getTatCaKhuon`, câu *"… là danh mục hệ thống đang tạm ngừng"*,
  **test quét 40** · `59fdf5c1` form sửa hoá đơn / ngân sách giữ danh mục đang ẩn (`BudgetCubit.danhMuc`) · `8e5357c6` trần danh mục
  riêng so mọi khuôn · `ca2a0364` bộ tạo bản sao so theo **tên** (G108 — ghi vào tệp ở Task 9). **Còn:** Task 7 (`ThayDoiKhuon`) ·
  8 (`LanTruyenKhuon`) · 9 (tài liệu) · review toàn nhánh · 10 (máy thật). Ledger + phán quyết + minor hoãn ở
  `.superpowers/sdd/2026-10-27-danh-muc-mac-dinh-theo-thao-tac-admin/progress.md` (git bỏ qua).
- 💎 **Premium theo Admin-web** (khảo sát chỉ đọc ba phía — `.superpowers/khao-sat-premium-2026-10-27/`): **(a)** trần 0 = **không
  tạo thêm** (`3ec874aa`, người dùng chốt; bản cũ đọc 0 là rác — hoá đơn / danh mục riêng thành không giới hạn). **(b)** chia B1 cột
  Premium + công tắc · B2 chính sách hạ cấp · B3 `scope_config` · B4 chống lùi đồng hồ; **spec B1** `bfbd5e5b`
  `specs/2026-10-27-phan-quyen-cot-premium-va-cong-tac-design.md` (`trangThaiQuyen` ba trạng thái, *"bảng của gói đang hiệu lực"*,
  22 / 31 công tắc, 9 mã không bao giờ khoá, câu *"Đang tạm ngừng"*) — chờ người dùng soát bản viết; lộ **G109** (Basic sau khi
  Premium hết hạn offline dùng trần Premium đã lưu → tạo không giới hạn). **(c)** **đơn 55**
  `CAN-LAM/LICH-SU/PHAN_QUYEN_THEO_GOI_HOP_DONG_VA_TAI_LIEU.md` (`6b40f112`): cột Premium cho Basic, Trụ 1 mã LIMIT → 0, Premium không hạn
  ba nghĩa, đính chính `docs/Functional-Mobile/4_TRU_COT.md` (31 khẳng định sai).

### 🧭 Phiên 15 (2026-10-27 chiều) — danh mục mặc định theo thao tác Admin-web (spec + kế hoạch), đơn 54, gộp `main` @ `5c3547b5` + soát 7 đơn

Không đổi mã client (cây `src/Client-app` giữ hash `458742dc…` — không chạy lại `flutter test`; mốc vẫn **8202 / 10 skip**, analyze **20**).

- 🧩 **Hai câu hỏi người dùng → một thiết kế:** *"Admin-web khôi phục danh mục xoá mềm có ảnh hưởng client không"* và *"Admin-web
  bật / tắt tính năng Premium, chỉnh trần — client đáp ứng chưa"*. Câu hai **chỉ trả lời, chưa làm**: client đọc 11 / 31 công tắc +
  5 / 5 trần **của cột Basic**; cột Premium bỏ qua (Premium còn hạn = mở hết, chốt spec 2026-10-08); `scope_config` / `downgrade_policy`
  không đọc; trần **0** (Admin-web cho đặt, bỏ tick *Không giới hạn* ra 0) bị `TranGoi.tuJson` đọc là rác (ví / ngân sách / mục tiêu → 3,
  hoá đơn / danh mục → không giới hạn); `account.permissions_updated` / `account.upgraded` → `lamMoi()` chạy đúng. `docs/Functional-Mobile/4_TRU_COT.md`
  (NPBao) tả client làm những thứ client không làm (chống tua lùi giờ theo `max(date_transaction)`, ân hạn 3 ngày, `READ_ONLY`,
  mã `FEATURE_LOCKED`) — chưa đặt đơn.
- 📐 **Spec** `specs/2026-10-27-danh-muc-mac-dinh-theo-thao-tac-admin-design.md` (duyệt từng phần, `6b2b210b` + vá `869c0817` +
  `4b8b2864`): admin xoá mềm khuôn từ `kMocAnTheoKhuon` (00:00 giờ VN 2026-10-27) → bản sao **ẩn** khỏi mọi danh sách CHỌN (tính lúc
  đọc, không cột mới; bảng tra tên giữ); khôi phục → hiện; đổi tên / biểu tượng / thêm từ khoá → lan truyền (`ThayDoiKhuon` → `LanTruyenKhuon`
  trước bộ tạo bản sao); bản sao đã xoá chỉ đổi tên cục bộ (đẩy `delete` là server bỏ tên mới — bắt khi soát spec); bộ tạo bản sao so
  theo **tên** (đóng vòng đẩy hỏng *"Trả nợ"* Chi ↔ khuôn Vay/nợ — G108 khi thi công); quét 40. **Kế hoạch 10 task** (gitignore):
  `docs/superpowers/plans/2026-10-27-danh-muc-mac-dinh-theo-thao-tac-admin.md` — **chưa thi công**, người dùng để phiên sau.
- 📮 **Đơn 54** `CAN-LAM/KHUON_DANH_MUC_ADMIN_KIEM_TRUNG_TEN.md` (`c1c0627b`): `restoreCategory` / `addCategory` không kiểm trùng tên theo
  đúng chỉ mục `uq_category_default_name` (chỉ tên — đo `pg_indexes` Supabase) → `P2002` → 500; vế C báo trước hành vi client + hai điều
  client dựa vào (pull trả khuôn đã xoá, nâng `Server_update_at`). Số đơn gia đình nay bắt đầu từ **55**.
- 🔀 **Gộp `main` @ `5c3547b5`** (khối 🔀 cùng tên dưới) + soát 7 đơn backend báo xong (`ce9d208d`): 47 · 53 đạt; 43 · 44 · 48 · 49 · 52
  chuyển lại `CAN-LAM/` lần hai (người dùng chốt).
- Đo trên Supabase dùng chung (chỉ `SELECT`): **16** khuôn danh mục sống, **0** xoá mềm (13 mã ổn định + *Thu nợ*, *Trả nợ*, *Xăng xe*);
  bảng quyền 36 tính năng (31 công tắc + 5 trần).

### 🔀 Gộp `main` @ `5c3547b5` (2026-10-27, commit gộp `bc0b28ce`, chưa push) — backend báo xong 7 đơn; PO duyệt thi công gia đình

- `850fe23b` (NPBao): ba hồi quy CAO đơn 53 sửa theo mã (`mapEntityFields` chỉ áp `is_deleted === true`; JIT PayOS tính `newExpiresAt`;
  `encrypt` thử `decrypt` chuỗi `enc:…`); chatbot `res.on('close')` + `signal` + `timeout: 60000`; AIOps chỉ mở khoá `Inactive`, khoá IP
  vĩnh viễn → tạm 4 giờ; migration **38** (unique `payos_transaction_id`) + **39** (cấm khoá IP vĩnh viễn) — **chưa áp** Supabase (đo);
  xoá `database/)2_can_lam_all_migrations.sql`. `5c3547b5`: viết lại đơn 50, tạo **đơn cho client**
  `docs/superpowers/client-app/CAN-LAM/GIA_DINH_NEN_MONG.md` (SQLite v32 `idhousehold` 5 bảng, module `features/household/`, 16 endpoint,
  7 mã đẩy vĩnh viễn — khớp mã client đã có) — **client chưa soát** bản này với `docs/Family/`.
- Không tệp `src/Client-app` nào đổi; `check-ignore` không khớp; một xung đột (tiêu đề `CAN-LAM/README.md`).
- Soát (banner 🔎 *"2026-10-27"* đầu mỗi đơn): xem `ce9d208d` và banner đầu README `CAN-LAM/`.

### 🧭 Phiên 14 (2026-10-27 sáng) — push, hai mã lỗi gia đình, đo Realme (tin nhiều lần · biên lai MB thật · máy ảnh khi giữ Gemma)

- ✅ **Push** 10 commit phiên 12–13 (`6e6a783d..3b25da10`, người dùng chọn).
- ✅ **`HOUSEHOLD_ROLE_FORBIDDEN` + `HOUSEHOLD_WALLET_LIMIT`** vào `_permanentCodes` (`85b7186f`, khối 🏠) — tên do `docs/Family/` đề xuất,
  backend **chưa** chấp nhận; người dùng chọn thêm sớm.
- ✅ **Đo Realme** (bản debug `423f84a5…` trỏ `127.0.0.1:3000`, cài đè bản release — cùng khoá debug, dữ liệu giữ; sao lưu CSDL máy
  `D:\FlowMoney-saoluu\realme-truoc-phien14-2026-10-27\`; `adb reverse tcp:3000 tcp:3999` → proxy WebSocket ở scratchpad → backend
  `PersonFinance` + khoá dev, danh tính kiểm bằng tài khoản 10 `Active` trên CSDL ấy):
  - **Cỡ chữ đã về thường** (treo từ phiên 10): `font_scale` 1.0, không ghi đè mật độ, `mGlobalConfiguration {1.0 … sw360dp 480dpi}`.
  - **Tin admin tới ba lần** (cùng `id`, bản sao ngay + sau 3 s — giả backend phát hai lần qua event bus + Redis): app nhận 3 lần → **1**
    hàng, **1** thông báo khay (id = `osScheduledId`), hệ điều hành thấy 1 lần đăng. Mục 5l `NOTIFICATION_FEATURE.md`.
  - **Biên lai MB thật:** `goi=com.mbmobile | khai=false`, mẫu `_mb`, form chọn sẵn Ví MB Bank. Mục 7 `BIEN_DONG_SO_DU_FEATURE.md`.
  - **Máy ảnh khi đang giữ Gemma** (~3,0 GB PSS): ColorOS **không** giết app, mô hình không nạp lại, form tự điền. Soát mã thấy nếu
    bị giết thì mất ảnh (màn Quét không gọi `retrieveLostData`) → **G107**, mở và đóng cùng phiên (gạch dưới).
- ✅ **G107** (người dùng chọn *"mở G107 và sửa ngay"*): `NhanAnhQuetBoDo` (`home/presentation/widgets/`, không vẽ gì, trong cột Trang
  chủ) gọi `nhanAnhQuetBoDo` (`quet_anh_page.dart` — vẫn là tệp duy nhất import `image_picker`) một lần mỗi lần Trang chủ dựng mới; có
  ảnh bỏ dở ⇒ `push('/quet')`. 5 ca test, ba ca chính đỏ trước khi sửa, bản sai bỏ `try` đỏ. Nghiệm thu Realme: `am crash` lúc máy ảnh
  mở (ColorOS chặn *Không giữ hoạt động*) → tiến trình mới đọc ảnh bằng Gemma → màn khoá → *Đang đọc* → form → người dùng Lưu. Mục 5
  `QUET_ANH_FEATURE.md`, *Buổi 5* mục 10 `KHOA_APP_FEATURE.md`, G107 `CLIENT_APP_KNOWN_GAPS.md`.
  - **TalkBack:** người dùng bỏ.
- Proxy đo (`proxy_nhan_doi.js`, scratchpad — mất khi phiên đóng): Node `http` chuyển thẳng HTTP; WebSocket qua gói `ws` của `src/Backend`
  (`require.resolve('ws', { paths: [cwd] })`, chạy với cwd `src/Backend`), gửi thêm bản sao của khung `42["system.broadcast"` theo tệp cờ
  (danh sách độ trễ ms). Không ghi body / token.

### 🧭 Phiên 13 (2026-10-26 tối) — ba việc nhỏ của bàn giao phiên 12 + Tin từ FlowMoney + đo Realme

- ✅ **Kéo về bị máy chủ từ chối không còn im lặng** (đơn 53 vế C — ghi chú `enc:…` làm mọi `/sync/pull` 500 `DECRYPT_FAILED`): lượt kéo bị
  máy chủ **trả lời** bằng lỗi (≥ 400 trừ 401 · 403 · 429 · 503 — `keoVeBiMayChuTuChoi`, người dùng chốt *mọi lỗi máy chủ trả lời*) bật
  `SyncEngine.keoVeBiTuChoi` (`ValueListenable<bool>`, chủ sở hữu `ApDuLieuKeoVe`) ⇒ Trang chủ hiện **`DongNhacKeoVe`** ngay sau
  `DongNhacMayChu`: *"Chưa nhận được dữ liệu mới"* / *"Thay đổi từ máy khác chưa về, thay đổi trên máy này vẫn được gửi lên"* (biểu tượng
  `sync_problem` nền hổ phách; Stitch biến thể 4 màn `006c5a2e…` — lượt sửa báo `timeout`, chờ người dùng nhìn). Lỗi vẫn nuốt: **không**
  `error` (không thông báo *"Đồng bộ hỏng"*), **không** giãn cách; tắt ở lượt kéo thành công và `stop()`, mất mạng giữ nguyên. ⚠️ Cố ý
  **không** đi qua `TrangThaiMayChu`: `MayChuInterceptor` đặt lại nó ở mọi phản hồi thành công — lượt đẩy thành công sẽ xoá dòng nhắc dù kéo
  vẫn hỏng. Ca canh `sync_keo_ve_bi_tu_choi_test.dart` (9) + `dong_nhac_keo_ve_test.dart` (7).
- ✅ **Trần tổng 120 s cho một lượt Trợ lý online** (`kTranTongOnline`, người dùng chốt): backend gửi `: ping` mỗi 15 s (đơn 47 việc 6) nên
  `receiveTimeout` 45 s không còn nổ, mà backend không có trần nào cho lời gọi Gemini — Gemini treo là vòng xoay quay mãi. Quá trần
  datasource huỷ chính `CancelToken` của lượt (đóng socket như Dừng) và phát `LoiOnline(http null, 'quá trần tổng 120 s')` — trang rơi về
  máy / giữ phần đã hiện như mọi lỗi online, không đổi. G96 vế 2, mục 15.8 `AI_EDGE_FEATURE.md`, mục 10 dòng 24 spec trợ lý online.
- ✅ **Tin từ FlowMoney** (`system.broadcast`, kế hoạch 7 task phiên 11, làm inline — người dùng chọn): `docTinHeThong` (`3a582a66`) ·
  luồng `RealtimeChannel.tinHeThong` (`5d62c79f`) · loại thứ 21 `tinHeThong` + nhóm thứ bảy `tinFlowMoney` — chip *FlowMoney*, hàng
  Cài đặt *Tin từ FlowMoney* (`e8b3b36b`) · `NhanTinHeThong` ghi Trung tâm + khay theo luật bộ quét, nối MỘT lần ở `main.dart` — mục
  **5l** `NOTIFICATION_FEATURE.md`. Kiểm lại backend sau gộp `2b926d92` (spec đo ở `36f1ea43`): 5 tin bảo trì đều mang `metadata.type`,
  Admin-web gửi `level` chữ thường — spec còn đúng. Stitch: màn Trung tâm `65dab656…` người dùng xác nhận; màn Cài đặt `065eccd8…` và
  biến thể 4 dòng nhắc `006c5a2e…` — ba lượt sửa báo `timeout`, **chưa** hiện khi hỏi (không gọi lại).
- ✅ **Nghiệm thu Realme 2026-10-26 tối** (APK debug `f3098b8b…` trỏ proxy đo `127.0.0.1:3999` qua `adb reverse` → backend dev trên
  `PersonFinance` + khoá dev; xác nhận danh tính CSDL bằng dòng `account_device_history` của lượt đăng nhập admin trước khi mở app;
  sao lưu SQLite máy trước khi cài; proxy Node ở scratchpad — ghi `x-device-name` mỗi request, tiêm `500 DECRYPT_FAILED` cho
  `/sync/pull` theo tệp cờ, không ghi body / token):
  - **Tin từ FlowMoney:** admin `POST /api/notifications/broadcast` (`critical`, app mở) → log `[RealtimeChannel] Tin hệ thống <id>`,
    khay đúng tiêu đề / nội dung, id khay = `osScheduledId('tinHeThong:<id>')`, hàng đầu Trung tâm (biểu tượng loa, dải `critical`,
    nội dung trọn), chip *FlowMoney* cuối dải không tràn ở 360 dp và lọc đúng · tin mang `metadata.type: SCHEDULED_MAINTENANCE` → không
    hàng, không khay · tắt nhóm ở Cài đặt (hàng *Tin từ FlowMoney* cuối khối *Loại thông báo*) → kênh nhận (log id) nhưng không hàng,
    không khay · bật lại, app ở nền (`warning`) → khay; người dùng chạm khay → **Trung tâm thông báo** (ảnh màn xác nhận) · bảng máy
    đúng **2** hàng `tinHeThong`, `osDeliveredAt` có. Chưa đo: một tin tới hai lần (cùng `id`) — chỉ unit test.
  - **Dòng nhắc kéo về:** proxy tiêm 500 → tắt / bật Wi-Fi (máy không bật dữ liệu di động) → log *"Kéo về bị máy chủ từ chối: HTTP 500
    code=DECRYPT_FAILED"*, Trang chủ hiện *"Chưa nhận được dữ liệu mới"* (tiêu đề một dòng ở 360 dp) · gỡ cờ, kích lại → dòng **tự ẩn** ·
    không thêm thông báo *"Đồng bộ chưa thành công"* (bảng giữ 20 hàng `syncFailed`, mới nhất 22/10).
  - **`x-device-name`:** engine app gửi `Realme RMX2205 (Android 13)` ở mọi request HTTP (bắt tay socket không mang — đã biết) ·
    **engine nền**: `am crash` + `cmd jobscheduler run -f … 1081` (job một-lần `TuChuyenTienWorker`, tra trong
    `no_backup/androidx.work.workdb`) → hai `/sync/pull` của lượt nền cùng tên, `[Nen] Xong — mốc kế 06/11 08:00`, job một-lần mới
    (1082) đã hẹn · backend: **một** dòng `account_device_history` *Realme RMX2205 (Android 13)* (tạo 14:49Z bởi engine app,
    `last_active_at` 15:00:06Z bởi engine nền), không thêm dòng `Dart/…`.
- ✅ Chú thích `ten_thiet_bi.dart:10` + khối phiên 11 dưới: CORS đã cho `x-device-name` từ backend `49eafef6` (`1c47b2c9`).

### 🛰️ Phiên 11 (2026-10-26 chiều) — soát năm mục tài liệu v4 với mã backend `36f1ea43`, làm ba mục người dùng chọn

- **Soát** (`Event-Notification-to-ClientApp.md` v4 — tài liệu backend, chỉ đọc): **429 `RETRY_LIMIT_EXCEEDED`** — `retry-guard.middleware.js`
  chặn POST / PUT trùng **y body** > 3 lần / 10 s cùng IP, GET miễn; client không chạm được trong vận hành thường (`/sync/push` mang
  `pushedAt` theo ms, `/sync/pull` và `order-status` là GET) → **không làm**, và **không** gửi `x-retry-count`. **`account.countdown`** —
  client đã tự trừ số ngày (`dem_nguoc_xoa.dart`) → **không làm**. Ba mục người dùng chọn làm: quá tải, `x-device-name`, broadcast.
- ✅ **503 quá tải** (`0d3aacc2`): `SERVER_OVERLOADED` (`load-shedding.middleware.js`, event loop > 250 ms, `Retry-After: 5`) và
  `DB_POOL_OVERLOADED` (`db-bulkhead.js`, không header) ở lượt đẩy → `SyncEngine` không tính lượt hỏng, hẹn theo `Retry-After` (sàn
  30 s), kết thúc `pending` — trước đó là chu kỳ `error` → thông báo *"Đồng bộ hỏng"* sau **một** chu kỳ. Trần 3 chu kỳ liên tiếp
  (`SyncEngine.soLanQuaTaiKhongTinh`), quá thì tính như lỗi thường; `start()` / `stop()` xoá chuỗi (qua `_resetBackoff`). Không
  qua `TrangThaiMayChu` (không dòng nhắc / toast). Bảng *Phân loại lỗi đẩy dữ liệu* (mục 6) cập nhật. ⚠️ Giới hạn đã biết: trần đếm
  **chu kỳ**, mà mỗi lần ghi cục bộ trong lúc chờ vẫn kích một chu kỳ (`scheduleSync` gộp trong 2 s; như bảo trì G89) — bốn lần
  ghi cách nhau hơn 2 s giữa một đợt quá tải vẫn chạm trần và báo.
- ✅ **`x-device-name`** (Android): kênh Kotlin `flowmoney/thiet_bi` (`ThietBi.kt`, **không** `device_info_plus`) → `docTenThietBi`
  (`core/api/ten_thiet_bi.dart`, ASCII in được ≤ 150) đọc **một lần** ở `setupDependencies`, gắn vào BaseOptions của Dio chung **và**
  Dio `/auth/refresh`; kênh đăng ký ở **cả** engine app lẫn engine nền (`TuChuyenTien.chayHeadless`) — backend thêm một dòng
  `account_device_history` mỗi khi tên đổi, nên mọi đường của một máy phải gửi cùng tên. Web / iOS không gửi — không có kênh gốc
  (CORS `app.js:32` **đã** cho header từ backend `49eafef6`, đơn 49 vế E; câu *"chưa cho"* cũ sửa 2026-10-26 phiên 13). **Đo máy ảo** (bản debug trỏ máy chủ thu header tạm): `/auth/profile`, `/payment/subscription-info`,
  `/sync/push`, `/sync/pull` đều mang `"Google sdk_gphone64_x86_64 (Android 16)"`; bắt tay socket không mang (backend không ghi ở đó).
  ✅ **Engine nền + máy thật đo 2026-10-26 phiên 13** (Realme, khối 🧭 trên). Hôm nay **chưa ai đọc** bảng ấy (`getDeviceHistory` 0 chỗ gọi ngoài test).
- ✅ Cùng phiên: `NOT_OWNER` + bốn mã `HOUSEHOLD_*` vào lỗi đẩy vĩnh viễn (`8f8694bd`, khối 🏠 dưới); một câu mục 1b
  `KHOA_APP_FEATURE.md` (Quên PIN chỉ mạnh bằng mật khẩu + hộp thư email trên máy, `89923b55`).
- 📝 **Tin từ FlowMoney (`system.broadcast`) — spec duyệt, kế hoạch xong, CHƯA có mã** (người dùng chọn *"dừng ở kế hoạch"*). Spec
  `docs/superpowers/specs/2026-10-26-tin-tu-flowmoney-broadcast-design.md` (`30c8bead`, `03009c0c`); kế hoạch 7 task
  `docs/superpowers/plans/2026-10-26-tin-tu-flowmoney-broadcast.md` (gitignore, chỉ trên máy viết). Người dùng chốt: chỉ tin admin
  gõ tay (bỏ 5 tin bảo trì có `metadata.type`) · Trung tâm thông báo + khay hệ điều hành · tin lúc không nối socket thì mất (không
  đơn backend) · nhóm riêng *"Tin từ FlowMoney"* (chip *"FlowMoney"*) · luồng riêng `RealtimeChannel.tinHeThong` + hàm thuần
  `docTinHeThong` — ngoại lệ hộp đen thứ hai sau `account.force_logout`. Task 0 = thêm hàng + chip vào hai màn Stitch, người dùng
  nhìn xác nhận; chưa ai chọn inline / agent con.

### 🔐 Khoá ứng dụng — PIN 6 số + vân tay Keystore (2026-10-25, mã xong + qua review toàn nhánh và đợt sửa cuối; nghiệm thu Realme buổi 1 — F1 + M11; buổi 2 — M5, thanh trạng thái, `flutter_secure_storage` 10; phiên 8 — M7 · M8 · M12, buổi 3)

- **Phiên 10 (2026-10-26 trưa; lượt sửa 2 của phiên 9 — người dùng đã chọn sửa cả bốn chỗ):** (1) **thẻ từng ngân sách** (`budget_tabs_view.dart`)
  chọn bố cục theo bề rộng thật (`doRongChu`, khuôn G74): không vừa một hàng thì hai số tiền xuống dưới căn phải — Realme 320 dp × 1,6 từng gãy *"Còn
  49 / 0.000 / đ"*; dòng phụ `formatLienKhoi`; (2) **Trang chủ** tách `TieuDeGiaoDichGanDay` (`home/presentation/widgets/`), tiêu đề `Flexible` — *Xem tất
  cả* thôi bị cắt; (3) **màn Đăng nhập** *Quên mật khẩu?* `Flexible` căn phải, chân trang `Wrap` căn giữa; (4) **lệch cỡ** thẻ tổng Sổ giao dịch + nút Google /
  Apple → `NhanCoDeu` (ô biểu tượng Apple 24 dp). Đo Realme (release) + máy ảo (debug, màn Đăng nhập) đạt, nhưng lộ **lỗi font nạp muộn**: Inter tải bằng
  `google_fonts` (không đóng gói) nạp sau khung đầu, phép đo chữ trong `LayoutBuilder` không chạy lại → nút *"Googl"* cụt khi mở lạnh; bộ test mù vì nạp font
  trước khi dựng. Sửa bằng **`BoCucTheoFont`** (`core/ui/do_chu.dart` — `LayoutBuilder` dựng lại khi `PaintingBinding.systemFonts` đổi) ở `NhanCoDeu`, thẻ
  ngân sách và chín chỗ đo chữ khác (người dùng chọn sửa luôn), **test quét 39** `core/ui/do_chu_qua_bo_cuc_theo_font_test.dart`. Chi tiết số đo: mục 10
  `KHOA_APP_FEATURE.md` (*Lượt sửa 2*). ⚠️ Mẹo đăng xuất máy ảo bằng xoá tệp kho rồi chép bản sao về **hỏng** với `flutter_secure_storage` 10.3.4 (token mất,
  phải đăng nhập lại — máy ảo đang ở màn Đăng nhập). Test **8.106 / 10 skip**, analyze 20. Commit `b7d30bd6` · `0251284e` · `711c3cf0`; chưa push.
  Cùng phiên: **soát bảo mật `00d32976..HEAD`** — 0 lỗ hổng đạt ngưỡng (ứng viên *Quên PIN + đặt lại mật khẩu qua email* bị loại
  3/10: chỗ yếu là luồng khôi phục tài khoản có từ trước); **soát lại cả 10 đơn `CAN-LAM/`** (người dùng yêu cầu, chỉ đọc mã `main` +
  CSDL Supabase) — không đơn nào được làm thêm, kết quả ở banner 🔎 README `CAN-LAM/` và đầu từng đơn. **Lượt sửa 3 cỡ chữ 1,6**
  (`544d29bb` + tiêu đề thẻ): thanh điều hướng dưới `NhanCoDeu` (+ `kieuDo`), thẻ *Chưa đặt ngân sách* bỏ trần dòng, khung thẻ việc chờ
  duyệt (D1 / C1) đo bằng `vuaSoDong` — nút xuống dưới khi chữ không vừa hai dòng (cụt cả ở cỡ thường 320 / 360 dp); đo Realme đạt —
  mục 10 `KHOA_APP_FEATURE.md` (*Lượt sửa 3*).

- **Phiên 9 (2026-10-26; người dùng chọn M15 + nút Google, dựng `--release`, nghiệm thu còn lại, rồi soát bảo mật · biên lai MB · M13):** (1) **M15** — hàng
  *Tự khoá sau* đo tiêu đề + giá trị bằng `TextPainter` (họ chữ theme + `textScaler`), không vừa thì giá trị xuống dưới dòng phụ (mục 8 `KHOA_APP_FEATURE.md`);
  **nút Google / Apple** màn Đăng nhập (ngoài mảng khoá app): đệm ngang 12 + nhãn một dòng tự co (`FittedBox`); test đo bằng font thật (`napFontThat`,
  Roboto ×1,1 ≈ Inter cỡ 1, ×1,76 ≈ Inter cỡ 1,6). (2) **M13** — màn khoá nhận phím số + Backspace
  của bàn phím vật lý (`Focus` riêng xin tiêu điểm tường minh; luật tắt số một định nghĩa `_tatSo`; mục 8 `KHOA_APP_FEATURE.md`). (3) **Buổi 4 Realme (bản release)** — R8 vân tay, M13, M15 đạt; cỡ chữ 1,6
  + 320 dp lộ lỗi bố cục ngoài mảng → người dùng chọn sửa cả: widget dùng chung **`NhanCoDeu`** (`shared/widgets/` — một nhóm nhãn trong các ô bằng nhau
  co CÙNG hệ số, đo lại ở cỡ đã co vì bề rộng chữ không tỉ lệ thẳng) cho **hàng nút nhanh** Trang chủ (+ đệm 2 dp mỗi ô — *"Thêm thuThêm chi"* dính ở cả cỡ 1;
  ngưỡng P17 0,85 → 0,8) và **hai tab Ngân sách**; tách `DauTrangChu` (chữ *FlowMoney* co, chuông cố định), `TheTongSoDu` (tiêu đề + chip `Wrap` đủ bề rộng,
  con số một dòng tự co), `TheTongSoGiaoDich` (ba cột `Expanded`, số tự co); chip *Giọng nói & Gõ* của ô Nhập nhanh (`Wrap`); nhãn *SỐ DƯ ĐẦU / CUỐI KỲ*
  ở trang Phân tích xuống dòng thay vì cắt (bản Xem trước báo cáo vốn không cắt); tiêu đề *Danh mục chi tiêu* trang Ngân sách `Flexible` (test lộ, máy chưa
  cuộn tới); **M16** — `android:defaultFocusHighlightEnabled=false` ở LaunchTheme + NormalTheme cả bốn `styles.xml` (bàn phím vật lý làm Android vẽ khung
  xanh-vàng quanh `FlutterView`). Test đo bằng font thật ×1,1 / ×1,76; ⚠️ bản release không vẽ sọc vàng — đo máy bằng mắt. Test **8.090 / 10 skip**,
  analyze 20.

- **Phiên 8 (2026-10-25 khuya; người dùng chọn cả bốn việc mở của bàn giao phiên 7):** (1) **M7 · M8 · M12 · `_napCho`** (`b49217ca`) — mốc chờ sau sai PIN xa hơn
  15 phút kẹp về `nay + kChoToiDa` **và ghi lại** kho (bẫy 28: kẹp không ghi = đếm ngược không về 0), `resumed` khi đang khoá đọc lại kho; lượt làm tươi P9 bỏ bản đọc
  khi `lanKiem` đã đổi; Kotlin `TIMEOUT` → `HUY`, `SECURITY_UPDATE_REQUIRED` → `KHONG_HO_TRO`, `xoaHet` bọc `try` từng alias; trang Đặt PIN đọc nghiêm ngặt (đọc hỏng ở chế
  độ `dat` → hỏi PIN hiện tại). (2) **`WebSocketConnectionClosed`** (`f8ae62ca`, ngoài mảng khoá app — kênh thời gian thực): gốc ở `socket_io_client` 3.1.6
  `WebSocketTransport.doClose` gọi `_ws?.close()` không `await` trong khi `package:web_socket` ném khi server đã đóng trước; bọc kết nối bằng `WebSocketDongEm`
  (`setWebSocketConnector`), `web_socket` khai thẳng ở pubspec; test máy chủ Engine.IO giả trên `ServerSocket` thô (ghi `41` + khung đóng **một** lần — `HttpServer`
  ghi hai lần thì không tái hiện). (3) **Thanh trạng thái một kiểu cho cả app** (`81c09b8a`): `VungThanhTrangThaiGoc` (`shared/widgets/`) dưới lớp khoá, hằng chung
  `kKieuThanhTrangThaiSang` / `kKieuThanhTrangThaiToi` (`shared/theme/`), màn Quét tự bọc kiểu tối (bẫy 26). (4) **Buổi 3 trên Realme** (mục 10 `KHOA_APP_FEATURE.md`):
  thanh trạng thái · 17 (320 dp) · 21 (Quét ảnh khi khoá) · 6a / 6b (chạm thông báo khi khoá, app sống / đã chết) · `WebSocketConnectionClosed` (khoá TK10 qua API
  admin — 0 dòng lỗi) · 11 (proxy `proxy_giu_pull.js` giữ `/sync/pull` — lượt đầu không bao giờ xong mà mở lại không hỏi PIN cũ) — **đạt**; lộ **M15** (hàng *Tự khoá
  sau* gãy dòng ở 320 dp). Người dùng chốt giữ `resetOnError` (bẫy 27) và giữ *không miễn khoá* lối app tự mở máy ảnh / chọn ảnh (spec mục 8). Test **8.051 / 10 skip**,
  analyze 20. Chưa push.

- **Buổi 2 (2026-10-25 tối, phiên 7, bản debug trên Realme — mục 10 *Buổi 2* `KHOA_APP_FEATURE.md`):** **`flutter_secure_storage` 9.2.4 → 10.3.4** ghim cứng
  (`f5a90f4b`, `AndroidOptions` mặc định): lần mở đầu gói chuyển kho thật **16 / 16 mục** sang RSA-OAEP + AES-GCM (~160 ms, logcat), lần hai đi thẳng; PIN, gói Premium,
  mốc kéo về, cài đặt khoá còn nguyên; bản `--release` dựng đạt. Hệ quả: `resetOnError` mặc định biến mục giải mã hỏng thành *vắng* (bẫy 27 — chấp nhận, cần root).
  Test: 7 lớp giả `implements FlutterSecureStorage` đổi `IOSOptions` / `MacOsOptions` → `AppleOptions`. **M5 đóng** (`f1daea24`, người dùng chọn *Back đưa app xuống
  nền*): `LopKhoaApp` giữ Back qua `didPopRoute` — đăng ký trước `Router` con và Flutter hỏi theo thứ tự đăng ký (bẫy 14); tấm Quên PIN mở thì Back = Huỷ; hàm dùng
  chung `duaAppXuongNen` tách từ `ThoatHaiLan`. **Thanh trạng thái** màn khoá tự đặt kiểu trong suốt (`AnnotatedRegion`, bẫy 26) + lớp mờ tấm Quên PIN phủ cả thanh
  trạng thái (`c5010e1b`). Đo trên máy đạt cả ba; vân tay sau khi nâng kho người dùng chạm — đạt.
- **Buổi 2b (2026-10-25 tối, các bước đăng xuất — mục 10 *Buổi 2b*):** backend nền trỏ `PersonFinance` (kiểm danh tính CSDL trước bằng script chỉ đọc), "mạng treo"
  giả bằng máy chủ TCP không trả lời (máy bay không cắt `adb reverse`), khoá tài khoản thử bằng API admin rồi mở lại ngay. **Đạt:** D-1 (vẫn khoá) · 10 / P12 · 10a mạng treo
  + có mạng · M11 trên máy · 12a (socket `force_logout` khi đang khoá) · 12b (phiên chết lúc mở lạnh) — **C1 ba đường đạt theo video** (tách khung 1/60 s bằng WinRT,
  định vị bằng cỡ JPEG); 11 đạt có điều kiện (lượt đồng bộ đầu xong < 1 s, chưa chen được vào giữa). Lộ **M14**: `dongPhien` xoá alias vân tay **trước** POST đăng xuất →
  đăng xuất bị cắt giữa chừng làm vân tay tự tắt với câu *"Vân tay trên máy đã thay đổi"* (sai lý do; an toàn không đổi) → ✅ người dùng chọn sửa câu báo: Kotlin
  trả mã mới `MAT_KHOA` khi alias không còn → *"Vân tay đã tắt — nhập mã PIN rồi bật lại trong Cài đặt"*; lặp D-1 trên Realme đạt. Quan sát
  ngoài khoá app: `Unhandled Exception: WebSocketConnectionClosed` từ `socket_io_client` khi server cắt socket (✅ sửa phiên 8, `f8ae62ca`). Script đo lưu
  `D:\FlowMoney-saoluu\cong-cu-do\`.

- **Nghiệm thu Realme buổi 1 (2026-10-25 chiều, bản release, backend tắt — mục 10 `KHOA_APP_FEATURE.md`):** đạt bật / mở lạnh / tự khoá (30 s, Ngay,
  5 phút) / sai PIN + chờ + P9 / vân tay (mở, tạm khoá, thêm vân tay mới → tự tắt) / **I1 tách riêng** (giờ tường +19,7 s, đồng hồ khởi động +90,2 s → khoá;
  giờ máy chỉnh bằng `adb shell cmd alarm set-time`) / G100 / G106 / chạm đôi. **Số vòng PBKDF2 = 50.000** (`73b25616`; 30k → 160–193 ms, 60k → 324 ms,
  50k → 297–357 ms). **F1:** quay lại app sau ≥ mức lộ ~1 khung Trang chủ trong hiệu ứng mở (engine vẽ lại khung cuối trước `resumed`; thẻ Đa nhiệm thì đen)
  → người dùng chọn che bằng Flutter ở `inactive` (`KhoaAppMo(che)`) → `4c7945ed`, đo lại hai đường (mở bằng lệnh, từ Đa nhiệm) không còn khung nội dung.
  **M11:** dòng nhắc *"Khoá ứng dụng đã tắt — bật lại trong Cài đặt"* sau đăng nhập mật khẩu (cùng commit). M5 (Back khi khoá gỡ route dưới) xác nhận trên máy.
  Còn: các bước **đăng xuất** (C1, M11 trên máy — cần backend `PersonFinance`), quét ảnh / PayOS / chạm thông báo khi khoá, 320 dp (ColorOS chặn `wm density`).

Người dùng chọn *"Bảo mật tiếp"* sau soát bảo mật (khối 🔒 bên dưới) và yêu cầu đối chiếu thị trường (khảo sát 2026-10-24, spec mục 2).
Spec `docs/superpowers/specs/2026-10-24-khoa-app-pin-sinh-trac-design.md` (người dùng duyệt từng phần; sau soát Task 12 đổi thân spec
mục 4/5/6 — đăng xuất chỉ xoá alias Keystore; sau review toàn nhánh (I4) cấu hình PIN xoá ở hook `sauXacThucMatKhau`, ngay sau `login()`), kế hoạch 13 task (gitignore) thi công bằng agent con
(Fable preflight 16 phát hiện · Sonnet thực thi · Opus soát từng task + review toàn nhánh), dải commit `a0c6dacf..393e626f` (30 commit, đếm 2026-10-25: 22 thi công · `f6699e64`
tài liệu Task 13 · 7 đợt sửa cuối `5fa1b69c..393e626f`). Tài liệu bàn giao đầy đủ: **`docs/KHOA_APP_FEATURE.md`** (quyết định, luồng, bản đồ tệp, mô hình đe doạ mục 1b, 28 bẫy (đếm 2026-10-25 khuya), Stitch, checklist nghiệm thu).

- **Làm gì:** Cá nhân → Bảo mật & Tuỳ chọn → *Khoá ứng dụng*: bật = đặt PIN 6 số (PBKDF2-HMAC-SHA256 Dart thuần, **cục bộ**, không lên
  server) + tuỳ chọn vân tay (kênh Kotlin `flowmoney/sinh_trac`, `BiometricPrompt` + `CryptoObject` trên khoá AES-GCM `AndroidKeyStore`,
  **không** `local_auth`); *Tự khoá sau* Ngay / **30 giây** / 1 / 5 phút; sai PIN 5 lần → chờ 30 s, 6 → 1 ph, 7 → 5 ph, ≥ 8 → 15 ph (đếm giữ
  qua lần tắt app); *Quên mã PIN?* = đăng xuất → đăng nhập lại bằng mật khẩu. Miễn phí mọi gói. Lớp phủ nằm ngoài `Navigator`.
- **Review toàn nhánh (Opus, 2026-10-25) → đợt sửa cuối:** **C1** (Critical) lớp che `KhoaAppDangRoi` giữ tới khi router đứng yên ở route công khai (`TheoDoiRouteCongKhai` + `AppRouter.laRouteCongKhai`,
  van an toàn 3 s; bộ theo dõi bỏ qua `PopupRoute` — màn Đăng nhập mở hộp thoại lý do ngay khung đầu, không bỏ qua là luôn chờ hết van) — trước đó gỡ ngay lúc phiên mất làm lộ trang được bảo vệ dưới hiệu ứng sang Đăng nhập; **I1** tự khoá đo thêm bằng đồng hồ khởi động `CLOCK_BOOTTIME` qua `dart:ffi` (chỉnh giờ máy
  lùi không vượt khoá nữa); **I2** kho phân biệt vắng / hỏng (`docNghiemNgat`; hỏng → vẫn khoá, `kCauKhongKiemDuoc`); **I3** `batVanTay` khi đã bật không gọi kênh + chống chạm đôi mở hai trang PIN;
  **I4** hook `sauXacThucMatKhau` xoá PIN cũ ngay khi mật khẩu được chấp nhận (không đợi vòng đồng bộ đầu); mục nhỏ M1–M4, M6, M9, M10, T1, T5–T7.
- **Test:** `flutter test` **8.051 pass / 10 skip** sau phiên 8 (2026-10-25 khuya, 5 ph 22 s; mảng khoá app 158 ca khai báo / 18 tệp); **8.037** sau M14 (mảng 150 ca); **8.035** sau M5 + thanh trạng thái (`c5010e1b`); **8.027** sau F1 + M11 (`4c7945ed`, 2026-10-25 chiều; mảng khoá app 142 ca); trước đó **8.017** (đo 2026-10-25 sau bản vá cuối `be3bdf26` — bộ theo dõi route bỏ qua hộp thoại, 3 ph 38 s theo log, +141 so với 7876; mốc trước đợt sửa 7.981), `flutter analyze` **20** (mức nền), `flutter build web --debug` đạt
  (import có điều kiện `dart:ffi`); mảng 128 ca / 16 tệp dưới `test/features/khoa_app/` + 1 ca `test/core/router/theo_doi_route_cong_khai_test.dart` (đếm grep 2026-10-25). Build `--release` đã dựng đạt ở Task 5
  (R8, manifest) — **chưa dựng lại sau đợt sửa cuối**, chưa chạy trên máy.
- **Việc còn (đều ở `KHOA_APP_FEATURE.md`)** — *cập nhật 2026-10-25 chiều: (1) xong phần không đăng xuất, (2) xong (50.000), M11 đã làm — dòng đầu khối; câu dưới là ảnh chụp trước buổi 1:* (1) **nghiệm thu Realme** (mục 9: 23 bước + D / E; **không đăng xuất ở đầu buổi**, nhánh Đăng xuất chỉ sau khi kiểm danh tính CSDL + chép CSDL; điểm mới: **C1 quay màn hình 60 fps** ba đường, **I1** đồng hồ khởi động tăng khi
  tắt màn hình + chỉnh giờ lùi vẫn khoá, G100 gỡ khỏi Đa nhiệm) — người dùng hoãn sang phiên sau; (2) **đo số vòng PBKDF2 trên bản release** (`kSoVongMacDinh` 30.000 là số tạm, mục tiêu 200–300 ms); (3) minor còn
  mở mục 8: M5 Back khi khoá pop route dưới · M7 `_lamTuoiKhoa` đè `lanKiem` · M8 `choDen` tương lai xa · **M11 mọi đăng nhập mật khẩu tắt khoá im lặng (hỏi người dùng có muốn dòng nhắc)** · M12 `TIMEOUT` → `LOI` · M13 phím vật lý; (4) đơn CAN-LAM 51 đã thêm banner —
  backend có thể tả lại §2.3 `01_XAC_THUC_VA_BAO_MAT.md` theo spec; (5) nâng `flutter_secure_storage` 9 → 10 trình riêng (cấu hình khoá app nằm
  trong kho ấy — spec mục 9).
- ⚠️ **Đổi thiết kế sau soát (bẫy lớn nhất):** đăng xuất xoá cấu hình PIN ở `dongPhien` thì giết tiến trình giữa `logout()` (POST trước, xoá
  token sau) là mở lại vào thẳng app không PIN — nay `dongPhien` chỉ xoá alias; cấu hình xoá ở hook `PhienDieuPhoi.sauXacThucMatKhau` (chỉ sau đăng nhập
  mật khẩu thành công, gọi ngay sau `login()`; **không** ở `moPhienCucBo`, **không** ở `sauDangNhap`). Hệ quả đã ghi ở mục 1b tài liệu: mọi đăng nhập mật khẩu tắt khoá; Quên PIN rồi đăng nhập tài khoản KHÁC thì dữ liệu cục bộ
  tài khoản cũ bị dọn (`purgeDataForOtherAccounts`).
- ⚠️ **Ghi nhận cho phiên sau:** khoá là lớp giao diện — SQLite không mã hoá, thông báo trên khay vẫn hiện, chụp màn hình được, ảnh Đa nhiệm chỉ trống từ Android 13, khuôn mặt Class 2 không dùng được, API 24–27 chỉ PIN (mục 1b).
  Quét 38 **không** canh log PIN / bí mật (chỉ `.balance · .amount · .note · .args · .noiDung · .ghiChu`) — bẫy 19.

### 🔒 Soát bảo mật toàn client-app (2026-10-24) — 0 lỗ hổng đạt ngưỡng; bốn đợt siết; đợt 5 soát CVE thư viện (vá Flutter `GHSA-frr6-h895-5pxp`); đợt 7 (referrer biên lai, lịch nhắc mất sau force-stop)

Người dùng: *"kiểm tra toàn bộ client-app xem hiện tại đang có lỗ hổng nào"*. Quy trình security-review áp lên **cả cây**
`src/Client-app` (không chỉ diff): năm agent theo mặt tấn công (xác thực / phiên · mạng · thành phần Android + IPC · deeplink +
đường dẫn tệp · lưu trữ + log + SQL) → bốn agent lọc dương tính giả → giữ độ tin ≥ 8. **Không ứng viên nào đạt**: log PII ở
Trang chủ 6/10 (có thật, mức thấp — đọc logcat cần máy chủ / bug report), `http://` 3/10 (địa chỉ commit là loopback / máy ảo
— rủi ro là quy trình phát hành), `MainActivity` export mở route bất kỳ 2/10 (chỉ điền sẵn, người dùng bấm Lưu), băm SHA-256
không salt của mật khẩu 2/10 (kho Keystore; mã chết).
- ✅ **Sửa 1 — log dữ liệu người dùng ở bản release** (`debugPrint` không bị lược): xoá 6 lệnh ở `home_page.dart` (có từ
  `271c7774`, 2026-08-12 — tổng tài sản, tên + số dư từng ví, 5 giao dịch kèm nguyên văn ghi chú = nội dung chuyển khoản D1,
  tên / SĐT người khác); `vong_lap_cong_cu.dart` chỉ in `g.args` khi `kDebugMode` (như `phien_mot_loi_goi.dart`). Canh bằng
  **quét 38** `core/utils/log_khong_lo_du_lieu_nguoi_dung_test.dart` (37 dành cho quét gia đình). Trái §13.6
  `docs/progress/Client-app.md` trước đó.
- ✅ **Sửa 2 — đổi mật khẩu không đóng phiên**: `changePassword` xoá token nhưng màn không báo `AuthBloc` → `authRedirect` đẩy
  `/login` về `/home`, `dongPhien` không chạy (đồng bộ, socket, cờ D1 / biên lai, lịch tự chuyển tiền nền chạy tiếp không
  token). Màn nay `add(LogoutRequested())` (khuôn nút Đăng xuất ở `profile_page.dart`); ca canh
  `profile/presentation/pages/change_password_page_test.dart` dựng router + `AppRouter.authRedirect` thật, thử bản sai đỏ.
- ✅ **Đợt 2 (cùng ngày, người dùng chọn *"Siết bảo mật đợt 2"*, thiết kế ngắn duyệt trong chat):** (a) địa chỉ backend chọn
  **lúc build** — `--dart-define=API_BASE_URL=…` thắng mặc định (10.0.2.2 / 127.0.0.1 giữ nguyên), không sửa tay
  `app_constants.dart` nữa; bản **release** gọi máy chủ công khai qua `http` là `StateError` ngay ở getter `baseUrl` (mọi nơi
  dùng — Dio, Dio làm mới, socket, engine nền — đều qua đó); nội bộ 127 / 10 / 172.16–31 / 192.168 / `localhost` vẫn cho http
  (`core/constants/dia_chi_may_chu.dart`, 19 ca); (b) `MainActivity` mang `flutter_deeplinking_enabled=false` (⚠️ đo Realme
  cùng tối: cờ này CHỈ chặn data URI — extra `route` lúc khởi động lạnh vẫn mở form; chặn thật ở router, *Đợt 6* dưới); (c)
  `allowBackup="false"` + `dataExtractionRules` (`res/xml/data_extraction_rules.xml`) loại chín vùng ở cả `cloud-backup` lẫn
  `device-transfer` — **đổi máy: đăng nhập lại, kéo dữ liệu đã đồng bộ; phần chỉ có trên máy không theo** (người dùng duyệt);
  (d) đăng nhập thôi ghi tên đăng nhập + băm SHA-256 mật khẩu (mã chết), đăng nhập / xoá phiên dọn hai khoá cũ; (e)
  `donTuJson` chỉ nhận `checkoutUrl` / `qrUrl` `https`. Ca canh: `core/constants/dia_chi_may_chu_test.dart`,
  `core/bao_mat_manifest_test.dart` (đọc manifest + XML — vùng mù), `auth/xoa_phien_tren_may_test.dart`,
  `premium/data/models/don_thanh_toan_test.dart`. Đo Realme cùng tối (*Đợt 6* dưới): ✅ `bmgr backupnow` trả *"Backup is not
  allowed"*, cờ gói mất `ALLOW_BACKUP`; ❌ `am start … --es route /add` **vẫn mở** form (đã sửa ở đợt 6). Chưa đo: chuyển máy
  trực tiếp (D2D); bản release build với `API_BASE_URL` http công khai văng lúc mở.
- ✅ **Đợt 3 (cùng ngày, người dùng chọn đúng bốn phương án đề xuất + ghim mô hình):** (a) `MainActivity.onCreate`
  `setRecentsScreenshotEnabled(false)` (Android 13+) — ảnh Đa nhiệm trống, **không** cờ cửa sổ bảo mật (chụp màn hình +
  `adb screencap` vẫn chạy; ca canh cấm chữ ấy trong `MainActivity.kt`); (b) màn Đổi mật khẩu bỏ công tắc *"đăng xuất thiết bị
  khác"* (server `auth.service.js` `changePassword` LUÔN thu hồi mọi token) → dòng *"Đổi mật khẩu sẽ đăng xuất mọi thiết bị,
  kể cả máy này."*; Stitch `2d791998…` gửi sửa — lượt gọi **timeout**; ✅ người dùng nhìn trên Stitch và xác nhận **đúng ý** (2026-10-24 phiên 4); (c) `build.gradle.kts`
  đọc `android/key.properties` → ký khoá thật, thiếu thì ký debug + cảnh báo (lệnh keytool + mẫu tệp ở *Lệnh hay dùng*
  `CLAUDE.md`); (d) thông báo màn khoá **không đổi** — theo cài đặt *"Ẩn nội dung nhạy cảm"* của máy (`NOTIFICATION_FEATURE.md`
  mục 2); (e) `kUrlMoHinh` ghim commit `1caa527c…` (HEAD đo: đúng cỡ + ETag SHA-256), không băm lại (`AI_EDGE_FEATURE.md` mục
  2); (f) CSV xuất: ô chữ mở đầu `= + - @` / tab / CR thêm `'` (số thuần giữ nguyên). ✅ Đo Realme cùng tối: thẻ FlowMoney
  trong Đa nhiệm là ô đen trơn (thẻ app bên cạnh vẫn hiện nội dung).
- ✅ **Đợt 4 (cùng ngày, người dùng chọn *"việc nhanh"*):** (a) quét 38 thêm `.ghiChu` — 5 lệnh `log` in `chinh.ghiChu`
  (từ khoá tìm, tên danh mục / ví lấy từ câu hỏi) nay chỉ in nội dung khi `kDebugMode` (release in số chỗ); 3 chỗ `"$ten"`
  (tên hoá đơn / ngân sách / mục tiêu), `ai_chat_page.dart` `debugPrintCauHong` và `slm_dien_giai.dart` (không ai gọi) chặn tay
  — **không ca canh** (quét theo tên biến bắt nhầm 6 chỗ: tên sự kiện socket, `${cau.length}`…); (b) BIDV / MB lấy *"Mã
  giao dịch"* / *"Ma GD"* lần **cuối** (ngân hàng gắn mã sau nội dung người chuyển viết — lần đầu là người lạ chọn được mã, tức
  khoá chống trùng `bienDong:<mã>`), nội dung BIDV kéo tới lần cuối; (c) `web/index.html` sql.js có `integrity` SHA-512 (khớp
  cdnjs, tính lại đối chiếu) + `crossorigin` (tệp `.wasm` tải qua `locateFile` không gắn được); (d) **đơn CAN-LAM 51**
  `TAI_LIEU_XAC_THUC_LECH_MA.md` — sửa `docs/Functional-Mobile/01_XAC_THUC_VA_BAO_MAT.md` §2.2–2.3 (không đăng nhập offline
  bằng băm, không SharedPreferences, không vân tay).
- ✅ **Đợt 5 — soát CVE thư viện (cùng ngày, người dùng chọn *"Soát CVE thư viện"* rồi cả bốn việc sửa):** hỏi OSV
  (`api.osv.dev/v1/querybatch`) **193** gói Pub hosted của `pubspec.lock` (bỏ 5 gói `sdk`) → **0** advisory; **146** toạ độ
  Maven của `gradlew :app:dependencies --configuration releaseRuntimeClasspath` (JDK `D:/Android/AndroidStudio/jbr`) → **1**
  (`okhttp 4.9.0`); đối chứng dương cả hai (`dio 4.0.0` → `GHSA-9324-jv53-9cc8`, `okhttp 3.12.0` → `GHSA-3cqm-mf7h-prrj`).
  OSV **không** theo dõi 18 toạ độ đóng của Google (ML Kit, Play Services, Firebase transport) và thư viện native của LiteRT /
  QNN — "0" không có nghĩa "sạch" ở vùng ấy; iOS chưa soát. Kết quả theo mức:
  (a) **Flutter 3.47.5 / Dart 3.13.4 — `GHSA-frr6-h895-5pxp` (High, công bố 2026-10-23):** `dart:io` trên Android dùng BoringSSL
  dựng sẵn, không chặn 8 chứng chỉ trung gian eMudhra lộ khoá → kẻ đứng giữa giả được chứng chỉ mọi tên miền. App **dính
  thật**: không `SecurityContext` / ghim chứng chỉ / adapter riêng, nên Dio (đăng nhập, `/sync/push`, PayOS, chat SSE, ảnh QR
  Dio trần) và socket.io đều qua đó; tải mô hình (`background_downloader`, TLS hệ thống) và mở trang PayOS (trình duyệt) thì
  không. Vá: Flutter **3.47.8** (Dart 3.13.7, 2026-10-23). (b) `okhttp 4.9.0` — CVE-2021-0341 (kiểm tên miền chứng chỉ sai,
  sửa ở 4.9.2): vào qua `flutter_gemma` → `large_file_handler` 0.5.2, mà `flutter_gemma` chỉ gọi gói ấy để **chép asset**,
  còn app nạp mô hình bằng `.fromFile(...)` (`slm_runtime.dart`) — không chạy tới được, chỉ máy quét báo. (c) SQLite Maven
  `sqlite3-native-library:3.52.0` (CVE-2026-11822 / 11824 FTS5, sửa 3.53.2) là **dương tính giả**: `libsqlite3.so` duy nhất
  trong APK release đọc ra **3.53.4** (source 2026-07-24) — gói `sqlite3` 3.5.1 tự dựng SQLite qua hook và thay bản Maven.
  (d) sql.js 1.8.0 của bản web mang **SQLite 3.39.3** (2022-09-05, đọc trong `.wasm`) — trước ~10 CVE SQLite đã sửa; OSV trả
  rỗng chỉ vì CVE ghi theo SQLite chứ không theo gói npm; mọi CVE ấy cần SQL do kẻ tấn công soạn, bản web chỉ để chạy thử.
  Bảo trì (không CVE): `flutter_gemma` / `flutter_gemma_litertlm` **ngừng phát triển** trên pub.dev (đổi tên `flutter_edge_ai`
  — bản vá sau này không về tên cũ); `sqlite3_flutter_libs` sang `0.6.0+eol` (không cần với `sqlite3` 3.x);
  `flutter_secure_storage` 9.2.4 (mới nhất 11.2.0; ✅ nâng **10.3.4** ngày 2026-10-25 tối — khối 🔐 *Buổi 2*). Sửa:
  ✅ **sql.js 1.8.0 → 1.15.1** (`web/index.html`: thẻ `<script>` + `integrity` SHA-512 mới — tự tính khớp cdnjs — + URL
  `locateFile`); `bao_mat_manifest_test.dart` thêm ca *mọi URL sql.js cùng một phiên bản* (thử bản sai: chỉ nâng thẻ, quên
  `locateFile` → đỏ `{1.15.1, 1.8.0}`). Đo Chrome headless (hạ tầng skill `chay-app`) trên trang dựng từ **chính** hai khối
  `<script>` của `index.html`: `sqlite_version()` = **3.54.0**, chèn / đọc chữ tiếng Việt, `create_function`, `export` rồi mở
  lại, `ON CONFLICT DO UPDATE` đạt, 0 lỗi JS; đối chứng âm đổi một ký tự mã băm → SRI chặn, `initSqlJs` không có. Changelog
  1.9 → 1.15.1 không đổi chữ ký API Drift dùng.
  ✅ **okhttp ràng buộc 4.12.0** (`android/app/build.gradle.kts`, khối `dependencies { constraints { … } }` kèm `because(…)` —
  nhẹ tay hơn `force`; giữ 4.x vì 5.x đổi API mà plugin biên dịch với 4.x): cây release `okhttp:4.9.0 -> 4.12.0` (kéo `okio`
  3.4.0 → 3.6.0), OSV hỏi lại **0** advisory; dex của APK release mang `okhttp/4.12.0` (bản trước: `okhttp/4.9.0`). Ca canh ở
  `bao_mat_manifest_test.dart` đọc `build.gradle.kts` (thử bản sai ràng buộc 4.9.0 → đỏ *"vẫn dính CVE-2021-0341"*).
  ✅ **Gỡ `sqlite3_flutter_libs`** (không tệp nào import; Drift mở CSDL qua `NativeDatabase` của `sqlite3` 3.5.1 — changelog
  `0.6.0+eol`: *"không còn cần từ `sqlite3` 3.x"*): lock mất đúng 8 dòng, cây release mất `project :sqlite3_flutter_libs` +
  AAR `sqlite3-native-library:3.52.0` (146 → 145 toạ độ); APK release vẫn mỗi ABI (arm64 / armeabi-v7a / x86_64) đúng một
  `libsqlite3.so` **3.53.4** như trước. iOS chưa dựng thử (không máy Mac).
  ✅ **Flutter 3.47.5 → 3.47.8** (Dart 3.13.4 → 3.13.7 — vá (a)): SDK git `~/flutter` nhánh `stable` ff tới `737ba8f8`; ghim
  CI `.github/workflows/client-app.yml`; khối *Toolchain* `CLAUDE.md`. Lock không đổi do SDK. Đo: `flutter analyze` **20**
  (0 error · 0 warning — đúng `MUC_NEN`), `flutter test` **7.870 / 10 skip** (4 ph 12 s; cũng 7.870 trên 3.47.5 ngay trước khi
  nâng — hai việc trên không đỏ ca nào), `flutter build apk --release` đạt 226,7 MB, `libflutter.so` mang engine `cf636b1d…`
  của 3.47.8; dòng cảnh báo ký debug **có hiện** ở `flutter build` (*"! FlowMoney: không có android/key.properties…"* — việc
  tồn của đợt 3). Bẫy: extension Dart của VS Code giữ `bin/cache/dart-sdk` và tự mở lại language-server < 1 s sau khi bị dừng
  (người dùng nhờ dừng → vòng canh dừng liên tục trong lúc thay SDK); checkout thẻ là *detached* → kênh `[user-branch]` (cả
  hai ghi ở *Toolchain*). ⚠️ **Chưa chạy trên máy thật** (không máy nào cắm): đăng nhập / đồng bộ qua TLS, Gemma, OCR trên
  APK mới. Bản vá chỉ tới máy khi **cài lại** — APK đang nằm trên Realme / OnePlus dựng trước hôm nay (Dart 3.13.4), vẫn dính.
  Phép kiểm web là trang thử dựng từ `index.html`, chưa `flutter build web` chạy app thật trên 3.47.8 (web chỉ để chạy thử).
- ✅ **Đo Realme tối 2026-10-24 + Đợt 6 (chặn route từ ngoài thật):** người dùng cắm Realme, chọn bản **debug 3.47.8** (cài đè
  19:03, cùng khoá `e315e3bf` — Realme hết dính `GHSA-frr6-h895-5pxp`) và đo bốn nhóm. Kết quả:
  ✅ không sao lưu (`Backup is not allowed`, mất `ALLOW_BACKUP`) · ✅ Đa nhiệm ô đen · ❌→✅ route ngoài (dưới) ·
  ✅ **G104 trên Realme** (lần đầu đo máy này): nói *"một triệu hai tiền sách"* → *"Đọc ra hai số khác nhau"* hai chip
  1.000.000 · 1.200.000, ô số tiền để 0 đ, danh mục *Giáo dục* (Gemma CPU nạp 1,2 s, lượt có tool 14,9 s) ·
  ✅ **Quét** tờ *ỦA TEA* hai lần: số tiền 398.800 đúng cả hai (lần 1 Gemma đọc 331.000, phép chốt G101 giữ số luật, không
  hiện chip; lần 2 luật = Gemma = 398.800), nhưng **ngày giờ điền lúc quét** — OCR đọc *"Ngày: 14/ 10/20Z6"*, *"Giờ vào:. 1407"*,
  *"Giò ra: 1407"* mà luật không nhận (`thieu={thoiGian}`); người dùng cho là tờ để lâu, mực mờ — **không sửa**, ghi lại.
  Mở camera / trình chọn ảnh khi đang giữ Gemma (2,1–2,8 GB) thì ColorOS **giết app ở nền** (`exit-info` SIGKILL / *OTHER KILLS
  BY SYSTEM*), app dựng lại và vẫn hoàn tất lượt quét. · ✅ đăng nhập / kéo / đẩy (6/6) / socket trên backend dev.
  **Đợt 6:** khởi động lạnh `am start -n com.flowmoney.flowmoney/.MainActivity --es route /add` **mở form Thêm giao dịch** dù đã có
  `flutter_deeplinking_enabled=false` — cờ ấy chỉ chặn data URI; extra `route` thành `defaultRouteName` và go_router lấy làm vị
  trí ban đầu. Sửa: `overridePlatformDefaultLocation: true` ở `AppRouter.createRouter` (người dùng chọn); ca canh
  `core/router/route_mac_dinh_nen_tang_test.dart` đọc vị trí ban đầu của `GoRouter` (không dựng trang — `authRedirect` lúc chưa
  đăng nhập che lỗi), đỏ `/add?noi=1` trước khi sửa; đo lại Realme 19:55: cùng lệnh → **Trang chủ**. Chú thích manifest và
  docstring `bao_mat_manifest_test.dart` sửa theo. Chưa đo: bấm thông báo hệ điều hành / tóm tắt D1 lúc khởi động lạnh (đi
  payload plugin và extra riêng, không qua route nền tảng).
  ⚠️ **Sự cố CSDL trong lượt đo** (lỗi quy trình phía Claude): `src/Backend/.env` trỏ **Supabase dùng chung** từ 2026-10-17
  (12 tài khoản 1–88, **không có tài khoản 10** — 0 hàng ở 17 bảng có cột tài khoản; 0 / 230 UUID của máy), còn tài khoản 10
  của Realme sống ở PostgreSQL 18 **cục bộ** `PersonFinance` (`D:\Program Files\PostgreSQL\18`; 20 tài khoản; refresh token
  cuối 2026-10-11). Chạy `npm run dev` trơn rồi mở app → `/auth/profile` 401 → `/auth/refresh` 401 → app tự đăng xuất (đúng
  thiết kế; tắt backend thì app giữ phiên). Xử lý (người dùng cho phép đích danh từng việc): `npx prisma generate` (client cũ
  2026-10-20); áp `database/26`, `27` ×2, `28`–`36` lên **`PersonFinance`** (mỗi tệp một giao tác, 33 xoá 0 tài khoản; trước đó
  `pg_dump` ra `D:\FlowMoney-saoluu\PersonFinance-truoc-mig26-36-2026-10-24.dump`), `prisma migrate diff` sau áp: 0 cột / 0 bảng
  thiếu; backend chạy với `DATABASE_URL` / `DIRECT_URL` trỏ cục bộ (không sửa `.env` — người dùng chốt chỉ ghi lại). Người
  dùng lỡ đăng nhập tài khoản **11** trước → app dọn dữ liệu tài khoản 10 trên máy (đúng thiết kế) → vào lại 10 kéo đủ phần
  server có. Đối chiếu bản sao chép trước đó (`D:\FlowMoney-saoluu\realme-tk10-2026-10-24\`): hàng **sống** trước = sau ở mọi bảng
  (6 ví · 90 giao dịch · 14 hoá đơn · 6 ngân sách · 2 mục tiêu · 16 danh mục); 25 hàng thiếu (2 ví · 18 giao dịch · 5 hoá đơn)
  đều **đã xoá mềm**, không hàng sống nào trỏ tới → không khôi phục. Mất thật là phần cục bộ → ghép lại từ bản sao (dừng app,
  ghép trên PC, `integrity_check` ok, gộp WAL, chép vào máy, xoá `-wal` / `-shm` cũ): thông báo 10 → 169, nhật ký 4 → 169,
  phản hồi B1 8 · B2 2, giây xem Phân tích 17, từ khoá về đúng tập cũ (*trà sữa*, *grab*; bỏ *grabfood* vừa gieo lại).
  Backend còn log 66 dòng *"Lỗi giải mã AES-256-GCM"* trên `PersonFinance` — khoá mã hoá ở `.env` hiện tại khác khoá đã mã hoá
  dữ liệu cũ (phía backend, chưa xử lý). ⚠️ **Đính chính (phiên 4):** câu *"hàng sống trước = sau ở mọi bảng"* trên chỉ **đếm
  hàng** — so từng cột thì **65 ghi chú khác** (bản mã `enc:…`); xem gạch *Đo Realme lượt 2 + Đợt 7* ngay dưới.
- ✅ **Đo Realme lượt 2 + Đợt 7 (2026-10-24 tối, phiên 4 — người dùng chọn *"Đo tiếp trên Realme"*):** bốn phép đo còn tồn:
  ✅ **chạm thông báo lúc app đóng** sau đợt 6, hai đường: (a) `flutter_local_notifications` — bật tạm *Tổng kết tuần* Thứ Bảy
  20:24 (trả về Thứ Hai 08:00 sau đo), `am crash` (activity không chạy), chạm → app tự sang **Xuất báo cáo 12/10 – 18/10**, qua
  cửa quyền Premium bằng gói đã lưu khi backend tắt; Trang chủ trống *"0 đ"* vài giây trước đó là khung khởi động bản debug,
  mở lạnh lại thấy đủ số. (b) tóm tắt Kotlin — chia sẻ ảnh trắng vào `NhanBienLaiActivity` bằng `am start`, `am crash`, chạm
  *"Có 1 biến động số dư mới"* → **Trung tâm thông báo, tab Biến động**. ✅ **D2D:** `bmgr` với `LocalTransport` không bật được
  cờ `is_device_transfer` (ColorOS chặn `WRITE_SECURE_SETTINGS` cho shell) → *"Backup is not allowed"*; với `D2dTransport` của
  Google, hệ thống **có** chạy sao lưu (`allowBackup=false` không chặn chuyển máy trên Android 12+) nhưng D2dTransport báo
  *"Package com.flowmoney.flowmoney doesn't have any backup data"* — `dataExtractionRules` loại sạch; phương thức trả về
  `BackupTransportService` (tác dụng phụ: lượt sao lưu dừng tiến trình app). ✅ **Bản release `API_BASE_URL=http://…` công
  khai** (ký khoá debug, 226,7 MB): `StateError` *"Bản phát hành không được gọi máy chủ công khai qua http"* ở `main.dart:57`
  (`sl<RealtimeChannel>()` đọc `baseUrl`) → **đứng ở màn chờ (logo)**, tiến trình sống, không văng; `verifySession` bắt mọi lỗi
  nên không đường nào đăng xuất / xoá dữ liệu. Cài lại bản debug ngay sau.
  **Đợt 7 — hai lỗi lộ trong lượt đo, sửa cùng tối (TDD, đo lại trên máy):** (1) **lịch nhắc mất im lặng sau force-stop**
  (**G106**) —
  `pendingIds()` đọc danh sách lịch của plugin (SharedPreferences), không phải AlarmManager; force-stop xoá báo thức, danh sách
  còn, `resync` thấy "đã chờ" thì bỏ qua → nhắc hoá đơn mất hẳn (khoá không đổi giữa các lượt). Đo: force-stop → 0 báo thức,
  mở app quét xong → vẫn 0, danh sách 3. Sửa: lượt `resync` đầu mỗi tiến trình (`ReminderScheduler._daKhoiPhuc`, DI giữ một
  bản) đặt lại cả lịch "đã chờ" — không huỷ trước, không ghi `dat_lich`. Đo lại: 0 → **3**, danh sách 3 (không nhân đôi). Bẫy
  **7.14** `NOTIFICATION_FEATURE.md`; ca canh `reminder_scheduler_test.dart` (2 ca mới đỏ trước khi sửa; 2 ca G59 / B5a đổi
  sang **một** bộ đặt lịch — lượt đầu của bộ mới nay là lượt khôi phục). (2) **`NhanBienLaiActivity` tin `EXTRA_REFERRER`** —
  đo trước khi sửa: `am start … --es android.intent.extra.REFERRER_NAME android-app://com.mbmobile` từ shell → hàng chờ
  `"goi":"com.mbmobile"`, Trung tâm thông báo *"Biên lai chưa đọc được · MB Bank"*, form *"Từ biên lai MB Bank"* chọn sẵn **Ví MB
  Bank**. Sửa: gỡ `EXTRA_REFERRER` + `EXTRA_REFERRER_NAME` trước khi đọc `referrer` (gói hệ thống ghi); log debug thêm `khai=`.
  Đo lại: cùng lệnh → `goi=com.android.shell | khai=true`; qua **bảng chia sẻ ColorOS** (`android/ResolverActivity`, uid 1000
  mở thay bên gửi) → `goi=com.android.shell | khai=false` — bảng chia sẻ chuyển danh tính bên gửi qua kênh hệ thống, không đặt
  extra. ⚠️ **Chưa đo với app MB thật**: nếu chính app MB đặt `EXTRA_REFERRER` khi chia sẻ thì nay `khai=true`, gói gửi rơi về
  bảng chia sẻ → nguồn *Biên lai* chung (mất mẫu `_mb`, mất học ví theo nguồn) — đo bằng một biên lai MB thật trên bản debug, đọc
  dòng `BienLaiThu: nhan | goi=… | khai=…`. Ca canh `bien_lai_noi_day_test.dart` (gỡ cả hai extra, trước dòng đọc).
  ✅ **Đo với app MB thật 2026-10-27 (phiên 14):** `goi=com.mbmobile | khai=false` — app MB không đặt extra; hàng *MB Bank* đọc mẫu
  `_mb`, form chọn sẵn Ví MB Bank (khối 🧭 Phiên 14).
  ⚠️ **Sự cố `enc:` (gốc phía backend, đơn CAN-LAM 52):** Trang chủ hiện ghi chú `enc:24…2106…`. So từng cột bản sao
  `realme-tk10-2026-10-24` với CSDL máy: chỉ cột `note` khác — **64 giao dịch + 1 hoá đơn** (đều `synced`). Gốc: `decrypt()`
  (`src/Backend/utils/crypto.util.js`) giải hỏng thì `return str` (bản mã); dữ liệu `PersonFinance` mã hoá bằng **khoá dev
  mặc định** của tệp ấy (65/65 giải được, khớp chữ gốc), còn backend chạy chiều nay dùng khoá `.env` (0/65). Không chỉ chữ rác:
  khoản *"Số dư ban đầu"* 200.000 đ mất tiền tố nên Thu nhập tháng 10 nói 200.000 thay vì 0. Người dùng chọn: **khôi phục 65
  ghi chú từ bản sao** (dừng app, sửa trên bản chép, `integrity_check` ok, `updated_at` / `sync_status` giữ nguyên, SHA-1 khớp,
  xoá `-wal` / `-shm` — bản trước khi sửa ở `D:\FlowMoney-saoluu\realme-tk10-truoc-khoi-phuc-ghichu-2026-10-24-2050\`) và **chỉ
  viết đơn backend**, không chặn ở client (client ghi `''` khi thiếu `note`, nên chỉ 5xx là không phá dữ liệu — bảng trong đơn).
  Bật backend cho Realme về sau phải kèm **`DATA_ENCRYPTION_KEY` = khoá dev mặc định** (*Lệnh hay dùng* `CLAUDE.md`).
  ⚠️ **Dấu vết thử trong dữ liệu máy:** nhật ký B5a có `dat_lich` / chạm của *Tổng kết tuần* Thứ Bảy 20:24 (lịch thử) và sự
  kiện của một hàng `bienDong` thử (đã *Bỏ qua* = xoá cứng); hai dòng hàng chờ biên lai thử bị xoá trước khi app nhập — đọc nhật
  ký để học giờ thì bỏ qua các mốc ấy. Mốc `flutter test` **7.876 / 10 skip** (+3). Bảo trì lộ khi build: Flutter cảnh báo
  Gradle 8.14, AGP 8.11.1, Kotlin 2.2.20 sắp hết hỗ trợ.
- **Còn lại, chưa sửa / chưa ghi mục G** (sau đợt 7): khoá app PIN 6 số + vân tay Keystore — **spec duyệt**
  (`docs/superpowers/specs/2026-10-24-khoa-app-pin-sinh-trac-design.md`, đối chiếu Money Lover / Money Manager / Spendee / Wallet /
  MoMo + OWASP MASVS-AUTH-2), **năm màn Stitch người dùng xác nhận**, kế hoạch 13 task (gitignore) — **chưa thi công**; ⚠️ **Cho kế hoạch gia đình lát 1 (Task 4):** `anh_xa_keo_ve.dart` lấy `idaccount` hàng kéo về từ payload (danh mục
  rơi về 0) — hàng của nhà đúng là người tạo, nhưng hàng riêng nên bỏ khi khác tài khoản phiên; **đừng** ép `Value(accountId)`.
- Đã soát và ổn: SQL đều hằng / bind; không bypass chứng chỉ; Bearer chỉ tới backend (đường tương đối, ảnh QR Dio trần không
  token), socket token qua `setAuth`; token chỉ ở `flutter_secure_storage`; mọi tên tệp từ deeplink / hàng chờ qua
  `tenTepBienLaiHopLe`, deeplink dựng bằng `Uri(queryParameters:)`; PendingIntent `IMMUTABLE` tường minh; tool AI chỉ đọc;
  không bí mật viết cứng. Mốc `flutter test` **7.834 / 10 skip** (+8) sau đợt 1, **7.860 / 10 skip** (+26) sau đợt 2;
  analyze 20; `flutter build apk --debug` đạt sau đợt 2 (manifest gộp mang `allowBackup="false"`, `dataExtractionRules`,
  `flutter_deeplinking_enabled`). Sau đợt 3: **7.865 / 10 skip** (+5), analyze 20; `flutter build apk --release` đạt
  (226,6 MB, chứng chỉ `CN=Android Debug` — đúng nhánh dự phòng khi thiếu `key.properties`); dòng cảnh báo ký debug in bằng
  `logger.quiet` (`warn` bị chế độ im của Gradle nuốt — đo bằng `gradlew -q assembleRelease --dry-run` với JDK
  `D:/Android/AndroidStudio/jbr`; `gradlew` trần dùng Java 8 hệ thống và gãy). Sau đợt 4: **7.868 / 10 skip** (+3), analyze 20.

### 🏠 Chức năng GIA ĐÌNH (nhà nhiều người) — brainstorming + spec 1/4 nền móng + đơn backend 50 (2026-10-23) — (lúc viết chưa có mã; lát 1 mã xong 2026-10-28, khối 🏠 đầu mục 14)

Người dùng: *"bổ sung chức năng dành cho vợ chồng"*. Brainstorming loại **kiến trúc**; mỗi quyết định chọn qua câu hỏi (bảng mục 1
spec): cả bốn nhu cầu (quỹ chung cùng ghi · xem chung · ai nợ ai · mục tiêu chung) · quỹ thật **và** chi tự trả · **gia đình nhiều
người** (tối đa 6) · ba vai Owner / Member / Viewer · chủ nhà cần Premium · riêng tư *chung + chọn thêm* · **hướng A — nhà là chủ
sở hữu thứ ba** (cột `idhousehold` cho ví, giao dịch, mục tiêu, ngân sách, danh mục; loại B quyền theo bản ghi, C chỉ chiếu) · dữ
liệu nhà **chỉ ở khu *Nhà mình*** · bộ danh mục riêng của nhà · giải tán = xoá mềm · phần server **backend làm theo đơn**.
- **Spec** `docs/superpowers/specs/2026-10-23-gia-dinh-nen-mong-design.md` — phần 1/4 (nền móng); ba phần con sau mỗi phần một
  spec + đơn. Hoá đơn chung, QR, offline tạo nhà, nhiều nhà / tài khoản: ngoài phạm vi.
- **Đơn 50** `CAN-LAM/LICH-SU/GIA_DINH_NEN_MONG.md` (người dùng: *"viết file trình bày chi tiết cho backend đọc"*) — agent gom điểm nối
  backend có `file:line`; SQL nháp migration 37, 12 endpoint + hình dạng trạng thái nhà, mã lỗi API, phạm vi kéo về, luật tham chiếu,
  4 mã đẩy mới, khoá quyền `household` + giới hạn `household_members`, `ReadOnly` theo Premium chủ, `household.changed`, sao danh mục,
  11 ca kiểm + câu SQL.
- ⚠️ **Lộ khi gom điểm nối (lỗ hổng có sẵn, đã xác minh bằng mã):** `/sync/push` chỉ so `payload.idaccount` với token; nhánh **sửa**
  của ví / giao dịch / ngân sách / hoá đơn / mục tiêu chỉ so `update_at`, `softDelete` xoá theo khoá chính — biết UUID là ghi đè / xoá
  được bản ghi người khác. Đặt làm **vế A (cao)** của đơn 50, mã mới `NOT_OWNER` (client sẽ thêm vào lỗi vĩnh viễn).
- Hai điều chỉnh spec trong lúc viết đơn: id nhà là **số nguyên do server cấp** (không UUID — nhà chỉ tạo khi có mạng); luật
  `HOUSEHOLD_SCOPE_MISMATCH` có **ngoại lệ** giao dịch riêng trỏ `idgoal` tới mục tiêu của nhà mình (khoản góp — phần 4).
- **2026-10-24 — kế hoạch thi công lát 1** `docs/superpowers/plans/2026-10-24-gia-dinh-nen-mong-lat-1.md` (gitignore, chỉ trên máy
  viết): 13 task, lát 1 = lõi + dữ liệu + trạng thái nhà, **chưa màn nào**; lát 2 (6 màn + route `/nha/*` + `MaQuyen.giaDinh`) viết
  sau khi Stitch có 6 màn. Người dùng **duyệt bốn chỗ kế hoạch khác spec** (câu hỏi chọn được, chọn cả bốn): `keoLaiToanBo` thay
  *"xoá mốc + `syncNow`"* (mốc kéo về nằm trong RAM — xoá kho không đủ) · một bộ `DieuPhoiDoiNha` (phủ cả máy thứ hai cùng tài
  khoản) · không hook `datNha` · trần thành viên từ `household.maxMembers`. Cả 12 chỗ ghi ở **mục 11 spec** (thắng thân khi lệch).
- Chưa có mã. Người dùng chọn *"dừng ở spec"*: **chưa** chọn cách thi công (agent con / inline), **chưa** cho vẽ 6 màn Stitch.
- ✅ **2026-10-26 — Task 5 của kế hoạch làm riêng, trước lát 1** (người dùng chọn): `NOT_OWNER` + bốn mã `HOUSEHOLD_*` đẩy vào
  `_permanentCodes` (`core/sync/gui_lo_dong_bo.dart`), năm ca ở `sync_failure_handling_test.dart`, bản sai đỏ. Backend bật vế A
  (kiểm chủ sở hữu) trước cả lát 1 thì hàng bị từ chối không bị đẩy lại mãi. Phần còn lại của lát 1 vẫn chưa có mã.
- ✅ **2026-10-27 — thêm sớm hai mã của bộ `docs/Family/`** (người dùng chọn, biết backend **chưa** chấp nhận tên):
  `HOUSEHOLD_ROLE_FORBIDDEN` (`01` mục 3) + `HOUSEHOLD_WALLET_LIMIT` (`02A`) vào `_permanentCodes` — `_permanentCodes` nay 15 mã; hai
  ca mới trong vòng ca gia đình của `sync_failure_handling_test.dart` đỏ trước khi thêm. Backend đặt tên khác lúc thi công thì sửa cả
  hai chỗ (mã + ca), không thì mã mới rơi về lỗi tạm và bị gửi lại mãi.
- 📝 **2026-10-26 (sau) — người dùng MỞ RỘNG thiết kế** (*"tạo nhóm gia đình, ví chung (nhiều ví), mời hoặc mã mời, góp quỹ, chủ ví đặt hạn mức
  từng thành viên — mở rộng giúp tôi"*). Brainstorming loại kiến trúc, 18 quyết định qua câu hỏi chọn được (bảng mục 2 `docs/Family/00_TONG_QUAN.md`):
  **bỏ** *ai nợ ai* và *cho nhà xem* · chỉ Chủ nhà cấu hình (ví chung, hạn mức, định mức, ngân sách, mục tiêu) · vượt hạn mức = **cảnh báo + báo
  Chủ nhà** (không chặn — app ghi sổ, không giữ tiền) · mời bằng **email** (trong app + thư kèm mã; một câu trả lời cho mọi email; mã gắn email) ·
  góp / rút = **cặp hai khoản** nối bằng `Idfund_pair` (không nới luật phạm vi) · cài đặt của nhà **trên server kèm `/households/me`** · nửa riêng
  tính là chi *"Góp quỹ gia đình"* · người ghi + Chủ nhà sửa / xoá · Thành viên chỉ thấy hạn mức của mình · **mục tiêu chung = công tắc trên ví
  chung** (tiến độ = số dư ví — tránh mất số khi hai người góp offline, vì `goals.currentAmount` là cột cộng dồn ghi-sau-thắng). Người dùng chỉ
  định viết vào **`docs/Family/`** (thư mục backend tạo) thành **bộ tệp theo phần** cho backend / PO xem và thảo luận: `00_TONG_QUAN` · `01_NEN_MONG`
  (mời email, ma trận vai × thực thể + `HOUSEHOLD_ROLE_FORBIDDEN`) · `02A` ví chung + góp / rút · `02B` hạn mức · `02C` định mức + tự góp ·
  `02D` ngân sách + báo cáo · `03` mục tiêu chung. Bộ này **thắng** spec 2026-10-23 và đơn 50 khi lệch (8 chỗ — mục 6 tổng quan); banner ở cả hai.
  14 loại thông báo mới, nhóm `giaDinh` (bảng mục 8 tổng quan). Soát backend **hoãn** tới sau khi tài liệu đủ (người dùng). Chưa có mã; kế hoạch lát 1
  (2026-10-24) vẫn dùng được cho lõi phần 1.

### 🔀 Gộp `main` @ `2b926d92` (2026-10-26, commit gộp `3636110d`, đã push cùng bộ `docs/Family/` — `1fedd00a..e36b4a4e`, người dùng yêu cầu để backend kéo về đọc) — PR #161–#163: backend báo xong 9 đơn CAN-LAM; `.gitignore` gỡ dòng chặn `plans/`

- **Người dùng:** *"trước khi làm thì hãy lấy code mới nhất về"* (để viết tài liệu gia đình vào `docs/Family/`). 3 commit backend, 85 tệp; **0 tệp
  `src/Client-app`** (cây giữ hash `69f561ce` → không chạy lại `flutter test`); `check-ignore` `test/` không khớp.
- **Backend chuyển đơn 43–49, 51, 52 sang `DA-XONG/`** kèm khối *"PO duyệt & hoàn tất thực thi 9 mục"* ở README; `CAN-LAM/` còn **50** +
  `CLIENT_INTEGRATION_GUIDE.md`. Thêm `docs/superpowers/client-app/CAN-LAM/README.md` (danh sách việc đề nghị client làm — mục 5 ghi *"PO hoãn
  gia đình"*). Người dùng hoãn soát tới sau khi viết xong tài liệu gia đình, rồi cùng ngày bảo *"quay lại phần đang làm dở"* ⇒ **client soát xong**
  (bốn agent chỉ đọc song song: mã HEAD + CSDL Supabase `SELECT`): **chỉ 45 đạt trọn**; 46, 51 đạt phần chính (ở lại `DA-XONG/` + banner phần dư);
  **43, 44, 47, 48, 49, 52 chuyển lại `CAN-LAM/`** (người dùng chốt) — banner 🔎 *"lượt báo xong"* đầu mỗi tệp. Đáng nhớ: 47 việc 5 và 48 việc 2
  backend báo làm mà mã không đỡ (48: script test nay chọn **tài khoản admin**, 4 giao dịch ghi vào ví thật của tài khoản 1). **Ba hồi quy CAO do
  chính lượt sửa → đơn mới 53** `CAN-LAM/HOI_QUY_SAU_LUOT_BAO_XONG.md`: `is_deleted: false` gỡ cờ xoá mềm (hàng đã xoá sống lại, `bc4e4f7f`) · JIT
  PayOS Premium vô thời hạn (49 G thiếu `newExpiresAt`) · `encrypt()` giữ chuỗi `enc:…` trong khi `decrypt()` nay ném (một ghi chú `enc:1:2:3` khoá
  mọi lượt `/sync/pull`). Danh sách việc backend đề nghị client: không mục nào vừa mới vừa cần (trả lời ở mục 10 tài liệu đồng bộ).
- **`SYNC_DOCUMENTATION.md` bị backend viết đè lần ba** (`bc4e4f7f`, lọt qua lượt gộp vì không xung đột). Người dùng bảo *"đang có 2 file về sync,
  đồng bộ về một file duy nhất trong folder sync"* ⇒ **gộp** bản client + `docs/Admin-web/Sync-To-ClientApp.md` (backend, v3.2) thành một
  `docs/superpowers/sync/SYNC_DOCUMENTATION.md` dựng lại từ mã (`75126cec`): bảng trường lấy bằng máy từ tệp test hợp đồng + `schema.prisma` +
  `anh_xa_keo_ve.dart`; tệp backend thay bằng vài dòng trỏ (người dùng cho phép đích danh); mục 14 *Trao đổi* để backend ghi thay vì viết đè.
- **Xung đột duy nhất:** `CAN-LAM/README.md` — lấy bản backend cho khối báo xong + bảng mục 0; banner client đổi thành *"client CHƯA soát"* +
  khối 🏠 báo trước thiết kế gia đình đang mở rộng; hàng 50 giữ bản client.
- **`.gitignore` của main gỡ 11 dòng** (`docs/superpowers/plans/`, `.superpowers/`, `docs/superpowers/client-app/`, `docs/superpowers/auth/`,
  `docs/category/`, `docs/deploy_Cloud/`, `docs/superpowers/sync/*`, `src/Backend/prisma/migrations/`, hai `seed_roles.js`) — 103 mục cục bộ hiện ra
  chưa theo dõi. Người dùng chọn **ẩn trên máy này** qua **`.git/info/exclude`** (không commit, không sửa `.gitignore` chung); kế hoạch backend đã
  commit trong `plans/` vẫn được theo dõi. Máy khác clone về sẽ **không** có lớp chặn này.

### 🔀 Gộp `main` @ `0ab9cbd4` (2026-10-25, commit gộp `1fedd00a`, đã push) — PR #159: sync contract v4, bảo trì, AIOps, admin; backend viết đè tài liệu đồng bộ của client lần hai

- **Nội dung:** commit backend `36f1ea43` — 39 tệp (`src/Backend` bảo trì / admin / AIOps, `src/Admin-web`, `docs/Admin-web/*`,
  `docs/Family/GIA_DINH_NEN_MONG.md` mới); mã đồng bộ đổi đúng một dòng (`sync.repository.js` thêm `create_at` vào select danh mục —
  client bỏ qua khoá lạ). **0 tệp `src/Client-app`** → không chạy lại `flutter test`; `check-ignore` không khớp; `CAN-LAM/` không bị đụng.
- **Xung đột duy nhất:** `docs/superpowers/sync/SYNC_DOCUMENTATION.md` — viết đè lần hai thành *"Hợp đồng v4.0"* (số trường sai; checklist
  mục 6 xin `provider` · `bank_tran_id` · `status` · `images` cho giao dịch và `id_bank_casso` cho ví). Người dùng chốt **giữ bản client**
  + đoạn đầu tệp; đơn 49 thêm phần *"Tái phát 2026-10-25"* (các việc client đã làm, hai việc không làm); README mục 0 dòng 49. Người dùng
  hỏi lại *"các cột ấy có cần không"* → không (quy tắc 4 giữ nguyên, xác nhận cùng ngày). Ràng buộc gốc đáng nhớ nếu có ngày mở lại:
  `ck_txn_provider` chỉ `Manual · Casso · SMS · OCR`, `ck_txn_bank_id` (`Casso`/`SMS` ⇒ có mã, `Manual`/`OCR` ⇒ trống).
- **Push:** `faebb440..1fedd00a` theo yêu cầu người dùng (để backend kéo về sửa đơn 43–52).

### 🔀 Gộp `main` @ `ee6a65e5` (2026-10-23, commit gộp `01c0d590`) — PR #153–#158: theo dõi thiết bị / IP, bảo trì nhiều lịch + nâng cấp, phân quyền 4 trụ, PIN admin; backend viết lại tài liệu đồng bộ của client; client đặt đơn 49

Người dùng: *"lấy code mới nhất về kiểm tra"*. 33 commit, 179 tệp — **không** tệp nào dưới `src/Client-app` hay `CAN-LAM/`;
`.gitignore` và CI không đổi, `check-ignore` không khớp; cây `src/Client-app` giữ hash `dd83f98f` → không chạy lại `flutter test`
(mốc 7826 vẫn đúng). Đã push cùng ngày theo yêu cầu người dùng (`84c7af34..cc4ee893`).
- **Xung đột duy nhất — `docs/superpowers/sync/SYNC_DOCUMENTATION.md`** (client tạo 2026-09-14): `6cbd248e` thay 75 dòng bằng
  *"Hợp đồng v3.0"* 223 dòng. Agent soát đối chiếu từng khẳng định với mã: ~15 chỗ sai (loại ví `e-wallet / other`, danh mục hệ
  thống `idaccount = 1` — tài khoản admin thật, công thức mốc kéo về `max(since, pulledAt − 2′)`, budgets trước transactions,
  tên cột `NameWallet` / `Total_amount`…), mất ghi chú G67 / G85 / G34 và câu *"bảng không phải hợp đồng"*. Người dùng hỏi
  *"tài liệu như thế nào, có hoạt động không, ảnh hưởng gì"* — trả lời: chỉ là tài liệu, app không đọc; hại nằm ở người / AI làm
  theo. Chốt **giữ bản client + đoạn đầu** trỏ đơn 49.
- **Soát mã backend (agent, đọc mã, chưa chạy):** `/sync/push` / `/sync/pull` vẫn khớp hợp đồng client — nhánh ánh xạ mới của
  `mapEntityFields` là tên client không gửi; `ENTITY_PRIORITY` goal 30 < bill 31 < budget 32 < transaction 40 vẫn giữ goal / bill
  trước giao dịch; mã lỗi, body 401, `/auth/refresh`, bắt tay socket không đổi; 503 `MAINTENANCE_MODE` vẫn `code` + `Retry-After`
  (G89 đọc đúng). `x-device-name` tuỳ chọn (thiếu → `user-agent`); client chưa gửi — `IP-Device-ClientApp.md` xin client thêm
  `device_info_plus` + interceptor + `deviceName` lúc đăng nhập (**chưa quyết**, chưa làm). `POST /admin/permissions/reset` phát
  `account.upgraded` tới mọi socket → client làm mới gói (vô hại). Đơn 45 vẫn mở (`sync.repository.js:117, 527, 553`).
- ⚠️ **Backend dev:** `schema.prisma` mang cột của migration 33 / 34 trên `account` (`pin_hash`, `is_first_login`,
  `created_by_admin_id`); `npm install` tự `prisma generate` → nếu CSDL dev chưa áp 33 / 34 thì **đăng nhập 500 `P2022`**
  (`auth.repository.js` `include` không `select`). Phải áp 30–36 **trước** `npm install` — phép đích danh (quy tắc 1). 27 và 36
  tự tạo lúc khởi động; thiếu 30–32 thì quyền rơi về mặc định; thiếu 35 thì log lỗi mỗi request, không hỏng. ✅ **2026-10-24
  tối:** đã áp 26–36 lên `PersonFinance` cục bộ (Supabase của `.env` vốn đã có) + `prisma generate` — khối 🔒 đầu mục 14.
- **Đơn 49** `CAN-LAM/LICH-SU/SOAT_SAU_GOP_EE6A65E5.md` (người dùng chọn một đơn gộp): A tài liệu client bị viết lại (bảng đối chiếu)
  + soát `Sync-To-ClientApp.md` cùng lỗi · B `Event-Notification-to-ClientApp.md` bảo xoá SQLite khi `ACCOUNT_DELETED` (ngược G89)
  · C trùng số migration **27** lần hai + tệp `)2_can_lam_all_migrations.sql` · D thứ tự áp trước `npm install` · E (thấp) hai
  route `devices` không có trong mã, CORS thiếu `x-device-name` (bản web sẽ hỏng preflight) · F (thấp) migration 33 xoá cứng
  tài khoản test khi tắt khoá ngoại. README `CAN-LAM/` cập nhật banner + mục 0.
- **Soát bốn tài liệu `docs/Admin-web/` (người dùng nhờ, cùng ngày — 4 agent song song, tôi kiểm lại chỗ mức cao):**
  `Event-Notification-to-ClientApp.md`, `Sync-To-ClientApp.md`, `IP-Device-ClientApp.md`, `DEVICE_TRACKING_AND_SYNC_PLAN.md` —
  không tệp nào khớp trọn. Mức cao: xoá SQLite khi `ACCOUNT_DELETED` (ngược G89); body 401 / 403 tả `code` lồng trong `data`
  (thật ở cấp gốc); hoá đơn `time_recurrence` `'Day'` (vỡ CHECK); xoá mềm bằng `is_deleted` (server chỉ đọc `isDeleted`, xoá
  chạy nhờ `operation: 'delete'`); mốc kéo về `pulledAt`. Tả như đã có: route / màn thiết bị Admin, *"hoàn tất 100%"*, test
  `[x]`. → **vế H đơn 49** (người dùng chọn bổ sung đơn 49). Lộ thêm **lỗi mã thật** → **vế G (CAO)**: `syncOrderWithPayOS`
  (`payment.service.js:673`, từ `c13873ef8` 2026-10-16) gọi `activatePremiumSubscription` sai chữ ký — webhook không tới thì đơn
  `PAID` mà tài khoản vẫn Basic, lỗi bị nuốt; ghi bẫy vào hàng G94 `CLIENT_APP_KNOWN_GAPS.md` (nghiệm thu PayOS sandbox).

### 🔢 G104 — câu *"một triệu hai tiền sách"* ra hai chip; *"X bậc Y"* một định nghĩa, X 1–99 (2026-10-23, người dùng chọn) — mã + test, chưa đo trên máy

Không máy nào cắm. Người dùng chọn G104 (đang hoãn) theo lối hai chip — lý do hoãn (3) của G104. Danh sách code-review 5.2 của
bàn giao `c4-a5-review` tôi đưa ra lúc đầu đã làm xong ở phiên 2 (`00d53226`, `f943ed9e`, `6c9e6e99`) — tệp bàn giao cũ, đã
đính chính với người dùng trước khi chọn lại.
- **Mã (`doc_cau_giao_dich.dart`, `them_giao_dich_cubit.dart`):** `_chonSoTien` — cụm *"X bậc Y"* viết chữ mà Y không ở chỗ của
  tiền và không hạng nào có cụm khác → `KetQuaDocCau.luaChonSoTien` = [cụt, dài] thay cảnh báo *"chưa rõ"*. Có chip thì AI
  **không** lấp ô số tiền, ô ấy không là `OThieu.soTien`; `khongDocDuocGi` tính cả chip; `cauDaDien` trả `''` khi chỉ có chip.
  `dienKetQua` đưa chip vào `luaChonTienCau`, ô số tiền về 0, bỏ dòng tóm tắt khi không còn gì để nói — khối `KhoiChonSoTien`
  có sẵn, không màn mới. Lời nhắc Gemma không đổi; Gemma vẫn được hỏi (ghi chú còn cụm số → `OThieu.ghiChu`), nên chip hiện
  sau đúng lượt chờ như trước. Huỷ lượt AI / mô hình chưa sẵn sàng → chip vẫn hiện.
- **Một định nghĩa *"X bậc Y"* (người dùng chốt cùng lượt):** chạy câu thật lộ luật điền *"trả hai trăm nghìn tám"* = 200.800 và
  *"một triệu hai trăm nghìn ba"* = 1.200.300 không hỏi. `_docXBacY` (X = cụm / bậc, số nguyên **1–99**) — luật điền, chip,
  `cachDocSoTien` cùng gọi. Ranh giới *"X một chữ số"* tôi đề xuất trước, rồi bỏ sau khi chạy câu thật: nó làm hỏng *"mười lăm
  triệu hai"* = 15.200.000 mà luật đang điền đúng (đã xin lỗi và hỏi lại). Dạng chữ số (*"1 triệu 2"*, `_mauTrieuLe`) cố ý
  không qua — bỏ cách đọc dài ở đó là `_mauSoDonVi` điền bản cụt *"12 triệu"* không hỏi.
- **Test:** `doc_cau_noi_test` nhóm *N1 — Y không ở chỗ của tiền* đổi kỳ vọng + nhóm *G104* 18 ca; `doc_cau_giao_dich_test`
  một ca đổi kỳ vọng; `them_giao_dich_kiem_cheo_test` +5. Ca mới đỏ trên mã cũ; bản sai *bỏ chốt AI không lấp* → 4 ca đỏ, *bỏ vế
  chip trong `khongDocDuocGi`* → 8 ca đỏ, *chip bật cả khi luật đã chọn cụm* → 2 ca đỏ. Soát sau cùng (bộ soát): chú thích
  `soTienKhac` và `_dungChoTien` thôi tả *"Gemma chọn"* cho ca G104. **Số đo:** `flutter test` **7826/7826** pass, 10 skip (4 ph 19 s; +23 so với 7803);
  `flutter analyze` **20**. Chi tiết + checklist đo máy: G104 `CLIENT_APP_KNOWN_GAPS.md`.

### ⏳ Trần chờ 20 s · vá khe Huỷ lúc tạo chat · G105 (2026-10-22 khuya, người dùng chọn sau buổi đo Realme) — mã + test, chưa đo trên máy

Ba việc từ buổi đo ở khối 🧷 dưới (`674ed646`):
- **Trần chờ lượt cũ 45 → 20 s** — người dùng hỏi *"có cách nào giảm thời gian"*. Lý lẽ mới: mọi đường rời pha AI màn Quét
  (kể cả Back — `PopScope` → `_bamHuy`) đều gọi lệnh dừng, nên ca thường chỉ là lượt bị Huỷ còn giữ chỗ tới hết pha nạp (nạp
  lạnh 1,3–9,2 s) hoặc hết prefill ảnh (5–7 s sau Huỷ). Trần chạm khi lệnh dừng hỏng (lượt trọn đo 55,9 s) hoặc Huỷ giữa lần
  nạp CPU đầu tiên sau cài đặt (27,2 s) → rơi về luật sau 20 s. Test canh ba vế. 5–9 s của ca thường không rút được từ phía
  app (`stopGeneration` không cắt prefill native).
- **Khe Huỷ lúc tạo chat** — tìm ra khi soát lý lẽ trần: năm lối sinh `await createChat(…)` rồi mới gán `_chatDangSinh`,
  Huỷ rơi vào khe ấy (dưới ~1,2 s sau khi *"Đang đọc bằng AI…"* hiện) thì `huy()` không có gì để dừng, lượt đọc ảnh chạy trọn
  23–56 s ở nền. Nay xét lại bộ đếm Huỷ (và thẻ `HuyLuot`) ngay sau `createChat`; `moPhien` đóng phiên vừa tạo trước khi ném.
- **G105** — dòng **toàn chữ thường** (*"card n"*, chữ lạ ở mép ảnh) xếp sau mọi dòng có chữ hoa khi chọn tên cửa hàng.
  Người dùng chọn *ưu tiên dòng viết hoa*; bản *"viết hoa thắng"* bị bộ chữ thật lật (R06, tên viết thường) nên làm bản hẹp.
  N01 chụp dính mép nay ra *"ỦA TEA 2DEE"* (đuôi *2DEE* không cắt).

**Test:** `luot_khong_ngat_duoc_test` — ca trần viết lại (đỏ trên 45 s) + 7 ca đọc mã khe Huỷ (đỏ trên mã cũ; bản sai *gán
`_chatDangSinh` trước khi xét* đỏ); `doc_hoa_don_test` +4; tờ `N01b` vào `hoa_don_quet_that_du_lieu.dart` (17 mục); 34 tờ chữ
thật cũ giữ nguyên; hai bản sai luật tên đỏ. **Số đo:** `flutter test` **7796/7796** pass, 10 skip (5 ph 35 s, +12 so với
7784); `flutter analyze` 20. Chi tiết: cuối bẫy 4.60 `AI_EDGE_FEATURE.md`, chốt 12 / 13 `QUET_ANH_FEATURE.md`, G105.

**Đo Realme CPU cùng khuya** (bản `5129e9df…`; `6fc0b3a1` thêm hai dòng log đo): khe Huỷ **đạt** — khởi động lại app, chạm
Huỷ ngay khi nạp xong → *"bỏ lượt — Huỷ tới lúc đang tạo chat (693 ms)"*, form điền bằng luật, không có *đọc ảnh xong*.
Tạo chat 28–693 ms (khe chỉ đáng kể ở lượt đầu sau nạp). Ba lần Huỷ sau khe: gộp + huỷ, không sập. G105 chờ người dùng
chụp lại tờ dính mép. Lộ khe cũ `_huyLuat` ↔ `setState(_pha = ai)` (cuối bẫy 4.60).

**Sau đó cùng khuya** (người dùng chọn): ✅ **khe cũ màn Quét** (`8d1ecca0`) — Huỷ trong lúc `await kho.luuMon` (sau phép xét
`_huyLuat`, trước pha AI) bị nuốt (Premium chạy trọn pha AI, Basic mở form); nay xét lại sau `luuMon`, 2 ca widget đỏ trên mã
cũ. G105 đo lại: chụp dính tấm thẻ tiếng Anh — chữ rác lẫn hoa thường vẫn thắng *ỦA TEA*; người dùng chọn **nhắc lúc chụp**:
✅ **sheet chọn nguồn ảnh theo đúng Stitch `50e001f2…`** (bản có dòng nhắc của `8027b781…`) (`2bdc2a68` — tiêu đề, dòng khoá, dòng nhắc `kNhacChupSat`, dòng phụ,
Huỷ nền xám; `isScrollControlled` + cuộn, không có thì tràn cả ở 360 dp), 5 ca widget, nghiệm thu Realme 360 dp đạt. Lượt
`edit_screens` đưa dòng nhắc lên Stitch trả timeout, rồi Stitch tạo **màn mới** `50e001f2…` cùng tên (màn `8027b781…` giữ
nguyên) — người dùng xác nhận. **Số đo:** `flutter test` **7803/7803** pass,
10 skip (4 ph 44 s, +7); `flutter analyze` 20.

### 🧷 Gộp lời dừng trùng — native chỉ nhận một `stopGeneration` mỗi chat (2026-10-22 tối, người dùng chọn lối A) — mã + test

Dây Huỷ của `6c9e6e99` (khối 🪪 dưới) làm nút Huỷ pha AI màn Quét gọi `huy()` **hai lần song song** trên cùng chat đọc ảnh
(`_docGemma.huy()` + `_docDanhMuc.huy()` → `PhienMotLoiGoi.huy()` → `runtime.huy()`), tức hai `stopGeneration` native khi
native chưa trả — OnePlus GPU từng sập ở lời gọi lặp. Hai lối đã trình: (A) chặn ở runtime, (B) để nguyên, đo máy trước —
người dùng chọn A. `SlmRuntimeThat._dungChat` nay đi qua lớp thuần **`GopLuotDung`** (`ai_edge/data/gop_luot_dung.dart`):
lời dừng tới khi chat ấy đang dừng thì chờ chung; lượt xong (kể cả hỏng / quá 2 s) là nhả chỗ. Thẻ hết giờ `HuyLuot` cùng
đường. Logcat in `[SLM] gộp lời dừng trùng vào lượt đang dừng` khi gộp. Người dùng không thấy gì khác trên app. Chi tiết +
ba bẫy viết lớp ấy: cuối bẫy 4.60 `AI_EDGE_FEATURE.md`.

**Test:** `gop_luot_dung_test` 7 ca (bốn bản sai — bỏ tra lượt đang dừng · `Map` thường · không nhả chỗ · không `Future.sync`
— đều đỏ đúng ca; bản đầu viết `whenComplete(() => _dangDung.remove(khoa))` tự khoá chết, ba ca đỏ bắt được) +
`luot_khong_ngat_duoc_test` +1 đọc mã (bản sai `_dungChat` gọi thẳng `stopGeneration` đỏ). **Số đo:** `flutter test`
**7784/7784** pass, 10 skip (6 ph 36 s, +8 so với 7776); `flutter analyze` 20.

**Đo Realme (CPU) cùng tối** (bản debug `16b71a1e…`, Premium, tài khoản 10, backend dev tắt — chưa đo OnePlus GPU): bốn lần
Huỷ pha AI màn Quét, mỗi lần **một** dòng gộp + **một** dòng huỷ, form ngay, không sập (PID không đổi ~20 phút). Chốt chờ
`_luotAnh` (khối ⏱️ / 4.60) **lần đầu thấy chạy thật**: Quét liền với nhịp chạm sát nhất → lượt mới tạo chat 2 ms sau khi
lượt bị bỏ xong; nhịp người thường / Nói thì lượt cũ (5–7 s sau Huỷ) xong trước. Ba sửa của Quét đạt: N01 14:07 + *ỦA TEA*,
R01 *STARBUCKS*. Nhập nhanh: *"tiền điện một triệu hai"* → 1.200.000, không chip (lượt AI ~15 s là của **danh mục** —
`OThieu.danhMuc`, tài khoản 10 không có từ khoá cho *tiền điện*; không phải phép kiểm số tiền); *"mua 20 quả trứng năm chục"*
→ hai chip 20.000 · 50.000. Lộ **G105** (dòng rác *"card n"* mép ảnh thắng tên cửa hàng) và một số đo mới: lượt đọc ảnh
trọn vẹn 55,9 s (N01, 10 món) > mốc 42 s của trần 45 s (cuối bẫy 4.60). Bảng: mục 7 `QUET_ANH_FEATURE.md`.

### 🪪 Huỷ đúng lượt — hết giờ dừng lượt của nó, Huỷ của Nhập nhanh tới lượt đang chờ (2026-10-22, người dùng chọn hai việc dư của bẫy 4.60) — mã + test, chưa đo trên máy

Nguyên tắc: **Huỷ của người dùng = `huy()` toàn cục** (muốn AI dừng hẳn — tăng bộ đếm chung, dừng `_chatDangSinh`), **hết
giờ = chỉ lượt của nó**.
- **Hết giờ dừng đúng lượt:** lớp thuần `HuyLuot` (`ai_edge/data/huy_luot.dart`). `DocAnhBangGemma` / `ChepLoiBangGemma` tạo
  một thẻ mỗi lượt, đưa vào `docAnh` / `chepLoi` (`huyLuot:` — tham số mới của `SlmDocAnh` / `SlmChepLoi`); `onTimeout` chỉ
  `huy()` thẻ ấy. Runtime xét thẻ sau `_boNap.can` (không tạo chat) và nghe nó để dừng **chính** chat của lượt (`_dungChat`,
  chung với `huy()`). Trước đó `onTimeout` gọi `huy()` toàn cục — có thể bỏ oan lượt khác đang chờ với `moc`. Trần vẫn ở
  lớp bọc (test được), chỉ phép dừng đi theo thẻ.
- **Huỷ tới lượt đang chờ:** `sinh` · `sinhDan` · `moPhien` ghi `moc` trước khi chờ lượt đọc ảnh cũ, kiểm ngay sau
  (`LuotNapBiHuy`, trước `createChat`); `PhienMotLoiGoi.huy()` nay gọi `runtime.huy()` **trước** mọi `await` — dây còn thiếu:
  Huỷ của Nhập nhanh / C3 / danh mục quét trước chỉ tới `_phien?.huy()`, lúc đang chờ thì `_phien` còn `null`, nên mô hình vẫn
  mở một phiên vô ích khi lượt cũ xong. Gọi trước mọi `await` vì micro Huỷ lượt Điền rồi mới mở lượt chép lời — bộ đếm tăng
  muộn là bỏ oan lượt chép lời. Hôm nay chỉ nhánh `moPhien` có đường Huỷ thật; `sinh` (không chỗ gọi) và `sinhDan` (Trợ lý
  không có nút Dừng trên máy) thêm để năm lối đồng nhất.

Người dùng không thấy gì khác trên app. Thẻ chưa mở sang `SlmRuntime` (bảy bản giả) — ghi ở bẫy 4.60.

**Test:** `huy_luot_test` 4 ca; `doc_anh_bang_gemma_test` / `chep_loi_bang_gemma_test` đổi ca *"quá hạn"* (thẻ của lượt bị
huỷ, `huy()` toàn cục **không** gọi) + đòi mỗi lượt mang thẻ chưa huỷ; `phien_mot_loi_goi_test` +1 (*huy() gọi runtime.huy()
đồng bộ*); `luot_khong_ngat_duoc_test` +8 đọc mã (`moc` ba lối chữ, kiểm sau khi chờ, thẻ ở `docAnh` / `chepLoi`). Ca mới đỏ
trên mã cũ; bốn bản sai cấy thử (bỏ / dời `runtime.huy()` ở `PhienMotLoiGoi`, `onTimeout` gọi lại `huy()` toàn cục, không đưa
thẻ) đều đỏ đúng ca. **Số đo:** `flutter test` **7776/7776** pass, 10 skip (4 ph 30 s, +13 so với 7763); `flutter analyze`
**20**.

### ⏱️ Trần 45 s cho chốt chờ lượt mô hình cũ (2026-10-22, phát hiện code-review — người dùng chọn) — mã + test, chưa đo trên máy

Chốt `LuotKhongNgatDuoc` (khối 🧾 A5 ngay dưới) không có trần: lượt đọc ảnh native **treo** thì Trợ lý AI, Nhập nhanh, lệnh
C3, Nói (Gemma) và Quét liền kẹt mãi ở *"Đang đọc bằng AI…"*. Nay `chay` / `cho` đợi tối đa `kTranChoLuotCu` **45 s** (tính
từ lúc bắt đầu đợi, cộng dồn qua lượt nối sau), quá trần ném `LuotCuChuaXong` → người gọi rơi về luật / mẫu câu như mọi lỗi
mô hình. Quá trần **không** giải phóng chỗ (lượt treo vẫn trên engine); lượt đã quá trần một lần thì lời gọi sau ném ngay.
45 s ≥ lượt đọc ảnh chậm nhất đã đo (42 s) và < trần 60 s / 90 s của hai lớp bọc — `onTimeout` của lớp bọc (lúc ấy còn gọi
`huy()` toàn cục; nay chỉ huỷ thẻ của lượt, khối 🪪) không còn chạy lúc lượt đang chờ. Hai phần dư (hết giờ của lượt đang chạy vẫn huỷ toàn cục; ba lối chữ chưa có
`moc`) làm ngay sau đó — khối 🪪 ngay trên.

**Test:** `luot_khong_ngat_duoc_test` +10 (7 trần dưới `fakeAsync` — kể cả ca canh ba hằng — và 3 đọc mã: `moc` ghi trước khi
chờ ở `docAnh` / `chepLoi`, `moHinhSan` không chờ). Bốn ca hành vi đỏ trên mã cũ; sáu bản sai cấy thử (bỏ ném-ngay, trần mới
mỗi lượt nối, không huỷ hẹn giờ, `moc` sau khi chờ, `moHinhSan` chờ, nhận chỗ qua `cho()`) đều đỏ đúng ca. **Số đo:**
`flutter test` **7762/7762** pass, 10 skip (5 ph 41 s, +10 so với 7752); `flutter analyze` **20**. Kiểm trên máy (khi có):
khó tạo native treo thật — phép đo khả thi chỉ là *Huỷ ở pha AI rồi Quét / Nói / Trợ lý ngay*, lượt mới chờ vài giây rồi chạy.

### 🧹 Siết test + dọn nhỏ theo code-review (2026-10-22, người dùng chọn cùng lượt với khối ⏱️) — không đổi hành vi

- Ca P7 `them_giao_dich_kiem_cheo_test` đòi **đúng** tóm tắt: lệch mà tóm tắt chỉ có số tiền → bỏ hẳn dòng (`ketQuaDien`
  `null`); thêm ca có ngày → *"Đã điền: Hôm qua"*. Bản sai *để lại "Đã điền: " cụt* xanh với ca cũ, đỏ với ca mới.
- `_chotSoTien` (`ThemGiaoDichCubit`) nhận cả `KetQuaDocCau` của lượt luật thay vì ba trường tách rời, tự xét `soTienCanKiem`.
- `0.5` viết tay → `kDungSaiTien` ở `chot_so_tien_cau.dart` và `doc_cau_giao_dich.dart` (`soTienKhac`, `soTienAiHopLe`).
- `QuetAnhPage`: cờ `_huyAi` thành getter `_tinHuyAi.isCompleted` (hai trạng thái cho một sự thật), docstring theo hành vi mới.
- Chú thích *"luôn có `OThieu.ghiChu`"* / *"cùng phép đọc"* ở `doc_cau_giao_dich.dart` nói rõ chỉ đúng cho lượt **chỉ có luật**.

**Số đo:** `flutter test` **7763/7763** pass, 10 skip (4 ph 59 s, +1 so với 7762); `flutter analyze` **20**.

### 🧾 A5 — ba ứng viên sửa của lượt Realme 21/10 (2026-10-22, người dùng duyệt) — mã + test, chưa đo trên máy

Bàn giao trước để lại ba ứng viên ở mục 7 `QUET_ANH_FEATURE.md`; người dùng chọn làm cả ba (không máy nào cắm).
- **Giờ in liền** (chốt 11): ỦA TEA N01 in *"Giò vào: 1407"* — OCR đọc "Giờ" thành "Giò", mất dấu hai chấm; tờ không có
  HH:MM nào nên form để 00:00. `_gioSauNhan` (`doc_hoa_don.dart`) đọc giờ sau nhãn *Giờ / Giờ vào / Giờ ra* (`1407`,
  `14.26`, `::1426`) — **chỉ là đường dự phòng** khi cả tờ không có HH:MM, xét từng dòng. N01 nay 14:07; R02 / R03 không đổi.
  Soát mã (code-review hai trục, cùng ngày) bắt bản đầu đọc nhầm *"Giỏ 120.000"* → 01:20 và *"Tổng đài 24 giờ: 1900"* →
  19:00; người dùng chọn siết (phút không dính nhóm nghìn; chặn số 1–2 chữ số ngay trước nhãn trừ đuôi ngày) — +7 ca.
  Các phát hiện khác của lượt soát: trần chờ cho `cho()` và siết test P7 + dọn nhỏ — làm trong phiên kế cùng ngày (khối ⏱️
  ngay trên).
- **Tên cửa hàng cắt ký tự rác hai đầu** (chốt 11b): `STARBUCKS"` → `STARBUCKS`; giữ ngoặc và `\p{M}`; chỉ hoá đơn.
- **Huỷ pha AI sang form ngay** (chốt 13; bẫy 4.60 `AI_EDGE_FEATURE.md`): `QuetAnhPage` chờ `Future.any([lượt đọc ảnh, tín hiệu
  Huỷ])` thay vì đứng ~5 s chờ native. Khi soát, thấy `SlmRuntimeThat` **không** tuần tự hoá lượt sinh (chỉ pha nạp) → người
  dùng chọn thêm chốt: `LuotKhongNgatDuoc` (`ai_edge/data/`) — `docAnh` chạy qua `chay`, `sinh` · `sinhDan` · `moPhien` ·
  `chepLoi` chờ `cho()`; `huy` / `dong` / `moHinhSan` không chờ (kẹt Huỷ / khoá chết). Nối dây canh bằng đọc mã.

**Test:** `doc_hoa_don_test` +18 (giờ sau nhãn + chặn, tên cắt rác), `hoa_don_quet_that_test` N01 / R01 đổi kỳ vọng,
`luot_khong_ngat_duoc_test` 12 ca mới (5 thời gian + 7 nối dây), `quet_anh_page_test` +1 (bản giả `ngatNgay: false`). Ca mới
đỏ trên mã cũ; bản sai *kiểm-và-nhận-chỗ qua `cho()`* làm 3 ca đỏ. **Số đo:** `flutter test` **7745/7745** pass, 10 skip
(5 ph 11 s, +31 so với 7714); `flutter analyze` **20**. Kiểm trên máy: N01 ra 14:07 · R01 ghi chú *STARBUCKS* · Huỷ ở
*"Đang đọc bằng AI…"* vào form ngay, rồi Quét lại liền một ảnh khác không sập.

### 🎯 C4 — kiểm chéo số tiền chỉ khi câu còn số tiền khác; gỡ đường kiểm ở nền (2026-10-22, người dùng chốt)

Nghiệm thu Realme hôm trước: Gemma đọc *"tiền điện một triệu hai"* thành 1.000.000 **2/2 lần** → ô trống + hai chip oan mỗi
lần, sau ~16 s chờ. Đo `cachDocSoTien` trên 14 câu mẫu: câu một cụm N2 (*năm chục · 45 · ba trăm rưỡi*) chỉ có **một** cách
đọc — lượt Gemma không thể đổi gì; câu một cụm N1 chỉ có thêm **bản cụt** X·đơn vị, đúng kiểu sai của Gemma. Người dùng chốt
(thu hẹp quyết định 5 của spec C4, khối 🔧 mục 12): **Gemma chỉ kiểm khi câu còn số tiền khác** — loại cả ca *"học phí hai
triệu năm"* vì *sổ ghi một lần trả tiền đã xảy ra, ít khi nói "hàng năm, hàng tháng"*.
- **Mã:** `KetQuaDocCau.soTienDangNoi` (cờ cũ đổi tên) + `soTienKhac` = `cachDocSoTien(ghi chú luật)` bỏ số luật — tính trên
  **ghi chú**, không trên cả câu (số trong tên ví đã đọc, *"bằng thẻ 365"*, không thành chip rác); getter `soTienCanKiem`.
  `chotSoTienCau(…, khac:)` ra chip chỉ khi số AI ∈ tập.
- **Lộ ra khi viết test:** câu còn số tiền khác thì số ấy nằm trong ghi chú → luôn có ô thiếu `ghiChu` → C2 hỏi Gemma
  **trước** khi điền. Đường *điền ngay rồi kiểm ở nền* chỉ còn chạy cho câu một cụm — đúng những câu thôi kiểm → người dùng
  chọn **gỡ**: `_kiemSoTienNen`, `huyKiemSoTien`, `dangKiemSoTien` (state), dòng *"Đang kiểm số tiền bằng AI…"* + Huỷ ở
  `ONhapNhanh`, nhánh micro nhường mô hình cho lượt kiểm.
- `cachDocSoTien` **không đổi** (vẫn giữ bản cụt cho đường luật bỏ trống *"một triệu hai tiền sách"*); lời nhắc Gemma không đổi.
  Đường luật bỏ trống ấy vẫn có thể điền bản cụt của Gemma không hỏi → **G104** (hoãn, chưa đo) *(✅ đóng 2026-10-23 bằng
  hai chip — khối 🔢 trên)*.

**Test:** `chot_so_tien_cau_test` +1, `doc_cau_noi_test` +11 (nhóm *soTienKhac*, kèm ca canh bất biến *cần kiểm ⇒ ô thiếu
`ghiChu`* và ca tên ví), `them_giao_dich_kiem_cheo_test` viết lại theo đường hỏi trước (câu hai số *"mua 20 quả trứng năm
chục"*; 15 → 12 ca — bỏ 5 ca chỉ của đường nền, gộp ca *"ô thiếu kiểm luôn"*, thêm 3 ca câu một cụm), `nhap_nhanh_test` đổi 2 ca + bỏ 1, một ca `them_giao_dich_cubit_test` đổi số AI sang số tiền
khác. Bốn ca mới đỏ trên mã cũ; bản sai *tính trên cả câu* làm 5 ca đỏ. **Số đo:** `flutter test` **7714/7714** pass, 10 skip (5 ph 13 s;
+8 so với 7706); `flutter analyze` **20**. Chưa đo trên máy (không máy nào cắm) — checklist mục 9 `GIONG_NOI_FEATURE.md`.

### 🎙️ C4 giọng nói — nghiệm thu Realme lần đầu (2026-10-21 tối) — ◐ hai lối chạy; G102 + G103 mở và đóng

Người dùng đọc câu vào Realme (CPU, tài khoản 10, Premium); Claude chấm bằng `uiautomator` + logcat, không bấm Lưu. Bảng ở mục
9.1 `GIONG_NOI_FEATURE.md`.
- **Lối Gemma** (tắt Wi-Fi + dữ liệu): 4 câu ra đúng số tiền; lời chép sai vài chữ (*Ăn → Anh*, *xăng → Săng*). Chép lời 3,4–5,5 s,
  lượt AI sau đó (danh mục / kiểm chéo) ~16 s. Đóng bản chữ + nạp bản hai cờ 962 ms, không sập.
- **Lối Android** (có mạng, *Speech Services by Google*): 4 câu ra chữ, dừng ~2 s sau chữ cuối.
- Kiểm chéo *"một triệu hai"* hiện hai chip đúng thiết kế, nhưng Gemma đọc sai 1.000.000 cả hai lần.

**Lỗi lộ ra — cả hai sửa cùng tối (TDD + kiểm lại trên máy):**
- **G102.** `speech_to_text` 7.5.0 tính `pauseFor` từ lúc bắt đầu nghe → lối Android tự dừng sau ~1,7 s âm thanh. Nay chờ tiếng đầu
  6 s rồi `changePauseFor(2 s)`, bọc `try` (hàm ném khi đã `notListening`). Lối Gemma: bản ghi không có tiếng sau 6 s thì không
  chép (Gemma vọng lại câu lệnh và app điền nó vào ô); `lamSachLoiChep` bỏ lời chép chứa mảnh câu lệnh.
- **G103.** Google viết *"từ mbbank"* (ví nguồn trượt về Tiền mặt) và *"500.000₫"* (ghi chú sót *₫*). Tên gọi tắt khớp `\s*`;
  `_chuanCau` đổi *₫ → đ* ở cả ba phép đọc câu.

⚠️ Bẫy đo: người dùng từng cho Google Dịch phát câu từ chính chiếc Realme — dịch vụ nghe thấy tiếng mà trả rỗng, cả Gboard cũng
không nhận, trông như lỗi của máy. Nói bằng giọng thật thì chạy.

**Test:** `nghe_android_test` 4 ca mới (gói `speech_to_text` thật qua kênh giả + `fakeAsync`), cubit +2, `chep_loi_test` +2,
`doc_cau_noi_test` +4; năm bản sai cấy thử của G102 đều đỏ, ba ca G103 đỏ trên mã cũ. **Số đo:** `flutter test`
**7706/7706** pass, 10 skip (5 ph 45 s); `flutter analyze` **20**.

### 🧠 G100 — gỡ task khỏi Đa nhiệm thôi nạp thêm một bản mô hình (2026-10-21 tối) — ✅ ĐÓNG (mã + test + nghiệm thu Realme)

Đường Back hai lần đã sửa trưa cùng ngày (xuống nền). Còn đường **vuốt app khỏi Đa nhiệm**: đo lại trên bản mới (Realme CPU,
tài khoản 10) — tiến trình sống (dịch vụ D1 giữ), engine dựng lại, quét một tờ là nạp bản thứ hai: Native 1,86 → **3,71 GB**,
PSS 4,80 GB. Đo thêm: `am crash` tiến trình đang giữ dịch vụ D1 → ColorOS dựng lại tiến trình cho dịch vụ sau ~2 s.

**Sửa — người dùng chọn *đóng hẳn tiến trình*** (trong ba lối: đóng hẳn · một engine cho cả tiến trình · để nguyên):
- `BoNapMoHinh.baoGiu` báo `true` sau khi nạp **xong**, `false` sau khi đóng; DI nối vào kênh `flowmoney/giu_mo_hinh`
  (`KenhGiuMoHinh`, `ai_edge/data/datasources/`). Đang nạp thì chưa báo — giết giữa pha nạp là đánh dấu GPU hỏng oan.
- `MainActivity.onDestroy`: không đổi cấu hình ∧ activity cuối ∧ đang giữ mô hình → `Process.killProcess` sau
  `super.onDestroy()`.

Người dùng không thấy gì khác: mở lại sau khi vuốt app đi vốn đã là dựng lại engine. Chưa dùng AI thì không giết.

**Nghiệm thu Realme (bản `9792b5c3…`):** chưa dùng AI → gỡ task, tiến trình giữ nguyên · Back hai lần → xuống nền, không giết ·
đang giữ mô hình → gỡ task: tiến trình chết, dịch vụ D1 lên lại ~1,1 s sau (54 MB), listener gắn lại · mở lại + quét: nạp **một**
bản, Native **1,90 GB** · lặp lần hai đạt. Chưa đo OnePlus GPU.

**Test:** `bo_nap_mo_hinh_test` +5 ca, `kenh_giu_mo_hinh_test` 5 ca (kênh + nối dây Kotlin / DI); bốn bản sai cấy thử đều đỏ.
**Số đo 2026-10-21 tối:** `flutter test` **7694/7694** pass, 10 skip (6 ph 17 s); `flutter analyze` **20**. Thân G100 ở
`CLIENT_APP_KNOWN_GAPS.md`.

### 🧾 G101 — Quét ảnh thôi điền sẵn số tiền sai (2026-10-21) — ✅ MỞ VÀ ĐÓNG (mã + test; nghiệm thu Realme Premium đạt cùng tối, Basic chưa nhìn trên máy)

Lộ khi nghiệm thu A5 trên Realme (CPU) cùng ngày: hai trong 15 tờ cũ qua `/quet` được **điền sẵn số sai, không chip**.
- R13: tổng in 72.127, OCR đọc *"2,127"*, form điền 2.127. Gemma đọc đúng 72.127 nhưng bị bỏ.
- R08: tổng in 75.700, OCR đọc *"75,706"*, form điền 75.706. Gemma đọc 55.000.

OCR khác buổi 08/10 vì `image_picker` nén lại ảnh. `chotTongQuet` bỏ số Gemma không in trên ảnh, rồi điền số luật không kiểm
gì thêm. Basic còn không đi qua phép chốt.

**Bàn đo.** Logcat của buổi nghiệm thu có nguyên chữ OCR của 16 lượt `/quet` (`[Quet][OCR]` in bằng `print`). Chép ra, che số
điện thoại / tên khách → `hoa_don_quet_that_du_lieu.dart`; ca kiểm chính dữ liệu: luật trên chữ ấy ra đúng dòng `[Quet][luat]`
cả 16 tờ. Ba ứng viên đo trên 34 tờ chữ (15 chữ 08/10 · 16 chữ `/quet` · 3 OnePlus), mỗi tờ cả hai gói, trước khi hỏi.

**Sửa — người dùng chọn ba lưới A + B + C:**
- **C** — số Gemma thêm / bớt một chữ số so với số luật cũng là ứng viên (trước chỉ nhận thay một chữ số, cùng độ dài).
- **A** — số luật đứng một mình mà nhỏ hơn thành tiền lớn nhất của các dòng trên dòng tổng → ô trống + toast.
- **B** — số luật đứng một mình mà tờ in một số khác lệch ≤ 1% (dòng VAT…) → hai chip [số luật, số gần nhất].
- `/quet` chốt **mọi** hoá đơn, kể cả Basic. Phép chốt chỉ bật `ai=1` khi số Gemma nằm trên form; danh mục Gemma chọn vẫn
  bật như cũ.

Kết quả trên 34 tờ chữ: **0** tờ điền sẵn sai. Cái giá: R13 chữ 08/10 (luật đúng, tờ có dòng tiền mặt OCR đọc 72,121) chuyển
sang hỏi chip. Thân G101 ở `CLIENT_APP_KNOWN_GAPS.md` có bảng đo; mục 1 bước 3b + chốt 4a ở `QUET_ANH_FEATURE.md`.

**Test:** `hoa_don_quet_that_test.dart` (17 ca dữ liệu + 4 ca G101), 13 ca lưới ở `hoa_don_that_test.dart`, 5 ca widget ở
`quet_anh_page_test.dart` (một ca riêng cho danh mục Gemma chọn vẫn bật `ai=1`), 1 ca form Basic có khối chip mà không chữ
*"AI"* ở `form_anh_quet_test.dart`. Mười một bản sai cấy thử đều bị bắt (một bản lọt lượt đầu → thêm ca OCR mất chữ số ở giữa).

**Số đo 2026-10-21:** `flutter test` **7684/7684** pass, 10 skip (4 ph 48 s; +42 so với 7642 sau G100); `flutter analyze` **20**.
**Nghiệm thu Realme Premium cùng tối** (bản `bf988d6f…`, R08 / R13 chép từ `app_flutter/spike_c4/do1/` sang `Download/fmquet/`,
chọn qua trình chọn ảnh): R08 → 0 đ + hai chip 75.706 · 75.700, chạm chip điền đúng; R13 → 0 đ + hai chip 72.127 · 2.127 — ✅.
Còn lại: nhìn đường Basic (khối chip không chữ *"AI"*, R13 ô trống) — cần OnePlus, tài khoản 18.

### 🚪 G95 — cổng lệnh tạo C3 thôi bắt câu xin viết chữ (2026-10-20) — ✅ ĐÓNG (mã + test; đo Realme đạt)

Lỗi lộ khi nghiệm thu OnePlus 2026-10-18. Câu *"Hay viet 15 loi khuyen tiet kiem tien cho sinh vien…"* qua được cổng rộng
`coVeLenhTao` (`ai_edge/domain/lenh_tao.dart`), vì hai lẽ: câu có *tiết kiệm*, một đối tượng tạo được; và số đếm *15* bị
`cachDocSoTien` đọc ra 15.000 đ. Màn chat vì thế hiện *"Đang đọc lệnh bằng AI… Huỷ"* ~5 s rồi câu mới được trả lời.

**Sửa:** thêm một vế loại trừ. Câu mở bằng động từ **xin viết chữ** thì không phải lệnh tạo.
- Động từ được tính: *viết · liệt kê · kể · soạn · giải thích · tóm tắt · gợi ý · phân tích*. Chúng đứng sau tiền tố lịch sự,
  có thể kèm *bạn* — vòng bỏ tiền tố tách thành `_sauTienTo`, dùng chung với `_nhan`.
- Chọn luật theo **động từ**, không theo danh từ đếm (*lời khuyên, cách, mẹo…*), vì không lệnh tạo nào mở đầu như thế, còn danh
  sách danh từ đếm không bao giờ đủ. `cachDocSoTien` không đổi, nên Nhập nhanh không bị ảnh hưởng.
- ⚠️ `ke` bỏ dấu là cả *kể* lẫn *kế*, và *kể từ* / *kể cả* là liên từ. Câu mở bằng *"kế hoạch… / kể từ… / kể cả…"* vẫn là
  lệnh. Vế *kể từ / kể cả* do lượt soát bắt sau bản đầu.
- Luật chỉ bắt động từ ở vị trí đầu. *"bạn có thể gợi ý…"* chưa bắt (cố ý, chờ câu đo).

**Test:** 11 ca mới ở `ai_edge/domain/lenh_tao_test.dart`.
- 8 ca không lọt, đỏ 8 / 8 trên mã cũ.
- 1 ca *kế hoạch*: bản sai bỏ chặn `ke hoach` làm nó đỏ.
- 1 ca *kể từ / kể cả*: bản sai rút tập chặn làm nó đỏ.
- 1 ca khoá đúng **10 câu C3 đã đo** trên Realme + OnePlus (mục 9.43 `AI_EDGE_FEATURE.md`): bản sai thêm `toi` vào danh sách làm
  nó đỏ.

**Đo trên máy — Realme RMX2205, 2026-10-20 19:19–19:21 (CPU, bản debug, gõ không dấu): đạt.**
- *"hay viet 15 loi khuyen…"*: không có *"Đang đọc lệnh bằng AI…"*, đi thẳng vào vòng hỏi đáp sáu tool.
- *"ke tu thang sau de danh 2 trieu moi thang"*: vẫn ra thẻ *"Tạo mục tiêu"* sau 15,6 s.

Lượt đo lộ **G99** (có từ trước G95): mô hình bịa *hạn 30/06/2027* cho câu chỉ nêu mốc bắt đầu, và lưới cho qua vì câu có chữ
*tháng*. **G99 đóng cùng ngày.** Regex `_mauMocBatDau` gạt cụm *kể từ / bắt đầu từ / từ + đơn vị + mốc* trước khi xét chữ thời
gian. Ca *"⚠️ G99"*: 8 câu đỏ trên mã cũ, 2 câu vẫn nhận hạn. Đo lại Realme 19:30: thẻ *"Đọc bằng luật · Tạo mục tiêu · Chưa rõ
tên, số tiền, hạn"*. Bảng đo ở thân G95 và G99, `CLIENT_APP_KNOWN_GAPS.md`.

**Số đo 2026-10-20:** sau G95 `flutter test` **7638/7638** pass, 10 skip (4 ph 00 s); sau G99 **7639/7639**, 10 skip (6 ph 09 s);
`flutter analyze` **20**. Người dùng chốt **giữ** luật *mức góp theo kỳ không phải số tiền đích* (thẻ nói *"Chưa rõ số tiền"*) khi
thấy thẻ G99 trống số tiền, không thêm dòng mức góp, không tự tính đích.

### 🔤 G97 — body lỗi không phải JSON ở datasource xác thực (2026-10-20) — ✅ MỞ VÀ ĐÓNG

Review toàn nhánh G89 đề nghị. Trang HTML của proxy / Render (Dio trả `String` khi `content-type` không phải JSON) làm
`AuthRemoteDataSourceImpl` đọc `String['message']` → `TypeError`, và màn Đăng nhập in nguyên câu *"type 'String' is not a subtype
of type 'int' of 'index'"* (nhánh 2xx cùng bệnh ở `data['success']`). Sửa bằng hai hàm `_cauLoi` / `_thanhCong` cho cả 14 lời gọi;
⚠️ `getProfile` chỉ giữ `statusCode` khi body là JSON — trang 404 của proxy không được thành *phiên chết* (mã cũ tình cờ ra
`unknown` nhờ chính `TypeError`). 30 ca ở `auth/data/datasources/auth_remote_data_source_body_khong_json_test.dart`, đỏ 27 / 30
trên mã cũ. Đo 2026-10-20: `flutter test` **7627/7627** pass, 10 skip (5 ph 19 s); `flutter analyze` **20**. Chi tiết: G97
`CLIENT_APP_KNOWN_GAPS.md`.

### 🛡️ G89 — máy chủ chặn + phần client đơn 43 (2026-10-20) — ✅ ĐÓNG: MÃ XONG + NGHIỆM THU OnePlus 13R ĐẠT 2026-10-20

Spec `docs/superpowers/specs/2026-10-20-g89-may-chu-chan-va-tai-khoan-bi-tu-choi-design.md` (người dùng duyệt bản viết 2026-10-20;
Stitch **`006c5a2eafc9461ab630163d1ff85de9`** *"Trang chủ - Dòng nhắc máy chủ (3 biến thể)"*). **12 commit `b7ca4512..98d58c64`.**
Việc đã làm: (1) `ACCOUNT_DELETED` **không** xoá SQLite ở mọi nguồn (`purgeDataForAccount` / `PhienDieuPhoi.xoaDuLieu` gỡ);
(2) `TrangThaiMayChu` ở `core/network` + `MayChuInterceptor` ở `core/api/interceptors/` (đứng sau `AuthInterceptor`, chỉ ghi từ
request mang phiên; quét 36 canh chỉ `DioClient` dựng nó); (3) `SyncEngine`: lượt bị chặn (bảo trì / phong toả có giờ) kết thúc `pending`, không tính lượt
hỏng, hẹn lại theo `Retry-After` (sàn 30 s, hàm `mocThuLaiKhiBiChan`); (4) `connect_error` có `data.code` → `buocDangXuat` +
dừng nối lại (khuôn `force_logout`); (5) `account.downgraded` = `RealtimeEvent.taiKhoanHaCap` + 403 `FEATURE_DISABLED` → làm mới
gói (giãn 30 s); (6) dòng nhắc Trang chủ, một toast, câu màn Đăng nhập (bảo trì / phong toả, có giờ nếu còn). Đo 2026-10-20:
`flutter test` **7597/7597** pass, 10 skip (5 ph 33 s, sau đợt dọn `2945cb5d`; trước G89 7533); `flutter analyze` **20** issue, 0
error; check-ignore không khớp. **Chỗ khác bản viết: mục 11 spec (20 mục)** — đáng nhớ: trần `Retry-After` 1 ngày (`kTranRetryAfter`), interceptor không bao
giờ đổi lỗi của nơi gọi (`try/catch` + `retry-after` đọc dạng danh sách), `error` kích hoạt thông báo `syncFailed` chứ không phải
toast nên lượt bị chặn dùng `pending`, hình dạng `connect_error` đã đo bằng mã gói. Ghi nhận: lúc bị chặn mọi nguồn kích hoạt đồng
bộ gửi request thẳng (sàn 30 s chỉ cho hẹn giờ); toast bảo trì có thể không hiện nếu đang có toast bậc cao (dòng nhắc vẫn nói).
✅ **Nghiệm thu OnePlus 13R đạt 2026-10-20 15:59–16:20** (bảng ở **mục 12 spec**; bản debug, `baseUrl` tạm sang IP LAN, backend dev
chạy sau `npm install`, thao tác admin qua API — cả hai việc ở `src/Backend` người dùng cho phép đích danh): bảo trì → dòng nhắc +
**một** toast, tắt → lượt hẹn kế đẩy được khoản ghi lúc bảo trì; phong toả có giờ → dòng nhắc *"Tới 16:29"*, gỡ → ẩn; khoá tài
khoản lúc mất mạng → hộp thoại, SQLite giữ nguyên — HTTP 401 thắng cuộc đua, đường socket ép thắng bằng cách phong toả IP trước
(**phong toả AIOps chặn HTTP nhưng không chặn bắt tay socket**), dòng `Nối hỏng` thô ở mục 11 #21; đăng nhập lúc bảo trì → câu
mới, không toast chồng. Lượt đo lộ **G98** (ví test id không phải UUID kẹt đẩy, kéo giãn cách đồng bộ 15 phút). G89
`CLIENT_APP_KNOWN_GAPS.md` đóng; `CAN-LAM/README.md` đơn 43: phần client xong và nghiệm thu đạt, phần dư backend giữ nguyên.

### ✂️ Chẻ `pullFromBackend` — sáu hàm dựng companion sang `anh_xa_keo_ve.dart` (2026-10-20)

Gợi ý của review toàn nhánh tách SyncEngine: `ap_du_lieu_keo_ve.dart` **743/800** dòng (quét 34), `pullFromBackend` một phương
thức ~616 dòng — lần thêm bảng / cột kéo về kế tiếp là chạm trần. Người dùng chọn làm **inline**. Không đổi hành vi.

- **Tệp mới `lib/core/sync/anh_xa_keo_ve.dart` (431 dòng):** `companionViKeoVe` · `companionGiaoDichKeoVe` ·
  `companionDanhMucKeoVe(c, catUuid:, catName:, existingLocal:)` (luật rơi về biểu tượng / màu của hàng cục bộ — người gọi đọc
  hàng, hàm không chạm CSDL) · `companionNganSachKeoVe` · `companionHoaDonKeoVe` · `companionMucTieuKeoVe` + `_deletedAtFrom`.
  Tham số hàng giữ `dynamic` như vòng `map` cũ. Mọi chốt *server im lặng = `Value.absent()`* (`balance`, `include_in_total`,
  `status`, `idgoal`, `idbill`, `previous_bill_id`, `anchor_day`, `period_end`, `auto_pay`) nay nằm ở tệp này. Nội bộ (quét 35).
- **`ap_du_lieu_keo_ve.dart` 743 → 355 dòng:** còn điều phối và mọi bước có tác dụng phụ, thứ tự không đổi (ví →
  `clearDefaultExcept`; `viDungToi` + `datNeoNhieuVi` **trước** ghi giao dịch — G85; vòng danh mục `getById` / bỏ `isLocalOnly` /
  gom từ khoá → repair → dọn seed → gộp trùng; mốc G67; tính lại số dư; cờ + `soLanKeoVeXong`).
- **Dời nguyên văn**, bằng script có neo dòng (lệch một dòng là dừng). Kiểm đa tập dòng (bỏ thụt lề) HEAD ↔ bản mới: mất đúng
  15 dòng — năm đầu `map((x) {`, năm `}).toList();`, `companions.add(CategoriesCompanion(`, chữ ký `static _deletedAtFrom`, và
  **ba chú thích chỉ vị trí đã sai sau khi dời** (*"cuối hàm này"* → `ApDuLieuKeoVe.pullFromBackend`; hai chỗ *"nhánh ví ở trên"*
  thêm `companionViKeoVe`). Bốn câu chỉ vị trí khác vẫn đúng trong ngữ cảnh mới, giữ nguyên.
- **Lưới:** không thêm test — 11 tệp `sync_pull_*` + `sync_payload_contract_test` đi qua đúng các hàm này. Ba bản sai trong tệp
  mới đều đỏ: đọc `balance` của server (`sync_pull_so_du_vi_test` 2 ca), `billId` `Value(null)` khi server im lặng
  (`sync_pull_giao_dich_idbill_test` 2 ca), bỏ qua `auto_pay` (`sync_pull_bill_auto_pay_test` 2 ca).
- **Số đếm (2026-10-20):** `core` 107 · `core/sync` **15** · `lib/` 659 · `test/` 664 `_test`. `flutter test` **7.533 pass / 10 skip / 0 fail** (4 ph 46 s; +2 — hai quét ví sinh một ca mỗi tệp `core/sync`); `flutter analyze` **20**.

### 🚪 Quét 35 — ngoài `core/sync` chỉ dùng sáu tệp cửa công khai (2026-10-20)

Gợi ý của review toàn nhánh tách SyncEngine: lớp / hàm top-level của Dart không có phạm vi thư mục, nên sau đợt tách bốn lớp
cộng tác và bốn tệp hàm thuần công khai cho cả package — gọi `ApDuLieuKeoVe` / `GuiLoDongBo` / `resolveCategoryId` từ ngoài là
đi vòng mọi cam kết thứ tự của `_runSync` mà không qua cờ `syncing`.

- **Quét 35** `test/core/sync/chi_core_sync_import_tep_noi_bo_test.dart`: tệp `lib/` ngoài `lib/core/sync/` chỉ được có chỉ thị
  (`import` / `export` / `part`, qua `test/helpers/chi_thi_dart.dart`) vào `core/sync` qua danh sách cố định **`cuaCongKhai`** —
  sáu tệp đo được (19 chỉ thị): `sync_engine` (11) · `sync_models` (4) · `sync_payload_normalizer` · `sync_checkpoint_store` ·
  `cong_so_du_vi` · `cong_vi_bi_giu`. Tám tệp còn lại (bốn lớp cộng tác + `uuid_dong_bo` · `moc_keo_ve` ·
  `bieu_tuong_danh_muc_mac_dinh` · `gieo_tu_khoa` · `backend_bool`) là nội bộ; tệp **mới** trong `core/sync` mặc định nội bộ.
  Luật 2: mỗi tên trong `cuaCongKhai` còn là tệp thật. Hai đối chứng: dương (≥ 15 chỉ thị vào cửa — bộ đọc mù là đỏ) và âm
  (bốn dạng chỉ thị giả vào tệp nội bộ bị bắt). Không áp lên `test/`. `conCho` rỗng. Bản sai (cấy import `moc_keo_ve.dart` vào
  `chay_nen.dart`) → đỏ đúng tệp.
- **Gỡ `SyncEngine.mocPullConDungKhong`** (hàm chuyển tiếp, 0 chỗ gọi ở `lib/` lẫn `test/`) và `import 'moc_keo_ve.dart' as moc`;
  `accountNotFoundCode` giữ (`sync_payload_contract_test` đọc).
- Số test quét kế tiếp: **36**; tổng **39** tệp (đếm bằng bảng 2026-10-20). `flutter test` **7.531 pass / 10 skip / 0 fail** (4 ph 30 s; +3); `flutter analyze` **20**.

### 🌱 Bộ gieo danh mục mặc định chạy sau MỖI lượt kéo về (2026-10-20) — quy tắc 8 khớp mã

Review toàn nhánh tách SyncEngine bắt: quy tắc 8 `CLAUDE.md` và spec `2026-09-07-per-account-default-categories-design.md`
(mục 5 + đoạn cuối) nói bộ gieo là *"phép đối chiếu chạy sau **mọi** lần pull"*, nhưng mã chỉ gieo **một lần mỗi phiên**
(`PhienDieuPhoiThat.batDongBo`, sau `start()` khi `hasCompletedPull`; trước đợt bịt điểm rò 2026-10-10 là `AuthBloc`, cùng luật).
Hệ quả người dùng thấy: lượt kéo đầu lúc đăng nhập hỏng (mạng chập chờn) → màn Danh mục **rỗng** cả phiên, kể cả khi lượt đồng
bộ nền sau đó kéo về được; danh mục mặc định server thêm sau chỉ tới ở lần mở app kế. Người dùng chốt **sửa mã cho khớp luật**.

- **Cổng `SyncEngine.sauKeoVe`** (`Future<int> Function(int idaccount)?`, constructor, khuôn `soDuVi` / `viBiGiu`; DI nối
  `DefaultCategorySeeder.seedForAccount` — `core/sync` không biết tên mảng). `_runSync` gọi nó ngay **sau Pull, trước lần thử
  đẩy lại**, chỉ khi `soLanKeoVeXong` **vừa tăng** (không xét `hasCompletedPull` — đúng mãi sau lượt đầu, còn Pull nuốt lỗi),
  với `idaccount` của **chu kỳ** (đúng cả `syncMotLuot` → lượt nền cũng gieo). Ba chốt ở `_sauMoiLuotKeoVe`: chạy trong cờ
  `syncing` (không gieo chồng — dạng G16); phiên đóng giữa lượt kéo thì bỏ; lỗi chỉ `debugPrint`, chu kỳ vẫn `idle` (lượt kéo sau
  thử lại). Trả > 0 → `scheduleSync()` như `_taoBanSao` cũ.
- **`PhienDieuPhoiThat`** gỡ hook `taoBanSaoDanhMuc` + `_taoBanSao`; `batDongBo(cho: true)` vẫn `await start()` — `start()` đợi
  chu kỳ đầu nên đường đăng nhập vẫn có bản sao trước `AuthSuccess` khi lượt kéo ấy thành công. Getter `hasCompletedPull`
  **giữ** (ca canh G14 `8889bb72`).
- **Test:** `test/core/sync/sync_gieo_sau_keo_ve_test.dart` **7 ca** (engine thật, Dio giả: lượt đầu hỏng → lượt sau có bản
  sao · đúng một lần mỗi lượt kéo xong · sau Pull · luỹ đẳng + hẹn đẩy chỉ khi tạo mới · lỗi không làm chu kỳ `error` · phiên đóng
  giữa lượt kéo · không nối cổng); thử **sáu** bản sai (gác `daKeoXong`, bỏ chốt phiên, `rethrow`, bỏ hẹn, hẹn khi 0, không gọi)
  — mỗi bản đỏ đúng ca. `phien_dieu_phoi_that_test`: ba ca bản sao → hai ca *đợi / không đợi chu kỳ đầu* (bản sai `unawaited`
  ở đường `cho` → đỏ). ⚠️ `AppDatabase.forTesting` có sẵn bộ mặc định cục bộ — ca dùng bộ gieo thật đòi *có* bản sao, không
  đòi đúng một hàng.
- **Số đo:** `flutter test` **7.528 pass / 10 skip / 0 fail** (5 ph 33 s; +6); `flutter analyze` **20** (không đổi);
  `sync_engine.dart` 506 → **535** dòng; `ap_du_lieu_keo_ve.dart` không đụng (743).

### ♻️ Tách SyncEngine (2026-10-19) — `SyncEngine` + ba lớp cộng tác + bốn tệp hàm thuần, quét 34

Người dùng chốt hướng **B** (tách lớp cộng tác, dời nguyên văn) kèm **quét 34**: mọi tệp `core/sync` ≤ **800** dòng. Spec
`docs/superpowers/specs/2026-10-19-tach-sync-engine-design.md`; kế hoạch `docs/superpowers/plans/2026-10-19-tach-sync-engine.md`
(gitignore). Không đổi hành vi, không đổi chữ nào người dùng thấy; API công khai của `SyncEngine` **giữ nguyên từng chữ**
(7 lớp giả `implements` và 4 lớp `extends SyncEngine` không phải sửa).

- **Cây `lib/core/sync/` (14 tệp, đo `readAsLinesSync` 2026-10-19, HEAD `a6c6fc7d`):** `ap_du_lieu_keo_ve.dart` **743**
  (`ApDuLieuKeoVe`: `pullFromBackend`, `napMoc` · `napMocNeuChuaCo` · `datLaiPhien`, mốc + checkpoint, `daKeoXong`,
  `soLanKeoVeXong`) · `sync_engine.dart` **506** (vòng đời, giãn cách, `_runSync` với **mọi cam kết thứ tự**, ba stream,
  hàm chuyển tiếp) · `thu_gom_day.dart` **455** (`ThuGomThaoTacDay`: `collectPendingOps` mục 0·1·2·1b·3·4·5·6,
  `_isSyncBlocked`) · `gui_lo_dong_bo.dart` **410** (`GuiLoDongBo`: `sendBatch`, `_permanentCodes`, `_classifyFailure`,
  `accountNotFoundCode`) · `sync_payload_normalizer` 165 · `sync_models` 151 · `moc_keo_ve` 103 · `sync_checkpoint_store` 68 ·
  `uuid_dong_bo` 59 · `gieo_tu_khoa` 55 · `bieu_tuong_danh_muc_mac_dinh` 45 · `backend_bool` 37 · `cong_vi_bi_giu` 30 ·
  `cong_so_du_vi` 12. Trước: một tệp **2.153** dòng làm bảy việc. Ba lớp cộng tác được dựng **trong thân constructor** của
  engine; ba thứ của engine được đọc **qua hàm** (`now`, `taiKhoanPhien`, `bacChan`).
- **Quét 34** `test/core/sync/sync_tep_khong_qua_dai_test.dart`: tệp dưới `lib/core/sync/` > 800 dòng ngoài `mienTru` là đỏ;
  trần riêng chỉ được giảm; `mienTru` **rỗng từ 2026-10-19** (cơ chế giữ cho tệp dài sau này). Số test quét tiếp theo: **35**.
- **Ba quét cột cục bộ đọc cả thư mục:** `vi_trung_ten_cuc_bo_test`, quét 7 (`wallet_cho_phep_am_test`) và quét 15
  (`ai_edge_cuc_bo_khong_dong_bo_test`) trước đọc danh sách cứng 2–3 tệp (engine + normalizer ± models / `cong_vi_bi_giu`) — sau tách thì cột cục bộ lọt vào tệp mới là mù. Nay
  đọc qua helper **`test/helpers/duong_dong_bo.dart`** (`tepDuongDongBo()`, mọi tệp `lib/core/sync/`); là helper, không đếm vào
  chuỗi quét đánh số.
- **Quá trình:** Phần 1 của thiết kế ước ~720 dòng cho **lớp kéo về** là **đo sai** (thật ~873) → nhấc **ba nhóm hàm thuần** ra khỏi
  lớp: mốc (vào `moc_keo_ve.dart`), biểu tượng / màu danh mục (`bieu_tuong_danh_muc_mac_dinh.dart`, tệp mới) và gieo từ khoá
  (`gieo_tu_khoa.dart`, tệp mới); `uuid_dong_bo` đã có từ Phần 1. **Hai docstring gắn nhầm**
  (lớp `SyncEngine` đứng trên `_ngayCucBoUtcIso`; `_deletedAtFrom` đứng trên `_idViMacDinhTrongLo`) đặt lại đúng chủ.
  ⚠️ Luật dời nguyên văn kiểm bằng hàm `kiem_nguyen_van` (diff `--cached` ghép dòng xoá / thêm, bỏ qua thụt lề) trước mỗi commit.
- **`app_database.g.dart` sinh lại** (`4ea604e2`, commit riêng — chỉ chú thích cột, gồm phần lệch `billId` đã ghi từ trước).
- **Commit:** `d3ec0f87` (canh trước khi tách) · `a1dc80eb` (hàm thuần) · `e4399a19` (`GuiLoDongBo`) · `5a7775e2`
  (`ThuGomThaoTacDay`) · `23253ec5` (`ApDuLieuKeoVe`, quét 34 hết miễn trừ) · `4f07ddc3` · `a6c6fc7d` (chú thích trỏ đúng tệp) ·
  `fd63db46` · `fd881308` · `ce8dfcd8` · `9ac31c93` (tài liệu sống + mốc) · `8889bb72` (ca canh G14) · `1dc5c7bd` (tài liệu sau review).
- **Review toàn nhánh (Opus, `c3584861..9ac31c93`):** *With fixes* — 0 Critical; Important duy nhất: **không ca nào đỏ khi bỏ
  `_keoVe.datLaiPhien()`** khỏi `stop()` → thêm ca `sync_checkpoint_test.dart` (`hasCompletedPull` về `false` sau `stop()`,
  `soLanKeoVeXong` giữ nguyên; thử bản sai thấy đỏ) — G14 vốn là lỗi im lặng, đợt tách đổi phép gán tại chỗ thành lời gọi sang
  lớp khác. Kiểm nguyên văn chạy trên **cả dải**: 252 dòng dư, không dòng nào ngoài danh mục cho phép. ⚠️ **Gợi ý để lại**
  (chưa làm): `ap_du_lieu_keo_ve.dart` **743/800** — lần thêm bảng / cột kéo về kế tiếp sẽ chạm trần, nên tính chẻ
  `pullFromBackend` trước; bảy hàm top-level của `core/sync` (`gieoTuKhoaKhiTrong`, `resolveCategoryId`, `toValidUuid`…) nay
  công khai cho cả package — có thể thêm quét "chỉ `core/sync` import tệp nội bộ của `core/sync`"; quy tắc 8 `CLAUDE.md` nói bộ
  gieo danh mục *"chạy sau mọi lần pull"* nhưng mã chỉ gọi qua `PhienDieuPhoiThat` sau `start()` (lệch có từ trước, chưa sửa —
  chờ người dùng).
- **Ngoài phạm vi, còn lại:** 17 `DateTime.now()` trần trong `core/sync` (đếm 2026-10-19 bằng `grep -o "DateTime.now()" lib/core/sync/*.dart | wc -l`: `ap_du_lieu_keo_ve` 13 · `gieo_tu_khoa` 1 · `gui_lo_dong_bo` 1 · `moc_keo_ve` 1 · `thu_gom_day` 1) (đổi sang đồng hồ tiêm được là đổi hành vi — để
  riêng); 5 `curly_braces_in_flow_control_structures` (nay ở `bieu_tuong_danh_muc_mac_dinh.dart`, trước ở `sync_engine.dart`;
  tổng `flutter analyze` vẫn 20 — bốn tệp mang: `core/database/connection/web.dart`,
  `core/sync/bieu_tuong_danh_muc_mac_dinh.dart`, `category/data/models/category_tree.dart`,
  `test/core/sync/e2e_sqlite_to_backend_sync_test.dart`); `pullFromBackend` vẫn **một phương thức ~616 dòng** (dời nguyên
  văn, chưa chẻ); 7 lớp giả `implements` và 4 lớp `extends SyncEngine` giữ nguyên. **Mốc cuối** (đo 2026-10-19 @`1dc5c7bd`, sau lượt sửa review toàn nhánh): `flutter test` **7.522 pass / 10 skip / 0 fail** (5 ph 22 s; 7.494 + 28 ca: quét 34, ba ca chặn, vòng `for` hai test quét ví đọc 14 tệp `core/sync`, ca canh `hasCompletedPull` về `false` sau `stop()` — G14, thử bản sai bỏ `datLaiPhien` thấy đỏ); `flutter analyze` **20** issue (đo @`fd63db46` 165 s, lượt sửa chỉ thêm một ca test + một chú thích, người sửa đo lại vẫn 20) — `core/database/connection/web.dart` 1 · `core/sync/bieu_tuong_danh_muc_mac_dinh.dart` 5 · `features/category/data/models/category_tree.dart` 1 · `test/core/sync/e2e_sqlite_to_backend_sync_test.dart` 13; `MUC_NEN` giữ 20.

### 🧹 Phần còn lại báo cáo soát kiến trúc — B · C · `other_daos` (2026-10-19, phiên 2) · `SyncEngine` brainstorm riêng

Người dùng chọn làm **cả bốn việc** còn lại của báo cáo `docs/superpowers/specs/2026-10-18-bao-cao-soat-kien-truc-toan-app.md`;
quyết định ghi ở mục *Quyết định người dùng 2026-10-19 (phiên 2)* cuối tệp ấy. Ba việc đầu là một kế hoạch
(`docs/superpowers/plans/2026-10-19-phan-con-lai-bao-cao-soat.md`, gitignore) thi công bằng **agent con** (Fable preflight ·
Sonnet thực thi · Opus soát từng task + review toàn nhánh); **`SyncEngine` là việc kiến trúc — spec riêng**, đang brainstorm
(người dùng chọn hướng *tách lớp cộng tác*, có quét **34** canh mỗi tệp `core/sync` ≤ 800 dòng; **đã thi công cùng ngày — khối ♻️ ngay trên**). Không đổi hành vi, không
đổi chữ nào người dùng thấy.

- **Sửa (`3a1669e8..d10ea922`):** `MonHang` JSON → hai hàm private của cổng `kho_anh_quet.dart` (`fe254036`);
  `dong_hang_bien_dong.dart` → `transaction/application/` — giao dịch thành mảng thứ **sáu** có `application/` (`b706fb3c`);
  ngày bắt đầu mặc định ngân sách một hàm `ngayBatDauMacDinh` (`a6e023bf`); chữ phần trăm một hàm `chuPhanTram`
  (`core/utils/phan_tram.dart`) thay **tám** bản viết tay + **test quét 33** (`a71474b9`, bản thứ tám ở thẻ ngân sách Trang chủ
  do review toàn nhánh bắt — `9527760a`); `DateFormatter` mỗi mẫu đang dùng một hàm, **mẫu chỉ có số dựng không locale**
  (chỉ `formatWeekdayDate` — tiêu đề nhóm ngày Sổ giao dịch — còn cần dữ liệu `vi_VN`), gỡ năm hàm 0 chỗ gọi, đổi nghĩa
  `formatDateTime` / `formatMonthYear` (0 chỗ gọi) (`3c84494e`); **37 dòng / 31 tệp** dựng `DateFormat` tay đi qua nó + **test
  quét 32** (`7ac2cea2`); `core/database/daos/other_daos.dart` tách `budget_dao` · `bill_dao` · `goal_dao`, thân nguyên văn
  (`925e38a9`).
- **Đóng không sửa (lý do ở báo cáo):** `NotificationPrefs.toJson/fromJson` giữ ở `domain/` (là chỗ áp dải hợp lệ = luật
  domain); "ngày cuối tháng" `DateTime(y, m + 1, 0).day` (một dòng, `bill_recurrence` bị luật 5b giữ bản riêng, hàm kẹp ngày
  khác biên); `summarizeTransactions` ↔ `tongThuChi`; bộ đọc đầu ra mô hình; repository gọi DAO thẳng.
- **Preflight Fable** (chỉ đọc, đo intl 0.20.3 thật): 0 Critical, 6 Important đều ở lệnh đếm / số dòng / CRLF trong kế hoạch —
  sửa trước khi thi công. ⚠️ `other_daos.dart` là CRLF → cắt ba DAO bằng script Dart `readAsLinesSync` + nghiệm thu từng dòng
  trên blob git, không qua `sed`.
- ⚠️ **`app_database.g.dart` lệch nguồn** (chú thích cột `Transaction.billId`, nguồn đổi ở `7baeb3a6` mà chưa sinh lại).
  `build_runner` không ghi lại vì bộ nhớ đệm (Task 7 đã hoàn tệp bằng git) — lần chạy `build_runner` có lý do thật kế tiếp sẽ
  thấy +5 −2 ở tệp này: **commit riêng**, đừng để lọt vào commit khác (ép ngay thì `build_runner clean` + dựng lại toàn bộ).
- Số đo (HEAD `d10ea922`): `flutter test` **7.494 / 10 skip / 0 fail** (+10 ca: quét 32 ×2, quét 33, `date_formatter_test`
  ×2, `phan_tram_test` ×2, ca `.mon.json`, `ngayBatDauMacDinh` ×2), `flutter analyze` **20**. Test quét kế tiếp lấy số **34**.

### 🧱 Sửa lệch kiến trúc toàn app — bốn lát (2026-10-19) · G94 vẫn chờ nghiệm thu sandbox

Trình báo cáo `docs/superpowers/specs/2026-10-18-bao-cao-soat-kien-truc-toan-app.md` (14 A · 7 B · 11 C) đầu phiên; người dùng
chốt hai việc + làm cả bốn lát bằng **agent con** (Fable soát kế hoạch, Sonnet thực thi, Opus soát từng task). Kế hoạch
`docs/superpowers/plans/2026-10-19-sua-lech-kien-truc-bon-lat.md` (gitignore). G94 **tạm gác** — vẫn chưa chạy trên máy nào.

- **Hai quyết định (mục *Quyết định người dùng 2026-10-19* của báo cáo):**
  - **Ngân sách tổng đi qua `khoanVaoThongKe`** (`getExpenses`, `2ee15556`) — *đã chi* bỏ *Điều chỉnh số dư*, *Số dư ban
    đầu*, nửa chi cặp nạp mục tiêu kiểu cũ; khớp *chi tháng này* ở Trang chủ / Phân tích / Sổ. Ngân sách theo danh mục không
    đổi (ba loại ấy không danh mục). `Spent` của ngân sách tổng trên server giảm ở lần đẩy kế (`cacheSpent` → payload).
  - **Cổng nền tảng → `data/datasources/`**, store / nguồn ở gốc `data/` (hàng mới mục 8 `KIEN_TRUC`); trang **được** gọi
    thẳng cổng, **không** được import datasource bọc CSDL / API (Dio) — **test quét 31** (`conCho` rỗng). Dời 8 tệp
    (`slm_runtime`, `phien_cong_cu`, `nguon_ly_do_thoat`, `nguon_tai_nen`, `tai_nen_background_downloader`, `luu_tep_platform`,
    `luu_anh_qr`, `mo_lien_ket`); bộ tải ảnh VietQR Dio trần tách khỏi `LuuAnhQr` (`premium/data/datasources/tai_anh_dio_tran.dart`).
- **Đổi hành vi (hai chỗ, có chủ đích):** ngân sách tổng (trên); form Thêm mục tiêu đề xuất số tiền mỗi kỳ đếm theo **ngày
  lịch** (`soTienMoiKyDeXuat`, `2c1b06be`) — trước trừ `DateTime` thô, mở form buổi tối hụt một ngày.
- **Không đổi hành vi:** luật *mục tiêu đã xong* một chỗ `daHoanThanh` + **test quét 30** (`2fa6fd50`); `transactionTypeLabel`
  / `budget_period` về `domain/` (`df3ef9f3`); bảng tra icon so tên bằng `normalizeCategoryName`, nguồn lệnh tạo C3 đọc
  qua repository (`0ec3f0ed`); Trung tâm thông báo ghi nhật ký qua `ThongBaoRepository.ghiNhatKy*` (`c8da40ae`); trang Trợ
  lý AI qua `TroLyOnlineRepository` → `LuotHoiOnline` (luồng + `huy` thuần), hết `CancelToken` (`1bc81a6e`); chu kỳ hoá đơn
  `kChuKyHoaDon` (`21566e47`); `bao_che_day_toast` → `shared/widgets/` (`dcb371e9`); thẻ khoá quyền lấy màu `AppColors`
  (`0620e4d2`).
- **Preflight (Fable, chạy thử trên bản sao cây) bắt hai lỗi kế hoạch trước khi thi công:** regex của script dời tệp neo `$`
  câm trên **246 / 1.309** tệp `.dart` CRLF (8 import gãy im lặng, phép kiểm grep của kế hoạch chỉ bắt 1 / 8); dời `luu_anh_qr`
  (lẫn Dio) vào `datasources/` là quét 31 đỏ trang Chờ thanh toán. ⚠️ `sed` / `awk` / `od` qua ống trong Git Bash **che `\r`**
  (đếm ra 0) — đếm CRLF bằng Dart; regex Dart đọc cả tệp đừng neo `$`. `git reset --hard` với `autocrlf=true` đổi LF → CRLF.
- **Soát từng task bắt thêm:** ca canh bảng tra icon chỉ đỏ khi hoàn tác `saveIcon` (0 chỗ gọi) — viết lại để canh `getIcon`
  (đường đọc di sản duy nhất); `KIEN_TRUC` mục (2) bảng test quét bị sót khi grep `"33 tệp"` (câu viết "tổng **33**").
- **Còn lại của báo cáo:** B `notification_prefs` / `MonHang` toJson ở `domain/`, `dong_hang_bien_dong`; mọi hàng C;
  `other_daos.dart` (ba DAO), `SyncEngine` 2.164 dòng.
- **Gỡ `CategoryIconRegistry`** (người dùng chốt cuối phiên): `saveIcon` 0 chỗ gọi — bảng chỉ còn đọc di sản (khoá secure
  storage `flowmoney_category_icon_registry_v1` của bản app cũ). Xoá lớp + ca test; `SyncEngine` bỏ hai nhánh dự phòng icon /
  màu từ bảng ấy — danh mục kéo về mà server không có icon / màu và máy chưa có hàng cục bộ rơi thẳng về mặc định theo tên.
  Khoá cũ nằm lại trên máy từng chạy bản cũ (vô hại, không ai đọc).
- **Review toàn nhánh (Opus): sẵn sàng merge sau đợt sửa** — 0 Critical; 4 Important đều là tài liệu / chú thích còn tả hành
  vi cũ (KIEN_TRUC Trợ lý online, 34 ↔ 35 tệp quét, AI_EDGE vị trí mã, chú thích ngân sách / thông báo) → sửa `44a99e78`; thêm ca
  canh DI truyền `taiAnhBangDioTran` (`77115e95` — không gửi token người dùng tới `img.vietqr.io`).
- Số đo: `flutter test` **7.484 / 10 skip / 0 fail** (sau gỡ registry, 6 ph 26 s; trước đó 7.486 ở `77115e95`), `flutter
  analyze` 20. **Chưa đẩy** (người dùng chọn), chưa viết bàn giao mới.

### ✅ G94 lát 2 — tính năng đơn thanh toán, mã xong 10 / 10 task (2026-10-18 tối) · 🚧 chờ nghiệm thu sandbox

Kế hoạch `docs/superpowers/plans/2026-10-18-g94-lat-2-tinh-nang-don-thanh-toan.md` (gitignore), thi công **inline**, người
dùng cho *"làm hết khỏi chờ duyệt"*. Màn Stitch (người dùng xác nhận bằng mắt cả năm): Màn Chờ `95b2774f…` · Chi tiết đơn
chờ xác nhận + hộp hỏi lại `408de0af…` · bốn trạng thái `d3b59018…` · Lịch sử mua `04c4aa7d…` · Nâng cấp `5c629d0a…`.

- **Người dùng thấy khác (Task 6–9, `463fcf0c` → `01e0d630`, sửa `ddd35e1a`):**
  - **Màn Chờ thanh toán** không tự mở trang PayOS nữa; có ảnh VietQR to + *Lưu mã QR* (vào `Pictures/FlowMoney`), khối
    *Thông tin chuyển khoản* (số TK, chủ TK, số tiền, nội dung — chép được), ba bước, nút phụ *Mở trang thanh toán PayOS*.
    Ô *Mã nhận diện* riêng bỏ (mã nằm cuối nội dung). Server trả `WAITING_CONFIRMATION` / `REFUND_PENDING` / `REFUNDED` →
    màn được **thay** bằng Chi tiết đơn.
  - **Chi tiết đơn** `/premium/don/:orderCode` (mới): thẻ đầu (gói, mã đơn + giờ tạo, nhãn); chờ xác nhận → *BẠN ĐÃ CHUYỂN
    THỪA* (đã chuyển / giá / thừa) + *Đồng ý kích hoạt gói* / *Yêu cầu hoàn tiền* (hộp hỏi lại); chờ hoàn tiền (thiếu / đã
    chọn hoàn / không rõ); đã hoàn (số + ngày); đã thanh toán; vừa kích hoạt → hạn mới + *Xong*. Mã rác → Lịch sử mua.
  - **Lịch sử mua**: mọi dòng có › và mở Chi tiết đơn; quay về nạp lại ngầm; nhãn + màu dùng chung.
  - **Nâng cấp**: thẻ *"Bạn đã chuyển thừa cho đơn #…"* đầu màn + **khoá** *Thanh toán* / *Gia hạn* kèm lý do; thẻ nhỏ
    *"Đơn #… đang chờ hoàn tiền"* (không khoá).
- **Chỗ thi công khác bản viết:** mười điểm ở banner đầu spec G94 (giá gói ở thân không ở thẻ đầu; thẻ Nâng cấp giữ kết quả
  cũ khi lượt đọc sau hỏng; Lịch sử nạp lại ngầm; không chép *"Tự động gia hạn"* của Stitch…).
- ⚠️ **Lỗi lượt soát cuối lát bắt được, sửa trước khi báo xong:** Nâng cấp từng `await context.push('/premium/cho-thanh-toan')`
  để biết lúc người dùng quay về — nhưng màn Chờ `pushReplacement` sang Chi tiết đơn và future ấy không về: quay lại là nút
  *Thanh toán* quay mãi, thẻ *chuyển thừa* đứng sau khi đã *Đồng ý*. Nay nghe `TickerMode` (màn hiện lại → mở nút + đọc lại)
  + `taiKhoanNangCap`; hai ca *đường chính* đỏ trước. Bẫy 22 `PREMIUM_FEATURE.md`.
- **Đo:** `flutter test` **7.466 / 10 skip / 0 fail** (+42 so với đầu phiên 7.424; +60 cả lát 2), analyze **20**, HEAD
  `ddd35e1a`; `flutter build apk --release` đạt **226,4 MB** (dựng ở `01e0d630`, trước bản sửa đường quay về — bản sửa chỉ
  đổi Dart, không đổi Kotlin / gói). Mỗi task: ca đỏ trước + bản sai có chủ ý (18 bản) làm đúng ca ấy đỏ.
- **Còn:** nghiệm thu OnePlus — tám bước ở spec mục 10, cần khoá PayOS sandbox + phép đích danh `npm install` ở
  `src/Backend`. Ngoài phạm vi, ghi lại: `premium/presentation/widgets/the_khoa_quyen.dart` còn 10 `Color(0x…)` (client viết
  2026-10-08, theo giá trị Stitch) — vào đợt soát toàn app.

Task 1–5 (phiên trước, cùng tối):

- **Xong (nền, chưa đổi màn nào):** `DongLichSu` đọc thêm số đã chuyển / đã hoàn / ngày hoàn / ngày tạo, `luc` thành
  getter; `domain/don_can_xu_ly.dart` (`donChoXacNhan`, `donChoHoanTien`, `soTienLech`, `lyDoHoanTien` ba nhánh); nhãn
  *Chờ hoàn tiền*; `DonThanhToanRepository.timDon`; `RealtimeEvent.donThanhToanDoi` ← sáu tên `payment.*` (im lặng,
  không kéo đồng bộ, `GoiRepository` không làm mới theo nó); cổng `LuuAnhQr` (Dio trần tải ảnh + kênh Kotlin
  `flowmoney/luu_anh` ghi `MediaStore.Images` ở `Pictures/FlowMoney`, không xin quyền Android 10+) — bản `--release`
  dựng đạt 226,3 MB; `ChiTietDonCubit` + `NhanTrangThaiDon` / `mauTrangThaiDon`. Commit `073920e6` → `026e221a`.
- **Đo:** `flutter test` **7.424 / 10 skip / 0 fail** (+18 từ đầu lát 2), analyze **20**.
- ~~**Còn:** Task 6–10~~ — xong cùng tối, khối trên.
- **Soát kiến trúc toàn app (chỉ đọc) đã chạy** — `docs/superpowers/specs/2026-10-18-bao-cao-soat-kien-truc-toan-app.md`:
  14 lệch rõ · 7 chưa chắc · 11 để biết; sửa SAU lượt G94, người dùng chọn lát; hai việc cần người dùng chốt.

### 🧱 G94 lát 1 — dọn kiến trúc mảng Premium, không đổi hành vi (2026-10-18 tối)

Spec `docs/superpowers/specs/2026-10-18-g94-don-thanh-toan-premium-design.md` mục 4; kế hoạch
`docs/superpowers/plans/2026-10-18-g94-lat-1-don-kien-truc-premium.md` (gitignore). Người dùng chốt cùng ngày: mọi phần mới
hay cũ phải khớp `KIEN_TRUC_CLIENT_APP.md`, và lượt G94 mở đầu bằng việc đưa **cả mảng Premium** về khớp.

- **Chín chỗ lệch đã sửa** (mục 1.3 spec): model + bộ đọc JSON (`TrangThaiGoi`, `TranGoi`, `DonThanhToan`, `DongLichSu`)
  `domain/` → `data/models/`; hằng / enum gói → `domain/hang_goi.dart`, trạng thái đơn → `domain/trang_thai_don.dart`;
  vòng import `trang_thai_goi` ↔ `tran_goi` gỡ; `domain/cau_loi_thanh_toan.dart` hết import Dio (câu theo
  `LoaiLoiThanhToan`, phép đọc Dio → `loaiLoiThanhToanTu` ở `data/datasources/payment_api.dart`); `PaymentApi` →
  `data/datasources/`; `DonThanhToanRepository` (interface + `_impl`) — Nâng cấp, Lịch sử mua, Chờ thanh toán thôi gọi
  thẳng API, nhận lỗi đã phân loại `LoiThanhToan`; bộ hỏi theo nhịp → `presentation/state/`; cửa chặn route
  `chan_theo_goi` → `presentation/bloc/`; `goi_repository` lấy `AppLifecycleState` từ `dart:ui`.
- **Không lệch, giữ chỗ** (tiền lệ toàn app — store / nguồn / cổng nền tảng ở `data/` gốc): `goi_store`,
  `dem_dang_hoat_dong`, `mo_lien_ket`, `co_quyen_nen`.
- **Cách làm:** năm commit mã (`a99dd4b2` · `a32b056c` · `61da10b0` · `9d9c134b` · `a0f3e3c2`), mỗi commit `flutter test`
  toàn phần xanh. ~85 lượt sửa import do một script dò ký hiệu (scratchpad, không vào repo). Lớp `TranGoi` chép sang tệp
  mới được đối chiếu bằng máy (trùng 71 dòng). Chuỗi thoát ` ` của `tomTatTran` giữ nguyên. Danh sách cho phép của
  quét 21 trỏ đường mới.
- **Đo:** `flutter test` **7.406 pass / 10 skip / 0 fail** (+8: bộ đọc lỗi Dio 4, repository 4; câu-theo-loại 4 thay 4 ca
  cũ), `flutter analyze` **20**. Kiểm bằng `grep`: `data/` + `domain/` của Premium 0 import `flutter/widgets` ·
  `material` · `go_router`; `domain/` 0 import Dio; `presentation/` 0 `sl<PaymentApi>`. Mảng Premium nay **32** tệp.
- **Kế tiếp:** lát 2 (tính năng G94) viết kế hoạch sau khi người dùng xác nhận năm màn Stitch (spec mục 9 — năm lượt
  `generate_screen_from_text` trả `timeout`, chưa thấy màn). Sau lượt G94: soát kiến trúc toàn client-app (spec mục 13).

### 🩹 Mở lượt G89 + G94: đợt sửa hai lỗi đang chạy ở màn Chờ thanh toán (2026-10-18 tối)

Thứ tự người dùng chốt chiều cùng ngày: đầu lượt chỉ sửa hai lỗi ở mã backend viết vào màn Chờ thanh toán, mỗi lỗi có ca
đỏ trước; spec → Stitch → màn mới đi sau. Chi tiết, gốc lỗi và việc còn lại: khối ✅ cuối khối 🔀 ở thân G94
`CLIENT_APP_KNOWN_GAPS.md`.

- **Đồng hồ trên máy về 0 thôi tự kết luận hết hạn** (G94 việc 1). `_nhipDem` chỉ còn cập nhật số giây; màn sang *"Đơn đã
  hết hạn"* duy nhất khi `order-status` trả `EXPIRED` — server tự trả `EXPIRED` cho đơn `PENDING` quá `expired_at` lúc
  đọc, còn `WAITING_CONFIRMATION` không bao giờ hết hạn. Trước đây trạng thái hết hạn theo đồng hồ chặn mọi câu trả lời
  sau đó, nên người chuyển thừa quay lại sau hạn không bao giờ thấy hộp xác nhận. Lỗi có từ bản client gốc 2026-10-06.
  Quá hạn theo máy mà server chưa trả lời thì màn đứng ở *"Còn 00:00"* và vẫn hỏi theo nhịp.
- **Lỗi khi xác nhận chuyển thừa có câu báo** (việc 3): `baoNhanh` loại lỗi, câu từ `cauLoiThanhToan(e, cauTuChoi: …)`
  — tham số mới thay câu 4xx *"Không tạo được đơn thanh toán"* (sai với `confirm-upgrade`, vốn trả 400 khi đơn không còn
  chờ xác nhận).
- Ca đỏ trước, đỏ đúng lý do: bốn ca của màn (ba cho việc 1 — một ca cũ ghim chính hành vi lỗi, viết lại theo hợp đồng
  mới — và một cho việc 3) cùng một ca unit. Toàn bộ `flutter test` **7.398 pass / 10 skip / 0 fail** (5 ph 03 s),
  `flutter analyze` **20**. Chưa nghiệm thu máy thật: cần backend dev chạy (`npm install` — phép đích danh) và PayOS
  sandbox.

### 🔀 Gộp `main` @ `e7570e16` (2026-10-18, commit gộp `fcbc2ba2`) — Redis đa nhà cung cấp, OTP qua Brevo / Resend, VietQR + đối soát thanh toán; backend báo đóng đơn 41–44, client soát bằng mã + CSDL; backend sửa 26 tệp client-app + tệp CI

- **Trước khi gộp, nhánh đã push** (người dùng chọn 2026-10-18): `51df7ff7..b54488c6`, 99 commit. Sau push,
  `git rev-list --count origin/TranQuangDat..HEAD` = 0.
- **Một xung đột:** bảng mục 0 của `CAN-LAM/README.md`. Backend viết lại bốn hàng 41–44, client có ba hàng 45–47. Bản gộp
  giữ nguyên văn bốn hàng của backend và ba hàng của client. 19 commit `main` (PR #139–#146, NPBao).
- **Backend sửa 26 tệp dưới `src/Client-app`** (6 tệp `lib/`, 20 tệp test) và tệp CI `.github/workflows/client-app.yml` (đếm lại 2026-10-18; bản đầu của khối này ghi nhầm 27 tệp, 7 tệp `lib/`):
  - `lib/core/constants/app_constants.dart`: cả nhánh máy ảo lẫn nhánh web / `adb reverse` trỏ sang
    `https://managementfinance.onrender.com/api`. Người dùng chốt trả về backend cục bộ → commit `93f9ea91`.
  - Premium, phủ một phần **G94**: `TrangThaiDon` thêm ba giá trị; `DonThanhToan` thêm `recognitionCode` · `qrUrl` ·
    `transferContent` · `amountReceived` · `fee`, dự phòng hạn 30 → 10 phút; `PaymentApi.xacNhanNangCap`
    (`POST /payment/confirm-upgrade`); màn Chờ thanh toán thêm ba thân (xác nhận chuyển thừa với hai nút, cần hoàn tiền,
    đã hoàn tiền), ô mã nhận diện có nút chép, ảnh VietQR; lịch sử mua có ba nhãn mới. Chỗ còn hở: khối G94
    `CLIENT_APP_KNOWN_GAPS.md` (soát 2026-10-18).
  - CI: bước đếm cảnh báo viết lại bằng Python, đọc được cả khi thiếu dòng tổng. `MUC_NEN` vẫn 20.
- **Sau gộp:** `git check-ignore --no-index` trên `src/Client-app/test/x_test.dart` không khớp. Cây `src/Client-app` đổi
  hash (`691e32ae…` → `8988cef1…`), nên chạy lại toàn bộ test sau `93f9ea91`: `flutter test` **7.394 pass / 10 skip /
  0 fail** (6 ph 17 s; thêm 2 ca của backend), `flutter analyze` **20**.
- **Soát đơn 41–44** (backend ghi *"✅ Đã xong 100%"* ở `3a5d320c`, không chuyển tệp):
  - **41** và **42** đạt trọn, client chuyển sang `DA-XONG/` (mục 4i mục lục).
  - **43** đạt A2 (`accountRejection` mặc định `ACCOUNT_INACTIVE` — chặn đúng đường làm client xoá SQLite), B, C. Còn
    A1 phần controller (`aiops.controller.js:249`, `:305` ghi đè `'Locked'`), A3 (mở khoá tự động không xét ai khoá),
    A4 (mã chết `feature.collector.js:231`), A5 (CSDL dev 0 CHECK trên `account`, chưa có `database/N`), A6 tuỳ chọn, và
    D: `grep` từng hàng ngày 2026-10-18 cho thấy **0 / 12** chỗ đính chính `Event-Notification-to-ClientApp.md` được sửa
    (khoảng 106 dòng thêm ở `3a5d320c` là phần thanh toán của đơn 44 F).
  - **44** đạt A, C, D, E, F. Mục B còn hai vế: đơn `WAITING_CONFIRMATION` / `REFUND_PENDING` vẫn bị webhook xử lý lại
    (ghi đè `amount_received`, phát lại sự kiện, và một lần chuyển đúng giá gói nâng gói khi người dùng chưa chọn), và chưa
    khử trùng theo `reference`. Kèm câu hỏi có mặc định cho backend: spec không đặt hạn cho `WAITING_CONFIRMATION`; client
    mặc định không hạn và sẽ thêm lối xác nhận ở Lịch sử mua.
  - **45, 46, 47** backend chưa đụng.
  - Chi tiết kèm số dòng: banner đầu hai tệp 43, 44 và banner đầu `CAN-LAM/README.md`.
  - **Người dùng chốt cùng ngày:** phần dư của đơn 43 không chặn — lượt **G89 + G94** bắt đầu từ phiên sau, mở bằng
    brainstorm → spec → Stitch. Phần gộp + tài liệu push cùng ngày.
- **Backend dev chạy lại cần `npm install`** (gói mới `resend`), mà `npm install` tự `prisma generate` — phép đích danh
  (quy tắc 1). CSDL dev đo 2026-10-18 đã khớp `schema.prisma` mới: `payment_order` 22 cột (có `qr_url` của
  `database/27`), `status` dài 25. Lần generate này vì thế không vỡ `P2022`. Redis chỉ đổi cách chọn địa chỉ
  (`config/redis.resolver.js`, mặc định `redis://127.0.0.1:6379`), kết nối vẫn `lazyConnect` như trước. Lượt này client
  không `npm install`, không áp migration.
- **Tài liệu client bị backend sửa:** `PREMIUM_FEATURE.md` (đoạn G94 — client viết lại theo kết quả soát) và cây thư mục
  mục 1 của tệp này (giữ, sửa dòng `Bank/`). `docs/Notification/Notification_Client-app.md` (tài liệu backend) thêm ba
  hàng; đơn 46 vẫn mở.

### 🌐 Trợ lý online hỗn hợp: có mạng hỏi backend (Gemini), hỏng / mất mạng rơi về mô hình trên máy — ✅ mã + đợt sửa sau review xong, NGHIỆM THU OnePlus 13R trên backend dev 2026-10-18 (người dùng chốt 2026-10-11)

Thi công khối 📝 2026-10-11 bên dưới. Spec `docs/superpowers/specs/2026-10-11-tro-ly-online-backend-fallback-tren-may-design.md`
(**mục 10**: 23 chỗ khác bản viết, đếm 2026-10-18 — 21 của mã / test (20–23 là ba quyết định người dùng + F4), dòng 18 là lệch đánh số bất biến với
`AI_AGENT_ARCHITECTURE.md` §6, dòng 19 tách tiêu chí ca 5 §6 của **spec** — Dừng); kế hoạch 13 task (gitignore) thi công bằng agent con — Fable soát kế hoạch (5 chặn, áp
thử Task 1–6), Sonnet làm, Opus soát từng task (mỗi task ≤ 1 vòng sửa); Task 2 **bỏ**. **22** commit `80d9dee8` → `fb92c16d`
(21 mã + test, `b6eb9975` id Stitch) + commit tài liệu Task 12; rồi đợt sửa sau review `1ddb90aa` (mã) · `0e52d591` (đơn 47) ·
`418b9e2d` (tài liệu) và F4 `f88137f7` + vòng sửa 1 `1c6ab600` (2026-10-18 — `boDanhDauMarkdown` gỡ `#` / `>` / `---`, giữ `>` trước
con số / dấu so sánh theo bẫy 4.36). Mục **15** `AI_EDGE_FEATURE.md`; đơn CAN-LAM **47**
(`CLIENT_TRO_LY_ONLINE.md`).

- **Luồng** (`_hoi`): Basic khoá → lệnh tạo C3 trên máy (bất kể mạng) → cổng online `nenHoiOnline` (công tắc `CongTacOnline`
  bật ∧ `ConnectionMonitor.coMangNgay()` ∧ `!chuDeBiChanOnline`) → tờ thông tin một lần → `_hoiOnline` (SSE `POST
  /ai/chatbot/chat/stream`, chunk nối thẳng, nhãn nguồn, nút Dừng) → luật rơi thuần `quyetDinhSauOnline`: hỏng **trước chữ
  đầu** thì **cùng câu** đi đường trên máy (nhãn *AI trên máy · máy chủ không phản hồi*); đứt giữa dòng giữ chữ + *kết nối gián
  đoạn*; máy chưa sẵn thì câu cố định theo nguyên nhân thật (`kMayChuHongKhongMoHinh` · `kKhongMangKhongMoHinh` · `kCauTuChoi` ·
  `cauKhoaHoiDap`).
- **Ba chốt hỏng im lặng** (đo trên mã backend + SDK, không có trong spec): `DuPhongOnline` **luôn** rơi về máy — server chẻ câu
  thông báo ⚠️ thành `delta` trước `done.fallback`, và `done {error}` cũng là rơi; `xepHistory` ghép history theo **cặp** (tin
  `user` + lời đáp AI ngay sau, ≤ 3 cặp cuối; tin mồ côi — câu bị chặn, Dừng không chữ, lệnh C3 — không lên Gemini) — SDK `@google/generative-ai` 0.24.1 ném *First content should be with role 'user'* và lỗi ấy mở
  circuit breaker **dùng chung mọi tài khoản**; `toiDa = 6` = `history.slice(-6)` phía server, đừng nâng; `AuthInterceptor`
  phát lại sau 401 bằng `fetch(copyWith(headers:))` — bản cũ mất `responseType: stream`, SSE đọc dồn thành `String`.
- **Phán quyết khác** (spec mục 10): DI `sl<DioClient>().dio` (GetIt không đăng ký `Dio`; docstring `dio_client.dart:11` sửa
  cùng lượt); `coMangNgay()` có sẵn thay `coMangLucNay()`; `chuDeBiChanOnline` so **hai lượt** (có dấu từ trọn / bỏ dấu chỉ từ
  một nghĩa — câu giá gõ không dấu của đô la / tiền ảo / cổ phiếu nay đi Gemini, chấp nhận); vị từ `_maySan` tách khỏi
  `_coMoHinh`; nút Dừng vẽ theo `_huyOnline` (còn sau chữ đầu); thẻ *Trợ lý online* + khối Riêng tư ở Cài đặt AI đặt **ngoài**
  cổng `ai_edge_model`; datasource bắt mọi lỗi giữa luồng thành `LoiOnline`.
- **Tệp**: `core/api/khung_sse.dart` (mới) · `core/api/interceptors/auth_interceptor.dart` · `ai_chat/domain/{su_kien_online,
  duong_hoi}.dart` (thư mục mới) · `ai_chat/data/datasources/tro_ly_online_remote_data_source.dart` · `ai_chat/data/cong_tac_online.dart`
  · `ai_chat/presentation/widgets/tro_ly_ai/` 5 tệp (`the_lenh_tao` dời nguyên văn, `dong_khoa` + `hang_chip` dời để trang dưới
  trần) · `ai_edge/domain/chu_de_chan.dart` · `ai_edge/presentation/pages/cai_dat_ai_page.dart` · DI; helper test
  `test/helpers/kho_gia.dart`. `lib/` 10 tệp mới, 5 tệp sửa (+ một dòng docstring `core/api/dio_client.dart` ở commit tài liệu);
  `core/network` không đổi.
- **Đợt sửa sau review toàn nhánh + ba quyết định người dùng (2026-10-17 khuya; một lượt Sonnet `1ddb90aa` mã · `0e52d591` đơn
  47 · `418b9e2d` tài liệu, re-review Opus 11/12 addressed, phần dư chữ gộp vào commit khép phiên)**: I1 `xepHistory` ghép theo
  **cặp** (tin `user` + lời đáp AI ngay sau, ≤ 3 cặp cuối — tin mồ côi không lên Gemini); M4 cổng máy-chưa-sẵn xét
  `chuDeBiChanOnline` TRƯỚC `matMang`; hằng mới **`kMayChuHongTuChoi`** (*"Máy chủ không phản hồi; AI trên máy chỉ nhận xét được
  trên số liệu của bạn trong app."*) cho câu định nghĩa / tư vấn khi vừa rơi từ online; `chuDeBiChanOnline` thôi chặn `'lãi suất'`
  trần — chỉ *ngân hàng / hôm nay / hiện nay* (+ không dấu), đường trên máy không đổi; chữ tờ thông tin + Riêng tư thêm vế history;
  ca 403 → `lamMoi`; M1 không nối chữ sau Dừng; hai docstring sai. Ba câu hỏi còn lại người dùng chốt: *Đang nghĩ…* sau tờ **giữ**;
  nhánh `catch` có chữ vẫn chưa có ca phủ (để). Đơn 47: lớp lỗi huỷ *tuỳ thời điểm* (nhận diện bằng `signal.aborted`), tiêu chí
  Dừng đo **ba** thời điểm.
- **Số đo** (2026-10-18 khuya tại `1c6ab600`, sau đợt sửa + F4): `flutter test` **7.392 pass / 10 skip / 0 fail** (6 phút 29
  giây, một mình; +18 đợt sửa, +6 F4), `flutter analyze` **20** (mức nền), `ai_chat_page.dart` **1.153** dòng. Lúc xong Task 12 (2026-10-17):
  `flutter test` **7.368 pass / 10 skip** (trước 7.240; **+128** — 52 ở 8 tệp test mới: `khung_sse` 8 ·
  datasource 16 · `duong_hoi` 16 · `cong_tac_online` 3 · bốn widget 9; 76 ở 5 tệp sửa: `chu_de_chan` +43 · `ai_chat_page` +24 ·
  `ly_do_khoa` +4 · `cai_dat_ai_page` +4 · `auth_interceptor` +1); chạy một mình 7 phút 43 giây. `flutter analyze` **20** (mức
  nền, 0 trong tệp lượt này). `ai_chat_page.dart` 1.079 → **1.141** dòng (đỉnh 1.164 sau Task 9, `mienTru` vẫn rỗng);
  `cai_dat_ai_page.dart` 633 → **694**; `injection_container.dart` 1.031 → 1.039.
- **Stitch** ba màn (`list_screens` 129 → 132; ba lượt gọi đều `timeout`, màn có sau ~25 phút): `1896d02b…` bong bóng online ·
  `7a6519d6…` tờ thông tin · `b320f4b9…` Cài đặt AI công tắc — người dùng xác nhận **đạt** 2026-10-17 tối (spec §7). Chữ tờ +
  Riêng tư nay thêm vế *"và vài tin gần nhất của cuộc trò chuyện"* (người dùng chốt 2026-10-18 khuya) — lệch Stitch đúng một vế,
  không vẽ lại.
- **Nghiệm thu OnePlus 13R (CPH2691, Android 16, ≈ 361 dp) — 2026-10-18 00:08–00:40**, bản debug `418b9e2d` với `baseUrl` đổi tạm
  `127.0.0.1` qua `adb reverse` (không commit), backend dev Node v22.19.0 chạy thật, `gemini-3.8-flash` + khoá dev (mô hình lúc đo; từ 2026-11 chatbot chính DeepSeek,
  `gemini-3.5-flash` dự phòng — đơn client-app mục 15); tài khoản thử
  `quangdat` (id 18) nâng Premium **tạm** trên CSDL dev bằng một câu `UPDATE` (người dùng cho phép đích danh) rồi trả về Basic cho ca
  7. **Cổng G0 đạt**: Gemini trả lời thật (15–40 s / lượt). **Đạt** theo chữ trên màn: ca 1 (nhãn *Trợ lý online* chấm xanh, không
  chip) · ca 2 (Gemini và máy đều *chưa có khoản chi*) · ca 3 (gỡ `adb reverse` → nhãn đỏ *AI trên máy · máy chủ không phản hồi*) ·
  ca 4 (máy bay: 0 dòng `[Online]`) · ca 6 (tờ một lần với chữ mới; công tắc tắt → đi máy, 0 request) · ca 7 (Basic: băng khoá, 0
  request) · ca 8 (từ chối tức thì) · ba quyết định người dùng (A3 `kMayChuHongTuChoi` · *lãi suất kép* đi Gemini, *lãi suất ngân
  hàng hôm nay* từ chối · chữ history, không tràn 361 dp) · I1 (câu online ngay sau câu bị chặn: không lỗi history, không breaker)
  · `DuPhongOnline` (Google 503 "high demand" ×4 trong 15 phút) rơi về máy, câu ⚠️ không hiện. **Ca 5** đo được nửa client: Dừng lúc
  đang chờ → `[Online] lỗi cancel` 5 s, socket đóng thật, không bong bóng; *"giữa dòng"* không bắt được (chữ chảy trong < 2,4 s —
  chu kỳ `uiautomator dump` trên máy). **Bỏ, người dùng chốt**: ca 9 + M4 (không xoá mô hình 2,41 GB).
- **Còn để** (cả ba thuộc backend — **G96**, đơn 47 việc 5–7 có số đo): (1) Dừng không tới server — client đóng socket (ESTABLISHED
  tới :3000 4 → 2 trong 1 s) nhưng backend không ghi dòng ngắt kết nối, *"Hoàn tất 14590ms"* 12 s sau → `req.on('close')` không nổ;
  (2) sau `meta` server im > 45 s khi Gemini suy nghĩ (49,9 s; curl 91 s) → client `receiveTimeout` rơi về máy trong khi server
  chạy tới cùng — người dùng chốt **giữ 45 s**, xin keep-alive `: ping`; (3) `maxOutputTokens: 1024` gồm token suy nghĩ → câu dài cụt
  ở điểm ngẫu nhiên, client hiện phần cụt không cảnh báo (đúng hợp đồng `done {}`). Ngoài phạm vi: **G95** `coVeLenhTao` bắt nhầm
  *"Hãy viết 15 lời khuyên tiết kiệm tiền…"* thành lệnh tạo (Gemma đọc ~5 s rồi câu mới đi online).

### ↩️ Hoàn tác kỳ trả kiểu cũ: đưa kỳ về chưa trả, không hoàn tiền (2026-10-17 tối, người dùng chốt)

Gỡ điểm chờ của việc 4c (khối 🔓 bên dưới, *Còn để* dòng đầu): xoá khoản trả kiểu cũ ở Sổ xong thì kỳ vẫn `Payed`, Hoàn
tác lặp lại câu bảo xoá ở Sổ — kỳ không còn lối về chưa trả. Người dùng chọn *"hỏi rồi đưa kỳ về chưa trả"*, duyệt chữ
hộp và luật kỳ kế tiếp; việc nhỏ nên thiết kế trong chat (không spec), inline, TDD — mỗi ca canh chính thử bằng bản sai
có chủ ý. Mục 6.1 · 6.3 · 6.10 `BILL_DOCUMENTATION.md`.

- **Rẽ ở trang theo bản đồ khoản chi**: `hoiHoanTacHoaDon(context, bill, coKhoanTra:)` — trang Hoá đơn
  `payments[bill.id] != null` (đi qua `_buildBillItem` → `_HangSoTien`), trang Chi tiết `_khoanChi.containsKey(b.id)`.
  Không có khoản → hộp *"Không tìm thấy khoản chi của lần trả này… hãy xoá nó ở đó trước; bước này không đổi số dư ví.
  Đưa kỳ "…" về chưa thanh toán [và gỡ kỳ kế tiếp (hạn dd/MM/yyyy, chưa trả)]?"* → **Đưa về chưa trả** →
  `DatLaiChuaTraEvent`. Khoản kiểu cũ không có `billId` nên không bao giờ ở trong bản đồ — rẽ không phải đoán. Không đưa
  lên Stitch (biến thể chữ của hộp sẵn có; người dùng đồng ý).
- **Vế kỳ sau chỉ khi thật sự có** (`01c54fe5`, người dùng chốt sau khi máy ảo bắt): *"và gỡ kỳ kế tiếp (hạn dd/MM/yyyy,
  chưa trả)"* theo `kySauConPhaiTra` (`bill_chain.dart` — kỳ sau nối chuỗi, chưa xoá mềm, `conPhaiTra`; trang Hoá đơn trên
  `state.bills`, Chi tiết trên `_chuoi`). Bản đầu nhắc theo `isRecurrence`: kỳ kiểu cũ *di h0c* 16/09 không nối chuỗi với
  kỳ 23/09 (tạo trước cột nối) nên kỳ 23/09 vẫn còn — hứa sai. Không đoán kỳ sau theo tên + hạn; hệ quả chấp nhận: hai kỳ
  cùng mở, trả lại kỳ cũ sinh kỳ trùng hạn với kỳ không nối (G87 không gộp, khác gốc chuỗi).
- **`BillRepository.datLaiChuaTra`**: tự kiểm lại (chưa trả → `BillNotPaidException`; còn khoản gắn `billId` →
  `BillPaymentStillLinkedException` mới); `Pending` + `isPaid false` + `pending`; không đụng sổ, không đụng số dư. ⚠️
  **Kỳ kế tiếp chỉ gỡ khi `conPhaiTra`** — kỳ kiểu cũ là kỳ cũ, tháng sau thường đã trả / bỏ qua.
- Câu lưới an toàn của `BillUndoUnavailableException` đổi thành *"Không tìm thấy khoản chi của lần thanh toán này. Mở lại
  trang rồi bấm Hoàn tác để đưa kỳ về chưa trả."* — **"mở lại trang"** vì hai trang không nạp lại bản đồ sau
  `BillError` (thiết kế duyệt ghi *"bấm Hoàn tác lại"*; đổi sau khi đọc listener của hai trang).
- ✅ **`undoPayment` cũng chỉ gỡ kỳ sau còn phải trả** (`bad1c077`, người dùng chốt *"sửa ngay, cùng luật"*): bản trước gỡ
  vô điều kiện, mà tab Lịch sử bày Hoàn tác cho mọi kỳ đã trả → hoàn tác tháng 9 khi tháng 10 đã trả là xoá mềm luôn tháng
  10, khoản chi của nó thành mồ côi (suy từ mã khi làm lượt này; ca canh đỏ với bản cũ). Hộp hoàn tiền nhắc kỳ sau theo
  `kySauConPhaiTra` (chung vế `_veKySau` với hộp "Đưa về chưa trả"; trước theo `isRecurrence`). Bộ gỡ xung đột không đổi
  hành vi. Hệ quả chấp nhận: trả lại kỳ vừa hoàn tác sinh kỳ trùng hạn với kỳ sau đã trả — `payBill` từ chối nó, lượt gộp
  G87 sau lần kéo về gỡ nó.
- ✅ **`undoSkip` (Hoàn tác bỏ qua) cùng luật** (`53e6d15a`, người dùng duyệt *"ok sửa"*): chỉ gỡ kỳ sau còn phải trả; hộp nói *", và
  kỳ kế tiếp (hạn …, chưa trả) sẽ bị gỡ"* theo `kySauConPhaiTra` (`_nhanKySau` chung cho ba hộp Hoàn tác). Ca canh đỏ với
  bản cũ: repository 2 (kỳ sau đã trả / bỏ qua giữ nguyên), trang Hoá đơn 2, trang Chi tiết 1 (đi trọn trên CSDL thật).
  Chưa nghiệm thu máy ảo: máy ảo không có kỳ nào đang bỏ qua — thử phải *Bỏ qua kỳ* rồi hoàn tác (đổi dữ liệu thử).
- **Số đo**: `flutter test` **7.240 pass / 10 skip** (trước 7.213; +27 — `9971a26b` +12: repository 7, bloc 2, trang Hoá
  đơn 1, trang Chi tiết 2; `01c54fe5` +7: `kySauConPhaiTra` 5, mỗi trang 1; `bad1c077` +3: `undoPayment` giữ kỳ sau đã trả
  / bỏ qua, hộp hoàn tiền khi kỳ sau đã trả; `53e6d15a` +5: `undoSkip` 2, trang Hoá đơn 2, trang Chi tiết 1; ca cũ *"hoàn tác hỏi xác nhận"* / *"báo lỗi không làm trắng"* nhận một khoản
  gắn `billId` để vẫn canh nhánh hoàn tiền); `flutter analyze` 20 (mức nền, 0 trong tệp lượt này).
- ✅ **Nghiệm thu máy ảo** `FlowMoney_16G` (`-gpu host`, 411 dp, tài khoản 10): ba kỳ kiểu cũ (*di h0c* 16/09, *Kiem*
  11/09, *TestAuto* 06/09) mở hộp mới ở cả hai trang, kỳ có khoản gắn `billId` vẫn hộp hoàn tiền. Trọn luồng trên
  *TestAuto* (người dùng cho phép): xoá khoản kiểu cũ ở Sổ (ví *test* −100.000 → −90.000 đ) → Hoàn tác → Đưa về chưa trả
  (tab *Cần thanh toán (5) · Lịch sử (8)*, ví không đổi) → trả lại, ngày 06/09 (ví −100.000 đ, tổng −3.256.000 đ như lúc
  đầu, dòng có *"Trả 06/09/2026"*). Kỳ *TestAuto* 13/09 do lần trả sinh ra (hàng tuần) **đã xoá** qua màn xác nhận xoá
  theo lựa chọn của người dùng — tab về *Cần thanh toán (4) · Lịch sử (9)* như đầu phiên. Chờ đẩy khi backend chạy: khoản
  kiểu cũ xoá mềm, khoản mới, kỳ 06/09, kỳ 13/09 xoá mềm. Sau `bad1c077`: hộp hoàn tiền của *Netflix* 28/09 (kỳ 05/10 đã
  trả) **không** hứa gỡ kỳ sau; của *TestAuto* 06/09 (lúc kỳ 13/09 còn) nêu *"(hạn 13/09/2026, chưa trả)"*. Danh sách cập
  nhật chậm ~1–2 s trên máy ảo.

### 🔓 Việc 4c — khoản trả hoá đơn khoá theo `billId`; khoản kiểu cũ / mồ côi mở khoá có cảnh báo (2026-10-17, người dùng chốt)

Spec `docs/superpowers/specs/2026-10-17-chu-so-huu-khoan-tra-hoa-don-design.md`; kế hoạch 8 task (gitignore) thi công bằng
agent con (Fable soát kế hoạch — 2 lỗi chặn ở test, chạy thử trên worktree tạm; Sonnet làm; Opus soát từng task + toàn
nhánh). Mục 6.10 `BILL_DOCUMENTATION.md`.

- **Luật** (`a385bd4a`): `transactionOwnerOf(tx, {hoaDonDaXoa = false})` khoá theo `billId`, không theo tiền tố — ghi chú
  hỏng lúc kéo về không làm mất khoá; khoản **kiểu cũ** (tiền tố, không `billId`) và **mồ côi** (`billId` + hoá đơn đã xoá
  mềm) thành của chính nó; `canhBaoXoaTaiSo` + `cauXacNhanXoaGiaoDich` giữ câu chữ một chỗ.
- **Cổng** (`44a4c2e2`): `HoaDonDaXoaNguon` + `hoaDonDaXoaCua` ở `transaction/data/`; DI nối
  `BillRepository.getById(id)?.isDeleted` (ca canh `getById` đọc cả hàng xoá mềm); không cạnh `transaction → bill`.
- **Widget** (`6afbac40`): vuốt xoá hỏi xác nhận kèm cảnh báo cho khoản đã mở khoá (giao dịch thường vẫn vuốt là xoá);
  bảng chi tiết nhận `bool hoaDonDaXoa`. **Trang** (`5da7f908`): Sổ giao dịch + Chi tiết ngân sách hỏi cổng trước khi mở
  bảng, ghép câu cảnh báo vào hộp xoá; trang Hoá đơn không đổi.
- **Câu Hoàn tác** kiểu cũ chỉ sang Sổ giao dịch, nói kỳ vẫn ghi đã trả (`b55d8906`); ca canh kéo về `idbill` có / thiếu
  (`f1a405e7`) và `"idbill": null` tường minh — hình dạng server thật gửi (`8e1e1e2d`, sau review toàn nhánh); chú thích
  lỗi thời về `billId` / `goalId` "cục bộ, kéo về luôn trống" (`7baeb3a6`, `ec7aff16`).
- **Số đo**: `flutter test` **7.213 pass / 10 skip** (trước 7.178; +35 — preflight ước +34, lượt sửa cuối +1);
  `flutter analyze` 20 (mức nền, 0 trong tệp 4c).
- **Nghiệm thu máy ảo** `FlowMoney_16G` (`-gpu host`, 411 dp, tài khoản 10): khoản kiểu cũ *di h0c* (06/09) vuốt → hộp
  "bản cũ" → Hủy, còn nguyên; bảng có Sửa · Xoá, hộp ghép cảnh báo + câu chung. Khoản mồ côi: hoá đơn thử *Thu mo coi
  1710* (12.000 đ, không lặp) trả → xoá kỳ đã trả → ở Sổ vuốt → hộp "Hoá đơn của khoản này đã xoá" → Xóa → tổng số dư về
  đúng −3.256.000 đ như trước lúc thử (dữ liệu thử đã dọn; hoá đơn thử xoá mềm chờ đẩy khi backend chạy). Khoản của hoá
  đơn còn (*Kiem t…* 19/09) vuốt → thông báo khoá. Chi tiết ngân sách Ăn uống: giao dịch thường có Sửa · Xoá, hộp chỉ câu
  chung.
- **Còn để** (báo người dùng): ✅ ~~xoá khoản kiểu cũ ở Sổ xong, kỳ vẫn `Payed`; bấm Hoàn tác lại vẫn hiện câu bảo xoá
  ở Sổ~~ — **gỡ cùng ngày** (khối ↩️ bên trên: Hoàn tác hỏi đưa kỳ về chưa trả không hoàn tiền).
  `khoaNhomCua` (B2) vẫn chỉ loại theo `billId` (spec mục 4). `app_database.g.dart` còn docstring cũ của cột `billId`
  (không chạy `build_runner` lượt này) — lần sinh kế ra một khối diff chỉ là chú thích.

### 🗑️ Màn xác nhận xoá hoá đơn; "Nhắc trước" là mặc định cho hoá đơn mới (2026-10-17, người dùng chốt)

Người dùng chọn bốn việc từ danh sách bàn giao: **1** màn xác nhận xoá hoá đơn, **4b** hàng "Nhắc trước", **4** đơn CAN-LAM
về tài liệu thông báo, **4c** spec `transactionOwnerOf` đọc `billId`. Hai việc mã làm inline, TDD; mỗi ca canh chính thử
bằng bản sai có chủ ý.

- **Việc 1** (`9f9125e4`, mục 6.10 `BILL_DOCUMENTATION.md`): ba lối xoá (thẻ danh sách, trang Chi tiết, form Sửa) qua
  **`xacNhanXoaHoaDon`** → route `/bills/:id/delete` (Stitch `124611f0…`), thay ba `AlertDialog`. Trang chỉ hỏi
  (`pop(true/false)`); chỗ gọi gửi `DeleteBillEvent`. `bill_delete_page.dart` viết lại bằng dữ liệu thật (mockup cũ rút
  khỏi danh sách chờ quét 11). Câu phụ theo trạng thái kỳ (người dùng chốt) vì xoá chỉ gỡ **một** hàng: còn phải trả —
  câu Stitch + "không tạo kỳ kế tiếp" nếu lặp; đã trả — "hãy Hoàn tác trước khi xoá"; bỏ qua — chỉ gỡ khỏi danh sách.
  Bẫy có sẵn lúc ấy: xoá kỳ đã trả thì khoản chi ở lại sổ và bị khoá (owner theo tiền tố) mà nút Hoàn tác mất —
  ✅ gỡ ở việc 4c (khối 🔓 bên trên).
- **Việc 4b** (`96ae06fb`): người dùng chọn *mặc định cho hoá đơn mới* (không gỡ hàng). Một hằng `kMucNhacTruoc`
  (1 · 3 · 5 · 7) cho chip form Thêm, danh sách form Sửa, hàng Cài đặt; form Thêm chọn sẵn chip qua `SoNgayNhacNguon` +
  `mucNhacChonSan` (ngoài bốn mức → 3; lựa chọn tay không bị đè); câu phụ hàng Cài đặt nói cả hai nghĩa; tool AI
  `danh_sach_hoa_don` đọc cùng ngưỡng (`CongCuHoaDon(soNgayNhac:)`, DI truyền một chỗ).
- **Nghiệm thu máy ảo** `FlowMoney_16G` (`-gpu host`, 411 dp, tài khoản 10): màn xác nhận từ thẻ danh sách (kỳ đang mở
  của hoá đơn lặp — câu "không tạo kỳ kế tiếp"), từ tab Lịch sử (kỳ đã trả — câu "Hoàn tác trước khi xoá"), từ trang Chi
  tiết (Hủy bỏ quay về Chi tiết); Cài đặt: bốn mức, câu phụ ba dòng không tràn; đặt 7 → form Thêm chọn sẵn chip **7
  ngày**; tạo hoá đơn thử *Thu xoa 1710* rồi xoá qua *Xác nhận Xóa* → biến khỏi danh sách, **một** toast. Dọn: hoá đơn
  thử **xoá mềm** qua giao diện (chờ đẩy khi backend chạy), tuỳ chọn trả về **3**.
- **Số đo**: `flutter test` **7.178 pass / 10 skip** (trước 7.146; +32 ca, ba tệp test mới — `_test.dart` 632);
  `flutter analyze` 20 (mức nền). Schema v31 không đổi.
- **Còn để** (ngoài phạm vi, báo người dùng): ở 320 dp hai hàng ngưỡng tiền của Cài đặt thông báo (`HangNguongSoDu`,
  `HangNguongChiLon`) tràn 12 / 28 px dưới font Ahem của `flutter test` — có từ trước, chưa đo trên máy hẹp thật.

### 🔗 Gỡ vòng cụm {analytics, bill, category, transaction} ở tầng domain — quét 29 `conCho` rỗng (2026-10-16, người dùng chốt)

Người dùng chốt: chiều chuẩn **`analytics → bill → transaction → category`**; cả ba lát một đợt; lát 3 **tách theo dữ
liệu hàm đọc** (không dời nguyên bốn tệp — `category/data/models/category_suggestion.dart` đọc hằng `kNguonGoiY*` nên dời
nguyên tệp sinh vòng ẩn qua `data/models` mà quét 29 không thấy). Spec `docs/superpowers/specs/2026-10-16-go-vong-mang-domain-design.md`.
Không màn hình, số liệu, hành vi nào đổi.

- **Lát 1** (`a74ea68d`): `khoan_vao_thong_ke.dart` → `transaction/domain/`; `LuaChonLoc` → `transaction/data/models/`.
  Rút 5 cạnh.
- **Lát 2** (`3e1d9e0d`): hằng `kGhiChuTraHoaDon` → `transaction/domain/transaction_owner.dart` (`bill_note.dart` giữ hàm
  `ghiChuTraHoaDon`); `khoan_lap.dart` → `bill/domain/`. Rút 3 cạnh.
- **Lát 3** (`f702a884`): `laGhiChuMay` → `khoan_vao_thong_ke.dart`; `mauHocTu` + `mauSoTienTu` → tệp mới
  `transaction/domain/mau_hoc_danh_muc.dart`; `gan_hang_loat.dart` → `transaction/domain/` trừ `hopLeTheoChieu` →
  `category/domain/category_classify.dart`; `kDungSaiTien` → `core/utils/dung_sai_tien.dart`. Rút 2 cạnh — `conCho` rỗng.
- Bằng chứng mỗi lát: quét 29 đỏ đúng các dòng *"đã gỡ — rút"* (5 · 3 · 2) trước khi sửa danh sách. Mốc
  `flutter test` **7.146 pass / 10 skip** không đổi qua ba lát; `flutter analyze` 20.
- Đo sau đợt: 14 mảng, 180 tệp domain, 26 cạnh mảng (trước: 14 · 179 · 32). Số tệp `.dart` (`git ls-files`, 2026-10-16):
  `lib/` 618 · `features/` 508 · `core` 96 · analytics 61 · transaction 76 · bill 39 · category 22 · tệp `*_test.dart` 629.
- Còn để lúc ấy: chú thích của `kGhiChuTraHoaDon` (dời nguyên văn) nói `TransactionEntity` không mang `billId` — ✅ sửa
  ở việc 4c (2026-10-17, khối 🔓).

### 🔕 Hoá đơn tắt nhắc là tắt THẬT; nhãn "Sắp đến hạn" theo tuỳ chọn "Nhắc trước" (2026-10-16, người dùng chốt)

Lượt soát toàn đợt 🧹 phát hiện `bill.timeNotification` NULL bị **ba nơi hiểu ba cách**: form Thêm hoá đơn ghi NULL khi
tắt công tắc "Nhắc trước hạn" và màn Chi tiết / bảng Thanh toán hiện "Không nhắc"; bộ luật thông báo và bộ đặt lịch hệ
điều hành lấp NULL bằng tuỳ chọn "Nhắc trước" chung (**tắt mà vẫn bị nhắc** — cả thông báo trong app lẫn lịch màn hình
khoá); nhãn "Sắp đến hạn" dùng mốc 3 cố định. Người dùng chọn "Sửa luôn" rồi "tắt là tắt thật".

⚠️ **Chờ backend — đơn CAN-LAM 45** (lượt soát Opus bắt): `/sync/push` ép NULL thành `'3'` khi tạo (`|| '3'`) và giữ số cũ
khi cập nhật (`?? existing`), pull trả về và client ghi đè — **tắt nhắc chỉ sống tới vòng đồng bộ đầu tiên**. Đo PostgreSQL
dev (chỉ đọc): 37 hoá đơn sống, **0** mang NULL — hệ quả của phép ép. Nghiệm thu máy ảo bên dưới chạy khi backend dev tắt
nên không đi qua vòng ấy. Client không đổi thêm; backend sửa là tính năng tự đúng.

- `d657b065` — `soNgayNhacRieng(bill)` (`bill/domain/bill_nhac_truoc.dart`; NULL / chuỗi không đọc được → `null` = tắt).
  Bộ luật bỏ hoá đơn tắt nhắc **sau** nhánh quá hạn (quá hạn vẫn báo); bộ đặt lịch bỏ nó **trước** `khongHuy.add` (lịch
  cũ bị huỷ ở `resync` kế). `NotificationRuleInput.defaultBillLeadDays` gỡ (không còn người đọc).
  `billDisplayStatusOf(…, {macDinh})`. Bốn ca ghim cách cũ lật (rules ×2, scheduler, scanner) + ca "tắt nhắc vẫn báo
  quá hạn", "tắt nhắc thì lịch cũ bị huỷ", `bill_nhac_truoc_test`.
- `d956bd9a` — cổng `bill/data/so_ngay_nhac_nguon.dart` (DI nối `NotificationPrefsStore`; `bill/` không import
  `notification/`); trang danh sách, trang chi tiết, bảng Thanh toán truyền tuỳ chọn vào nhãn. Mỗi ca đỏ trước khi nối.
- Commit tài liệu cùng đợt: mục 7b / 7c `BILL_DOCUMENTATION.md` (kèm sửa câu cũ *"cột không nằm trong payload đẩy"* —
  sai, payload 21 trường có `time_notification`), `NOTIFICATION_FEATURE.md`, câu phụ hàng "Nhắc trước" ở Cài đặt thông
  báo (`hang_nguong.dart`: câu cũ hứa nhắc cho hoá đơn không tự đặt số ngày).
- **Người dùng chốt thêm:** hoá đơn bật **tự trả** mà tắt nhắc cũng **không** nhận lời báo trước "Hoá đơn sắp được tự trả"
  (`reminder_scheduler.dart`) — tắt là tắt hết; thông báo "đã tự trả" sau khi trả vẫn có.
- **Còn để (lúc ấy):** tuỳ chọn "Nhắc trước" chỉ là ngưỡng nhãn của hoá đơn tắt nhắc; tool AI `danh_sach_hoa_don`
  dùng mốc 3. ✅ Cả hai làm 2026-10-17 — người dùng chọn *mặc định cho hoá đơn mới* (khối 🗑️ ngay đầu mục 14).

### 🧹 Nợ kiến trúc nhỏ — gỡ vòng `bill` ↔ `notification` ở tầng domain, quét 29, bịt lỗ quét 25 / 27 / 28 (2026-10-16, người dùng chốt)

Người dùng chốt năm việc, thi công bằng agent con; không màn hình, số liệu, hành vi app nào đổi. Sáu commit mã / test (cộng hai commit tài liệu và một commit sửa chữ cuối) trên nhánh
`TranQuangDat` từ `e01bd561`:

- **Gỡ vòng ở tầng domain** (`16f0997e`): `billLeadDays` + `mocNhacMacDinh` dời từ `notification/domain/notification_rules.dart`
  về `bill/domain/bill_nhac_truoc.dart` — luật thuần nằm ở mảng của dữ liệu nó đọc. `bill_status.dart` thôi import
  `notification_rules.dart`; `reminder_scheduler.dart` và bộ luật import từ tệp mới. ⚠️ Cạnh
  `bill/application/bill_payment_conflict_resolver.dart → notification_rules.dart` (`NotificationKind.billPaidOnOtherDevice`)
  **còn và cố ý**: bộ điều phối phát thông báo, không phải luật thuần.
- **Bộ đọc chỉ thị chung** (`4ddb182e`, `6d167603`): `test/helpers/chi_thi_dart.dart` (`duongChiThi`, `dichTrongLib`;
  13 ca ở `chi_thi_dart_test.dart`, test helper không đếm vào dãy quét). Quét 25 (luật 5, 5b, 7), quét 28 và quét 27 (luật 2,
  4) đọc chỉ thị qua nó: thấy `part` (không `part of`), từng vế `if (…)` của import có điều kiện, chỉ thị xuống dòng, và
  `export` (quét 27 trước chỉ đọc dòng `import `). Ba giới hạn đã biết ghi ở docstring helper (dòng dạng chỉ thị trong chuỗi
  `'''`; chú thích chen giữa các vế điều kiện; dòng chỉ thị trong chú thích khối `/* … */`) — hiện 0 trường hợp trong `lib/`.
- **Quét 27 luật 1** (`bf3bb08d`): `mauKieu` bắt thêm `is X ?` và `X(` (hai dạng tách bạch: mẫu `case X(…)` của Dart 3, và dựng hàng `X(…)` trực tiếp). Đo: 0 chỗ trúng
  mới trong phạm vi quét.
- **Quét 29** (`45113fd0`) `core/ui/domain_khong_vong_mang_test.dart`: đồ thị cấp mảng (nguồn chỉ `features/*/domain/`, đích
  mọi tầng của mảng khác); mọi cạnh có hai đầu cùng một thành phần liên thông mạnh > 1 phải ở danh sách chờ `conCho`
  **mười cạnh**, chỉ được giảm (cạnh trong danh sách mà hết nằm trên vòng → đỏ "rút"). Đo 2026-10-16: 14 mảng, 179 tệp domain,
  32 cạnh; cụm duy nhất {analytics, bill, category, transaction} = bốn cặp hai chiều (`analytics|category`,
  `analytics|transaction`, `bill|transaction`, `category|transaction`) + hai cạnh một chiều (`analytics->bill`,
  `category->bill`). Luật trên **cạnh** (không trên cặp) vì thiết kế "cặp + cụm" mù ca cuối — vòng dài kéo thêm mảng vào cụm.
- **Hai ca `moc_tu_tra_nen_test` / `moc_trich_nen_test`** (`949b5e62`): *mốc sớm nhất thắng* chạy cả hai thứ tự — thứ tự gốc
  bắt bản sai "phần tử đầu thắng", thứ tự đảo bắt "phần tử cuối thắng"; mỗi bản sai chỉ một `expect` bắt được, cần cả hai.
- **Số đo** (2026-10-16, sau `949b5e62`): `flutter test` **7.133 / 10 skip / 0 fail** (trước 7.118; +13 helper +2 quét 29),
  `flutter analyze` **20** (mức nền không đổi, `MUC_NEN` không đổi). Test quét: **33** tệp (30 mang số 1–29, hai tệp số 14, 3
  không số); số kế tiếp **30**.
- **Bản sai đã chạy** (cấy vào `lib/` rồi hoàn tác): (a) `bill_note.dart` + import có điều kiện xuống dòng — quét 28 cũ XANH, mới
  đỏ; (b) `uu_tien_hop_le.dart` + `export 'package:drift/drift.dart';` — quét 27 luật 2 cũ xanh, mới đỏ; (c) `so_du_vi_service.dart`
  + `part '../application/x.dart';` — quét 25 luật 7 cũ xanh, mới đỏ; quét 29: xoá `'bill->transaction'` khỏi `conCho` · thêm
  `'goal->wallet'` · cấy `import notification_rules.dart` lại vào `bill_status.dart` (cụm phình thêm ai_edge, notification) ·
  cấy `category_classify.dart` vào `budget/domain/budget_health.dart` (budget kéo vào cụm) — cả bốn đỏ đúng chỗ.
- **Nợ còn giữ có tên:** bốn cặp hai chiều của cụm {analytics, bill, category, transaction} (mười cạnh chờ của quét 29) —
  người dùng chốt không gỡ đợt này (gỡ 2026-10-16, khối 🔗). Cạnh `application/` → `notification` còn, cố ý.

### 🗳️ Bốn quyết định chờ người dùng — chốt và thi công (2026-10-16 tối)

Người dùng chọn làm *"phần B"* trong danh sách việc không chờ backend (những việc chỉ cần họ quyết), rồi chốt cả bốn qua
câu hỏi chọn được:

- **Hàng năm nút nhanh Trang chủ → theo Stitch `c8f09f19…`** (`c65092c1`): chỉ *Thêm chi* nền đặc `#1A1A19`, bốn nút
  trắng viền `#D5D5CE` + bóng, biểu tượng `arrow_downward` · `arrow_upward` · `sync_alt` · `qr_code_scanner` · `mic`, nhãn
  cách 6 dp; giữ `Expanded` (kiểu `justify-between` của Stitch tràn ở 320 dp). Các màn Trang chủ khác trên Stitch không
  vẽ hàng nút này — `c8f09f19…` là thiết kế duy nhất.
- **Ô Nhập nhanh lúc nói → theo Stitch `d696e81e…`, trừ một điểm** (`796250ce`): nhãn *"Giọng nói & Gõ"* /
  *"● Đang nghe…"*, đỏ lỗi `#BA1A1A` (viền · nút dừng ■ · chấm ghi), khối hai chip vào trong thẻ; GIỮ hai dòng trạng thái
  hiện lần lượt. Tia sét giữ `#F25F5C` — hai màn Stitch (C2 `8afdfe11…`, C4) mâu thuẫn. Mục 8 `GIONG_NOI_FEATURE.md`.
- **Dự án A / phép thử A2 → hoãn tới khi `litert-torch` #1013 đóng.** Kiểm 2026-10-16: còn mở, bình luận cuối 27/08. Mục
  10.6 `AI_EDGE_FEATURE.md`.
- **B1 học sai → đánh dấu + bỏ qua** (thiết kế duyệt cùng ngày, phương án gỡ: *mở Sửa rồi Lưu*): bảng cục bộ
  `DanhMucAiDoans` (**schema v31**), `KetQuaDocCau.danhMucTuAi` (nhánh AI của `docCauGiaoDich`; `ketQuaTuBienDong` khi
  Gemma chọn danh mục ảnh quét — lệnh tạo C3 không tạo giao dịch nên không có đường thứ ba), cubit đánh dấu ở `daGuiLuu`
  (tạo mới, không tách) và gỡ ở đường sửa, B1 bỏ mẫu mang dấu ở `_hocTuSo` (mô hình + mẫu đề xuất) và `taiDuLieuGan`. Mục 5d
  `CATEGORY_RATIONALE.md`. Ca canh học chạy hai chiều trên cùng sổ; bốn bản sai có chủ ý đều bị bắt. Hai ca canh có sẵn
  phải sửa theo: số schema ở `bill_schema_v21_test` / `schema_v24` / `v29` / `v30`, danh sách DAO cấm của quét 22.
- `flutter test` **7.118 / 10 skip / 0 fail** (+22 ca), `flutter analyze` **20**. ✅ **Nghiệm thu máy ảo** (`FlowMoney_16G`, `-gpu host`, APK debug cài 15:18 dựng từ
  `af4963d7`): hàng năm nút đúng Stitch; ô Nhập nhanh chờ có nhãn *"Giọng nói & Gõ"*; bấm micro → nhãn *"● Đang nghe…"*,
  viền đỏ, nút ■ đỏ, Điền khoá — đúng Stitch; 0 điểm ảnh vàng thuần trên ba ảnh. CSDL máy ảo di trú lên `user_version 31`,
  dữ liệu nguyên (tài khoản 10: 138 giao dịch, 7 ví, 30 hoá đơn). Khung hình đầu sau lần mở đầu có di trú hiện 0 đ trước khi
  dữ liệu nạp xong (vài giây sau đủ). Chưa đo: hai chip trong thẻ (cần câu nói thật lệch số), máy thật 320 dp — để lượt C4
  trên OnePlus.

### 🧾 Trang Hoá đơn — tab "Cần thanh toán" đếm theo kỳ này, kỳ các tháng sau dưới tiêu đề nhóm (2026-10-16, người dùng chốt)

- **Lệch cũ:** thẻ tổng (`summarizeBills`) đếm hoá đơn chưa trả có hạn trước đầu tháng sau (kể cả nợ quá hạn), còn tab
  (`splitBills`) đếm **mọi** kỳ chưa đóng. `payBill` sinh ngay kỳ tháng sau mỗi lần trả một hoá đơn lặp, nên lệch là
  ca **thường**: máy ảo `FlowMoney_16G` có sẵn một hoá đơn hạn 04/12, tức với luật cũ tab ghi (5) khi thẻ ghi 4.
- **Chốt** (người dùng chọn trong ba phương án, có xem bản vẽ ASCII): tab đếm **kỳ này**. Kỳ chưa trả có hạn từ đầu
  tháng sau vẫn hiện trong tab, dưới tiêu đề **"CÁC THÁNG SAU (n)"**, không vào số. Tháng này hết nợ mà còn nhóm ấy
  thì hiện *"Không còn hoá đơn nào phải trả trong tháng này."*. Phương án *"thẻ đếm mọi hoá đơn"* bị loại vì ngược
  quyết định cũ (thẻ từng hiện 183.000 đ khi tháng ấy chỉ nợ 60.000 đ).
- **Mã:** `thuocKyNay(bill, now)` ở `bill/domain/bill_status.dart` là định nghĩa duy nhất của "kỳ này", dùng chung
  cho `summarizeBills` và `splitBills(bills, now)`. `BillSections` có thêm `chuaDongCacThangSau`.
  `bill_page.dart` dựng thêm tiêu đề nhóm (key `bill-nhom-cac-thang-sau`) và dòng *"trong tháng này"*
  (key `bill-thang-nay-trong`). Lượt sau cùng ngày: khối Nhận xét (`ai_edge/domain/goi_so_hoa_don.dart`) và tool
  `danh_sach_hoa_don` (`hang_hoa_don.dart`, tập `ky_nay`) thôi chép tay phép chặn cuối tháng, gọi `thuocKyNay`
  (refactor không đổi hành vi — 1.845 ca `ai_edge` + `bill` xanh trước và sau).
- **Test:** +11 ca (7 domain, gồm ca bất biến *số trên tab = số trên thẻ* trên bốn mốc; 4 widget, gồm 360 dp). Bảy
  bản sai có chủ ý làm đỏ **10/11** ca mới: luật cũ của `splitBills`, biên đóng, biên 00:00 ngày cuối tháng, so cùng
  tháng (bỏ nợ cũ), chia kỳ trước khi xét đã trả, số tab cộng cả các tháng sau, luôn dựng nhóm. Ca *không tràn ở
  360 dp* chưa thử với bản sai nào; nó chỉ đòi dựng được nhóm thật (*"CÁC THÁNG SAU (12)"*). `flutter test` **7.096 / 10 skip / 0 fail**, `flutter analyze` **20**.
- **Nghiệm thu máy ảo** (`FlowMoney_16G`, `-gpu host`, APK debug 13:36): thẻ *"4 hóa đơn chưa thanh toán"* =
  tab *(4)*. Nhóm *"CÁC THÁNG SAU"* hiện dưới kỳ quá hạn cuối, đếm đúng sau khi thêm rồi xoá mềm một hoá đơn thử hạn
  16/11 (2 → 1). Ở 360 dp (`wm density 480`) có 0 điểm ảnh vàng thuần; mật độ đã trả về 420.
- **Stitch:** lệnh `edit_screens` lên màn `e8b460b4…` trả **timeout** và không đổi màn ấy. Người dùng tự tạo màn mới
  **`f4ed09da…` "Hoá đơn - Có mục Các tháng sau"** (đo `list_screens`: 128 → 129 màn, chỉ thêm màn này). Đối chiếu
  HTML: tiêu đề `text-[12px] font-semibold tracking-[0.05em] uppercase text-[#454743] mt-6 mb-2` — bản Flutter khớp cỡ,
  độ đậm, giãn chữ và khoảng cách (đệm đáy thẻ 16 + đệm trên 8 = 24; dưới 8), **lệch màu**: đã dùng
  `AppColors.textSecondary` `#767872` → đổi sang `Color(0xFF454743)` cục bộ (cùng khuôn `the_cho_xoa_trang_chu.dart`;
  `AppColors.onSurfaceVariant` là bí danh của `#767872`), ca widget canh màu.

### 🔀 Gộp `main` @ `d72ccd45` (2026-10-16, commit gộp `e49100ed`) — Payment premium: đối soát chuyển thừa / thiếu, hoàn tiền có minh chứng, mã nhận diện 6 ký tự, hạn đơn 10 phút; client đặt đơn 44, mở G94

- **Không xung đột** (`git merge-tree` sạch, không tệp nào cả hai bên cùng đổi). 8 commit `main` (PR #138, NPBao), chỉ
  chạm `src/Backend`, `src/Admin-web`, `docs/Payment/`. Cây `src/Client-app` **không đổi hash** (`2b3b5ecb…` trước và
  sau) → không chạy lại `flutter test` (mốc vẫn 7.085 / 10 skip). `CAN-LAM/` không đổi (backend chưa trả lời đơn 41, 42,
  43). `git check-ignore --no-index` trên `src/Client-app/test/x_test.dart` **không khớp**. Client không `npm install`,
  không `prisma generate`, không áp migration.
- ⚠️ **Backend dev KHÔNG khởi động được ngay sau gộp:** `api/admin.routes.js` require `middleware/upload.middleware.js`
  → `multer`, mà `node_modules` dev chưa có. `npm install` sẽ tự `prisma generate` (bẫy *Ghi chú vận hành*). Lúc ấy
  `schema.prisma` mang 9 cột mới của `payment_order` mà CSDL dev **chưa có**: đo 2026-10-16 bảng có 12 cột, 0 cột mới,
  `status varchar(20)`; `Server_update_at` vẫn đủ 6 bảng. Mọi truy vấn `payment_order` sẽ vỡ `P2022`. Chạy lại backend
  dev cần **ba việc, mỗi việc một phép đích danh** (quy tắc 1): `npm install`; áp
  `database/20_add_payment_reconciliation_and_refund_fields.sql` + `24_add_is_template_to_payment_order.sql`; khởi động.
- **Thứ chạm client** (đọc mã ở `d72ccd45`): ba trạng thái đơn mới `WAITING_CONFIRMATION` · `REFUND_PENDING` ·
  `REFUNDED`, `POST /api/payment/confirm-upgrade` `{ orderCode, accept }`, ba sự kiện tới phòng tài khoản
  (`payment.overpaid_confirmation`, `payment.underpaid_warning`, `payment.refunded`). Hạn đơn 30 → **10 phút**.
  `order-status` trả thêm `amountReceived`, `recognitionCode`, `transferContent`. `create-order` thêm `recognitionCode`,
  `transferContent` (`description` = nội dung chuyển khoản). Endpoint cũ giữ hình dạng. Client đọc ba trạng thái mới là
  `pending` → **G94** (`CLIENT_APP_KNOWN_GAPS.md`): người chuyển thừa / thiếu thấy *"Đơn đã hết hạn"*, không có lối gọi
  `confirm-upgrade`, lịch sử ghi đơn đã hoàn tiền là *"Chờ thanh toán"*, năm chỗ chữ *30 phút* nay sai. Người dùng
  chốt: làm **cùng lượt G89**, sau khi backend đóng đơn 43.
- **Đơn 44** `CAN-LAM/LICH-SU/SOAT_SAU_GOP_D72CCD45.md`:
  - **A (cao):** tệp thanh toán số 20 và 24 **trùng số** với `20_add_server_update_at_sync_tables.sql` /
    `24_add_actor_role_to_aiops_incident.sql`; `apply_migration_20.js` bị viết đè sang tệp thanh toán, nên migration
    đồng bộ `Server_update_at` không còn script áp (`git grep`: 0 chỗ nhắc).
  - **B (vừa):** webhook chỉ chặn xử lý lại khi `PAID` → `REFUNDED` lùi về `REFUND_PENDING`, `amount_received` bị ghi đè.
  - **C (vừa):** `/([A-Z0-9]{6})/` bắt `CSCYDE` (tiền tố PayOS) thay mã nhận diện (chạy thử `node -e`).
  - **D (vừa):** `schema.prisma` `status VarChar(25)` mà không SQL nào nới (`WAITING_CONFIRMATION` đúng 20 ký tự).
  - **E (thấp):** `confirm-upgrade` thiếu `accept` thì mặc định kích hoạt.
  - **F (thấp):** hợp đồng mới chưa vào `Event-Notification-to-ClientApp.md`.
  
  **Đơn 43 B vẫn mở:** `findOrCreateOrderByCode` giống hệt từng dòng; đơn tự tạo lấy `amount` từ webhook nên luôn đi
  nhánh PAID, hậu quả không đổi.
- Nhánh **đã push** cùng lượt này (người dùng chọn 2026-10-16): `fce511a1..22b09b8e`, rồi `51df7ff7` (commit ghi lựa
  chọn G94) — đo `git rev-parse` remote = HEAD cả hai lần.

### 🧱 G88 gạch 4 + quét 28 — G88 ĐÓNG (2026-10-16, chín commit mã `48bba881` → `4b7740a3` (đếm bằng `git rev-list --count`) + commit test sau review toàn nhánh `36180d62`, đã push 2026-10-16 cùng lượt gộp `d72ccd45`; nghiệm thu máy ảo ✅ đạt 2026-10-16)

Spec `docs/superpowers/specs/2026-10-15-g88-gach-4-va-quet-28-design.md` (khối ✅ đầu tệp); kế hoạch 9 task `plans/2026-10-15-g88-gach-4-va-quet-28.md` (gitignore). Thi công bằng agent con mỗi task (Fable preflight · Sonnet thực thi · Opus soát). Đợt cuối của G88: 18 dòng / 7 tệp hạ tầng `core` → `features/` còn **8** dòng / 4 tệp, cả tám trỏ vào **năm tệp domain thuần** hợp thức hoá bằng danh sách cố định.

- **Commit:** T1 `48bba881` quét 28 (`core/ui/domain_khong_import_tang_tren_test.dart`) · T2 `592cc0f4` `pickHomeBudget` → `budget/domain/pick_home_budget.dart` · T3 `ee05046e` `DongDanhMuc` / `ThongKeKy` / `DongChiBatThuong` → `analytics/data/models/thong_ke_ky.dart`, `LuaChonLoc` → `analytics/data/models/lua_chon_loc.dart` · T4 `62392229` `KhoAnhQuet` → `features/transaction/data/datasources/kho_anh_quet.dart` · T5 `8368815f` `noiBoNgheKetQuaDay` về cuối `core/di/injection_container.dart` (tệp `core/sync/noi_bo_nghe_ket_qua_day.dart` xoá) · T6 `9e9df270` hai cổng `CongSoDuVi` · `CongViBiGiu` / `BanGhiGiuKhoiDay` ở `core/sync/`, bản thật `SoDuViService implements CongSoDuVi` · `ViBiGiuDongBo` (`features/wallet/data/vi_bi_giu_dong_bo.dart`), `SyncEngine` nhận hai cổng **bắt buộc**, helper test `taoSyncEngineThu` (`test/helpers/sync_engine_thu.dart`) · T7 `9f0c4960` + `e56d22ef` lịch nền tách theo mảng: `mocTuTraNen` (`bill/domain`), `mocTrichNen` (`goal/domain`), `gopLichNen` (`core/nen/lich_nen.dart`, thay `lichNenKeTiep`), DI chọn phần theo quyền gói · T8 `4b7740a3` quét 25 luật 5 từ ratchet `conChoCoreImport` → danh sách cố định `domainThuanChoCore` (`wallet_status` · `wallet_type` · `bill_pay_status` · `bill_recurrence` · `uu_tien_hop_le`) + luật 5b canh chúng thuần.
- **Test quét:** quét 25 nay **tám** luật; **quét 28** mới (hai luật: `features/*/domain/` không import `presentation/`; đường `data/` phải là `data/models/`; `conCho` rỗng); số quét kế tiếp **29**.
- **Đo bằng máy 2026-10-16 (HEAD `4b7740a3`):** `lib/core` import `features/` **178** = điểm ghép **170** (DI 111 · router 54 · `chay_nen` 4 · `phien_dieu_phoi_that` 1) + hạ tầng **8** (`sync_engine` 4 · `sync_payload_normalizer` 2 · `wallet_dao` 1 · `other_daos` 1); trước đợt 184 = 166 + 18. Domain → `presentation/` / `data/` ngoài `data/models/` **0**; 178 tệp domain. `flutter test` 7.075 → **7.085** pass / **10** skip (đo ở `36180d62` — lượt sửa sau review toàn nhánh thêm 3 ca; tại `4b7740a3` là 7.082), `flutter analyze` **20**.
- ✅ **Nghiệm thu máy ảo** (APK `006ea8b0…`, `lastUpdateTime` 2026-10-16 01:06:11; 15 ảnh trước/sau, cắt 100 px thanh trạng thái): 3 cặp giống hệt (01 · 08 · 10), phần còn lại lệch giải thích được — ngày 15 → 16/10 (số ngày còn lại, nhịp chi, ngày hoá đơn, danh sách cam kết 30 ngày), toast đồng bộ khi backend tắt (09), cuộn lệch vài px, con trỏ nhấp nháy (11); vàng `#FFFF00` **0** ở 15 ảnh; `E/flutter` **0**; `SyncEngine` khởi động (17 dòng); app không chết lúc mở. ⚠️ **Lỗ:** đẩy / kéo thật với máy chủ (backend tắt — phủ bằng bộ test đồng bộ engine thật); lượt nền WorkManager thật; điều kiện quyền gói của lịch nền ở DI chỉ canh bằng ca đọc nguồn; Trợ lý AI trên máy ảo rơi về *"Chưa có mô hình"* (gói số `hang_tong_quan` phủ bằng test). Bước neo số dư của engine (cổng `datNeoNhieuVi`) có thêm ca đòi kết quả từ `36180d62` (`sync_pull_so_du_vi_test` — bắt cả bản "vá neo sau khi ghi" và ví chỉ chạm qua giao dịch kéo về; cổng làm rỗng thì ca *"pull KHÔNG ghi đè số dư"* vốn đã đỏ).
- **Nợ còn giữ có tên, không thuộc G88 (cập nhật 2026-10-16):** vòng `bill/domain/bill_status.dart` ↔ `notification/domain/notification_rules.dart` và regex quét 27 còn hở **đã trả** — xem khối 🧹 đầu mục này (mục 14); bốn cặp hai chiều của cụm {analytics, bill, category, transaction} đã gỡ cùng ngày 2026-10-16 — xem khối 🔗 đầu mục 14, `conCho` của quét 29 rỗng. Các khối bên dưới là lịch sử có ngày — `lichNenKeTiep`, `core/sync/noi_bo_nghe_ket_qua_day`, `conChoCoreImport` trong chúng là đường / tên **tại thời điểm ấy**.

### 🧱 Entity Thông báo + gạch 5 + gạch 6 — G88 gạch 3 đợt 4/4 ĐÓNG (2026-10-15, bảy commit mã `73429f46` → `08effea7`, đã push tới `fce511a1`; nghiệm thu máy ảo ✅ đạt 2026-10-15)

Spec `docs/superpowers/specs/2026-10-15-entity-thong-bao-application-design.md` (khối ✅ *"Số đo sau thi công"* và *"Nghiệm thu máy ảo"* đầu tệp); kế hoạch 8 task `plans/2026-10-15-entity-thong-bao-application.md` (gitignore). Thi công bằng agent con mỗi task (Fable preflight · Sonnet thực thi · Opus soát), mọi task qua soát không lỗi Quan trọng. Một đợt xong **ba gạch** của G88: gạch 3 (Entity Thông báo — đợt cuối), gạch 5 (`core/notification` dời hết) và gạch 6 (`data/services/` → `application/`).

- **Commit:** T1 `73429f46` quét 27 (luật 4: interface repository không import Drift; `conChoKieu` bắt `AppNotificationEvent`) · T2 `362ae94a` `NotificationEntity` (`notification/data/models/notification_entity.dart`, 92 dòng, 14 trường — bỏ cột chết `osScheduledId`) + `companionTu` · T3 `2cb1c00f` `ThongBaoRepository` + `ThongBaoRepositoryImpl` (`data/repositories/`) thay `ThongBaoNguon`, hai trang nhận Entity, `chenLai(Entity)` thay `insertIfAbsent(Companion)` · T4 `5e19895d` ba hàm `hang*` và `deXuatThongBao` nhận Entity, record `SuKienNhatKy` (`domain/hoc_gio_thong_bao.dart`) thay hàng sự kiện · T5 `28d0a2f3` chiều import đúng trước khi có `application/`: `GoalAutoDepositEvent` / `BillAutoPayEvent` về `goal/domain/goal_auto_deposit.dart` · `bill/domain/bill_auto_pay.dart` (**theo spec 7.1 — runner không `export` lại**), `budget_health` → `budget/domain/`, `category_suggestion_engine` → `category/domain/`, `so_du_vi_service` → `wallet/data/` · T6 `d95674ef` gạch 5: 34 tệp `core/notification` dời bằng `git mv` (31 về `features/notification/{domain, data, data/datasources, application}`, 3 về `core/nen` · `core/ocr` · `core/utils`), 39 test soi gương · T7 `08effea7` gạch 6: `data/services/` → `application/` ở ví · danh mục · hoá đơn · mục tiêu (9 tệp + 3 test), quét 25 luật 7.
- **Cây sau đợt:** `core/notification` **không còn**; `lib/core` **15** chủ đề; `features/notification` **48** tệp (domain 11 · data 17 · application 8 · presentation 12); `features/<x>/application/` có ở **năm** mảng — **17** tệp (thông báo 8 · ví 4 · danh mục 2 · hoá đơn 2 · mục tiêu 1); `tha_vi_bi_giu` ở `wallet/data/` (datasource gọi — luật 7, phán quyết preflight C2). Bảng thông báo vẫn **cục bộ** (quy tắc 9) — Entity chỉ là kiểu của repository, không đụng `SyncEntityType`.
- **Test quét:** quét 27 **bốn** luật, `conChoKieu` **rỗng** (ba danh sách chờ đều rỗng); quét 25 **bảy** luật (luật 7: `data/` và `domain/` không import `application/`; `tangMang` có `application`; `diemGhep` có `phien_dieu_phoi_that.dart`). Ratchet `conChoCoreImport` đo **43 → 47 (T4, Luật tăng) → 45 (T5) → 18 (T6)**, 7 mục; TOTAL `lib/core` import `features/` **184** = điểm ghép **166** (DI 107 · router 54 · `chay_nen` 4 · `phien_dieu_phoi_that` 1) + hạ tầng **18** — nợ gạch 4.
- Đo bằng máy 2026-10-15 (HEAD `08effea7`): `find lib/features -path "*/data/services/*"` **0**; `ThongBaoNguon` **0** dòng mã (ba dòng chú thích *"trước là …"*); tệp `data/` · `domain/` import `application/` **0**; 11 tệp `*_repository.dart` không import Drift; Entity **7/14** mảng. `flutter test` 7.069 → **7.075** pass / **10** skip, `flutter analyze` **20** (`MUC_NEN` không đổi).
- ✅ **Nghiệm thu máy ảo `FlowMoney_16G`:** APK trước `d3b7b908…`, sau `adedaef848dfc4a321b663945e948abe023a0607` (`lastUpdateTime` 15:51:49 → 19:45:37); 18 ảnh, cắt 100 px thanh trạng thái: **11/18 cặp cùng SHA-1 (0 px)**, 7 cặp lệch đều giải thích được (số chuông 26 → 25 vì ảnh trước chụp trước một lần gỡ mềm; giờ tương đối thẻ đầu *"4 → 8 giờ trước"*; toast ở khung mờ khác; form Thêm giao dịch cuộn lệch do toạ độ chạm khác); vàng thuần `#FFFF00` 0; logcat 0 `E/flutter`. ⚠️ **Lỗ** (máy ảo không có dữ liệu): *Hoàn tác* xoá cứng hàng D1 (`chenLai`) · nhập biến động / biên lai / phiên ngân hàng · chạy nền — phủ bằng `thong_bao_repository_test` (4 ca) + `notification_entity_companion_test` (2) · `nhap_bien_dong_test` (32) · `nhap_bien_lai_test` (25) · `nhap_phien_ngan_hang_test` (16) · `notification_scanner_lich_nen_test` (3).
- ⚠️ **Tham chiếu cũ biết và để nguyên:** chú thích Kotlin `MainActivity.kt:42` · `:48` và `PhienNganHang.kt:43` còn nêu `lib/core/notification/…` (các `*_noi_day_test` chỉ so hằng, không hỏng im lặng). Các khối 🧱 / 🧩 / 🗂️ bên dưới là lịch sử có ngày — đường dẫn `core/notification/…` và `data/services/…` trong chúng là đường **tại thời điểm ấy**.
- Đợt kế của G88: **gạch 4** (18 dòng `core` → `features`).

### 🧱 Entity Danh mục — G88 gạch 3, đợt 3/4 ĐÓNG (2026-10-15, 6 commit mã `f443a647` → `811e1ea8`, đã push tới `fce511a1`; nghiệm thu máy ảo ✅ đạt 2026-10-15)

Spec `docs/superpowers/specs/2026-10-15-entity-danh-muc-design.md` (khối ✅ *"Số đo sau thi công"* và *"Nghiệm thu máy ảo"* đầu tệp); kế hoạch 7 task `plans/2026-10-15-entity-danh-muc.md` (gitignore); thi công bằng **agent con mỗi task**, mọi task qua soát (không lỗi Quan trọng). Gộp ba việc: Danh mục + hai nợ Mục tiêu + `ghiPhanHoi`.

- **Commit:** T1 `f443a647` quét 27 mở rộng · T2 `34f54ec9` `CategoryEntity` (13 trường chỉ đọc, `Equatable`) · T3 `2e04954d` đổi kiểu trục Danh mục (87 tệp: 41 `lib` + 46 `test`; `watchAllRows → watchAll`, `getRowById → getById`, `loadBangTraTen` giữ tên) · T4 `3cfaed55` `PhanHoiTaiPhanBo` + `ghiPhanHoi` · T5 `406c20c6` `watchGoalTransactions → Stream<List<TransactionEntity>>` (bỏ 9 phép ép + 2 `?? ''`) · T6 `811e1ea8` `goal_auto_deposit_runner` dời `goal/data/services/`.
- **Test quét 27** nay **ba luật**: luật 1 quét cả `features/*/domain/` theo tên kiểu (ba sàn đếm), luật 2 `domain/` không import `core/database` / `package:drift`, luật 3 `features/*/data` không khai `<dynamic>` trần. `conChoDomain` **rỗng**, `conChoDynamic` **rỗng**, `conChoKieu` chỉ còn `AppNotification` (9 tệp).
- Đo bằng máy 2026-10-15 (HEAD `811e1ea8`): lối chuyển tiếp trả hàng Drift **4 → 0**; Entity **6/14** mảng; ratchet quét 25 **43 giữ**, TOTAL import `features/` trong `core` **185**; `AiRebalancingFeedbacksCompanion` dựng duy nhất ở `budget/data/tai_phan_bo_nguon.dart` (tên còn trong một docstring `ai_edge/domain/ap_dung_ke_hoach.dart`).
- `flutter test` 7.065 → **7.069** pass / **10** skip, `flutter analyze` **20**. ✅ **Nghiệm thu máy ảo `FlowMoney_16G`:** APK trước `94394e4c…`, sau `d3b7b9083a981c80110e8228eba5f200d4354562` (`lastUpdateTime` 2026-10-15 12:09:02); 27/29 cặp ảnh 0 px, hai cặp (`17`, `18` — Thêm hoá đơn) lệch do cuộn dừng lệch 1 px; vàng thuần 0; chip lọc danh mục ở Sổ, thẻ gợi ý danh mục (`food`) và `pop<CategoryEntity>` của form đạt; logcat sạch. ⚠️ Lỗ còn mở: *Đề xuất cân đối ngân sách* (không hiện, dữ liệu không đủ) và C1 (`demChuaGan` = 0; phủ bằng test).
- Đợt kế: **Thông báo** (gạch 3 còn 1/4, cùng gạch 4–5 `core/notification`).

### 🧩 Entity Giao dịch + Ví — G88 gạch 3, đợt 2/4 ĐÓNG (2026-10-14, mã `54a6efd1` → `3252db88`, đã push tới `fce511a1`; nghiệm thu máy ảo ✅ đạt 2026-10-14, `14e9284c` tài liệu + `692c7091` tệp đo)

Spec `docs/superpowers/specs/2026-10-14-entity-giao-dich-vi-design.md` (khối ✅ *"Số đo sau thi công"* đầu tệp; duyệt `c2c723cb`); kế hoạch 9 task `plans/2026-10-14-entity-giao-dich-vi.md` (gitignore); thi công bằng **agent con mỗi task** (Task 1 `54a6efd1` + `2b0922bd` · Task 2 `a8deac2a` · Task 3 `3bbb988e` · Task 4 `d89d79c4` · Task 5 `08014289` · Task 6 `908b99ec` + `92d39914` · Task 7 `3252db88`). Thuần đổi kiểu, cùng khuôn đợt Hoá đơn.

- `WalletEntity` / `TransactionEntity` (`wallet|transaction/data/models/`) là kiểu **duy nhất** từ repository trở lên (trừ `goal/domain/goal_auto_deposit_runner.dart`, nằm nhầm tầng — cầm hàng Drift qua DAO, spec mục 11; và `GoalRepository.watchGoalTransactions` — `Stream<dynamic>` chở hàng Drift `Transaction`, nợ có tên, quét 27 không bắt được `dynamic`): domain, Bloc, trang, `shared/`, `lib/core` (trừ `database`, `sync`). `WalletEntity.fromDrift` (dời từ `_toEntity`, 6 chỗ gọi); `TransactionEntity` mang thêm `billId` và `deletedAt` **chỉ đọc**. Repository gộp tên: `WalletRepository.getActive` / `getAll` / `watchAll`, `TransactionRepository.getAll` / `watchAll`; sáu lối `…Rows` đã bỏ. Phản hồi B2 vào `bill/domain/de_xuat_hoa_don.dart` bằng record `PhanHoiGoiYHoaDon`, nguồn `de_xuat_hoa_don_nguon` dựng.
- **Test quét 27** mở rộng sang `lib/core` (trừ `database`, `sync`; ba điểm ghép **không** miễn trừ), mẫu thêm `;` / `.fromJson`, luật 2 cấm cả `package:drift`; `Wallet` và `Transaction` không còn khoá trong `conChoKieu`. **Quét 2** phân loại thêm 6 chỗ đọc mọi ví. **Ratchet quét 25** hạ tầng 40 → **43**, câu luật tăng viết lại: *tăng chỉ khi thay một kiểu Drift bằng Entity trong lộ trình G88 gạch 3; không bao giờ vì ghép một mảng mới vào `core`*. Test quét mới lấy số **28**.
- Đo bằng máy 2026-10-14: tệp `domain/` import `core/database` **12 → 8** (`bill/domain` = 0); `Wallet` / `Transaction` Drift ở `presentation/` + `shared/` + `lib/core` **0**; lối chuyển tiếp trả hàng Drift **10 → 4** (`loadBangTraTen` · `watchAllRows` · `getRowById` của Danh mục + `TaiPhanBoNguon.ghiPhanHoi`); hạ tầng `core` import `features/` **43** (`notification_rules` 12 · `notification_scanner` 7 · `de_xuat_thong_bao_nguon` 1); `wallet_entity.dart` 147 dòng, `transaction_entity.dart` 153; Entity **5/14**; thống nhất xong Hoá đơn, Ví, Giao dịch; Mục tiêu / Ngân sách ngoài lộ trình, còn nợ (`goal_auto_deposit_runner`, `watchGoalTransactions`).
- `flutter test` 7.057 → **7.065** (9 skip, 0 fail ở `3252db88`; **10** skip từ `692c7091` — tệp đo `do_from_drift_test` chạy tay), `flutter analyze` **20**. ✅ **Nghiệm thu máy ảo 2026-10-14 ĐẠT** (`FlowMoney_16G`, `-gpu host`, demo mode 12:00, backend dev tắt — không có máy thật cắm): bản trước `b0164475…` (`lastUpdateTime` 14:05:48) ↔ bản sau `94394e4c88b237b2010a04b7c4a82a51cc73c7d9` (HEAD `84628ee1`, `lastUpdateTime` 21:29:25); **24 cặp ảnh**, cắt 100 px thanh trạng thái: **22/24 cặp 0 px khác**; 2 cặp lệch, không cặp nào do mã — (1) `20_ns_chi_tiet` 997 px, do thời gian: số *"Theo thời gian đã trôi"* tính theo `DateTime.now()` (22.403 đ lúc 21:21, 22.416 đ lúc 21:33 = 50.000 × ngày trôi / 31; +13 đ ≈ 11,5 phút × 1,12 đ/phút); (2) `22_pt_du_bao` 2 px, nhiễu vẽ: hai điểm khử răng cưa trên nét đứt *"Theo ngân sách"*, mọi px khác kể cả số cuối đường bằng 0. Vàng thuần `#FFFF00` **0** trên cả 24 ảnh sau. Nhập nhanh (đo lại có ảnh `nn2_1…3`): chọn **Ví MoMo** ở bảng chọn ví (ảnh xác nhận ví ≠ Tiền mặt), gõ `45k tien mat` (ví vẫn MoMo, số tiền 0 đ), bấm Điền → ví **Tiền mặt**, số tiền 45.000 đ, dòng *"Đã điền: 45.000 đ · Tiền mặt"*; KHÔNG Lưu, thoát bằng Back. `fromDrift` toàn sổ (`test/tool/do_from_drift_test.dart`, `692c7091`): **92 hàng · trung vị 0,028 ms** / 20 lượt (nhỏ nhất 0,026, lớn nhất 0,652) ≈ 0,3 µs mỗi hàng — không đáng tối ưu. Hai lỗ: màn Gắn danh mục (C1) không chụp được — 4 hàng sống không danh mục (ngoài chuyển khoản) đều là ghi chú máy (*Tích lũy…*, *Điều chỉnh số dư*, *Số dư ban đầu*) nên `demChuaGan` = 0, muốn có màn phải ghi dữ liệu (cấm); thẻ gợi ý danh mục ở màn Thêm giao dịch không có ảnh. Ảnh ở scratchpad, không vào repo. Commit: tệp đo `692c7091`, tài liệu `14e9284c` + vòng sửa sau.
- Đợt kế: **Danh mục** → Thông báo (gạch 3 còn 2/4). ✅ Danh mục đã đóng 2026-10-15 — xem khối 🧱 Entity Danh mục ngay trên.

### 🧱 Entity Hoá đơn — G88 gạch 3, đợt 1/4 ĐÓNG (2026-10-14, 6 commit mã `2a912871` → `a085deb0`, đã push tới `fce511a1`)

Spec `docs/superpowers/specs/2026-10-14-entity-hoa-don-design.md` (khối ✅ *"Số đo sau thi công"* đầu tệp); kế hoạch 7 task `plans/2026-10-14-entity-hoa-don.md` (gitignore); thi công bằng **agent con mỗi task**. Thuần đổi kiểu: thân hàm domain / widget / luật thông báo không đổi.

- `BillEntity` (`bill/data/models/bill_entity.dart`) là kiểu **duy nhất** từ repository trở lên — domain, Bloc, trang, và 9 tệp ngoài mảng (thông báo, Phân tích, AI Edge, `reminder_scheduler`…). Ghi qua `BillDraft` (Dart thuần) → `companionTaoTu` / `companionSuaTu` (`bill/data/models/bill_draft_companion.dart`). `BillAutoPayRunner` về `bill/data/services/`. `paymentsOf` trả `TransactionEntity`. `BillRepository` thêm `getUpcoming`, `getAllIncludingDeleted`.
- **Test quét 27** `core/ui/presentation_domain_khong_kieu_drift_test.dart`: `presentation/` + `shared/` không nhắc kiểu hàng Drift (danh sách chờ theo kiểu, chỉ giảm — `Bill` không còn khoá); `domain/` không import `core/database` (danh sách chờ chỉ giảm). Ratchet quét 25 nâng +1 ở ba tệp thông báo (về 0 ở gạch 5). Test quét mới lấy số **28**.
- Đo bằng máy 2026-10-14: tệp `domain/` import `core/database` **24 → 12** (Hoá đơn 11 → **1**: `de_xuat_hoa_don.dart` cần `Transaction` + `GoiYHoaDonPhanHoi` — tháo ở đợt Giao dịch); `Bill` Drift ở `presentation/` + `shared/` **0**; lối chuyển tiếp trả hàng Drift **11 → 10**; Entity **5/14**. `bill_entity.dart` 192 dòng, `bill_draft_companion.dart` 78, `bill_repository_impl.dart` 426.
- `flutter test` 7.047 → **7.057** (+9 skip), `flutter analyze` **20**. Máy ảo `FlowMoney_16G` (APK debug trước `7af9d631…`, sau `b0164475…`): **15/15 cặp ảnh giống hệt SHA-1**; trả → hoàn tác và bỏ qua → hoàn tác đạt. Trang Hoá đơn có **hai** tab (kế hoạch ghi ba). Thẻ *"Có vẻ là khoản lặp"* (B2) không hiện ở cả hai bản — không kiểm được bằng ảnh. Bằng chứng đổi bản chỉ là `Success` của adb + hai APK khác SHA-1.
- ⚠️ Còn **một** `Iterable<Bill>` (hàng Drift) ở `wallet/data/vi_trung_ten_nguon.dart` — **cố ý** (spec mục 7: cổng đọc của ví, không phải sót). Đừng "dọn".
- Đợt kế: **Giao dịch + Ví** → Danh mục → Thông báo (gạch 3 còn 3/4).

### 🩹 G91 + G92 + G93 đóng (2026-10-14, chưa push)

Hai lỗi có sẵn ghi ở lượt soát đợt tách bốn trang, cộng một lỗi cùng gốc tìm ra khi điều tra G92; người dùng chọn sửa cả ba (TDD). Chi tiết ở thân từng mục `CLIENT_APP_KNOWN_GAPS.md`.

- **G91** (`95ca2ccf`): `d1DangHienPin` của `KhoiNhacSauNganHang` thêm vế `context.coQuyen(MaQuyen.bankNotificationParser)` — Basic còn `docBienDong` bật không còn mất cả hai hàng gợi ý pin. Ca ⭐ G91 ở `nhac_sau_ngan_hang_cai_dat_test.dart`.
- **G92**: `GoiRepository.choNapKho()` (future của lượt nạp kho gần nhất, không gồm `lamMoi`); `chanTheoGoi` và `chanTheoQuyen` (nay `Future`) chờ nó rồi mới đọc gói. Cửa trần chặn nhầm Premium mở lạnh deeplink; cửa quyền hỏng **chiều ngược** (Basic bị tắt `export_reports` lọt qua vì Basic mặc định thiếu khoá). 5 ca ở `chan_theo_goi_test.dart`; máy ảo `FlowMoney_16G` (APK debug `3654946f…`): mã cũ mở lạnh `/goals/add` → màn Premium, mã mới 3/3 → form, mở nóng + `/export-report` + mở thường đạt.
- **G93**: từ G86, `moPhienCucBo` quét **trước** `AuthSuccess`, lúc `GoiRepository` chưa có tài khoản → `coQuyenNen` trả `true` → Basic có bảng `features` khoá tắt vẫn được tự trả / tự trích ở lượt quét đầu mỗi phiên (đường nền đã chặn từ trước). Sửa: hook `datGoi` của `PhienDieuPhoiThat` (DI → `GoiRepository.datTaiKhoan`) chạy trước bộ quét; `noiPhien` so với phiên đã nối của nó (biến `daNoi`) thay vì `idaccount`, để `AuthSuccess` vẫn `lamMoi` + áp `loaiPhien`. Bốn ca test đỏ trên mã cũ (`phien_dieu_phoi_that_test` ×3, `goi_repository_test` ×1). Không đo được trên máy (cần Basic hạ cấp); máy ảo chỉ kiểm hồi quy.
- ⚠️ Bẫy nghiệm thu: form mở bằng `am start -n … -d` là trang gốc — mũi tên *Quay lại* đứng yên. Không phải lỗi (app không khai deeplink); người dùng chốt để nguyên.
- Máy ảo `FlowMoney_16G` (APK debug `c71c957d…`, tài khoản Premium, backend tắt) — chỉ kiểm hồi quy: mở lạnh `/goals/add` → form; logcat có `[NotificationScanner] Quét xong` rồi 30 s sau `[Premium] lamMoi hỏng … DioException` (tức `noiPhien` vẫn làm mới ở `AuthSuccess` dù tài khoản đã đặt sẵn); mở thường → Trang chủ. Lượt `am start` ngay sau `adb install` có lần bị nuốt (không tạo tiến trình, không exit-info) — chờ vài giây sau khi cài.
- `flutter test` 7.039 → **7.047** (+9 skip; G91 +1, G92 +5, G93 +2), `flutter analyze` **20**.
- **Cùng ngày, trưa — Entity Hoá đơn (G88 gạch 3, đợt 1/4): spec + kế hoạch xong, chưa thi công.** Spec
  `specs/2026-10-14-entity-hoa-don-design.md` (người dùng duyệt 6 phần, `f45e6f4f`); kế hoạch 7 task theo đơn vị biên dịch
  (gitignore), preflight xong. Người dùng chọn bàn giao thay vì thi công ngay — phiên sau hỏi lối (agent con / inline). ✅ **Đã thi công và đóng cùng ngày — xem khối 🧱 Entity Hoá đơn ngay trên.**

### 🪚 Tách bốn trang lớn — G88 gạch 2 đóng (2026-10-13, 9 commit mã `ecd01990` → `c4ea8437`, chưa push)

Spec `docs/superpowers/specs/2026-10-13-tach-bon-trang-lon-design.md` (khối 🔧 và ✅ đầu tệp); kế hoạch 11 task `plans/2026-10-13-tach-bon-trang-lon.md` (gitignore); thi công bằng **agent con mỗi task** (người dùng chốt). Cùng loại việc với đợt tách trang Phân tích: widget theo khối, trạng thái và mọi `sl<…>` ở lại trang, dời nguyên văn, giữ `Key` và chữ.

- Đo `wc -l` 2026-10-13, trước → sau: `goal_add_page` 1.570 → **791** · `goal_detail_page` 1.480 → **664** · `notification_settings_page` 1.615 → **866** · `report_preview_page` 1.270 → **243**. 30 tệp widget mới (`goal/presentation/widgets/them_muc_tieu/` 7 · `chi_tiet_muc_tieu/` 7 · `notification/presentation/widgets/cai_dat_thong_bao/` 6 · `analytics/presentation/widgets/xem_truoc_bao_cao/` 10) + 2 tệp `domain/` (`goal/domain/chu_ky_muc_tieu.dart`, `notification/domain/cau_chu_dong_y.dart`). `mienTru` của quét 23 **rỗng**.
- **Thay đổi hành vi duy nhất:** hai ô số tiền của phiếu Nạp / Rút (Chi tiết mục tiêu) nay có **trần 13 chữ số**; lưới `o_nhap_tien_co_tran_test` (quét 8) nhận cả `controller: tên,` không gạch dưới (tham số widget) — bản cũ mù im lặng khi ô dời ra widget.
- `flutter test` 7.037 → **7.039** (+9 skip; +2 ca `goal_detail_phieu_tran_test`), `flutter analyze` **20**. Máy ảo `FlowMoney_16G`: 32 cặp ảnh trước / sau **0 px khác**, vàng thuần 0 (APK debug SHA-1 trước `bf59ba5b…`, sau `7af9d631…`). Chưa chụp: Cài đặt thông báo khi D1 bật / khối nhắc sau ngân hàng bật (cần quyền hệ điều hành) và dòng gợi ý giờ — các ca widget test dựng trang ở trạng thái ấy xanh.
- Chỗ khác bản viết của spec: xem khối 🔧 của spec (thứ tự phiếu Nạp / Rút trước lưới ô tiền; `_dongQuyenBienDong` / `_dongQuyenPhien` và `_buildHistorySection` ở lại trang vì đọc kênh nền tảng / repository; ba hằng chuỗi đồng ý sang `cau_chu_dong_y.dart`; `DaiDuDoanMucTieu` / `DauBaoCao` nhận thêm tham số).
- ⚠️ Các khối lịch sử cũ hơn của mục 14 còn gọi hàm riêng tư của bốn trang theo tên lúc viết (`_showDepositDialog` → `moPhieuNapTien`, `_theBienDong` → `TheBienDong`, `_khoiDongTien` → `KhoiDongTienBaoCao`…): đọc tên mới trong thư mục `widgets/<tên trang>/`.
- Lỗi có sẵn, không sửa: `TextEditingController` của hai phiếu Nạp / Rút không `dispose` (spec mục 9).

### 🎙️ C4 giọng nói — MÃ XONG 2026-10-12 (*nghiệm thu Realme lần đầu 2026-10-21 tối — khối 🎙️ đầu mục 14*)

Task 1–15 của kế hoạch xong (39 commit, `f992ecac` → `e5809642`); `flutter test` **7037** ca (+9 skip, sau đợt sửa review toàn nhánh 2026-10-12; mốc trước 7032), `flutter analyze` 20, Cubit form 1.132 dòng (trần quét 23: 1.200). Tài liệu đầy đủ: **`docs/GIONG_NOI_FEATURE.md`** (người dùng thấy gì, chọn lối, luật N1/N2/ngày/ví gọi tắt, kiểm chéo, Gemma một bản hai cờ, bảng tệp + test, chốt hỏng-im-lặng, lệch Stitch, checklist đo máy). Tóm tắt: micro ở ô Nhập nhanh + nút **Nói** Trang chủ (`/add?noi=1`); **Android trước, Gemma chép lời dự phòng**; nói xong tự Điền qua `dienTuCau`; số tiền đọc bằng dạng nói mới được Gemma kiểm chéo, lệch thì hai chip. Spike gỡ hết (miễn trừ quét 25 rỗng), thêm test quét **26**. Người dùng chốt giữa chừng: N1 chỉ khi Y ở chỗ tiền (lối A, đổi thân spec §3.2); *"ngày X tháng này"* không lùi. 🚧 **Phần kiểm thử trên máy (spec mục 9) chưa làm** — chuỗi mã lỗi `speech_to_text`, ngưỡng −35 dBFS, `kChoLoiSauDone`, RAM bản hai cờ, giọng thật cả hai lối, hộp quyền ColorOS, 320 dp thật. Hai màn Stitch lệch bản thi công (`d696e81e…`, `c8f09f19…`) chờ người dùng quyết. **Chưa push.**

### 📝 (lịch sử) C4 giọng nói — spec duyệt + kế hoạch 16 task (2026-10-12), nay đã thi công

Spec `docs/superpowers/specs/2026-10-12-c4-giong-noi-nhap-giao-dich-design.md` (khối 🔧 *Soát với mã* đầu spec thắng thân
spec), kế hoạch `docs/superpowers/plans/2026-10-12-c4-giong-noi-nhap-giao-dich.md` (gitignore). Người dùng chốt: **Android
nghe trước, Gemma chép lời khi mất mạng** · micro ở **ô Nhập nhanh** + nút **Nói** ở Trang chủ (`/add?noi=1`) · luật học
thêm dạng nói tiền (*một triệu hai*, *năm chục*, *ba trăm rưỡi* — chỉ CHỌN trong tập `cachDocSoTien`), ngày (*ngày năm tháng
chín*, *mùng X*), ví gọi tắt (*bằng MB Bank*) · **Gemma kiểm chéo số đọc bằng dạng nói, lệch thì hai chip** (thu hẹp 2026-10-22: chỉ khi câu còn số tiền khác — khối 🎯 mục 14) · nói xong tự
Điền qua `ThemGiaoDichCubit.dienTuCau`. Lúc lập kế hoạch lộ **ba lỗi sẵn có** cùng vùng: *"1 triệu 2"* đọc 1.000.000 im
lặng; *"từ"* bỏ dấu thành *"tư"* (4) làm câu chuyển ví bằng chữ mất số tiền; *"quả"* bỏ dấu trùng *"qua"*. Phạm vi lần thi
công: **dừng trước kiểm thử trên máy** (spec mục 9). Cách thi công **chưa chọn** — hỏi người dùng. Bàn giao:
`C:/Users/tadd1/AppData/Local/Temp/flowmoney-handoff-2026-10-12-c4-ke-hoach.md`.

### 🕗 G90 đóng 2026-10-12 — bảng chọn giờ dùng đồng hồ 24 giờ trên máy đặt 12 giờ

**Gốc lỗi** (đo bằng widget test thăm dò, rồi đối chứng trên máy ảo): bảng chọn giờ của Flutter lấy **kiểu hiển thị** từ
ngôn ngữ (`vi` = HH:mm, không có nút SA/CH) nhưng **đọc giờ gõ vào** theo `MediaQuery.alwaysUse24HourFormat`, tức cài đặt
đồng hồ của máy. Máy 12 giờ thì hai bên lệch: ô giờ chỉ nhận 1–12 rồi ghép với SA/CH **ẩn** của giờ đang chọn. Nặng hơn mô
tả lúc mở: ngoài lời từ chối (gõ `20`, `0` → *"Nhập thời gian hợp lệ"*) còn **hai ca sai im lặng** — từ 20:00 gõ `8` lưu
**20:00**, từ 08:00 gõ `12` lưu **00:00**. Chế độ mặt đồng hồ không lỗi (vẽ 00–23 hai vòng).

**Sửa** (`9bc57c63`): `bocDongHo24Gio` ở `core/constants/app_localization.dart` ép `alwaysUse24HourFormat: true`; `main.dart`
gọi nó ở lớp **ngoài cùng** `builder` của `MaterialApp.router` (bọc `AppToast`). Đặt ở tầng app chứ không ở năm chỗ gọi
`showTimePicker`: bảng chọn giờ thêm sau tự đúng, không ai phải nhớ — cùng lý lẽ với việc ghim `locale`. Không chỗ nào khác
trong `lib/` đọc cờ ấy hay gọi `TimeOfDay.format` (đo 2026-10-12) nên không đổi gì nhìn thấy được ngoài bảng chọn giờ. Test:
nhóm *G90* ở `test/core/constants/app_localization_test.dart` — ca tiền đề (không bọc thì máy 12 giờ từ chối `20`), bốn ca
hành vi, ca nối dây `main.dart`. ⚠️ `platformDispatcher.alwaysUse24HourFormatTestValue = true` **không** tới được `MediaQuery`
của `MaterialApp` trong `flutter test` (đo: vẫn `false`) — môi trường test là máy 12 giờ; trục 24 giờ nghiệm thu trên máy.

**Nghiệm thu máy ảo** `FlowMoney_16G` (`time_12_24 = 12`, mở lại app; bản debug trỏ `10.0.2.2`, backend tắt — app mở từ phiên
lưu sẵn): Cài đặt thông báo, *Giờ nhắc trong ngày* 08:00 → gõ `20` ra 20:00 · từ 20:00 gõ `8` ra 08:00 · từ 08:00 gõ `12` ra
12:00; *Giờ nhắc* (ghi chép) 20:00 → gõ `0` ra 00:00, trả lại 20:00; form Thêm mục tiêu, giờ trích gõ `21` ra 21:00 (rời
form, không lưu); mặt đồng hồ hiện 00–23. **Đối chứng**: dựng tạm `main.dart` của `HEAD~1` (không bọc), cùng máy cùng cài
đặt → gõ `20` báo *"Nhập thời gian hợp lệ"* — chứng minh cài đặt 12 giờ tới được app; rồi dựng lại bản sửa (`bd0d16c6…`), đo
lại `20` / `8` đạt. Hai ô giờ trả về 08:00 / 20:00, `time_12_24` trả về **chưa đặt** (như trước lượt đo). Máy ảo nay cài bản
**debug** `bd0d16c6…` (trước là release `26c101bc…`); nó vẫn hiện mục tiêu *Thu nen* vì chưa kéo về lệnh xoá (backend tắt).
Đo **ba trong năm** chỗ gọi; ô giờ Tổng kết tuần (`notification_settings_page.dart:508`, nay `:504`) và hai mốc Giờ im lặng (`:1279`, nay `HangGioImLang` ở `widgets/cai_dat_thong_bao/khung_cai_dat.dart`;
phải bật công tắc) chưa chạm — cùng một lớp bọc, không có đường riêng. Chưa đo trên Realme / OnePlus (không máy nào cắm).
`flutter test` **6696/6696** + 9 skip, analyze **20**.

### 📱 Nghiệm thu Realme 2026-10-11 tối — chạy nền (Task 10), mười màn, Thêm giao dịch sau tách; mở G90

Realme RMX2205 `4DRWEAHIWCW8V879` (Android 13, ColorOS, 360 × 800 dp) + máy ảo `FlowMoney_16G` cho hai ca chạy nền. APK debug
`bd365248…` và release `26c101bc…`, dựng từ `aa95e0d3` với base URL **tạm** trỏ `127.0.0.1` (`adb reverse`), mã nguồn trả lại,
không commit; tài khoản 10 (`dat`, Premium). OnePlus không cắm — việc *"nghiệm thu OnePlus"* của các đợt 2026-10-10/11 đo trên Realme.

- **Chạy nền** — bảng đủ ở §8.1 spec `2026-10-10-tu-chuyen-tien-chay-nen-design.md`: đạt (a) Dart → Kotlin · (b) app mở,
  tự nổ (`quetNgay`, không `[Nen]`) · (c)+(d) app đóng, tự nổ, không ép (giết bằng `am crash`) · (f) hai máy ra **một** hàng
  v5 (⚠️ không phải đua thật — máy ảo nổ trễ 1,5 phút, kéo về trước khi quét) · (g) release R8 trên máy ảo · (h) vuốt Recents
  lần này **không** force-stop; (e) Basic bỏ qua (người dùng chọn). Ca **hoá đơn tự trả ở nền chưa đo** — cả buổi dùng một
  mục tiêu thử. Ghi nhận: *"Số dư ví sắp cạn"* bắn ngay khi ví đích vừa được **nạp** từ 0 lên 1.000 đ (đúng luật ngưỡng, UX
  lạ — chưa mở mục G).
- **Mười màn sau hai đợt tái cấu trúc 2026-10-10** (bản debug): 18 ảnh (Trang chủ đầu / cuối, Sổ, Phân tích 6 vị trí, Hoá đơn
  danh sách / thêm / thêm-cuộn dưới, Mục tiêu danh sách / chi tiết, Ngân sách, Thông báo, Cá nhân 2) — **vàng thuần 0** cả 18,
  xem bằng mắt không cắt chữ / chồng; Hoá đơn chi tiết, bảng thanh toán, trang sửa mở / đóng bình thường. Màn Gắn danh mục
  không chụp — không có giao dịch chưa gắn (không tạo thêm).
- **Form hoá đơn không cho chọn nhóm** đo trên máy: nhóm `TESTTT` (`is_group = 1`) vắng ở cả form Thêm lẫn Sửa, con `test`,
  `test1` có (đối chiếu SQLite máy).
- **Thêm giao dịch sau khi tách sang `ThemGiaoDichCubit`:** bàn phím `51.000 + 1.000 − 2.000` → `52.000 − 2.000 = 50.000 đ`;
  chạm số tiền ẩn / hiện 16 phím (✓ lên thanh tiêu đề); Nhập nhanh *"chuyen 500k tu tien mat sang tiet kiem"* → *"Đã điền:
  500.000 đ · Chuyển ví · Tiền mặt → Tiết kiệm"*, nguồn *"Đọc bằng luật"*; lưu khoản chi 1.000 đ *Giải trí* → toast *"Thêm
  giao dịch thành công!"* + về Trang chủ, chi tháng 310k → 311k; sửa thành 10.000 đ → *"Đã lưu thay đổi"*; xoá → hộp *"Xoá
  giao dịch? Số dư ví sẽ được hoàn lại"* → chi về 310k. Lần đẩy sau khi lưu có một xung đột danh mục (server mới hơn, LWW lấy
  bản server — vô hại).
- **Trợ lý AI**, câu chào *"xin chao"* (CPU): mô hình đáp tự nhiên, sinh xong **7.543 ms** (token đầu 4.435 ms) — trước ghi ~23 s.
- **Mở G90** (máy ảo): bảng chọn giờ, chế độ gõ chữ, từ chối mọi giờ > 12 khi máy đặt định dạng 12 giờ — năm chỗ
  `showTimePicker`, chưa sửa (`CLIENT_APP_KNOWN_GAPS.md`) → ✅ **đóng 2026-10-12**, khối 🕗 ngay trên.
- **Dọn** (qua giao diện): khoản chi thử xoá mềm; mục tiêu *"Thu nen"* rút 4.000 đ về *Tiết kiệm* rồi xoá (PostgreSQL
  `Delete_at` 14:57Z) — bốn khoản trích + một khoản rút **ở lại** làm lịch sử (khoản trích mục tiêu không xoá được từ sổ);
  thứ tự MuaXe → MuaDT khôi phục sau một cú vuốt nhầm thành kéo thả. Máy ảo đang cài bản release `26c101bc…` (trỏ
  `127.0.0.1`), `time_12_24` trả về mặc định.
- ⚠️ Khi nối lại backend, **phiên Realme cũ bị server từ chối** → app về màn Đăng nhập **không hộp thoại** (người dùng đăng
  nhập lại). Chỉ ghi nhận, chưa tìm nguyên nhân.

### 🧩 Tách trang Thêm giao dịch ra Cubit + lớp nguồn — G88 gạch 1 đóng (2026-10-11 tối, 6 task xong, chưa push)

Người dùng chốt 2026-10-11 làm **trước C4** (C4 giọng nói chạm đúng màn này, như C2, C3, A5, D1 đã chạm). Spec `docs/superpowers/specs/2026-10-11-tach-trang-them-giao-dich-cubit-design.md` (bốn quyết định ở mục 0; khối *"Chỗ bản thi công KHÁC bản viết"* ở đầu tệp); kế hoạch 7 task `plans/2026-10-11-tach-trang-them-giao-dich-cubit.md` (gitignore), thi công bằng **agent con mỗi task** (người dùng chọn), commit `21d4c594` → `18ae5749` + commit đóng sổ, sổ theo dõi `.superpowers/sdd/2026-10-11-tach-trang-them-giao-dich-cubit/` (gitignore). **Không đổi hành vi**: màn, chữ, `Key`, schema, payload, `pubspec` giữ nguyên; 24 tệp test dựng trang không sửa kỳ vọng nào (chỉ chú thích / chữ `reason:` còn trỏ tên cũ được trỏ lại).

- Trạng thái 61 trường và mọi logic của form (chọn ví, gợi ý ba nguồn, đề xuất từ khoá, chiều tiền, điền sẵn, tách khoản, lưu) ở **`ThemGiaoDichCubit`** + `ThemGiaoDichState` (`presentation/bloc/`; không import `material` / `widgets`, không `BuildContext`); mọi đọc / ghi dữ liệu qua **`ThemGiaoDichNguon`** (`data/`, cổng tiêm được, bản thật dùng `sl` lúc cần — hai dòng `sl<WalletRepository>().getActive(` và `sl<TransactionRepository>().getAll(` (tên cũ `…Rows`, đổi 2026-10-14 đợt Entity Giao dịch + Ví) vẫn nằm trên **một** dòng). Trang còn ô nhập chữ và focus, hộp thoại xác nhận, mở trang chọn danh mục, toast, `pop`, nghe `TransactionBloc`.
- **Cửa điền sẵn chung cho mọi nguồn — Nhập nhanh (C2), D1, biên lai, quét ảnh (A5) và C4 giọng nói sắp tới — là `ThemGiaoDichCubit.dienKetQua(KetQuaDocCau, chonDuoc:)`** (`dienTuCau` cho câu chữ). C4 cắm vào đó, không cắm vào trang.
- Số đo `wc -l` 2026-10-11: trang **2.007 → 779**, Cubit **1.097**, state **184**, nguồn **352** (spec ước ~700 / ~800 / ~200 / ~250 — Cubit lớn hơn vì thân hàm dời nguyên văn kèm chú thích ⚠️, vẫn dưới trần 1.200); `mienTru` của quét 23 còn **4** tệp. Test mới **64 ca** (Cubit 52 + nguồn 12; helper `test/helpers/them_giao_dich_nguon_gia.dart`): `flutter test` **6.681** (+9 skip; 6.617 trước đợt), `flutter analyze` **20**.
- Máy ảo `FlowMoney_16G` (APK debug SHA-1 `d3488de6…`, tài khoản 10): 5 cặp ảnh trước / sau **0 px khác**, vàng thuần 0; 12 luồng làm tay **11 ✅ · 1 ◐** — thẻ gợi ý theo số tiền ở 360 × 640 dp cuộn hết cỡ mà đầu thẻ vẫn bị cắt (giới hạn G58 có từ trước; không có APK cũ để đối chứng đúng khổ ấy; ở 360 × 800 và 411 dp thì ổn). Câu thử *"chuyen 500k tu tien mat sang techcombank"* không dựng được ví đích vì tài khoản 10 không có ví Techcombank — thay bằng ví có thật (*Tiết kiệm*), đạt. Nghiệm thu OnePlus chưa làm, gộp vào lượt nghiệm thu kế (việc 1 của thứ tự).
- ⚠️ Các khối cũ hơn của mục 14 còn gọi hàm riêng tư của trang theo tên lúc viết. Bảng đổi tên: `_saveTransaction` + `_luuTach` → `ThemGiaoDichCubit.chuanBiLuu` · `_loadSuggestion` → `_napGoiY` · `_dienKetQua` → `dienKetQua` · `_dienTuCau` / `_onNoteChanged` (trang còn hàm chuyển tiếp cùng tên) → logic ở `dienTuCau` / `ghiChuDoi` · `_amountString` → `chuoiSoTien` · `_huong` → `huong` · `_selectedWallet` → `viNguon` · `_hienBanPhimSo` → `hienBanPhimSo` (đều ở `ThemGiaoDichState` / Cubit); `_henGoiYTheoForm`, `_goiYSoTien`, `_choPhanXu` giữ tên (riêng tư trong Cubit).

### 📝 Trợ lý online (hỗn hợp: có mạng hỏi backend Gemini, hỏng / mất mạng rơi về mô hình trên máy) — spec duyệt + kế hoạch viết, CHƯA thi công (2026-10-11 chiều, người dùng chốt để sau)

> ✅ **Ảnh chụp 2026-10-11 — thi công xong 2026-10-17**, khối 🌐 đầu mục 14. Hai chỗ dưới đây khác mã: `coMangLucNay()` **không
> làm** (dùng `coMangNgay()` có sẵn từ C4), và DI dùng `sl<DioClient>().dio` — spec mục 10 dòng 1–2.

- Đảo quyết định treo từ 2026-09-26 (🛑 *chatbot trực tuyến chưa nhận*): người dùng chốt **"kết nối AI chatbox ở backend vào, khi
  có mạng dùng ở backend, không có thì offline"** và **"tuân thủ cấu trúc hệ thống, tránh sau này phải sửa lại"**. Brainstorm sáu phần,
  11 quyết định (lối A *thử online từng câu, thang rơi*; mở kiến thức nhưng giữ chặn dữ liệu sống; tờ thông tin một lần; lịch sử trong
  phiên màn; không thẻ FHS; không huy hiệu header; Dừng chỉ cho online; cờ gắn máy; bất biến số chỉ còn cho AI trên máy; không chờ
  đồng bộ). Spec `docs/superpowers/specs/2026-10-11-tro-ly-online-backend-fallback-tren-may-design.md` (`5e7240a7`); kế hoạch 13
  task `plans/2026-10-11-tro-ly-online-backend-fallback-tren-may.md` (gitignore) — **0 dòng mã đổi**, thi công **để sau**, vị trí
  trong thứ tự việc chưa xếp (sau nghiệm thu OnePlus → tách Thêm giao dịch → C4 → … theo bàn giao).
- Vị trí tệp đã soát với bảng luật mục 8 `KIEN_TRUC_CLIENT_APP.md` và lộ trình G88 (gạch 1–6 không bị cản): datasource SSE ở
  `ai_chat/data/datasources/`, bộ tách SSE ở `core/api/`, hàm thuần ở `ai_chat/domain` + `chuDeBiChanOnline` cạnh `chuDeBiChan`,
  công tắc theo khuôn `CongTacAi`, thẻ lệnh tạo C3 dời ra `widgets/tro_ly_ai/` để trang < 1.200 dòng; đọc mạng qua
  `ConnectionMonitor.coMangLucNay()` (mới), không gọi `Connectivity()` ở trang.
- Backend đo thật cùng ngày: mô-đun chatbot đủ, route gắn, unit 28/28 + integration 3/3; `thug63` (Basic) → 403 `FEATURE_DISABLED`;
  **`.env` dev không có `GEMINI_API_KEY` / `GEMINI_MODEL`** → mọi câu online về `done.fallback` (thang rơi phủ ca này). Khoá là việc
  của người dùng/backend. Khi thi công: Task 0 là Stitch 3 màn; tài liệu phải đổi gồm bất biến ① ② `AI_AGENT_ARCHITECTURE.md`,
  hàng *Bảo mật* mục 7 `KIEN_TRUC`, khối *Riêng tư* màn Cài đặt AI, đơn CAN-LAM thông báo backend (số **kế tiếp** — 43 đã dùng
  cho đơn soát sau gộp `cd2ee572`, 2026-10-15).

### 🔀 Gộp `main` @ `cd2ee572` (2026-10-15, commit gộp `12104082`) — hợp đồng sự kiện tới client-app, PayOS VietQR + đối soát webhook, phong toả AIOps lưu CSDL; client đặt đơn 43

- **Không xung đột** (`git merge-tree` sạch); 13 commit `main` (PR #131–#134, NPBao). Cây `src/Client-app` **không đổi hash**
  (`368a28f3…` trước và sau) → không chạy lại `flutter test`; `CAN-LAM/` không đổi (backend chưa trả lời đơn 41, 42 — mã chưa có
  `BILL_PERIOD_ALREADY_PAID`, module sync không đổi); `git check-ignore --no-index` trên `src/Client-app/test/x_test.dart`
  **không khớp**. `package.json` / `schema.prisma` đổi phía backend — client không `npm install`, không `prisma generate`.
- Thứ chạm client: (1) tài liệu mới **`docs/Admin-web/Event-Notification-to-ClientApp.md`** (NPBao, *"PO đã phê duyệt"*) —
  19 sự kiện socket / mã HTTP client phải xử lý, tự chấm client *"bỏ sót"* 11 mục. Đối chiếu mã hai phía 2026-10-15: 8 mục
  client đã làm đúng; `user.notification` là **mã chết** phía backend; `FEATURE_DISABLED` client không chạm được (không gọi
  `/api/ai/*`); đếm ngược chờ xoá và hạ gói theo hạn đã tự chạy ở máy; 503 quá tải / 429 đã được giãn cách ≥ 30 s phủ. Thiếu thật:
  `connect_error` có `data.code` (client nối lại mỗi 60 s mãi mãi), `account.downgraded` (hạ gói trước hạn không thấy ngay),
  dải bảo trì / phong toả (G89). (2) PayOS: endpoint client (`create-order`, `order-status/:orderCode`, `subscription-info`)
  **không đổi** hình dạng; webhook thêm nhánh tự tạo đơn khi `orderCode` lạ. (3) Phong toả AIOps nay **lưu CSDL** (ba bảng
  `aiops_*quarantine*` — `database/26`, backend tạo bằng DDL `IF NOT EXISTS` lúc khởi động; **chưa có** trên CSDL dev vì backend
  chưa chạy từ khi gộp — đo: chỉ `aiops_incident`, `aiops_setting`) → khởi động lại backend **không còn** xoá danh sách;
  loopback vẫn không thể bị đưa vào.
- **Đơn 43** `CAN-LAM/LICH-SU/SOAT_SAU_GOP_CD2EE572.md` (mức cao): **A** AIOps khoá tài khoản ghi `Status = 'Locked'` — CSDL dev **không
  có** `ck_account_status` (đo: bảng `account` 0 CHECK) nên ghi được — `auth.js` trả `ACCOUNT_DELETED` → client **xoá SQLite**
  (mất phần chưa đồng bộ); kích hoạt bằng 15 lần đăng nhập sai cho tên của người khác. **B** webhook `orderCode` lạ → đơn gắn
  tài khoản `idaccount` nhỏ nhất → nâng Premium nhầm. **C** 503 đăng nhập lúc bảo trì mất `code`. **D** 12 chỗ hợp đồng lệch mã.
  Hiện CSDL dev không hàng nào mang `'Locked'` (chỉ `Active`, `Deleted`).
- **Người dùng chốt 2026-10-15:** phần client (xét lại xoá SQLite khi `ACCOUNT_DELETED` từ request thường · `connect_error` →
  dừng nối lại + đăng xuất · `account.downgraded` → làm mới gói · dải bảo trì / phong toả đọc mã HTTP + `code`) làm **một lượt
  sau khi backend đóng đơn 43**. Nhận broadcast qua socket vẫn theo quyết định 2026-09-30 (không nhận).

### 🔀 Gộp `main` @ `79e46225` (2026-10-11) — Admin-web v1.0.0 + chuyển ngữ, AIOps `actor_role`, `maintenance_history`; backend chưa trả lời đơn 41, 42

- Commit gộp `a02d8607`, **không xung đột** (`git merge-tree` sạch; không tệp nào cả hai bên cùng đổi), cây `src/Client-app`
  **không đổi hash** (`17adfa32…` trước và sau) → không chạy lại `flutter test`. Năm commit `main` (PR #128–#130, NPBao):
  Admin-web **50** tệp (Version 1.0.0, chuyển ngữ EN/VI — `Project.md` §17), Backend **31** tệp, `docs/Admin-web` 6,
  `docs/Rule_Project/testing-guidelines.md` mới. PR #129 là `origin/TranQuangDat` @ `5e4b6686` gộp vào `main`; **46 commit**
  sau mốc ấy của nhánh này vẫn chưa push (người dùng dặn).
- Backend, chỗ chạm client: **AIOps quarantine thôi cô lập loopback ở MỌI môi trường** (`isProtectedIp` — loopback,
  `ADMIN_TRUSTED_IPS` ở `.env`, IP phiên admin đăng ký lúc đăng nhập; trước chỉ miễn khi `NODE_ENV=development`) → bàn
  `adb reverse` không còn ăn 403 dù môi trường nào; `/auth/login` và `/auth/me` trả thêm **`currentClientIp`** (client không
  đọc, bỏ qua); `maintenance.manager` ghi lịch sử bảo trì vào bảng mới và **bảo trì tức thì mặc định là KHẨN CẤP** (phát
  broadcast tới client); `.env.example` thêm `ADMIN_TRUSTED_IPS` (có mặc định, không bắt buộc). `package.json` **không đổi**
  → không `npm install`. Phần còn lại là AIOps (`anomaly.detector`, `feature.collector`), admin, test backend.
- Migration **`database/24`** (`aiops_incident.actor_role`) và **`25`** (bảng `maintenance_history`): **chính backend tự áp
  qua `initTable()` lúc khởi động** (`ALTER … ADD COLUMN IF NOT EXISTS`, `CREATE TABLE IF NOT EXISTS`) — client **không chạy
  SQL nào**; đo CSDL dev ngay sau `npm run dev` (chạy nền theo lựa chọn người dùng): cột và bảng **có**, 0 hàng. `schema.prisma`
  thêm `actor_role` nhưng `grep` **0** chỗ dùng `prisma.aiops_incident` (AIOps đi qua `pool`) → **không `prisma generate`**
  (người dùng chốt; client Prisma cũ thiếu một cột không ai truy vấn — vô hại).
- ⚠️ **`.gitignore` gốc của `main` thêm lại `Test/` trần** (dòng 12; ý backend: ẩn `Test/` ở gốc repo — **25** script của
  NPBao từ `b147feeb`, cộng 3 ở `scratch/` cùng commit; đếm tách bằng `git ls-tree` 2026-10-11 — nhưng chúng **đang được
  theo dõi** nên ignore không có tác dụng gì với họ). Hai tệp AIOps lớn (`anomaly.detector` +356, `feature.collector` +121)
  chỉ `grep` dòng chạm client: vector auth nay **loại 401 ở `/auth/refresh`** khỏi phép đếm (đường bình thường của client,
  từng gây 403 cả bàn thử 2026-10-03); không đọc trọn. Vì `core.ignorecase=true`,
  dòng ấy khớp lại `src/Client-app/test/…` (`git check-ignore --no-index` trả `.gitignore:12:Test/`) — đúng lỗi client đã gỡ
  2026-09-21, tái phát theo đường gộp. Client neo thành **`/Test/`** cùng ngày (người dùng chốt; `scratch/` giữ nguyên) kèm
  chú thích và câu kiểm; quy tắc 6 `CLAUDE.md` cập nhật. ⚠️ Trên NTFS `src/Client-app/Test` và `test` là **một** thư mục —
  `ls -d src/*/Test` in ra nó không phải thư mục lạ.
- `Project.md`: §3.3 (dòng 377–389) **nguyên** → đơn 42 chưa trả lời, `Project.md:1961` vẫn `core/constants/app_router.dart`
  (đã thêm vào phụ lục đơn 42 cùng ngày); §16 mới *Quy chuẩn kiểm thử 2 tầng* (nguồn `docs/Rule_Project/testing-guidelines.md`,
  tự nhận phạm vi cả `src/Client-app`, ví dụ toàn React) — đọc, **chưa cần đổi gì** phía client; §17 i18n Admin-web. `ls CAN-LAM/`
  vẫn **41 · 42** · `CLIENT_INTEGRATION_GUIDE.md` + README.
- Cùng ngày, trước gộp: đơn 42 sửa *28 → 29 test quét* + phụ lục ba chỗ (`3a929cb6`); xoá `src/Client-app/analyze_output.txt`
  (`bb60b0c0`, người dùng chốt). Nghiệm thu OnePlus (việc 1 của thứ tự 2026-10-11) **chưa làm** — không máy nào cắm lúc đó.
- **Ba quyết định người dùng sau lượt soát (2026-10-11 trưa):** (1) `testing-guidelines.md` §4.3 tả client có *"huy hiệu Premium
  trên AppBar đổi màu vàng khi nhận socket"* — **không có** trong mã → thêm **hàng thứ tư** phụ lục đơn 42 kèm câu thay thế;
  (2) **bảo trì khẩn cấp**: backend phát `user.notification` (client cố ý không nghe từ 2026-09-30) + `system.broadcast`
  (`io.emit` tới mọi socket, client không dịch) rồi trả **503 `code: MAINTENANCE_MODE`** + `Retry-After: 60` cho mọi request
  người dùng (middleware không đổi ở lượt này; `/auth/login` đi qua rồi `auth.service` từ chối người dùng thường) — client hiện:
  đăng nhập hiện đúng `message` của server, đồng bộ rơi `transportFailed` (im lặng, giãn cách), không dải báo → **để nguyên**,
  ghi mục ngỏ **G89** `CLIENT_APP_KNOWN_GAPS.md`; (3) `Project.md` §16 kiểm thử 2 tầng → **không phản hồi**, chỉ ghi nhận.

### 🗂️ Dọn vị trí tệp theo luật mục 8 + test quét 25 (2026-10-10 khuya, 12 task xong, chưa push)

Trả nợ **G88 gạch 7** (+ ba chỗ cùng luật đo thêm). Spec `docs/superpowers/specs/2026-10-10-don-vi-tri-tep-theo-luat-design.md`
(bốn quyết định của người dùng ở mục 0); kế hoạch 12 task `plans/2026-10-10-don-vi-tri-tep-theo-luat.md` (gitignore), thi công
bằng **agent con mỗi task** (người dùng chọn), commit `b1a8cbd7` → `e2ab224c` + commit tài liệu.
**Không đổi hành vi, không nghiệm thu máy thật riêng.** 19 tệp dời + 2 tách + 11 test dời, `git mv` một commit mỗi nhóm;
import tính lại bằng script (lib dùng import tương đối 100 %). `spike_sql` gỡ (bảng đo 9.30 giữ), `spike_c4` miễn trừ tới sau C4.
`buoc_dang_xuat` ở lại `core/auth` thành hàng luật *"kiểu thuần hạ tầng core cần"*; `bill_recurrence` về `features/bill/domain`
(tiền lệ `bill_pay_status`; `sync_engine` import features 6 → 7). **Test quét 25** `test/core/ui/vi_tri_tep_theo_luat_test.dart`:
sáu luật + ratchet `core → features` (`conChoCoreImport` 12 tệp / **37** dòng hạ tầng; điểm ghép **138** không trần — DI 82 ·
router 54 · `chay_nen` 2; tổng **175**. Spec / kế hoạch đoán 172 / 135 vì đếm thiếu hai import `_impl` của DI và import
`current_account` của router, nay trỏ vào `features/`). `flutter test` **6617/6617** (+9 skip — −6 `spike_sql_test` ·
−1 `widget_test` placeholder · +3 quét 25; trùng số với mốc 6617 của đợt bịt điểm rò dưới là tình cờ) · analyze **20**.
Cây mới đếm ở mục 3 `docs/KIEN_TRUC_CLIENT_APP.md` (lib 546 · test 595 · core 124 · features 408).

### 🧱 Bịt điểm rò kiến trúc Client-app (2026-10-10, 15 task xong, chưa push)

Sau bản đánh giá kiến trúc cùng ngày, người dùng chọn **giữ** feature-first ba tầng + hàm thuần + test quét và chỉ bịt bốn
chỗ méo đo được. Spec `docs/superpowers/specs/2026-10-10-bit-diem-ro-kien-truc-client-design.md` (duyệt từng phần);
kế hoạch 15 task `plans/2026-10-10-bit-diem-ro-kien-truc-client.md` (gitignore), thi công bằng **agent con mỗi task**
(người dùng chọn), sổ theo dõi `.superpowers/sdd/2026-10-10-bit-diem-ro-kien-truc-client/progress.md` (gitignore, các
phán quyết R1–R16). **Người dùng không thấy gì khác** — so ảnh 23 màn trước/sau trên máy ảo: 18 ảnh khác 0 px, phần còn
lại giải thích được (chữ "N phút trước", lệch cuộn); OnePlus chưa đo. Tài liệu mới: **`docs/KIEN_TRUC_CLIENT_APP.md`**.

| Việc | Đã làm | Chốt bằng |
|---|---|---|
| 1. UI thôi gọi CSDL | 17 tệp `presentation` đọc qua repository (11 lối chuyển tiếp `*Rows` / `getById` / `ghiPhanHoi` — còn 10 sau đợt Hoá đơn 2026-10-14, `BillRepository.getById` nay trả `BillEntity`; còn **4** từ đợt Entity Giao dịch + Ví 2026-10-14; **0** từ đợt Entity Danh mục 2026-10-15, đếm bằng máy), cổng `ThongBaoRepository` (`features/notification/data/repositories/`; trước 2026-10-15 là `ThongBaoNguon` ở `core/notification/`), lớp `GanDanhMucNguon` | **test quét 22** `test/core/ui/presentation_khong_cham_csdl_test.dart`, `conCho` rỗng |
| 2. Tách hai trang | `analytics_page` 4.208 → **339** dòng + 14 tệp `widgets/phan_tich/`; `add_transaction_page` 3.107 → **2.007** + 7 tệp `widgets/them_giao_dich/` (spec ước ~1.800 — R15) | **test quét 23** `tep_presentation_khong_qua_dai_test.dart`, trần 1.200, `mienTru` 5 tệp chỉ giảm |
| 3. Rút điều phối phiên | `PhienDieuPhoi` / `PhienDieuPhoiThat` (`core/auth/`, hook hàm); `AuthBloc` 560 → **377** dòng (kể docstring đầu lớp), `sl<` 23 → **0**; bỏ tham số `defaultAccountDataInitializer` (R3) | **test quét 24** `test/features/auth/auth_bloc_khong_sl_test.dart`; chủ sở hữu `start()` (quét 4) chuyển sang `phien_dieu_phoi_that.dart` |
| 4. CI + tài liệu | `.github/workflows/client-app.yml` — analyze + đếm ≤ `MUC_NEN` 20 + toàn bộ `flutter test`, Ubuntu, `TZ=Asia/Ho_Chi_Minh`, test đỏ in thành annotation; xanh trên GitHub lượt 3. Tài liệu kiến trúc, đơn **CAN-LAM 42** (`Project.md` §3.3), **G88** | lượt CI xanh |

Số đo trước → sau (cùng cách đếm): `sl<AppDatabase>` ở `presentation/` **29 → 0**; tệp `presentation` > 1.200 dòng
**6 → 5**; `flutter test` **6587 → 6617** (+9 skip; +3 ca tiền đề ở đợt sửa cuối; **6618** sau khi form hoá đơn thôi cho chọn nhóm danh mục; **6621** sau gói dọn nợ nhỏ: +3 ca), `flutter analyze` **20 → 20**; workflow CI **0 → 1**. `core` import
`features/` 172 dòng, 36 ở hạ tầng — **không đổi** (nợ G88 (4)). *(Sau đợt dọn vị trí tệp cùng ngày: 175 / 37 — khối 🗂️ trên.)*

- ⚠️ **Hai số thứ tự test quét bị dùng hai lần ở số 14** (`ai_edge_khong_tinh_test`, `dau_tien_mot_noi_test` — cả hai
  docstring ghi *"thứ mười bốn"*), nên dãy 1–24 phủ **25** tệp (1–25 phủ **26** từ đợt dọn vị trí tệp; 1–26 phủ **27** từ C4; 1–27 phủ **28** từ 2026-10-14), cộng **3** tệp cùng khuôn không đánh số, tổng **31** (đếm 2026-10-14); bảng đủ ở mục 6
  `docs/KIEN_TRUC_CLIENT_APP.md`. Test quét mới thì lấy số **28** trở đi (27 là `presentation_domain_khong_kieu_drift_test`, 2026-10-14; 26 là test quét C4, 25 là `vi_tri_tep_theo_luat_test`, 2026-10-10), và đếm lại bảng.
- ⚠️ **Trang đọc ví phải viết trên một dòng** `sl<WalletRepository>().getActive(…)` / `.getAll(` /
  `.watchAll(` (đổi tên từ `…Rows` ngày 2026-10-14, đợt Entity Giao dịch + Ví) — `wallet_picker_sources_test` nhận diện theo chuỗi; tệp nhắc `WalletRepository` mà có dòng `.getAll(` / `.watchAll(` thì `tepDocViQuaTruong` của quét 2 bắt.
- ⚠️ **Test dựng trang có đọc qua DI** phải gọi `dangKyNguonDocGia(db)` (`test/helpers/nguon_doc_gia.dart`); test AuthBloc
  muốn kiểm thứ tự mở phiên phải dựng `PhienDieuPhoiThat` (helper `phien()`), `AuthBloc` trần = không điều phối gì.
- ✅ Form hoá đơn từng **giữ** danh sách danh mục gồm cả hàng **nhóm** (R8); người dùng chốt cùng ngày: **không** cho chọn
  nhóm — hai form đọc `selectableChildren`, lối `getCategoryRows` gỡ, hoá đơn cũ gắn nhóm phải chọn lại khi sửa.
- Còn mở: ~~nghiệm thu OnePlus của đợt~~ (✅ mười màn đo trên **Realme** 2026-10-11 — khối 📱 đầu mục 14); minor hoãn ghi trong sổ theo dõi (thứ tự import, `ignore_for_file:
  use_key_in_widget_constructors` ở 14 tệp `phan_tich/` — R13, regex quét 22/24 không bắt `GetIt.I`).

### ⚡ Tự chuyển tiền chạy nền — mở lại G22 (2026-10-10)

Người dùng mở lại G22: **tự trả hoá đơn và trích mục tiêu chạy cả khi app đóng** (Android), lượt nền **đồng bộ** luôn.
Spec `docs/superpowers/specs/2026-10-10-tu-chuyen-tien-chay-nen-design.md` (duyệt từng phần); kế hoạch 10 task
`plans/2026-10-10-tu-chuyen-tien-chay-nen.md` (gitignore). Giao dịch vốn đã ghi theo mốc kỳ, nên thứ người dùng thấy
khác là **thông báo đúng lúc** và **máy khác thấy ngay**.

- **Luồng:** cuối mỗi lượt quét, `LichNen.henNeuDoi` (`lib/core/nen/lich_nen.dart`) tính lịch kế — từ 2026-10-16 (G88 gạch 4) **gộp** hai phần bằng `gopLichNen`: `mocTuTraNen` (`features/bill/domain/moc_tu_tra_nen.dart`; hoá đơn tự trả: ngày đến hạn lúc **giờ nhắc chung**) và `mocTrichNen` (`features/goal/domain/moc_trich_nen.dart`; kỳ trích: `kyKeTiep`), DI chọn phần theo quyền gói; trước đó là một hàm `lichNenKeTiep` ở `core/nen` — mốc **tương
  lai** gần nhất (sớm nhất giữa các phần) + cờ `coTuDong` — và chỉ khi
  lịch **đổi** mới gửi `henNen` qua kênh `flowmoney/tu_chuyen_tien`. `TuChuyenTien.kt` hẹn WorkManager một-lần (theo mốc)
  + định kỳ 6 giờ. `TuChuyenTienWorker`: app đang mở → `quetNgay` vào engine của app và **chờ**; app đóng → `FlutterEngine`
  headless chạy `chayNenTuChuyenTien` (`main.dart`, `@pragma`) → `chayNen()` (`lib/core/nen/chay_nen.dart`) →
  `setupDependencies(cheDoNen: true)` → `LuotNen` (gói → nhật ký → `syncMotLuot` → `scan` → `syncMotLuot`) → `nenXong`
  kèm mốc kế; worker hẹn lượt kế bằng **APPEND_OR_REPLACE**.
- **Năm chốt hỏng im lặng:** (1) `GoiRepository.datTaiKhoan` **trước** khi quét ở nền — `coQuyenNen` trả `true` khi gói
  chưa có tài khoản, thiếu là Basic được tự trả (đường trong app: hook `datGoi` của `moPhienCucBo`, G93 2026-10-14); (2) lượt nền **không tự `henNen`** — `REPLACE` lên chính công việc
  đang chạy là WorkManager huỷ nó; (3) `noiBoNgheKetQuaDay()` (nay ở cuối `lib/core/di/injection_container.dart`, từ 2026-10-16; trước đó `lib/core/sync/`) gọi ở **cả** `main.dart` lẫn
  `chay_nen.dart` — thiếu ở nền là `BILL_ALREADY_PAID` về không ai gỡ; (4) ở nền `AuthInterceptor(cheDoNen: true)`
  **không** làm mới / xoá token — app và nền cùng làm mới một refresh token là backend đếm dùng lại token; (5) khoá thuê
  `khoa_tu_chuyen_tiens` (schema **v30**, cục bộ) lấy bằng **một câu `UPDATE`** — khoá tệp không chặn hai isolate cùng
  tiến trình; `busy_timeout = 5000` ở `connection/native.dart`.
- **Hai máy cùng trích một kỳ:** khoản trích mang id tất định `idKhoanTrichTuDong` (UUID v5 của mục tiêu + mốc **UTC**)
  → server một hàng; hàng cùng id đã có (kể cả xoá mềm) → `KyDaTrichException`, không trừ tiền, không sự kiện, chỉ đẩy
  mốc. `autoDepositLastRun` nay ghi **cùng giao tác** với khoản nạp (`depositToGoal(mocChayMoi:)`). Không cần backend.
- **Chữ (chỉ Android, `coChayNen`):** bỏ lời nhắc *"Đến kỳ trích tự động… Mở app"*; nhắc tự trả *"…sẽ được tự trả"*;
  `goiYTuTra(chayNen:)` thay hằng `kBillAutoPayHint`; ô giờ trích *"Tiền được chuyển gần giờ này; máy đang ngủ sâu thì
  có thể muộn hơn"*. iOS giữ nguyên.
- **Giới hạn:** giờ không chính xác tới phút; Realme force-stop huỷ WorkManager; ca *trích phần còn thiếu* ở hai máy có
  số liệu khác nhau → LWW giữ một số tiền.
- ✅ **Nghiệm thu Realme + máy ảo 2026-10-11** — khối 📱 đầu mục 14, bảng ở §8.1 spec.

### ⚡ Mở app không chờ mạng — G86 · thẻ hoá đơn 360 dp — G52 · kỳ hoá đơn trùng — G87 (2026-10-09)

C4 giọng nói **hoãn** (người dùng: *"làm phần khác trước đi"*) — ba lối còn treo: đo 20 câu trước · lối A Android ·
lối B Gemma nghe; xem bàn giao.

- **G86** — người dùng báo *"khi vào phải đợi vài giây mới hiện thông tin"*. `AuthBloc._onAuthCheckRequested` nay chạy
  phần **không chạm mạng** trước (người dùng đã lưu → `idaccount` → dọn tài khoản khác → `cat_*` → **bộ quét thông báo**,
  gồm nhập hàng chờ D1 / biên lai / phiên ngân hàng, chuông, quá hạn, tự trả, tự trích) rồi **phát `AuthSuccess`**; sau đó
  mới `verifySession()`: phiên chết → `_dungMoiThuCuaPhien` + đăng xuất; hợp lệ / không rõ → đọc lại người dùng (thẻ chờ
  xoá, phát lại khi đổi) → socket → SyncEngine. Sau mỗi `await` kiểm `_vanLaPhien(user)` (lỗi có sẵn: đăng xuất lúc đang
  chờ server bị đè lại). ⚠️ Đổi so với trước: phiên chết vẫn **dọn dữ liệu tài khoản khác** và **chạy một lượt quét cục
  bộ** trước khi bị đẩy ra (trước đây không làm gì) — người dùng chấp nhận. Nhánh `verifySession` ở các spec viết trước
  2026-10-09 (vd. §4.3 / dòng *"Mở app"* spec cưỡng chế đăng xuất) tả thứ tự cũ: *xác minh rồi mới `AuthSuccess`*.
- **G52** — dòng *danh mục • ví • Tự trả* của thẻ hoá đơn bị cắt ở 360 dp (chip cùng hàng); nay trải rộng dưới chip.
- **G87** — kỳ hoá đơn trùng (cùng gốc chuỗi, cùng hạn) sống lại sau xung đột `BILL_ALREADY_PAID` vì Pull cùng chu kỳ
  ghi đè lệnh xoá; bộ tự trả trừ tiền từng kỳ trùng (Netflix 05/10 trừ 3 lần trên server dev). Nay `gopKyTrung` chạy
  đầu lượt quét **chỉ sau một lần kéo về thành công** (`soLanKeoVeXong`) + chốt trong `payBill` + bộ tự trả bỏ qua kỳ trùng. Mục 6.8 `BILL_DOCUMENTATION.md`.


### 🔒 Phân quyền tính năng theo gói — phía client (2026-10-08 khuya, mã xong, nghiệm thu OnePlus đạt)

Bước 5 của đơn 39. Spec `docs/superpowers/specs/2026-10-08-phan-quyen-tinh-nang-client-design.md` (người dùng duyệt),
kế hoạch 10 task (gitignore), tài liệu **`docs/PREMIUM_FEATURE.md` mục 8**. Client nay thi hành đủ **11 quyền + 5 trần**
của `/payment/subscription-info` (bản backend viết sẵn: 2 quyền, 3 trần, ba lỗi). Một định nghĩa **`duocDung`**
(`premium/domain/quyen_tinh_nang.dart`, `enum MaQuyen`): Premium còn hạn → mở; bảng là của Basic
(`!laPremium(nhanLuc)` — ⚠️ **không** xét `loai`, server trả gói gốc) và có khoá → theo khoá; còn lại → mặc định
(**mở**, trừ ba quyền AI). Bốn cửa: `GoiCubit.coQuyen` / `context.coQuyen` trong cây widget; `coQuyenNen` cho bộ chạy
nền + cửa nhập (bỏ lượt, không ghi gì); `redirectTaoTheoGoi` thêm `/bills/add`, `/categories/*/new`;
`redirectTheoQuyen` ở `/export-report`; màn Nâng cấp nhận `?quyen=`. Widget khoá `the_khoa_quyen.dart` theo ba màn
Stitch người dùng xác nhận. Ba lỗi đóng: bảng không xét hạn offline · đếm danh mục riêng tính 13 bản sao mặc định
(`laBanSaoMacDinh`) · đếm hoá đơn tính kỳ `Skipped` (`conPhaiTra`). Test quét `lib/` thứ **21**. Không đổi schema,
không đổi payload. ✅ **Nghiệm thu OnePlus đạt** (tài khoản Basic mới `thuquyen1`, bảng mục 8.7 `PREMIUM_FEATURE.md`): trần hoá đơn / danh mục riêng, sáu chỗ khoá, admin gạt `cashflow_forecast` → khối mở trong ≤ 2 s qua socket, gạt lại khoá trong ≤ 3 s. Lượt đo bắt **hai lỗi, đã sửa**: nút tải trang Phân tích đi route thứ hai `/analytics/export` không có cửa quyền (`7b180f8d`), thẻ khoá giãn hết màn ở Cài đặt AI (`154f3963`).

### 🔀 Gộp `main` @ `0eb4a05f` · áp `database/21–23` · G67 mốc theo giờ-server (2026-10-08 tối)

- Gộp PR #127 không xung đột (backend đóng đơn 39 — phân quyền tính năng động, và đơn 40 — migration 21). Backend tự sửa
  7 tệp `src/Client-app` (Premium: trần hoá đơn / danh mục riêng, `quyenTinhNang`, `GoiCubit.duocDung…`). Chi tiết
  (chuyển từ hàng *Việc thuộc backend* `CLAUDE.md` khi dọn tệp ấy 2026-10-13): đơn 39 = bảng `feature` +
  `account_type_permission`, Admin-web `/permissions`, socket `account.permissions_updated` = `RealtimeEvent.taiKhoanNangCap`;
  đơn 40 = `database/21` (trigger + DEFAULT `Server_update_at` về UTC); `DA-XONG/` khi ấy 58 tệp. Bảy tệp backend sửa:
  `TranGoi` thêm `hoaDon` (3) · `danhMucRieng` (5), trần thành `int?` (`null` từ server = không giới hạn);
  `TrangThaiGoi.quyenTinhNang` đọc `features`; sáu getter `GoiCubit.duocDung…` khi ấy chưa chặn gì và `redirectTaoTheoGoi`
  chưa có route hoá đơn / danh mục — ✅ client làm trọn khuya cùng ngày (getter bỏ hết, thay bằng `duocDung` + `MaQuyen`).
  ⚠️ Tệp 23 ghi `created_at` / `updated_at` bảng phân quyền bằng `NOW()` = giờ phiên `Asia/Bangkok` (chỉ cột kiểm toán, vô hại).
- CSDL dev áp `database/21–23` (cho phép đích danh) + `prisma generate`; `/subscription-info` trả `limits` + `features`.
- ✅ **G67 đóng:** mốc kéo về nay từ `maxSince` của server (`core/sync/moc_keo_ve.dart`), khoá lưu
  `sync_last_pull_v2_<id>` ép kéo toàn bộ một lần. Nghiệm thu hai máy ảo (tài khoản 27) đạt hai lượt; lượt một lộ mốc
  "nhỏ nhất" neo vào bảng lâu không đổi (đổi sang lớn nhất + kẹp) và **G85** — vá neo sau khi ghi sổ làm neo nuốt giao
  dịch của máy kia ở ví seed (nay vá trước). Mục G67, G85 `CLIENT_APP_KNOWN_GAPS.md`.
- Bản release thôi in số tiền / tham số mô hình ra logcat (`[Quet][Gemma]`, `PhienMotLoiGoi`).

### 📷 A5 — nút Quét đọc hoá đơn / biên lai + tách khoản chi theo danh mục (2026-10-08, mã xong, chờ nghiệm thu)

Spec `docs/superpowers/specs/2026-10-07-a5-quet-hoa-don-bien-lai-design.md` (người dùng duyệt; thêm mục 11 tách +
11.2b chọn món cùng ngày), kế hoạch 14 task `plans/2026-10-08-a5-quet-va-tach-danh-muc.md` (gitignore), tài liệu
`docs/QUET_ANH_FEATURE.md`. Nút **Quét** Trang chủ (thôi toast *đang phát triển*) → sheet Chụp / Chọn ảnh
(`image_picker`, gói chính thức) → màn `/quet` *Đang đọc ảnh…* (ML Kit → `docAnhQuet`, AI lấp ô thiếu khi Premium) →
form điền sẵn khoá `quet:`. Form Thêm giao dịch có thêm **tách khoản chi theo danh mục** (mọi khoản chi mới) và, với
ảnh hoá đơn, **tick từng món**; Lưu ghi N giao dịch trong **một** giao tác, một toast. Không đổi schema (v29), không đổi
payload. Test quét `lib/` thứ **20** (`image_picker` một nơi). Bản `--release` dựng được (224,9 MB). Còn: nghiệm thu
Realme với ≥ 5 hoá đơn giấy người dùng chụp (Task 14); A5b (app đoán danh mục từng món) sau bảng đo.


### 🔀 Gộp `main` @ `8bbdd97` (2026-09-27, **fast-forward** — không có commit gộp) — backend đóng đơn chatbot, banner Module Bank, `gemini-3.8-flash`

Ba commit NPBao ngày 2026-09-27 (`eceb6c9`, `c5526f8`, `69a5f91`), **không đụng `src/Client-app`**; nhánh `TranQuangDat`
là tổ tiên của `main` nên gộp là fast-forward. Backend đóng đơn `CHATBOT_AI_SOAT_SAU_422DEBF.md` ở `eceb6c9` và chuyển
sang `DA-XONG/` (nay **43** tệp + mục lục, đếm 2026-09-27). Client soát bằng mã cùng ngày — dòng "client soát" ở đầu đơn:

- **8/9 mục xong.** Lệnh nghiệm thu mục 1 và 5 ra 0 dòng; mục 2 bốn chỗ cùng 🟢; mục 3 backend chọn lối *cả hai* —
  `delta` mang cả `text` lẫn `content`, `GET /snapshot` thêm alias `/financial-health`, nhận `history` lẫn
  `conversationHistory` — và sửa `ChatbotAI.md` + `ChatbotAI_Moblie.md` theo; mục 4 **Redis token-bucket** (Lua, rơi về
  bộ nhớ khi Redis chưa `ready`), **circuit breaker** (5 lỗi / 60 s → OPEN 30 s → HALF-OPEN) và **snapshot cache**
  (`cache:snapshot:{id}`, TTL 120 s) nay có thật; mục 6 đủ; 7.1 `Math.abs` ở tổng chi, top danh mục, 50/30/20, so hai kỳ
  và tool, test thêm ca số âm; 7.2 mẫu số động theo giao dịch đầu tiên (⚠️ kẹp sàn **14 ngày** thay vì trả `null` như
  `cuaSoNhinLai`); 7.3 fallback thành thông báo minh bạch, `done` mang `{fallback: true, reason}` (vẫn phát dạng `delta`
  thường); 7.5 Admin-web đọc `text ?? content`, gọi `/snapshot`; 7.6 `CloudDeploy.md` và `Project.md` ghi `npm install`;
  mục 8 backend chọn **sửa** — banner ⏸️ ở cả năm tệp (`Project.md:993, 1075`, mục 3 `progress/Client-app.md`, §8
  `Rule_project.md`, `progress/Backend.md:74`, đầu `docs/Bank/Client-app.md`).
- ✅ **`npm install` đã chạy trong `src/Backend`** theo cho phép đích danh của người dùng (chỉ thiếu
  `@google/generative-ai`; `ioredis`, `express-rate-limit` đã có). `chatbot.service.js` nạp được. Redis **không** bắt buộc.
  Bốn tệp test đơn vị của chatbot (`tests/unit/`) chạy **25/25** xanh — ⚠️ chúng viết bằng **`node:test`** (`npm test` =
  `node --test`); gọi bằng `jest` thì cả bốn báo *"must contain at least one test"*, và hook `rtk` nuốt sạch output của
  jest — phải `rtk proxy` hoặc ghi ra tệp.
- **Đo thật** `generateSnapshot(10, {bypassCache: true})` sau sửa: FHS **57**, quỹ khẩn cấp **12,9 tháng**, top danh mục
  giảm dần (Di chuyển 42 % · Chi khác 36 % · Mua sắm 7 %) — trước `eceb6c9` các số này là 0 / âm / đảo; truy vấn 7.1
  chạy lại vẫn 23/23 `Chi` âm, 6/6 `Thu` dương. Cùng phép đo lộ **hai lỗi mới**: `overBudgetAlerts` không lọc ngân sách
  hết hạn nên *"Di chuyển"* báo **hai** dòng (143 % và 570 %); 50/30/20 xếp bằng từ khoá tên danh mục nên *"Di chuyển"*
  và *"Chi khác"* rơi ngoài cả ba nhóm — cơ cấu ra `0 % / 6 % / 0 %` trong khi hai danh mục ấy chiếm 78 % chi.
- **Chưa xong / mới lệch → đơn mới `CAN-LAM/CHATBOT_AI_CON_LECH_SAU_8BBDD97.md`** (người dùng chọn viết đơn): tên mô hình
  Gemini của chatbot mang **ba** phiên bản (2.0 / 2.5 / 3.8 — `69a5f91` chỉ đổi hai chỗ; client không kiểm được
  `gemini-3.8-flash` có tồn tại); 7.4 hằng nợ chưa sửa (`debtToIncomeRatio: 0.1`, `hasHighInterestDebt: false`) mà
  `Project.md:2744` vẫn kể là chỉ số; `ChatbotAI.md:113` vẫn hứa "khử toàn bộ tên riêng, làm tròn số" (tool gửi số chính
  xác; che tên cần `userName` mà năm chỗ gọi `maskPII` không truyền); `Project.md:2758` vẫn "2 endpoint" với
  `GET /financial-health`; `ChatbotAI_Moblie.md` chưa tả `done.fallback`; nhánh lỗi `generateSnapshot` vẫn trả FHS **65**
  + quỹ **1,5 tháng** cứng; và hai lỗi đo được ở trên.
- Tài liệu client sửa theo: hàng backend `CLAUDE.md`; đường dẫn `CAN-LAM/` → `DA-XONG/` ở `AI_AGENT_ARCHITECTURE.md`
  (kèm phạm vi `maskPII` mới), `AI_ARCHITECTURE_REVIEW.md`, `PROGRESS-BACKEND.md`, hai đơn `DA-XONG/` (đơn bỏ liên kết
  ngân hàng ghi backend đã sửa năm chỗ), hai plan 2026-09-21. Mã client **không đổi**; `flutter test` **3824/3824** (3
  skip), `flutter analyze` **26** — mức nền. Người dùng dặn *"soát file xong thì dừng"* — ba việc còn lại của bàn giao
  (bộ câu hỏi thật + spike SQL · tính năng biến động số dư · chế độ trực tuyến) **chưa mở** — *rồi cùng chiều người dùng
  mở việc đầu*: ✅ **đo bộ câu hỏi MỚI 22 câu trên Realme** (mục **9.29** `AI_EDGE_FEATURE.md`; tự soạn, hoàn toàn khác bộ
  cũ vì app không lưu lịch sử chat): **15 ✅ · 3 ◐ · 4 ✗ · bịa 0**; hai lỗi tool (trần 4 hàng tổng kết, hoá đơn thiếu ngày
  đến hạn), ba lỗi định tuyến/tham số, chắn oan 0. `npm install`, build release từ HEAD (`006cb1b6…`) và cài lên Realme
  cùng lượt — bản trên máy trước đó là của lần 13. Rồi ✅ **spike E2B sinh SQL** (mục **9.30**) trên 12 câu: **0 đúng
  hẳn · 2 do may · 10 sai, 6 sai im lặng**; đường đo giữ trong repo sau `--dart-define=SPIKE_SQL=true`
  (`ai_chat/spike/spike_sql.dart` + 6 ca test) *(gỡ 2026-10-10)*, bản thường không mang. Người dùng chốt: không SQL, sửa hai lỗi (a) trước
  → ✅ **mục 9.31**: hàng hoá đơn mang *Đến hạn* (E8 ✅), tổng kết trả danh mục ít nhất + nhãn hai đầu + *Số danh mục*
  (E3 hết lỗi tool, còn lỗi mô hình chọn sai đầu). Kế: spec **tool truy vấn tổng quát có hàng rào** (có tham số *chọn*).
- ✅ **Tool truy vấn giao dịch — mã xong cùng ngày, 🛑 cổng E chưa đo** (mục **9.32** `AI_EDGE_FEATURE.md`; spec
  `specs/2026-09-27-tool-truy-van-giao-dich-design.md` đã duyệt; kế hoạch 10 task thi công inline, Task 1–9, một commit mỗi
  task `60037b5` → `960addb`): `truy_van_giao_dich` **thay** cả `tim_giao_dich` lẫn `tong_ket_thu_chi_ky` — 8 tham số cũ +
  `gop` (khong · danh_muc · vi) + `chon` (nhieu_nhat · it_nhat); `gopGiaoDich` ở `transaction/domain`, `hangNhomGiaoDich`;
  `chon` bốn mã cho `danh_sach_ngan_sach`; ba luật mới của bộ chỉnh tham số (chọn · gộp · hai chiều) + `chinhThamSoNganSach`;
  `BoCongCu` **sáu** tool; ví dụ định tuyến viết lại. Người dùng hỏi giữa chừng có nên chuyển sang SQL agent / thư viện
  nhúng — trả lời **không** bằng số đo 9.30, họ chốt giữ thiết kế tool. `tools_json` **5.633** đo lại trên Realme, hằng
  trần đặt lại (`e7add53`). Không đổi schema, payload, `pubspec`. 🛑 **Cổng E lần 1 (Task 10, Realme 19:06–19:50, 0 sập)
  CHƯA ĐẠT thiếu đúng một câu**: 34 câu cổng D — A 8/8 · B 3/4 · C tool **20/20** · tham số 18/20 · nội dung 18/20 · SAI 0 ·
  ĐC3 ✅ (bằng lần 13 về tổng số, nhưng **C13 lên, C9 và C16 tụt** — mô hình điền thừa `chon` cho câu liệt kê); 22 câu mới
  **18 ✅ · 2 ◐ · 2 ✗ · bịa 0** (cần ≥ 19) — **bốn câu đích E3 · E5 · E15 · E18 đều đúng**, tụt E13 (một lời gọi thay vì hai
  kỳ), E11 (không nói "không có"); lần đầu có ca **chắn oan** trên máy thật (E15, bẫy 4.49, mẫu câu cứu). Hai câu người dùng tự hỏi sau buổi đo lộ thêm **bẫy 4.50** (`kiemTen` chặn oan *"danh mục đã đặt ngân sách bao gồm…"*) và một
  tool thiếu (*"danh mục chưa đặt ngân sách"* → mô hình nói SAI "không có"). Rồi người dùng chọn ba việc; ✅ **vòng sửa 1** xong cùng tối (luật 10 gỡ `chon` thừa · chữ kỳ "đầu năm" · `chon` cho
  tool mục tiêu · `doiTuongRong`; `tools_json` 5.938): đo lại E11 ✅ C9 ✅ E5 ✅ C16 ◐ → 22 câu mới **19 ✅**, dòng ≥ 19 đạt;
  chưa chạy lại trọn 56. ✅ **Vòng sửa 2** cùng đêm (spec `2026-09-27-chan-oan-4-49-4-50-va-chon-chua-dat-design.md`, `211b3f8`): **4.49** gán nhãn ngược xét theo vế, **4.50** từ chức năng `kiemTen`, **`chon=chua_dat`** cho tool ngân sách qua `deXuatTuKho` (một nguồn với thẻ Chưa đặt ngân sách); đo lại E15 · "chưa đặt" · "đã đặt" đều ✅; `tools_json` 6.031; `flutter test` 3888/3888, analyze 26. Còn E13 và chưa chạy lại trọn 56 câu. 📝 **Rà toàn diện tool còn thiếu** cùng đêm: 13 loại câu
  chưa trả lời được → spec `2026-09-27-mo-rong-tool-tro-ly-ai-bon-nhom-design.md` (người dùng duyệt bốn phần, lối gộp) + kế hoạch
  12 task / ba lát (gitignore) — **chưa thi công**; bàn giao ở `C:/Users/tadd1/AppData/Local/Temp/flowmoney-handoff-2026-09-27-sau-cong-e.md`. ⚠️ Bẫy đo: `ps -ef` của Git Bash không thấy
  script `nohup`, hai bản đo chồng nhau làm bật khỏi màn chat — kiểm/diệt bằng PowerShell `Get-CimInstance Win32_Process`.

### 🛑 Trợ lý AI — lát 1 mở rộng bộ tool (2026-09-28): mã xong, đo 4/7 trên OnePlus

Thi công kế hoạch `docs/superpowers/plans/2026-09-27-mo-rong-tool-tro-ly-ai.md` Task 1–5 (commit `06b5cfb` →
`fc00bb9`, chưa push). Chi tiết, bảng đo ba cột và năm hướng sửa: mục **9.33** `docs/AI_EDGE_FEATURE.md`.

- ✅ **Kỳ tự do và so hai kỳ chạy**: *tháng 8 · từ 1/9 đến 15/9 · 3 tháng gần nhất* đều ra đúng khoảng (bộ chỉnh luật
  11 đè tham số của mô hình); E13 *"nhiều hơn hay ít hơn tháng trước"* ra `so_voi=ky_truoc`.
- 🛑 **Tool `du_bao_dong_tien` không được gọi lần nào** ở ba câu đích (câu 16–17 chặng 3 và *"30 ngày tới phải chi
  gì"*) — mô hình chọn tool ví, tool hoá đơn, tool giao dịch. Một câu **SAI** (*"Không có dữ liệu về ví nào"* sau
  lượt trả 4 hàng).
- `BoCongCu` **bảy** tool; `tools_json` **6.960**; `flutter test` **3949/3949**, `flutter analyze` **26**.
- ⚠️ Đo trên **OnePlus 13R**, không phải Realme — người dùng chốt *"có máy nào thì test máy đó"*. E2B trên GPU máy
  này viết hỏng chuỗi số ở 4/5 câu có số (bẫy 4.51), nên hầu hết câu rơi về mẫu câu.
- ✅ **Vòng sửa 3 cùng ngày (`c0467a9`)** — người dùng chọn định tuyến ở tầng mã + ba việc kèm: đo lại **6/6**, lát 1
  gộp **7/7 câu đích đúng**. `kiemCauTraLoi` nay **năm** lớp chắn (thêm `kiemPhuDinh`). `flutter test` **3971/3971**.
- ⚠️ Còn mở: bẫy 4.51 — trên OnePlus mọi câu có số của mô hình đều hỏng chuỗi số nên mọi câu trả lời là mẫu câu; cần
  đo cùng APK trên Realme.
- ✅ **Lát 2 cùng ngày (`cb7cc3a` → `91b3296`, mục 9.34)**: tool `tong_quan_tai_chinh`, `danh_sach_danh_muc`, chặn
  chủ đề ngoài phạm vi — đo **8/9 ✅ + 1 ◐**. Chín tool khai cùng lúc **vỡ trần token**; người dùng chọn không nâng
  `maxTokens` → phiên chỉ khai tool đích (`BoCongCu.khaiBaoCho`). ⭐ Hỏng chuỗi số đi theo **độ dài prompt**: phiên
  một tool thì mô hình viết đúng số. `flutter test` **4040/4040**.
- 🚧 **Lát 3 Task 9 cùng ngày (`0712290`, `fc8afaf`, mục 9.35)**: `danh_sach_hoa_don` nhận `ky` (kỳ tới kể cả kỳ dự
  kiến, mọi kỳ), hậu tố *tự trả*, *Cố định mỗi tháng*; vòng chiếu kỳ tách thành `cacKyChieuCua` dùng chung với dự
  báo 30 ngày. **Chưa đo máy.** `flutter test` **4074/4074**.
- 🚧 **Task 10 cùng ngày (`9212318`, `820f20f`)**: `danh_sach_muc_tieu` mang kỳ trích tiếp, trích mỗi kỳ, ví nguồn
  không đủ / không chạy được; câu về trích cho mục tiêu định tuyến sang tool mục tiêu (người dùng chốt). ⚠️ Lộ ra
  và sửa **bộ trích tự động rút tiền từ ví nguồn đã xoá mềm** (bẫy 4.8 `GOAL_FEATURE.md`, luật nay là một hàm
  `viNguonChoTrich`). **Chưa đo máy.**
- 🚧 **Task 11 cùng ngày (`c51fb81`)**: `danh_sach_ngan_sach chon=can_doi` — cùng kế hoạch với thẻ *Đề xuất cân
  đối* qua hàm ghép mới `keHoachTaiPhanBoTu`. `flutter test` **4101/4101** (4 skip).
- 🛑 **Cổng F lần 1 CHƯA ĐẠT** (Realme, mục 9.36 `AI_EDGE_FEATURE.md`): 11 câu cũ tụt, F 12/16, SAI 3; người dùng chọn
  **cả năm gốc** G1–G5 ngày 2026-09-28 chiều — ✅ mã xong cùng chiều, 🛑 **đo lại 19 câu cùng chiều (Realme 15:13–15:32, APK `84ac2013…`): 9 ✅ · 7 ◐ · 3 ✗ — SAI 3 → 0, F 14/16, nhưng còn 4 câu cũ tụt (DC1 · B1 · C11 · E6) nên cổng F CHƯA ĐẠT**; ba gốc mới H1–H3 ở cuối mục 9.37 (mục 9.37, `7ce43e1` → `eeaadc4`;
  G5 qua spec `2026-09-28-g5-chan-menh-de-sai-design.md`: lớp chắn thứ sáu `kiemKy` + số tổng gán cho đối tượng trong
  `kiemNhan`).
- ✅ **Cổng F lần 3 ĐẠT** (Realme 2026-09-28 18:34–18:40, APK `46b3bdec…`, cuối mục 9.37): người dùng đáp *"sửa tiếp
  tục"* với H1–H3, vòng sửa `f1a5bd1` — H1 mẫu câu cho câu một số đích (`hangMucTieu(nhomSo:)`) và câu liệt kê
  (`cauHoiLietKe`), H2 chặn *lãi suất* + *"cần để dành / cần tích"* → tool mục tiêu, H3 luật 15 kỳ *"… này"* nêu trong
  câu thắng `ky`, `can_doi` rỗng → *"không ngân sách nào cần cân đối"*. Đo lại 9 câu: 8 ✅ · 1 ◐ · SAI 0 → gộp SAI 0, F
  16/16, 0 câu cũ tụt. Chưa sửa C4 (biên *"dưới"*). `flutter test` **4158/4158** (3 skip). Mốc trọn 72 câu cùng tối
  (18:47–19:47): **70 ✅ · 2 ◐ (C4 · C16) · SAI 0**, nền A2 phiên sáu tool 45,5 s / một tool 23,8 s (cuối mục 9.37).
- 📝 **Spec + kế hoạch nhóm B viết tối 2026-09-28** (người dùng duyệt từng thiết kế): B5a nhật ký thông báo (v26), B2
  khoản lặp → gợi ý hoá đơn (v27), B3 chi bất thường theo danh mục (mở lại quyết định 17/09), B4 tầng 3 ước tính theo
  thói quen của khối Dự báo (mở lại 16/09), B5b học giờ thông báo. Spec ở `docs/superpowers/specs/2026-09-28-b*`, kế hoạch
  ở `plans/` (gitignore). Người dùng **duyệt đổi bất biến ④** (*"không tool nào ghi thẳng"*) cho nhóm C, thứ tự C1 → C2
  → D1 → C3 → C4. *(Bàn giao ghi ở dòng dưới là ảnh chụp 28/09 — bàn giao mới nhất ở mục nhóm A ngay sau.)* Bàn giao `C:/Users/tadd1/AppData/Local/Temp/flowmoney-handoff-2026-09-28-sau-vong-sua-h1-h3.md`
  (trước buổi đo lần 3); bản trước `…-sau-vong-sua-cong-f.md`. Kế hoạch nhóm A `plans/2026-09-28-nhom-a-a3-a4-a2.md` và bản đồ nhóm B–D `plans/2026-09-28-nhom-b-sau-b1-ban-do.md` (gitignore) soạn cùng chiều. Bàn giao trước `C:/Users/tadd1/AppData/Local/Temp/flowmoney-handoff-2026-09-28-sau-cong-f.md`; cũ hơn ở
  `C:/Users/tadd1/AppData/Local/Temp/flowmoney-handoff-2026-09-28-sau-lat-2.md`.
- ✅ **Nhóm A sau cổng F — A3 · A4 · A2 mã xong 2026-09-29** (mục **9.38** `AI_EDGE_FEATURE.md`, `109aeb4` → `d27b3e3`):
  **A3** tool dự báo gộp kỳ quá hạn cùng hoá đơn một hàng (`gopCamKetQuaHan` ở `analytics/domain`, nhãn *Tổng quá hạn* ·
  *Mỗi kỳ* · *Số kỳ quá hạn*; `duBaoCua` và trang Phân tích không đổi) — kèm hai lỗi có từ lát 1 làm mẫu câu của chính
  tool trượt `kiemTen` (*"hoá đơn · quá hạn"*, nhãn *"Ví thiếu"*); **A4** toast đồng bộ im khi `transportFailed`;
  **A2** năm họ câu cũ (hoá đơn · ví · ngân sách · gợi ý hạn mức · mục tiêu) sang phiên một tool, bảng
  `kBang72Cau` ghim tool đích của 72 câu. Đo Realme 09:35–09:57: 18 câu đổi đường **17 ✅ · 1 ◐ · SAI 0**, chờ TB **43,7
  → 24,0 s**; A3 thấy trên máy (*Kiem · Tổng quá hạn 90.000 đ*); A4 ✅ (không toast 2,2 s sau `transport failed`).
  🛑 **Cổng ra chưa trọn: F12 tụt** — phiên một tool mô hình điền thừa `trang_thai: da_tra`, bộ chỉnh hoá đơn giữ nó (họ
  bẫy 4.44); hướng sửa (gỡ `trang_thai` khi câu tự trả không nêu trạng thái trả) **chờ người dùng chọn** — ✅ **người
  dùng chọn, sửa và đo lại Realme trưa 2026-09-29** (cuối mục 9.38 `AI_EDGE_FEATURE.md`): cổng ra nhóm A **trọn**. Người dùng
  dặn sau vòng đo này **dừng nhóm A, chuyển sang phần kế** (B1). `flutter test` **4254/4254** (3 skip), analyze 26. Bàn
  giao sau nhóm A: `C:/Users/tadd1/AppData/Local/Temp/flowmoney-handoff-2026-09-29-sau-nhom-a.md`.
- ✅ **B1 xong trọn 7 task 2026-09-29 trưa** — nghiệm thu trên **Realme** bản release: thẻ học hiện đúng câu lý do,
  *Bỏ qua* hai lần → lần ba thẻ học thôi hiện, bảng phản hồi đúng ba hàng (đọc bằng bản debug cài đè cùng khoá ký, rồi
  trả lại release). Lượt ấy bắt **lỗi của chính công cụ đo Task 6** (ứng viên từ khoá gồm hàng mặc định toàn cục → hoà
  giả, "phủ 0 %"; sửa `9f407e6`) và một **từ khoá mặc định gây nhầm** `grab` → Ăn uống (seed backend) — hai câu hỏi
  người dùng chốt cùng trưa: **xin backend sửa seed** (`DA-XONG/SEED_TU_KHOA_GRAB.md`) và **giữ luật Bỏ qua như spec**,
  mục **5d** `docs/CATEGORY_RATIONALE.md`. Lượt ấy còn **đóng G49** (thẻ tổng và tiêu đề ngày Sổ giao dịch lệch Trang
  chủ), **G50** (cặp nạp mục tiêu dạng cũ bị tính là thu **và** chi — chi tháng 9 tài khoản 10 nay **1.851.000**, thu
  **14.635.000**) và **F12** (cổng ra nhóm A trọn). ⚠️ Realme nay mang **11** giao dịch thử 10.000 đ ngày
  29/09, ví Tiền mặt (**6** *grab …* → Di chuyển · **5** *ca phe …* → Ăn uống; tổng chi tháng 9 **2.241.000 → 2.351.000**,
  rồi **1.851.000** sau G50; Trang chủ tổng số dư 12.794.000) — **đáp án mọi bộ câu AI đo
  trên Realme phải tính lại**. `flutter test` **4309/4309** (4 skip) sau G49 hai vế + G50 + F12 (**4301** sau B1), analyze 26. *(Ảnh chụp trước đó cùng ngày:)*
- 🚧 **B1 — gợi ý danh mục học từ ghi chú: Task 1–6 xong mã 2026-09-29, Task 7 (nghiệm thu + tài liệu) dở — người dùng
  cho tạm dừng** (banner đầu spec `specs/2026-09-28-goi-y-danh-muc-hoc-tu-ghi-chu-design.md`; `bf7a076` → `8bee5d7`,
  sửa `4ef4a5b`): Naive Bayes nhị phân hoá ở `category/domain/phan_loai_ghi_chu.dart`, bảng cục bộ **schema v25**
  `GoiYDanhMucPhanHois` (test quét 15 canh), màn Thêm giao dịch đi mô hình trước rồi từ khoá, ghi phản hồi và thôi gợi
  ý cặp bị bỏ qua hai lần. ⭐ **Đo leave-one-out: dữ liệu thật chưa đủ để học** — ≤ 3 ghi chú tự gõ mỗi tài khoản (máy ảo
  và PostgreSQL dev, chỉ đọc), ngưỡng là 10. 🐞 Nghiệm thu trên máy lộ **lỗi có từ trước**: thẻ gợi ý (cả nguồn từ khoá)
  vỡ bố cục với theme thật — bẫy 4.11, đã sửa. ⚠️ Người dùng dặn: **có máy thật cắm thì nghiệm thu trên máy thật**, máy
  ảo chỉ khi không có. ⚠️ Realme: người dùng duyệt nhập ~10 giao dịch thử và **giữ lại** (đáp án các bộ câu AI phải tính
  lại); phiên dừng khi mới nhập dở và **Assistive Touch trên Realme đọc ra đang tắt** — xem bàn giao
  `C:/Users/tadd1/AppData/Local/Temp/flowmoney-handoff-2026-09-29-b1-tam-dung.md`.
- ✅ **B5a — nhật ký thông báo xong trọn 7 task 2026-09-29 chiều** (mục **5h** `docs/NOTIFICATION_FEATURE.md`; spec
  `specs/2026-09-28-b5a-nhat-ky-thong-bao-design.md`; `bf3f74b` spike → `fc8c7b5` … `771a9cc`): bảng cục bộ **schema v26**
  `AppNotificationEvents`, **chỉ ghi** (B5b mới đọc), chín mã *(mười từ B5b)*, cửa ghi duy nhất `NhatKyThongBao`; `osDeliveredAt` nay được
  ghi. ⚠️ **API chạm đổi tên** `payloadDaCham`/`payloadKhoiDong` → `chamTho`/`chamKhoiDong` (cú chạm **thô**, router là chỗ
  khử trùng duy nhất). ⭐ **Spike Realme (Task 1)**: nút *Hoãn* vào **isolate nền kể cả khi app còn sống** → mọi `hoan` trên
  Android đi qua tệp hàng chờ, vào bảng ở lần `start` kế tiếp. Nghiệm thu Realme bản debug: `mo_trong_app` · `cham_hdh`
  (đúng một hàng) · `nut_tra_ngay` · `hoan` (mốc lúc bấm) · `osDeliveredAt` · `dat_lich` · `huy_lich` ✅; ca *app đóng hẳn*
  **không dựng được** (Realme huỷ thông báo khi force-stop). Lượt ấy thấy một giới hạn spec chưa ghi: **lịch hoãn không có
  `dat_lich` nên huỷ nó không có `huy_lich`** — vô hại với B5b (§2.4 spec ấy không đếm `hoan` là tới máy), ghi ở giới hạn
  mục 5h. Bốn hoá đơn thử `B5a Mot · Hai · Ba · Bon` đã **xoá mềm** qua giao diện; Realme trả về bản **release** (SHA-1
  `1671b313…`). `flutter test` **4353/4353** (4 skip), analyze 26. Kế là **B2**.
- ✅ **B2 — gợi ý tạo hoá đơn từ khoản lặp xong trọn 7 task 2026-09-29 chiều muộn** (mục **6.9**
  `docs/bill/BILL_DOCUMENTATION.md`; spec `specs/2026-09-28-b2-khoan-lap-goi-y-hoa-don-design.md`; `36dad9d` → `da8ace2`):
  hàm thuần `timKhoanLap` / `khoaNhomCua` (`transaction/domain/khoan_lap.dart`) + `chonDeXuatHoaDon`, bảng cục bộ
  **schema v27** `GoiYHoaDonPhanHois` (`bo_qua` mở lại sau 3 khoản mới, `da_tao` ẩn vĩnh viễn), `/bills/add` nhận query
  điền sẵn và form `pop(true)`, thẻ `TheKhoanLap` trên trang Hoá đơn (màn Stitch `e8b460b4…`, người dùng xác nhận).
  ⚠️ **Trang Hoá đơn nay cả trang cuộn, hàng tab ghim** (`NestedScrollView`, người dùng chốt) — đo trước: thẻ ba dòng
  làm `Column` + `Expanded` cũ tràn **219 px** ở 360 × 640. Nghiệm thu **Realme** (người dùng duyệt nhập và **giữ** dữ
  liệu thử: ba *"Tien nha T7/T8/T9"* 3.000.000 đ ngày 5/7–5/9 + ba *"Gui xe"* 50.000 đ 15/9–29/9, và hoá đơn *Tien nha*
  tạo từ thẻ): thẻ hai dòng đúng thứ tự, **Tạo** điền đủ tên / tiền / *Hàng tháng* / bắt đầu 05/09 / kỳ đầu 05/10 / ví /
  danh mục → hoá đơn `anchor_day` 5 + hàng `da_tao`; **Bỏ qua** → `bo_qua`, thẻ biến mất; tab ghim khi cuộn. Lượt ấy bắt
  **dòng phụ bị cắt mất chu kỳ ở 360 dp** (sửa `da8ace2`: tách hai dòng) và **mở rồi đóng G51** — số tiền trên thẻ hoá
  đơn bị cắt ở 360 dp, có từ trước (`77521f2`, nghiệm thu lại trên Realme: *10.000 đ · 3.000.000 đ · 100.000 đ* hiện đủ). ⚠️ Tài khoản 10 trên Realme nay: chi tháng 9 **5.001.000**, thu **14.635.000**, tổng
  số dư ví **3.644.000** (đọc Trang chủ) — **đáp án bộ câu AI phải tính lại**. Realme về bản **release** `4dd6aa52…`.
  `flutter test` **4427/4427** (4 skip; 4423 sau B2, +4 ca G51), analyze 26. Kế là **B3**.
- ✅ **B3 — chi bất thường theo danh mục xong trọn 5 task 2026-09-29 tối** (mục **3.35** `docs/ANALYTICS_FEATURE.md`; spec
  `specs/2026-09-28-b3-chi-bat-thuong-theo-danh-muc-design.md`; `9c68762` → `a4aeca2`): người dùng **mở lại quyết định
  17/09** cho câu hỏi khác (*Khoản chi lớn* giữ nguyên). Hàm thuần `chiBatThuong` (trung vị + MAD, ≤ 12 tháng đã đóng có
  phát sinh, cần ≥ 4, `z > 3,5` **và** phần vượt > `nguongCoNghia`); `nguongCoNghia` và thu nhập mỗi tháng **dời về
  `analytics/domain`**, không đổi hành vi (31 ca mức nền giữ nguyên). `ThongKeKy.chiBatThuong` chỉ khi đơn vị Tháng (`null`
  = không xét, rỗng = đã xét); khối Nhận xét trang Phân tích thêm câu *"Riêng {tên} kỳ này đã chi …, cao hơn hẳn mức thường
  lệ …"*, qua sáu lớp chắn. Nghiệm thu **Realme** (người dùng duyệt nhập và **giữ**: năm khoản *Ăn uống* 10/4–10/8 quanh
  900.000 + 1.500.000 ngày 20/9): T9 có câu *"…đã chi 1.600.000 đ, cao hơn hẳn mức thường lệ 900.000 đ"*, viền cảnh báo; T8
  và Tuần 38 không có. Lượt ấy **mở G53** (nhãn trục thác nước in đè khi số dư âm, có từ trước, chưa sửa). ⚠️ Tài khoản 10
  trên Realme nay: chi tháng 9 **6.501.000**, thu **14.635.000**, tổng số dư ví **−2.356.000** (số dư cuối kỳ trên khối
  Dòng tiền) — **đáp án bộ câu AI phải tính lại**. Realme bản **release** `4e9b7f66…`. `flutter test` **4455/4455** (4
  skip), analyze 26. Người dùng dặn **dừng sau B3, bàn giao cho phiên sau** — kế là **B4**.
- ✅ **G53 đóng 2026-09-29 tối** (người dùng chọn *sửa trước B4*): hàm thuần **`daiTrucCot`** (`du_bao_dong_tien.dart`,
  cạnh `daiTrucDuBao`) — sàn **và** trần là bội của bước tròn, trục chứa 0, 3–5 khoảng; thác nước dùng nó thay cho
  `minY = lo` + bước `(dải × 1,12)/3`. Widget test dựng đúng số Realme **đỏ trên mã cũ** với đúng *"5.9M"* / *"5.5M"*;
  Realme bản release `79c2cbb1…` in *5M · 0 · −5M · −10M · −15M*. Bẫy **4.21** vế bốn. Cùng ảnh lộ chỗ **khác, có từ
  trước**: nhãn **trục hoành** thác nước dính nhau ở 360 dp (*"Di chuyển"* / *"Chưa phân l…"*). Commit `.gitignore`
  (`.widget_preview/`) riêng theo người dùng.
- ✅ **Cùng tối, hai việc người dùng chọn làm trước B4:** (1) khối *Dòng tiền tự do* chuyển sang `daiTrucCot` — sàn cũ
  `đáy × 1,15` là cùng cơ chế G53 ở dạng **tiềm ẩn** (widget test dựng tự do −100.000: *"-115K"* đè *"0"*); Realme trục
  nay *15M · 10M · 5M · 0*. (2) **G54 mở và đóng**: nhãn trục hoành thác nước nay **xoay −35°, một dòng** theo màn Stitch
  `52450ac5…` (bản A8 #10 lệch Stitch không ghi lý do), đầu phải neo tâm cột, cắt ở 72 dp; Realme bản release
  `d8c10019…`: chín nhãn không chạm nhau, *"Chưa phân loại"* đủ chữ.
- ✅ **Rồi ba chỗ nhỏ có từ trước, người dùng chọn sửa trước B4** (hỏi bằng câu chọn, mỗi chỗ một lối): **G55** — chấm kỳ
  đầu/cuối của bốn biểu đồ đường bị `FlClipData.all()` cắt nửa → `FlClipData.vertical()` (⚠️ không có tác dụng — sửa thật ở G79, 2026-10-07; giữ phòng thủ bẫy 4.17 cho
  trục dọc — chấm giá trị 0 ở đáy khối Xu hướng vẫn cắt nửa, cố ý); **G56** — *"chi vượt thu nhập 26360,0%"* → từ 2 lần
  thu nhập nói *"chi gấp N lần thu nhập"*, một hàm `soLanChiGapThuNhap` cho thẻ Số dư còn lại, khối Nhận xét và tool
  tổng quan, loại số mới `LoaiSo.soLan` cho `kiemSo`; **G57** — nút rộng *"Tạo hóa đơn lặp lại mới"* đè hàng tab ở 360 dp
  → nút **+** ở thanh tiêu đề theo màn Stitch `e8b460b4…`. Chi tiết ở `CLIENT_APP_KNOWN_GAPS.md`. Nghiệm thu Realme bản
  release `a28ffea7…`: chấm T4/T9 tròn đủ; Tuần 38 thẻ *Số dư còn lại* *"Chi gấp 265 lần thu nhập"*, khối Nhận xét
  *"Kỳ này chi 2.646.000 đ; chi gấp 265 lần thu nhập…"*; trang Hoá đơn có **+** trên thanh tiêu đề, chạm mở *"Thêm Hóa
  Đơn Định Kỳ"*. `flutter test` **4479/4479** (4 skip), analyze 26.
- ✅ **B4 — tầng 3 "ước tính theo thói quen" của khối Dự báo — XONG trọn 6 task 2026-09-29 tối** (người dùng xác nhận
  lại việc mở quyết định 16/09; spec `specs/2026-09-28-b4-uoc-tinh-chi-tuy-y-design.md`, kế hoạch gitignore cùng tên ở
  `plans/`, nhật ký thi công cuối tệp; mục **3.27** `ANALYTICS_FEATURE.md`). `KhoanThuChi.laKhoanCamKet` +
  `AnalyticsRepositoryImpl.dungKhoan` (`3b72ad4`) · hàm thuần `uocTinhChiTuyY` (`fe169e0`) · `ThongKeKy.uocTinhChiTuyY`
  (`897bdb4`) — ⚠️ lệch kế hoạch có chủ ý: phép chọn ngân sách tách thành **`nganSachDangChay`** dùng chung với tầng 2 ·
  màn Stitch `7aa215e9…` · dòng chữ phụ trong `_BaConSoDuBao` (`a5b76db`; `_KhoiDuBao.uocTinh` **`required`** vì khối dựng ở
  hai chỗ). ⚠️ **Tính tay từ SQLite Realme lộ hai loại khoản spec không lường, tầng 3 đếm lại thứ tầng 1 đã có** — người
  dùng chọn sửa cả hai (`c4c715f`): (a) khoản nhập tay của một **khoản lặp đã thành hoá đơn** qua B2 (*"Tien nha T8/T9"*
  3.000.000 → hoá đơn *Tien nha* hạn 05/10) không mang `billId` → nay khoá `khoaNhomCua` nằm trong tập **`da_tao`** của
  bảng phản hồi B2 là cam kết; nguồn **thứ tám** của `watchKy` là `GoiYHoaDonDao.watchAll` (stream, không đọc một lần);
  (b) **hàng trả hoá đơn trước 12/09** (không `billId`) → tiền tố `kGhiChuTraHoaDon`, cùng cách G50. Nghiệm thu Realme
  bản debug: dữ liệu thật → dòng **im** (p75 = 0, khớp tính tay); nhập ba khoản *Giải trí* thử (người dùng duyệt, **giữ**:
  *Xem phim* 200.000 ngày 15/07, *Di choi* 300.000 ngày 19/08, *Xem ca nhac* 250.000 ngày 16/09) → *"Nếu tiêu như thói quen
  (12 tuần gần nhất): chi thêm khoảng 0 đ – 280.000 đ, còn khoảng -7.911.000 đ – -7.631.000 đ."* — **đúng từng số tính
  tay**. ⚠️ Tài khoản 10 trên Realme nay: chi tháng 9 **6.751.000**, tổng số dư ví **−3.106.000** — đáp án bộ câu AI phải
  tính lại. Ca *"ngân sách tổng → im"* chỉ kiểm bằng test repository: giao diện không tạo được ngân sách tổng.
- ✅ **G58 mở và đóng cùng tối** (người dùng thấy giữa lượt nghiệm thu B4, báo *"đang có lỗi pixel trên màn hình"*): màn
  **Thêm giao dịch**, bàn phím hệ thống mở (gõ ghi chú) ở 360 dp → hàng phím cuối tràn 9,7 px **và** ô ghi chú đang gõ bị
  ép về 0. Có từ nhóm C UX (`2263f9b`, 19/09). Người dùng chọn **ẩn 16 phím số khi `viewInsets.bottom > 0`** (`76cc309`).
  Chi tiết `CLIENT_APP_KNOWN_GAPS.md`. `flutter test` **4508/4508** (4 skip), analyze 26.
- ✅ **B5b — học giờ và đề xuất thông báo — XONG trọn 7 task 2026-09-29 tối** (spec `specs/2026-09-28-b5b-…`, banner
  đầu tệp; mục **5i** `NOTIFICATION_FEATURE.md`). Chỉ đề xuất: giờ nhắc hoá đơn, giờ + thứ tổng kết, giờ ghi chép, tắt
  nhóm bị lờ — hàm thuần `deXuatThongBao` (`2011f49`), `loaiTuKhoa` (`90c7cac`, `5e2f1cb`), `DeXuatThongBaoNguon`
  (`88f5d27`), dòng gợi ý ở trang Cài đặt (`ead9e7e`, Stitch `065eccd8…`), thẻ *"Có N gợi ý"* ở trung tâm (`9eeb696`,
  Stitch `65dab656…`) — hai màn người dùng duyệt. ⚠️ **Soát kế hoạch với mã lộ ba chỗ spec sai**, người dùng chốt: "tới
  máy" của lịch đặt trước **đếm theo khoá** (`huy_lich.luc` là lúc huỷ, luôn sớm hơn giờ nổ trong `dat_lich.luc`); loại
  `luonBao` không đếm vào nhóm bị lờ; và **G59** — đổi giờ nhắc **không dời** lịch đang chờ (khoá không chứa giờ → cùng
  id → `resync` bỏ qua), sửa **trước** B5b (`c9c6e38`, `resync(datLai: true)`). Nghiệm thu Realme bản debug (người dùng
  duyệt **bơm thử rồi xoá** 25 hàng `cham_hdh` 20:0x): thẻ → Cài đặt → dòng gợi ý dưới ô 08:00 → *Đổi sang 20:00* →
  `dumpsys alarm` hai lịch hoá đơn 02/10 **08:00 → 20:00**; quay về thẻ mất; đặt lại 08:00 bằng bộ chọn giờ → lịch về
  08:00; *Bỏ qua* → im khi mở lại; dọn 26 hàng thử, `integrity_check` ok. Realme trả về bản **release** `76924bc2…`.
  ✅ **G60 mở rồi đóng** (lộ khi viết ca G59; người dùng chọn sửa, `d57cb09`): bảng chọn thứ tổng kết tràn ở màn cao
  dưới ~700 dp — nay `isScrollControlled` + thân cuộn được; Realme bản release `351d062e…`.
  `flutter test` **4571/4571** (4 skip), analyze 26. **Nhóm B xong trọn** (B1 → B5a → B2 → B3 → B4 → B5b); kế theo lộ
  trình 28/09: **C1**.
- ✅ **C1 — gắn danh mục hàng loạt, xong 2026-09-29 tối** — việc **đầu tiên của nhóm C** (bất biến ④ *"không tool nào
  ghi thẳng"*; mục **5e** `CATEGORY_RATIONALE.md`, **9.40** `AI_EDGE_FEATURE.md`). Hàm thuần `category/domain/gan_hang_loat.dart`
  (`xetGan` — **một** định nghĩa của khoản cần gắn, qua `laGhiChuMay` của B1 · `demChuaGan` · `hopLeTheoChieu` ·
  `dungDanhSachGan` · `phanHoiGan` · `cauKetQuaGan`), nguồn `category/data/gan_danh_muc_nguon.dart` (học B1 từ sổ + `tatCap`;
  ⚠️ `apDungGan` **đọc lại hàng tươi** trước `updateTransaction` — ghi từ ảnh chụp là đè lần sửa vừa kéo về), màn
  `GanDanhMucPage` ở route **con** `/transactions/gan-danh-muc` trên navigator gốc, thẻ *"Có N giao dịch chưa có danh
  mục"* trên Sổ giao dịch đọc **stream** `watchAll`. Ba màn Stitch người dùng duyệt (`a829606a…`, `5023f081…`, bảng chọn
  lọc theo chiều `45c91102…`). Soát kế hoạch với mã trước Task 1 lộ năm chỗ lệch (banner đầu spec). Realme tài khoản 10:
  **`demChuaGan = 0`** trên dữ liệu thật — 16 hàng trống danh mục đều do máy sinh; nghiệm thu bằng 4 khoản thử (người
  dùng duyệt **nhập rồi xoá**, đã xoá) — thẻ 4 → 1, *Chưa phân loại* 255.000 → 120.000 đ, đúng 2 hàng phản hồi `chon`.
  ⚠️ Ba khoản *grab* thử **không** được đoán vì B1 đang thôi gợi ý cặp (*grab*, Di chuyển) — đúng thiết kế. Lần đẩy lên
  server **chưa đo** (Realme không tới backend). `flutter test` **4616/4616** (4 skip), analyze 26; Realme bản release
  `d79b9b34…`. Kế theo lộ trình: **C2**.
- ✅ **C2 — ô Nhập nhanh (nhập giao dịch bằng câu), mã xong + đo Realme 2026-09-30** (spec
  `2026-09-28-c2-nhap-giao-dich-bang-cau-design.md`, mục **9.41** `AI_EDGE_FEATURE.md`). Thẻ *NHẬP NHANH* ở đầu vùng cuộn màn
  Thêm giao dịch (Stitch `8afdfe11…`, trạng thái đọc AI `63e981f5…`): gõ câu → **Điền** → form điền sẵn, ✓ mới lưu. Luật ở
  `transaction/domain/doc_cau_giao_dich.dart` (số tiền bốn cách nói, loại khớp **từng từ có phân biệt dấu**, ngày, ví, ghi
  chú, danh mục **tên → B1 khi chắc → từ khoá → AI**); ⭐ người dùng chọn **"AI đọc mọi câu"** — máy có mô hình và công tắc
  bật thì `DocCauBangAi` (`transaction/data/`) hỏi Gemma một tool `dien_giao_dich`, rồi **luật kiểm từng ô**
  (`cachDocSoTien`: AI chọn cách đọc, không được đưa ra chữ số không có trong câu). **Lối B mở sang chỗ thứ hai.** Dời ra
  `core/utils`: `so_bang_chu` (một bộ đọc số chữ cho cả `kiem_so` lẫn `chinh_tham_so` — hai bộ cũ **mù hàng chục**),
  `ngay_trong_cau` (+ `ngayHopLe`; đọc cả *"thứ X tuần trước"*), `tenNeuTrongCau` / `timTenTrongCau`. Đo 10 câu: số tiền
  10/10, danh mục 7/2/1 — bước từ khoá thêm sau lượt đo, **chưa đo lại**. `flutter test` **4773/4773** (4 skip), analyze
  26; Realme bản release `8c3d40a3…` (chưa có bước từ khoá). 🔁 Sau lượt đo người dùng quyết **ĐỔI LẦN HAI**: *luật
  trước, AI chỉ khi các lớp trước bó tay* + **AI là lớp cuối cho MỌI ô**. Lý do: ~18 s mỗi câu, luật một mình đủ số tiền
  8/10, AI sai cả hai câu có ngày.
- ✅ **C2 đổi lần hai + chuyển ví + luật ngày — thi công và đo Realme 2026-09-30** (`b0c9f9b` → `05c6ce2`; spec C2 banner
  *ĐỔI LẦN HAI*, §2.3, §2.8, **§2.9**, §8; cuối mục 9.41 `AI_EDGE_FEATURE.md`). Người dùng chốt bằng câu hỏi chọn: ô
  **thiếu** gọi AI là **số tiền · ngày · ví · danh mục · ghi chú** (`KetQuaDocCau.oThieu`; hai ô cuối sửa sau lượt đo 3 — *"chỗ nào
  không điền được thì sẽ cho AI vào để điền mà"*; ghi chú = còn sót số tiền, AI chỉ bớt chữ); thu/chi không; **chờ AI
  rồi điền một lần**; AI chỉ **lấp** ô luật để trống (luật thắng cả số tiền); luật mới *đầu tháng (này / trước)*, *cuối
  tháng trước*, cụm chỉ kỳ không phải ngày thiếu. Giữa phiên người dùng báo câu **chuyển giữa hai ví** bị điền thành khoản
  chi → §2.9 (ví đích sau *sang · vào · đến · tới*, *qua* khi có *chuyển*; ví nguồn sau *từ*; tool `chuyen_vi` + `vi_den`;
  `timCacTenTrongCau` ở `core/utils/khop_ten.dart`). Tôi siết *câu có nhắc ngày* từ chữ lẻ sang **cụm** (`cauNhacNgay`,
  `core/utils/ngay_trong_cau.dart`). Đo 14 câu (bản `be5b4f9c…`): gọi AI **4/14**, số tiền 14/14, chuyển ví ✅, câu không
  gọi AI điền tức thì. Hai chỗ lượt đo lộ ra **đã sửa** (`ed397be`): *thẻ / quẹt / ck* chỉ nhận ví ngân hàng (*"quẹt thẻ
  ăn phở 45k"* từng nhận ví Tiền mặt), so chữ ví **có dấu** (*"vì"* ≠ *ví*); dòng nguồn *"Đọc bằng AI"* chỉ khi AI đổi
  một ô. Đo lượt 4 (bản `474a61cb…`, cuối 9.41): trà sữa → Ăn uống qua AI; *"ăn sáng 30k, grab 50k"* AI không dọn được
  ghi chú (lớp kiểm chặn đúng). `flutter test` **4822/4822** (4 skip), analyze 26. Việc kế (người dùng chốt): **đề xuất thêm từ khoá từ thói quen**
  — ✅ thi công cùng ngày (khối kế tiếp); rồi D1 → C3 → C4. Lượt soát tài liệu cuối ngày 30/09 sửa tên hàm C2 trong spec C2 và ghi chú **spec / kế hoạch D1
  và C3** (viết 28/09, trước C2): D1 gọi một `_dienTuKetQua` không tồn tại (đường điền thật `_apDungKetQua` nhận **câu**,
  D1 phải tách), C3 cần mở bộ chọn số tiền riêng tư `_chonSoTien` và vấp test quét 14 với trường `walletId` nếu đặt ở
  `ai_edge/`.
- ✅ **Đề xuất thêm từ khoá từ thói quen — thi công 2026-09-30** (`e913f21` → `b2c57de`; spec
  `specs/2026-09-30-de-xuat-them-tu-khoa-design.md`, màn Stitch `8ca1338e…` người dùng duyệt; mục **5f**
  `CATEGORY_RATIONALE.md`). Màn Thêm giao dịch: form có danh mục + ghi chú lặp một cụm với danh mục ấy ≥ 3 lần, ≥ 60 %
  (ngưỡng B1, tính cả lần đang nhập) → dòng *"Thêm ‘x’ làm từ khoá của Y?"* dưới hàng Danh mục; cụm là từ khoá của đúng
  một danh mục khác → *"… — chuyển sang Y?"*. Bấm là ghi ngay (Chuyển bỏ ở danh mục cũ **trước**), dòng *"Đã thêm …"* tự ẩn
  sau 2 giây (người dùng chốt khi duyệt Stitch); ✕ ghi `bo_qua` nguồn **`de_xuat_tu_khoa`**, tập tắt riêng qua
  `tatCapTu(…, nguon:)`. Hàm thuần `category/domain/de_xuat_tu_khoa.dart`. ⚠️ Kèm sửa **lỗ hổng có sẵn**:
  `saveKeywords` không đánh dấu danh mục `pending` nên từ khoá sửa ở trang *Từ khoá của tôi* không lên server — nay có
  `pending` + `scheduleSync()`. `flutter test` **4852/4852** (4 skip), analyze 26. ✅ Nghiệm thu Realme làm ngày
  2026-10-01 — khối riêng bên dưới (lúc thi công không máy nào cắm). Cùng ngày người dùng chốt **ba dự án huấn luyện** (A spike tinh chỉnh Gemma · B mô hình
  nhỏ định tuyến · C học trên máy từng người), thứ tự A → B → C, làm **sau C4** — cuối mục 10.3 `AI_EDGE_FEATURE.md`.
- ✅ **D1 — đọc biến động số dư trên máy, XONG + nghiệm thu máy thật 2026-09-30** (`1d7ca56` → `02f995f`; tài liệu
  bàn giao **`docs/BIEN_DONG_SO_DU_FEATURE.md`**; spec `specs/2026-09-28-d1-doc-bien-dong-so-du-design.md` có banner
  lệch-thiết-kế; kế hoạch `plans/2026-09-28-d1-doc-bien-dong-so-du.md`, gitignore). Kotlin `BienDongListenerService`
  lọc thô + hàng chờ + tóm tắt không số → `NhapBienDong` (loại 20, nhóm thứ sáu `bienDong`) → thẻ *"Có N mục chờ ghi"*
  (chữ cũ *"…biến động chưa ghi"* tới 2026-10-03) ở Sổ giao dịch / cú chạm tóm tắt (`MoTuTomTatBienDong`) → trung tâm lọc sẵn → form `/add` điền sẵn → Lưu / Bỏ qua
  **xoá cứng** hàng (ngoại lệ mục 4.3 `NOTIFICATION_FEATURE.md`). Màn xin đồng ý bắt buộc (Stitch `bed4d292…`) liệt kê
  **nguồn đang đọc** (người dùng chốt, không bảy nguồn Stitch vẽ): danh sách trắng đo trên máy **MB Bank · MoMo ·
  ZaloPay**. ⭐ Chốt đáng nhớ: cờ Kotlin gắn **máy**, `docBienDong` gắn **tài khoản** → mỗi lượt nhập ghi lại cờ theo tài
  khoản đang đăng nhập, đăng xuất thì tắt · lần đầu một cặp nguồn + đuôi TK thì ví **trống** (không ví mặc định) · danh
  mục đoán trên nội dung tin bằng `doanDanhMucTuGhiChu` (tách khỏi `docCauGiaoDich`) · chế độ thu mẫu bản debug chỉ log
  **hình dạng đã che** (quy tắc §13.6 `progress/Client-app.md`, người dùng chốt). Nghiệm thu OnePlus 13R (debug rồi
  release): đồng ý → cờ bật; tin MoMo → tóm tắt → Lưu (thu 10.000 đ, `Manual`) → hàng + tệp đã xoá; lần hai chọn sẵn ví
  MoMo; Bỏ qua; tắt → không tóm tắt; logcat release 0 byte. ⚠️ Lộ **ba** lỗi lúc thi công / đo, đã sửa: Sổ giao dịch
  tràn **89 px** khi hai thẻ lối vào cùng có (nay cuộn cùng danh sách) · bảng *Chọn ví* tràn 13 px khi 5 ví (`41dfc9c`,
  có từ trước) · chip *Biến động* ngoài mép phải khi mở trung tâm lọc sẵn (`802dcd2`, **chưa cài lên máy**). Chưa đo: tin
  MB qua đường thật. Đơn soát `DA-XONG/D1_DOC_BIEN_DONG_XONG_SOAT.md` xin backend đổi ô chức năng 3 + bốn chỗ tài liệu.
  **Việc sau D1, người dùng chốt:** bàn phím số ẩn khi màn đã có số tiền (Stitch trước) · gợi ý Chuyển khoản cho cặp trừ
  + cộng · chia sẻ biên lai ví điện tử (MoMo / ZaloPay không bắn tin khi chuyển đi; gộp C4). `flutter test`
  **4963/4963** (4 skip), analyze 26. Ngoài phạm vi, chưa sửa: `NotificationPrefs.==` thiếu bốn trường Tổng kết tuần.
- ✅ **D1 nghiệm thu trên Realme RMX2205 (2026-09-30 tối)** — MB Bank cả hai chiều, chip `802dcd2` đạt; lộ **bốn lỗi**,
  sửa + đo lại đạt (bảng mục **5b** `BIEN_DONG_SO_DU_FEATURE.md`): hai lần chuyển cùng tiền ≤ 5 phút bị gộp → vân tay
  số dư sau GD `104a1da` · tóm tắt nhóm của badge rỗng khi không con `3456b69` · *"Số dư ví sắp cạn"* cho ví mới 0 đ và
  treo sau khi ví hồi `bf17877` · Hans đóng băng app ở nền → hàng gợi ý pin trong thẻ D1 `31302d0`. `flutter test`
  **4988/4988** (4 skip).
- ✅ **Bàn phím số ẩn khi màn Thêm giao dịch đã có số tiền (2026-09-30 tối, việc sau D1 số 1)** — Stitch `b52c0651…`,
  nghiệm thu Realme 360 dp (màn 0 đ · Nhập nhanh điền · chạm hiện / ẩn · chạm lúc bàn phím hệ thống mở · form biến
  động *Bỏ qua · ✓*). Cờ `_hienBanPhimSo` (nay `hienBanPhimSo` của `ThemGiaoDichState`) tắt khi mở với số tiền (sửa · biến động có `soTien`) hoặc khi Nhập nhanh điền
  được số tiền; chạm khối số tiền để đảo. **Một luật cho nút lưu:** 16 phím không trên màn (theo cờ, hoặc bàn phím hệ
  thống mở — G58) thì ✓ ở thanh tiêu đề — trước đó lúc gõ ghi chú **không có nút lưu nào**. Chi tiết mục 6
  `BIEN_DONG_SO_DU_FEATURE.md`; ca test `ban_phim_so_an_test.dart`. Không đổi schema, không đổi payload. `flutter test`
  **4997/4997** (4 skip), analyze 26.
- ✅ **Gợi ý Chuyển khoản từ biến động (2026-09-30 tối, việc sau D1 số 2)** — spec
  `specs/2026-09-30-goi-y-chuyen-khoan-bien-dong-design.md`, Stitch `8ae63d90…` (bản thi công đặt nút ở hàng riêng —
  lệch có chủ ý, ghi đầu spec). Luật **cặp + nội dung tin** vì MoMo không bắn tin khi chuyển với MB (đo 5 hàng thật);
  hàm thuần `transaction/domain/goi_y_chuyen_khoan.dart`; thẻ trên form biến động, Lưu nhớ ví **theo phía** và xoá cả
  hàng cặp. Chi tiết mục 6 `BIEN_DONG_SO_DU_FEATURE.md`. Không đổi schema, không đổi payload. `flutter test`
  **5025/5025** (4 skip), analyze 26.
- ✅ **C3 — lệnh tạo hoá đơn / mục tiêu / ngân sách ở màn Trợ lý AI (2026-09-30 đêm)** — chỉ luật, không mô hình;
  thẻ *"Mình hiểu là: …"* + nút mở form điền sẵn, người dùng bấm Lưu. Soát lần hai trước Task 1 (banner spec): mở
  `chonSoTienTrongCau` (một định nghĩa với C2), trường `idVi` / `idDanhMuc` (test quét 14), import `kBang72Cau`, bỏ
  `cycle` ngân sách, và **ô nhập mở cả khi chưa có mô hình** (người dùng chốt). `/goals/add` nhận query. Realme: ba
  lệnh → thẻ < 1 s, ba form đúng; câu hỏi gần giống lệnh đi vòng tool như cũ. Mục **9.42** `AI_EDGE_FEATURE.md`.
  `flutter test` **5088/5088** (4 skip), analyze 26.
- ✅ **C3 đổi lần hai — lệnh tạo đọc bằng AI: XONG 2026-10-01 (`3442495` → `4310174`), đo Realme 10/10 câu ra thẻ
  đúng.** Người dùng: *"tôi muốn tạo bằng AI mới đúng"* (spec C3 §8). Cổng rộng luật `coVeLenhTao` → phiên AI
  riêng ba tool `DocLenhBangAi` (vòng đời dùng chung với C2: `PhienMotLoiGoi`) → lưới kiểm `lenhTaoTuAi` (luật đọc
  trước, AI chỉ lấp ô trống, mỗi ô một chốt) → thẻ có dòng nguồn *"Đọc bằng AI"* / *"Đọc bằng luật"*; chỉ báo
  *"Đang đọc lệnh bằng AI…"* + **Huỷ**. Máy chưa có mô hình: bộ luật 9.42 làm dự phòng. Ba chốt siết hơn spec (ví
  chỉ khi câu nhắc ví · ngày gốc ngoài đoạn số tiền · chữ thời gian so có dấu) và một chỗ lệch có chủ ý (Huỷ →
  *"Đã huỷ."*, không đi vòng hỏi đáp). Màn Stitch thẻ lệnh `59454c61…` đã hiện, thẻ chỉnh theo. Mục **9.43**
  `AI_EDGE_FEATURE.md`. ⭐ Người dùng chốt giữa buổi đo: **ngày nêu trong câu là ngày BẮT ĐẦU hoá đơn** (ngày N sắp
  tới; query thêm `start`). Lượt đo bắt sáu lỗi bộ test mù — chữ *"hoá đơn"* của lệnh khớp danh mục *Hóa đơn* ·
  mô hình gọi nhầm tool (ngân sách ↔ hoá đơn ↔ tiết kiệm; nay luật `_loaiTheoDauHieu` giữ loại) · *"2 triệu mỗi
  tháng"* thành số tiền đích · tên dính chữ chu kỳ · Huỷ không phản hồi ~5 s. Thẻ sau 13–18 s (CPU), `tools_json`
  2.024 ký tự, 0 vỡ trần. `flutter test` **5156/5156** (4 skip), analyze 26. Chưa đo OnePlus. Kế: **C4**.
- ✅ **Nghiệm thu Realme cho *đề xuất thêm từ khoá* (2026-10-01 chiều, Giai đoạn 0b)** — bảng ở mục **5f**
  `CATEGORY_RATIONALE.md`. Thêm (*trà sữa* lần 3 → dòng → **Thêm** → SQLite có từ khoá + phản hồi `chon`), ✕ (*gui xe*,
  ghi `bo_qua`, ẩn cả lượt), Nhập nhanh *"trà sữa 40k"* → Ăn uống bằng luật: **đạt**. Ca ***grab* hỏng trên dữ liệu
  thật**: Di chuyển của mọi tài khoản seed cũ có `grabcar`, và luật *"cụm nằm trong một từ khoá đã có → im"* chặn
  *grab* dù thói quen 7/7 — ca ⭐ *chuyển* xanh vì fixture không có `grabcar`. Người dùng chọn: luật ấy **chỉ áp khi
  cụm không đang là từ khoá của danh mục khác**; hai ca test mới (một đỏ trên mã cũ), build lại (`259d273c…`), đo lại:
  dòng *chuyển* hiện → **Chuyển** → *"Đã chuyển ‘grab’ sang Di chuyển"* thấy ở khung 0,5–2,1 s, mất ở 2,5 s → Nhập
  nhanh *"grab 35k"* ra Di chuyển (*"Khớp với “grab” trong ghi chú."*). ⚠️ Khoản 4 *trà sữa* ra Ăn uống **nhờ B1**
  (cùng ngưỡng, đứng trước từ khoá), không phải nhờ từ khoá vừa thêm — giá trị riêng của từ khoá chỉ lộ ở ca *grab*,
  nơi B1 đang thôi gợi ý. Đồng bộ PostgreSQL **không đo** (bản debug máy thật trỏ `10.0.2.2`). Dọn: ba khoản thử xoá
  mềm qua giao diện; hai từ khoá *trà sữa* / *grab* **giữ** (người dùng chọn). 🔴 Lượt đo **mở G61**: người dùng hỏi
  và đúng — **không còn lối vào trang nhập từ khoá** (`watchTree` trả `defaultChildren: const []` từ 2026-09-07, form
  sửa danh mục không vẽ `_KeywordsEditor`). `flutter test` **5158/5158** (4 skip), analyze 26. Schema, payload,
  `pubspec` không đổi.
- ✅ **G61 đóng (2026-10-01 chiều muộn) — form danh mục có ô từ khoá, nghiệm thu Realme** — người dùng chọn *ô từ khoá trong form sửa
  danh mục*. Màn Stitch *Sửa danh mục* (`a5a6ecb3…`) **vốn đã vẽ** khối từ khoá dưới thẻ Cố định; `_formBody` của
  `category_add_page.dart` (tạo mới + sửa) nay dựng khối *Từ khóa nhận diện* bằng `_KeywordsEditor` sẵn có, lưu qua
  `saveChild(keywords:)`. `_save` nhận luôn **chữ đang gõ dở** ở ô từ khoá (cả trang từ khoá riêng). Lệch Stitch có chủ
  ý: nhãn không ghi *"cho AI"*, chip *"+ Thêm"* là ô nhập. 6 ca ở tệp mới `category_form_tu_khoa_test.dart`, cả sáu đỏ
  trên mã cũ. `flutter test` **5164/5164** (4 skip), analyze 26. Realme (bản debug `f04ed2ea…`): form sửa Ăn uống
  hiện ba thẻ; gõ *bún bò* rồi Lưu khi chưa Enter → SQLite có; mở lại, gỡ, Lưu → về ba từ khoá cũ. ⚠️ Giới hạn còn lại: gỡ **hết** từ khoá của một danh mục thì pull kế gieo lại bộ của server.
- 🚧 **Spike C4 — giọng nói / chụp hoá đơn: màn đo dựng xong, CHƯA đo (2026-10-01 chiều muộn, `6e6fde9`)** — kế hoạch
  `plans/2026-09-28-c4-spike-giong-noi-chup-hoa-don.md` (gitignore; có khối *soát với mã 2026-10-01* ở đầu). Người dùng
  **cho phép thêm bốn gói** cho spike: `speech_to_text` 7.5.0 · `google_mlkit_text_recognition` 0.17.1 · `record` 7.1.1 ·
  `image_picker` 1.2.3 — gói của lối thua sẽ gỡ sau khi chọn lối. Mã **bỏ đi**, sau cờ `--dart-define=SPIKE_C4=true`:
  route `/spike-c4` và nút *Quét* ở Trang chủ chỉ mở khi có cờ; bản thường giữ SnackBar cũ. Màn
  `ai_chat/spike/spike_c4_page.dart`: giọng nói lối A (`SpeechRecognizer`, công tắc *chỉ chạy trên máy*) / lối B (ghi WAV
  16 kHz mono → Gemma), hoá đơn lối A (ML Kit Latin → luật `docHoaDonTuChu`) / lối B (ảnh → Gemma → JSON); mỗi lượt in
  một dòng `[C4] <mã> | …` kèm thời gian và kết quả `docCauGiaoDich`. `SlmRuntimeThat.spikeDaPhuongThuc` nạp **lại** mô
  hình với `supportImage` / `supportAudio` (tệp duy nhất được import gói — test quét 16); màn gọi `dong()` khi rời.
  `RECORD_AUDIO` + `<queries>` `RecognitionService` **chỉ ở manifest debug**. `flutter test` **5176/5176** (4 skip, +12 ca
  ở `ai_chat/spike_c4_test`), analyze 26. Realme (bản debug có cờ `95a61dfe…`): màn mở, nạp 6 ví / 15 danh mục; lối A
  hoá đơn chạy trên một ảnh **dựng bằng máy** trong 963 ms nhưng trả **200.000** thay vì 191.862 — ML Kit tách nhãn
  (*TỔNG CỘNG*) và số thành **hai cột**, nên luật theo dòng không ghép được và rơi về *số lớn nhất* (tiền khách đưa).
  ⚠️ Phải ghép nhãn với số theo **toạ độ dòng** (`boundingBox`) trước khi đo, nếu không phép so A / B là so một bộ luật
  hỏng với mô hình. Chưa làm: lối B (ảnh / âm thanh) chưa chạy lần nào trên 1.9.0, RAM đỉnh chưa đo; 60 lượt đọc + 15
  ảnh thật cần người dùng.

### ✅ Dự án C việc hai — nhịp chi ngân sách + G66 (2026-10-04)

Người dùng chọn việc thứ hai của dự án C là *nhịp / ngưỡng ngân sách*; brainstorm đổi hình dạng: **màu 70/90 giữ nguyên**,
**không** thêm thông báo, thay giả định *chi đều* bằng **nhịp học từ ≤ 6 kỳ đã đóng** (kể cả trước ngày tạo ngân sách, ≥ 3
kỳ có chi, trung vị) ở ba chỗ — dự phóng *Đề xuất cân đối* (thẻ + thông báo `budgetRebalance` + tool `can_doi`), ô NHỊP CHI
trang chi tiết, trạng thái nhịp của tool `danh_sach_ngan_sach`. Spec `specs/2026-10-04-du-an-c-nhip-chi-ngan-sach-design.md`,
chi tiết thi công ở mục 11.5 (3) `AI_EDGE_FEATURE.md`.

- **G66 trước** (người dùng chọn, `02d46ca`): ngân sách bắt đầu ngày 29–31 trôi hẳn về ngày đã kẹp từ kỳ thứ hai — nay
  **`BudgetEntity.mocKy(s)`** là định nghĩa duy nhất của lưới kỳ, nhảy `s + 1` chu kỳ từ `startDate`; `currentPeriod`,
  `recentPeriods`, `expiresAt` cùng gọi nó; `_anchor` / `periodAnchor` bỏ. Dữ liệu thật không có ngân sách nào dính.
- **Nhịp chi** (`3e827dc` → `8eb5b93`, 9 task inline): `nhip_chi.dart` thuần (`hocNhipChi`, `viTriTrongKy`) · `kyDaDongTruoc`
  trên lưới `mocKy` · `BudgetRepository.nhipChiTheoNganSach` đọc khoản chi **một** lượt (vế danh mục `khoanThuocNganSach`
  tách khỏi `getExpenses`) · cửa **`docNhipChi`** — nhịp là phần phụ, hỏng thì `{}` → chi đều · `budgetPaceOf(nhipChi:)`,
  `duPhongCua(nhipChi:)`, `DuLieuTaiPhanBo.nhipTheoNganSach`, `hangNganSach(nhipTheoNganSach:)`. Không đổi schema, payload,
  `tools_json`, khoá thông báo.
- ⭐ **Phép đo lật dự đoán "im"**: CSDL Realme có giao dịch từ **10/04/2026** (dữ liệu thử B2/B3 người dùng cho giữ) → *Ăn uống*
  học được 5 kỳ; dự phóng 1.048.709 → 930.000, chip *chậm* → *đúng nhịp*. Nghiệm thu Realme 360 dp đạt cả hai chiều.
- **Lỗi có từ trước lộ khi nghiệm thu**: ở 360 dp dòng *"Theo …: X"* cùng hàng chip dài bị cắt "…" — người dùng chọn đưa xuống
  **hàng riêng dưới chip** (`8eb5b93`). Trang chi tiết ngân sách chưa có màn Stitch; lượt `generate_screen_from_text` trả
  `timeout` — ✅ người dùng xác nhận tối cùng ngày: màn **có**, `414e3e01cd43401ea7be9217b5cb09f5`.
- `flutter test` **5615/5615**, 8 skip (thêm công cụ đo `test/tool/do_nhip_chi_test.dart`), analyze 26.

### 🔀 Gộp `main` @ `b38367e` (2026-10-05, commit gộp `9abb785`) — CORS động, sửa socket, làn ưu tiên Admin; backend đóng đơn 35

> Chuyển từ `CLAUDE.md` ngày 2026-10-13 (đợt dọn `CLAUDE.md`) — trước đó khối này chỉ nằm ở hàng *Việc thuộc backend*. Chi
> tiết soát: `docs/superpowers/backend/DA-XONG/SOAT_SAU_GOP_B38367E.md`.

- **Không xung đột**, cây `src/Client-app` không đổi hash `850866c4…`. PR #119–#120: CORS động `config/cors.js`, sửa kết nối
  socket, sửa làn ưu tiên Admin + chặn IP, bỏ ngoại lệ `isAdmin` ở `authLimiter`.
- Backend **đóng đơn 35** và chuyển sang `DA-XONG/` — `ls CAN-LAM/` khi ấy còn **đơn 34** `CLIENT_NHAC_SAU_APP_NGAN_HANG.md` + README.
- Client soát cùng ngày (đọc mã + `node --test` **166/166**): đơn 35 đạt cả bốn mục, nhưng đặt **đơn 36**
  `CAN-LAM/SOAT_SAU_GOP_B38367E.md` — lớp bảo trì cho qua mọi URL **chứa** `/auth/login` kể cả trong query (đo:
  `/api/sync/push?x=/auth/login` lọt khi bảo trì BẬT) + bốn chỗ nhẹ (khoá dự phòng `'secret'`, `/api/admin/*` ưu tiên trước xác
  thực, cắt tải nhận môi trường test theo đường dẫn chứa `test` — dính ở máy dev `D:\test_kltn`, CORS mọi project Vercel cùng
  tiền tố); client không phải sửa gì; nodemon nạp lại được (`index.js` tạo lại 09:40:30), OnePlus nối lại socket ngay.

### 🔀 Gộp `main` @ `f44ee8b` (2026-10-04, commit gộp `b5648b9`) — backend đóng đơn 31–33, AIOps bốn vector

- Bảy PR của NPBao (#111–#117, 03–04/10): AIOps Sentinel bốn vector + nhật ký sự cố (RCA), bảo trì hai chế độ có giờ
  kết thúc hẹn trước, che IP ở `refreshtoken`. **Không xung đột**, không đụng `src/Client-app` (cây giữ hash
  `ad38eb94…`, bộ test client không đổi — 5551/5551 đo trước gộp). **Không gói npm mới** (`package.json` chỉ đổi script).
- **Migration `database/15–18`** — CSDL dev **chưa áp** (tới `14`), backend **vẫn chạy được**: bảng `aiops_incident` /
  `aiops_setting` (15, 16) do chính `AIOpsIncidentRepository.initTable()` **tự tạo** lúc khởi động (`CREATE TABLE IF NOT
  EXISTS`, lỗi thì rơi về bộ nhớ); mã AIOps đọc/ghi qua `pool` chứ không qua model Prisma nên không cần `prisma
  generate`. 17 (che IP cũ của `refreshtoken`, `UPDATE`) và 18 (nới cột băm / IP) chỉ đổi dữ liệu và độ rộng cột —
  mã mới ghi IP đã che `a.b.xx.xx` vừa `varchar(45)`. Áp 17–18 vẫn cần câu cho phép gọi đúng việc.
- **Backend đóng cả ba đơn 31–33** và tự chuyển sang `DA-XONG/` (51 tệp + mục lục). Client soát bằng mã cùng ngày:
  - **33** ✅ — heuristic 4 (`feature.collector.js`) chỉ đếm khi `req.tokenReuseDetected` và chặn từ lần **thứ năm**; IP
    lấy `req.ip || req.socket.remoteAddress` rồi bỏ `::ffff:`; loopback được **miễn** khi `NODE_ENV=development` (`.env`
    dev đang đặt đúng thế) → bàn thử `adb reverse` thôi bị 403 15 phút; thân 403 có `code: 'AIOPS_QUARANTINED'`.
  - **31** ✅ — `allExpenses` chỉ nhận `Vay/no` **tiền ra**, DTI bỏ *Cho vay* và mọi khoản tiền vào, `trendVsLastMonth`
    trả `null` khi kỳ trước rỗng (`calculateTrendVsLastMonth`, có test). Backend **tự chọn** câu đơn để ngỏ: *cho vay*
    (tiền ra) **vẫn là tiết kiệm** trong 50/30/20 (`savingsKeywords` giữ `'cho vay'`). `node --test` FHS + quarantine:
    **29/29**.
  - **32** ✅ — hai câu trả lời trùng mặc định của client (không màn đồng ý riêng; backend tự ghi nguồn biên lai vào
    `LogicBusinessAI.md`, `Project.md`).
- ⚠️ `CAN-LAM/README.md` ghi *"0 đơn tồn đọng"* nhưng `ls` thấy **một** đơn: **34** `CLIENT_NHAC_SAU_APP_NGAN_HANG.md`
  (client viết 10-03 tối, **chưa push** nên backend chưa thấy). README do backend quản — không sửa.
- Ghi nhận, **không** ảnh hưởng client (Dio trên Android không gửi `Origin` / `Referer` / `x-client-platform`): đường
  ưu tiên Admin-web nhận diện bằng header **tự khai** (`x-client-platform: admin-web` trên `/auth/login`, `/auth/refresh`
  là bỏ qua quarantine và cắt tải), và quarantine bỏ qua `/auth/login` khi `username` **chứa** chữ `admin`. ✅ **Đơn 35
  viết 2026-10-04** theo yêu cầu người dùng — `CAN-LAM/SOAT_UU_TIEN_ADMIN_VA_CHAN_IP.md` (đọc mã, chưa chạy): hai chỗ ấy
  cộng hai chỗ cùng họ soát thêm — bước 4 làn ưu tiên đọc role bằng `jwt.decode` (không kiểm chữ ký), và `authLimiter`
  không gắn route nào; ca 10 `tests/unit/aiops.quarantine.test.js` đang khoá hành vi sai. Client không phải sửa gì.
- `Notification_Client-app.md` (backend quản) nay tả client đúng v27 / 9 tool / 20 loại / chuông có số đếm; một chữ
  lệch nhỏ: nhóm thứ sáu ghi `transaction`, tên thật là `bienDong`.

### ✅ Nhắc ghi sau khi dùng app ngân hàng — xong trọn 10 task, nghiệm thu Realme debug + release (2026-10-03)

- **Tài liệu chính: mục 8 `docs/BIEN_DONG_SO_DU_FEATURE.md`** (luồng, kiến trúc, quyết định, bẫy, bảng đo chạy nền,
  bảng nghiệm thu 13 dòng). Spec `specs/2026-10-03-nhac-ghi-sau-app-ngan-hang-design.md`; kế hoạch (gitignore) cùng tên ở
  `plans/` — nhật ký thi công cuối tệp. Thông báo cho backend: `CAN-LAM/CLIENT_NHAC_SAU_APP_NGAN_HANG.md`.
- **Người dùng thấy:** công tắc mới (mặc định TẮT) dưới *Biến động số dư* ở *Cài đặt thông báo → Tự động hoá giao
  dịch* → màn đồng ý → quyền *Truy cập dữ liệu sử dụng*. Dùng MB Bank / MoMo / ZaloPay ≥ 20 giây mà quanh đó không có
  tin, biên lai hay giao dịch → dòng *"MB Bank · HH:mm – HH:mm — Chưa thấy giao dịch nào"* trong danh sách *Biến động*
  (thẻ Sổ giao dịch nay *"Có N mục chờ ghi"*) + thông báo **im lặng** có nút *Không có giao dịch* → form số tiền trống,
  giờ = lúc mở app ngân hàng, ví theo nguồn.
- **Mã:** `77b0ff8` → `5cfb429` (Task 1–8) + bốn bản sửa lúc nghiệm thu: `c18e095` dải *"Đã xoá thông báo"* đứng yên
  hàng phút (`persist: false` — Flutter mới giữ SnackBar có `action`; đây là SnackBarAction duy nhất của app) ·
  `c2d6985` *Đăng xuất* ở **drawer** không làm gì (có sẵn từ 19/09 — context của drawer đã bị gỡ khi drawer đóng) ·
  `8deeeb5` phiên lúc **không ai đăng nhập** thành dòng nhắc khi đăng nhập lại (cờ máy `nhac_phien_dang_xuat`) ·
  `4818bcf` thanh tiêu đề màn đồng ý cụt ở 360 dp → *"Nhắc ghi giao dịch"*. Không đổi schema, không thêm trường đồng bộ,
  không thêm `NotificationKind`.
- **Đo:** nhắc tới 4–7 phút sau khi rời app (đường D1 hoặc worker 15 phút); bản release 1 vòng ~13 phút. Chưa đo: dòng 8
  (chuyển thật **có** tin → không nhắc — lần chuyển thật MB không bắn tin, nên đo được ca ngược: có nhắc), Doze (rút cáp,
  người dùng tự đo). `flutter test` **5551/5551**, 7 skip; analyze 26. Realme để lại debug `5efd5658…`.

### 🔀 Gộp `main` @ `29e9a89` (2026-10-03, commit gộp `8d31143`) — AIOps Sentinel chặn IP ở đường bình thường của client

- PR #109 (`7f1a096`): Admin-web thời gian thực + **AIOps Sentinel** (`modules/aiops/`). **Không xung đột**, chỉ chạm
  `src/Backend`, `src/Admin-web`, `docs/Admin-web`; cây `src/Client-app` giữ hash `f65c6734…` nên bộ test client không
  đổi (5463/5463 đo trước gộp). `node --check` 20 tệp JS đổi: 0 lỗi; không gói npm mới; không migration.
- ⚠️ **Nodemon không tự nạp lại** sau gộp (lớp vỏ cha đã bị dừng — nó chỉ in *restarting*, `node index.js` vẫn là tiến
  trình 08:51). Dừng cả cây rồi chạy lại `npm run dev` (người dùng cho phép): khởi động sạch 10:53, `/health` 200.
- **Đơn mới `CAN-LAM/SOAT_SAU_GOP_29E9A89.md`** (người dùng chọn viết): middleware *AIOps Quarantine* chặn IP **15 phút
  sau một 401 ở `/auth/refresh`** (heuristic 4) — đường bình thường của client (refresh hết hạn, tài khoản khoá / xoá —
  G36); IP lấy từ phần tử đầu `X-Forwarded-For` (tự khai được, bỏ qua `trust proxy`) → chặn được IP người khác; đếm theo
  IP phạt nhóm dùng chung (CGNAT; dev: mọi máy qua `adb reverse` là `127.0.0.1`); thân 403 dùng `error` thay `code`.
  Đo bằng `curl` với IP TEST-NET `203.0.113.7`. Client không đổi gì: 403 ở refresh là *tạm thời* (`LamMoiTamThoi`).
- ⚠️ **Dev:** một máy dính 401 ở `/auth/refresh` là mọi máy bị 403 `AIOPS_QUARANTINED` 15 phút; danh sách trong bộ nhớ —
  khởi động lại backend là sạch. ✅ **Hết từ gộp `f44ee8b`** (2026-10-04): đơn 33 đóng, loopback được miễn khi
  `NODE_ENV=development` — khối 🔀 `f44ee8b` phía trên.

### 🔀 Gộp `main` @ `1edab22` (2026-10-07, commit gộp `6b07033`) — backend đóng đơn 34, 37, 38; áp `database/20`

- Sáu commit backend: **migration 20** `Server_update_at` cho sáu bảng đồng bộ (đơn 37 — `/sync/pull` lọc, sắp và trả
  `maxSince` theo giờ server; LWW vẫn theo `update_at`), `/payment/subscription-info` trả thêm `limits · price ·
  packageDays` (đơn 38 — client đã đọc khi có, không đổi mã), sửa `CLIENT_INTEGRATION_GUIDE.md`, chuyển 34/37/38 sang
  `DA-XONG/` (**56** tệp). Xung đột duy nhất ở `CAN-LAM/README.md` (README của main viết trước đơn 39 — client thêm lại).
  Cây `src/Client-app` không đổi.
- ✅ **Áp `database/20` lên CSDL dev 2026-10-07** — người dùng cho phép đích danh (*"ok bạn hãy thực hiện"* sau câu hỏi
  gọi tên việc). Một giao tác `pg` từ `src/Backend`, tệp không BOM, backend dev không chạy. Đo trước/sau: 507 hàng sáu
  bảng không đổi, `Server_update_at = Update_at` ở mọi hàng cũ, đủ sáu cột `NOT NULL` · sáu chỉ mục · sáu trigger.
  `npx prisma generate`: `account.findFirst` chạy; `node --test tests/v2/sync.engine.test.js` **11/11**.
- 🛑 **Đo thấy cột mang HAI đồng hồ** (giao tác ROLLBACK, không để lại dữ liệu): giờ phiên PostgreSQL là
  `Asia/Bangkok`; Prisma `create` lưu UTC (`11:27:04`), Prisma `update` bị trigger `set_server_update_at()` ghi đè thành
  `CURRENT_TIMESTAMP` theo giờ phiên (`18:26:46` cho giá trị gửi `11:26:46Z`) — lệch **+7 tiếng**. Đơn **40**
  `CAN-LAM/SERVER_UPDATE_AT_HAI_DONG_HO.md` (mức cao). Hệ quả với client **hiện nay** chỉ là kéo lại thừa hàng vừa sửa
  trong 7 tiếng (mốc vẫn theo `update_at`); nhưng **G67 chưa đóng được** — client chỉ đổi mốc sang `maxSince` sau khi
  backend sửa đồng hồ (mục G67 `CLIENT_APP_KNOWN_GAPS.md`).

### 🔀 Gộp `main` @ `872462f` (2026-10-06, commit gộp `f088b2a`) — module thanh toán PayOS, backend đóng đơn 36

Hai commit NPBao (`0a118af`, `872462f`) cộng ba commit gộp: module `payment` (PayOS — tạo link, webhook, gói đăng ký,
scheduler hết hạn), `database/19_create_payment_subscription_tables.sql` (lúc gộp **chưa áp** lên CSDL dev; ✅ **áp tối
2026-10-06** theo cho phép đích danh + `prisma generate` — gạch cuối khối này), `schema.prisma` thêm model; cộng sửa đơn **36** (vá lách query bảo trì, bỏ `'secret'`, bỏ `isAdmin` theo URL,
CORS) và chuyển nó sang `DA-XONG/` (đếm bằng máy: **53** tệp). Phía client: hai chỗ dọn cảnh báo (`change_password_page.dart`
bỏ import thừa, `e2e_sqlite_to_backend_sync_test.dart` bỏ `?.`) — `flutter analyze` 26 → **21**; test liên quan xanh.

- **Xung đột duy nhất:** `CAN-LAM/README.md` — README của backend viết lại từ bản chưa có **đơn 37** nên làm rơi nó; bản gộp
  giữ cả hai (36 ✅, 37 ⏳).
- ✅ **`CAN-LAM/CLIENT_INTEGRATION_GUIDE.md`** (cũng ở `docs/Payment/`): backend giao client tích hợp thanh toán PayOS —
  **client đã tích hợp cùng ngày**, xem khối *Premium qua PayOS* ngay dưới. Hướng dẫn lệch mã ở **năm** chỗ (client theo mã):
  `payment.success` → sự kiện thật `account.upgraded`; return URL sang web Admin; `localhost:10000` → 3000; `http` → Dio;
  `/subscription-info` trả `accountType` không phải `type` — gom vào đơn **38** `CAN-LAM/CLIENT_PREMIUM_PAYOS.md`.
- ⚠️ **Backend dev KHÔNG khởi động được sau gộp** cho tới khi chạy `npm install` ở `src/Backend`: gói mới **`@payos/node`**
  chưa có trong `node_modules`, và `modules/payment/payos.client.js:1` nạp nó ngay khi `api/index.js` nạp routes — đo
  2026-10-06: `MODULE_NOT_FOUND '@payos/node'`. Client **chưa chạy** `npm install` (đụng `src/Backend`, cần cho phép đích
  danh — như lần gói Gemini 2026-09-27). Module thanh toán còn cần biến PayOS trong `.env`.
  ✅ **`npm install` đã chạy cùng ngày** theo cho phép của người dùng (*"ok hãy chạy backend đi"*) — backend dev chạy lại
  (`npm run dev`, cổng 3000, Redis vắng như mọi lần).
- ⚠️ **Bẫy do chính `npm install` sinh ra:** `package.json` có `"postinstall": "prisma generate"`, nên cài gói là **tự sinh
  lại Prisma client** theo `schema.prisma` mới — client ấy đòi cột `account.premium_expires_at` mà CSDL dev chưa có
  (`database/19` chưa áp), và **mọi** truy vấn bảng `account` vỡ `P2022`, kể cả đăng nhập (đo bằng `account.findFirst`).
  Đã sinh lại client từ `schema.prisma` của `3ef5db7` (trước gộp) — đo lại chạy. Hệ quả: `/api/payment/*` **chưa dùng
  được trên dev** (client không có model `payment_order`) tới khi áp `database/19` **và** `prisma generate` — cần cho phép
  đích danh. Lỡ chạy lại `npm install` thì khôi phục bằng `git show 3ef5db7:src/Backend/prisma/schema.prisma > prisma/schema.truoc_gop.prisma && npx prisma generate --schema prisma/schema.truoc_gop.prisma && rm prisma/schema.truoc_gop.prisma` (chạy trong `src/Backend`).
- ✅ **Áp `database/19` tối 2026-10-06** — người dùng cho phép đích danh (chọn *"Cho phép áp database/19"*). Một giao tác
  `pg` từ `src/Backend`, tệp không BOM, backend tắt sẵn. Đo trước/sau: `account` 19 hàng không đổi, thêm cột
  `premium_expires_at`, bảng `payment_order` + `payment_transaction`, sáu chỉ mục. `npx prisma generate` theo
  `schema.prisma` **hiện tại**: `account.findFirst` chạy, `payment_order.count()` = 0 — **lệnh khôi phục ngay trên thôi cần**
  (nay `npm install` sinh client khớp CSDL dev). Còn thiếu khoá PayOS trong `.env` (đếm 0).

### ✅ Premium qua PayOS — phía client (mã xong 2026-10-06 chiều, 15/17 task; 🚧 Task 16 nghiệm thu sandbox chờ người dùng)

Spec `docs/superpowers/specs/2026-10-06-premium-payos-client-design.md` (brainstorm 8 câu + kiến trúc + 5 phần, người dùng
duyệt; khối *"Chỗ thêm lúc viết"* có 6 điểm); kế hoạch 17 task `plans/2026-10-06-premium-payos-client.md` (gitignore, *Nhật
ký* cuối tệp); tài liệu `docs/PREMIUM_FEATURE.md`; đơn backend **38** `CAN-LAM/CLIENT_PREMIUM_PAYOS.md` (không chặn client).
Commit `b37b389` → `f94221b` (15 commit, một mỗi task; Task 5 làm trước Task 4 để `GoiRepository` biên dịch).

- **Chốt của người dùng:** bốn đặc quyền — Basic **3 ví · 3 ngân sách · 3 mục tiêu** đang hoạt động (bằng trần là vượt; hạ
  cấp thì giữ nguyên, chỉ không tạo thêm) + **Trợ lý AI & Nhập nhanh** khoá cho Basic (kể cả lệnh tạo C3); **đồng bộ không
  tách**; cache hạn theo tài khoản **so giờ máy** (lùi giờ máy khi offline kéo dài được — chấp nhận); **client thi hành,
  server quyết con số** (`limits`); mở `checkoutUrl` **ngoài app** (`url_launcher`, người dùng duyệt gói); nghiệm thu bằng
  **sandbox PayOS**; kiến trúc A — mô-đun `features/premium/`, một `conTaoDuoc`, **một cửa chặn** ở `redirect` ba route tạo.
- **Mô-đun:** `TrangThaiGoi` / `TranGoi` / `conTaoDuoc` thuần · `GoiStore` secure storage `goi_tai_khoan_<id>` ·
  `PaymentApi` Dio · `GoiRepository` (kho thắng `type`, `lamMoi` không ném, resumed giãn 5 phút, socket hỏi ngay) ·
  `NguonDemDangHoatDong` · `redirectTaoTheoGoi` · `GoiCubit` singleton ở gốc cây · ba màn `/premium`,
  `/premium/cho-thanh-toan` (poll 3 s khi đang hiện, PAID → lamMoi → Thành công → pop hai lớp), `/premium/lich-su` · thẻ Gói
  tab Cá nhân · dòng nhắc Trang chủ ≤ 3 ngày · băng khoá Trợ lý AI (Basic xét trước) · ô Nhập nhanh khoá.
  `RealtimeEvent.taiKhoanNangCap` (`account.upgraded`, tín hiệu, không toast, không kéo đồng bộ); `UserModel.loaiTaiKhoan`.
  **Không đổi schema, không trường đồng bộ.** `flutter test` **6023/6023** / 9 skip; analyze **21**; build `--release` đạt.
- ⚠️ **Bẫy lượt thi công bắt được, test mù:** `BlocProvider.of` bọc `ProviderNotFoundException` thành `FlutterError` (dùng
  `context.read`); hàng chữ cạnh vòng xoay tràn 155 px, khối chữ trong `Wrap` tràn 47 px ở 360 dp; không `pumpAndSettle`
  khi vòng xoay quay; xoá mềm là `deletedAt`; ngân sách không lặp hết hạn ở cuối kỳ đầu; Kotlin daemon rơi về biên dịch
  thường in stack trace mà build vẫn đạt — đọc `√ Built`.
- **Stitch:** 8 màn/khối tạo xong (5 lượt trả `timeout` nhưng màn có thật) — id ở `PREMIUM_FEATURE.md` mục 5, ✅ **người
  dùng xác nhận tối 2026-10-06**. **Việc còn:** Task 16 (sandbox: dán khoá PayOS vào `.env` — `database/19` + `generate` ✅ xong tối 2026-10-06 —
  ngrok hoặc webhook tự ký, 10 bước spec mục 13).

### ✅ E4 — SnackBar thành toast (2026-10-06 tối; ✅ nghiệm thu máy thật cùng tối)

✅ **Realme 360 dp**: bấm ✓ thiếu danh mục khi 16 phím số hiện → viên đỏ "!" *"Vui lòng chọn danh mục"* nổi **trên** bàn
phím số, không che *000 · 0 · ⌫* · vuốt ngang → tắt sau 0,5 s · trung tâm thông báo vuốt xoá → viên thùng rác *"Đã xoá thông
báo · Hoàn tác"*, bấm Hoàn tác thẻ trở lại. ⚠️ Lần bấm đầu **hụt** vì toast sống 3 s mà lệnh adb chụp-kéo-bấm mất hơn thế —
thông báo cũ *"Đồng bộ chưa thành công"* bị xoá thật (vô hại). Đo bằng adb thì chạm Hoàn tác trong **cùng** lệnh `adb shell`.

Người dùng chọn E4 của lượt UX 2026-09-19 và duyệt thiết kế trong chat (bounded, không spec). Đếm bằng máy: **88**
`SnackBar` ở **31** tệp (con số 176 của kế hoạch UX đếm cả lời gọi `showSnackBar(`), **một** có `action` (*Hoàn tác* ở
trung tâm thông báo).

- **Kênh** `ThongBaoNhanh.hien(cau, loai:, hanhDong:)` + hàm gọn **`baoNhanh(...)`** (`core/ui/thong_bao_nhanh.dart`):
  `LoaiThongBao` **lỗi** (vòng đỏ `expense`) · **xong** (xanh `income`, ✓) · **thông tin** (đen); `HanhDongToast` là nút
  chữ bên phải viên. Chưa đăng ký DI (widget test trần) thì bỏ qua.
- **`AppToast`**: câu phản hồi bậc **cao nhất** `_Bac.phanHoi` — người dùng chọn *"câu phản hồi thắng"* (đè mất mạng /
  đồng bộ lỗi, toast nền tới sau không đè nó); viên có nút mới nhận chạm (`IgnorePointer` theo `hanhDong`), bấm thì chạy
  rồi ẩn, không bấm vẫn **tự ẩn** (hết bẫy `persist` của SnackBar có `action`); bàn phím mở thì viên nổi **12 dp trên
  bàn phím** (trước nằm cố định trên thanh tab — sau bàn phím); câu tối đa **3** dòng.
- **Gán loại**: *"Vui lòng…"*, lỗi bắt được, câu chặn thao tác → lỗi; *"Đã…"*, *"…thành công"*, `*OperationSuccess` →
  xong; lưu giao dịch **kèm cảnh báo ngân sách** → thông tin; *"Đã đánh dấu…"*, *"đang phát triển"*, *"hệ điều hành
  đang chặn"* → thông tin.
- **Test**: helper `test/helpers/bat_thong_bao.dart` — `batThongBao()` gom câu trên kênh (kiểm câu + loại thay vì tìm chữ
  trên màn), `bocToast(bat)` dựng `AppToast` thật cho ca cần bấm *Hoàn tác*. **Test quét `lib/` thứ 19**
  `core/ui/khong_snackbar_test.dart` cấm `SnackBar` / `ScaffoldMessenger` mới. ⚠️ Đo vị trí viên phải bơm **ba** nhịp:
  ticker của `AnimatedSlide` bắt đầu ở khung SAU khung dựng — hai nhịp thì viên còn lệch nửa chiều cao (25 dp).
- **Stitch** `fb68baba5ad04368918911cbf987725b` *"Thông báo nổi (toast) - Ba biến thể"* — lượt gọi trả `timeout`, màn
  xuất hiện sau (✅ người dùng xác nhận tối 2026-10-06). Đối chiếu ra bốn chỗ lệch; người dùng chọn **chép cả bốn**
  (`719293c`): ① viên neo **trên bàn phím SỐ tự vẽ** của Thêm giao dịch — `BaoCheDayToast` (`core/ui/`; nay `shared/widgets/`, 2026-10-19) bọc 16 phím,
  đo khoảng đáy bị che, báo vào `cheDayToast`; `AppToast` nổi 12 dp trên đó (hệ điều hành không báo `viewInsets` cho
  bàn phím tự vẽ, nên bản trước đè hai hàng phím dưới). ⚠️ Rời cây thì trả 0 qua **microtask + quyền sở hữu kênh**
  — gán thẳng trong `dispose` là setState lúc cây khoá, và có thể xoá số của vùng mới dựng cùng khung. ② **Vuốt ngang**
  > 60 dp hoặc nhanh → viên bay ra rồi ẩn, **không** chạy Hoàn tác; kéo ngắn trượt về; viên nhận chạm chỉ trong đúng
  hình viên (`Center` không nhận chạm ở phần trống). ③ **Mọi toast tự ẩn sau 3 giây** (trước 4). ④ Viên lỗi dấu **"!"**
  (`Icons.priority_high`); câu mang biểu tượng riêng `bieuTuong` — thùng rác cho *"Đã xoá thông báo"*.
- Commit `7667ba6` (kênh + AppToast) · `acaa2a7` (88 chỗ + test) · `bbd378a` (dòng import) · `719293c` (theo Stitch).
  `flutter test` **6049/6049** / 9 skip, analyze 21. **Còn**: nghiệm thu máy thật — viên trên bàn phím hệ thống và trên
  16 phím số ở 360 dp, vuốt tắt, nút Hoàn tác bấm được.

### 🚧 Dự án C việc ba — thứ tự khối trang Phân tích theo thói quen xem (mã xong 2026-10-06, CHƯA nghiệm thu máy thật)

Spec `docs/superpowers/specs/2026-10-05-du-an-c-thu-tu-khoi-phan-tich-design.md` (duyệt); kế hoạch 9 task
`…/plans/2026-10-05-du-an-c-thu-tu-khoi-phan-tich.md` (gitignore). Task 1–8 xong (`fce6b00` → `6c5f7e2`), chi tiết ở mục
**3.36** `ANALYTICS_FEATURE.md`. Người dùng chọn **học rồi đề xuất**: trang đo giây đứng yên trên từng cụm (chín cụm),
đủ ≥ 5 ngày đã qua mà một cụm thắng ≥ 60 % thì hiện **một** thẻ *"Bạn hay xem ‹cụm› — đưa lên đầu trang?"*; bấm **Đưa
lên** mới đổi thứ tự và giữ nguyên; dòng *Về mặc định* cuối trang khi thứ tự khác mặc định. Schema **v29** — hai bảng
**cục bộ** `PhanTichGiayXems` · `PhanTichThuTuPhanHois` (test quét 15). `ThuTuKhoiCubit` riêng; **không đăng ký thì trang
y hệt cũ**. `flutter test` **5898** pass / 9 skip (ca skip thứ chín là công cụ `test/tool/bom_giay_xem_test.dart`),
`flutter analyze` 26.

🛑 **Việc còn lại — nghiệm thu máy thật** (Task 9 Step 3; 2026-10-06 không máy nào cắm, người dùng chọn làm tài liệu trước):
ba vế "trang đang hiện" của `TheoDoiXem` (sang tab khác, route chồng, tắt màn — giây **không** được tăng) là vùng
`flutter test` mù; rồi bơm 5 ngày → thẻ → Đưa lên / Về mặc định / Bỏ qua; 360 dp đưa *Xu hướng* lên đầu không tràn.

### ✅ G63 đóng — ví trùng tên giữa hai máy (2026-10-05 tối)

Trọn 14 task của kế hoạch (`f2a2f52` → `614634f`) + hai bản sửa do nghiệm thu bắt (`2274a1f`, `3544cc4`). Spec
`docs/superpowers/specs/2026-10-05-g63-vi-trung-ten-hai-may-design.md` (banner *thi công xong* + chỗ bản thi công khác bản
viết); mục G63 `CLIENT_APP_KNOWN_GAPS.md`.

- **Lõi** (Task 1–8): schema **v28** — cột **cục bộ** `wallets.bi_tu_choi_trung_ten` (payload ví vẫn 13 trường);
  `ViTrungTenResolver` là bộ nghe thứ **hai** của `pushResultStream` (đặt cờ khi `WALLET_NAME_DUPLICATE` /
  `UNIQUE_VIOLATION` trên ví); *bị giữ* = cờ ∧ còn ví sống khác cùng tên không mang cờ — **một** định nghĩa `capViTrungTen`
  (`wallet/domain/vi_trung_ten.dart`), đọc qua `ViTrungTenNguon` (engine hỏi qua cổng `CongViBiGiu` → `ViBiGiuDongBo` từ 2026-10-16); `_collectPendingOps` mục **0** giữ ví ấy cùng hoá đơn /
  mục tiêu / giao dịch dính tới nó; Sửa ví chỉ kiểm trùng tên khi tên đổi; kéo về có ví mặc định → máy chỉ còn một;
  `GopViService` + kế hoạch thuần `keHoachGop` (một nguồn cho hộp xác nhận và thi hành).
- **Giao diện** (Task 9–12, bốn màn Stitch người dùng xác nhận): thẻ **"VÍ TRÙNG TÊN"** đầu màn Quản lý ví
  (`c5a2cece…`) — mỗi cặp một hộp con với **Đổi tên** (hộp `5fea1834…`, gợi ý *"‹tên› (2)"*) và **Gộp** (hộp `303d12a1…`,
  in đúng dòng của kế hoạch); nhãn **CHƯA ĐỒNG BỘ** + chấm đỏ trên dòng ví — hàng tên + nhãn nay là **`Wrap`** (Stitch
  cũng `flex-wrap`; `Flexible` không đủ, hai nhãn đã tràn 31 px ở 360 dp với font test); dòng nhắc Trang chủ có ✕
  (`5dd90541…`), cờ ẩn `AnNhacViTrungTen` trong bộ nhớ, `AuthBloc` đặt lại khi đăng nhập.
- **Nghiệm thu hai máy ảo** (`FlowMoney_16G` × 2, `-read-only`; tài khoản thử **27** `thug63` tạo qua `POST
  /api/auth/register`; người dùng chọn) — đạt cả bốn bước spec mục 10. ⚠️ **Hai lỗi 5820 ca test mù:** (1) **vòng đồng bộ
  nóng** — bước **1b** gửi kèm danh mục của giao dịch **bị giữ** ở mọi chu kỳ → xung đột (không lỗi, không giãn cách) →
  `sync.completed` về chính máy ấy → `syncNow` → chạy bù: 291 chu kỳ / 5 giây; sửa: 1b bỏ giao dịch bị giữ. (2) **máy kia
  kéo thiếu sau Đổi tên** — bản ghi ghi lúc offline rồi bị giữ lên server với giờ ghi cũ hơn mốc kéo về của máy kia; sửa
  phần G63 bằng **`ThaViBiGiu`** (`wallet/data/services/tha_vi_bi_giu.dart`: gỡ cờ + mốc chặn, làm mới giờ sửa của ví và
  bản ghi từng bị giữ — gọi ở Đổi tên và ở engine bước 0 cho ví mang cờ mà không còn cặp, `ViTrungTenNguon.viCanTha`).
  Ca chung → **G67**, đơn backend **CAN-LAM 37** `KEO_VE_BO_SOT_BAN_GHI_DAY_MUON.md`.
- ⚠️ Bẫy đo: `uiautomator dump` gọi qua Git Bash cần `MSYS_NO_PATHCONV=1` — thiếu thì `/sdcard/ui.xml` thành đường dẫn
  Windows và dump ra **rỗng, im lặng**. Hai máy ảo cùng một AVD chạy song song bằng `-read-only` (không lưu gì khi tắt).

### 🧹 Dọn ví trùng tên trên Realme + mở G63 (2026-10-03)

Lượt đồng bộ đầu sau 11 ngày (đăng nhập lại khi nghiệm thu chia sẻ biên lai) báo **10 lỗi** — *"10 failed"* ghi từ 28/09.
Chẩn đoán trên CSDL Realme + PostgreSQL: hai máy cùng tài khoản 10 mỗi máy tự tạo "Ví MB Bank" / "Ví MoMo" ngày 30/09
→ máy đẩy sau kẹt `WALLET_NAME_DUPLICATE` mãi, pull kéo ví server về không xét tên → Realme có **hai ví trùng tên** (và hai
ví mặc định), giao dịch trong ví bị từ chối gửi lại mọi chu kỳ. Người dùng chốt **không làm tính năng** (chỉ xảy ra khi một
tài khoản dùng trên hai máy) → **G63 hoãn**, kèm phác thảo lối sửa đã duyệt một nửa; dữ liệu Realme **dọn qua giao diện**
(xoá 7 giao dịch thử + hai ví trùng của Realme), đo lại: server còn đúng một ví mỗi loại, Realme đồng bộ sạch. Mục G63
`CLIENT_APP_KNOWN_GAPS.md`.

📝 **2026-10-05 — G63 hết hoãn:** người dùng chọn làm. Thiết kế duyệt trong chat (phạm vi **chỉ ví**; cờ mặc định **bản
server thắng**; dòng nhắc Trang chủ có ✕), spec `docs/superpowers/specs/2026-10-05-g63-vi-trung-ten-hai-may-design.md`
— người dùng duyệt bản viết; kế hoạch 14 task (gitignore). **Chiều cùng ngày: Task 1–8 xong** (`f2a2f52` → `6a68d86`):
schema **v28** (cột cục bộ `wallets.bi_tu_choi_trung_ten`), `ViTrungTenResolver` (bộ nghe thứ hai của `pushResultStream`),
`_collectPendingOps` có mục 0 *bản ghi bị giữ*, Sửa ví chỉ kiểm trùng tên khi tên đổi, kéo về chỉ còn một ví mặc định,
`GopViService`. **Còn Task 9–13** (thẻ Gộp / Đổi tên, dòng nhắc Trang chủ, nghiệm thu hai máy, đóng G63) — ✅ **xong tối cùng ngày**, khối *✅ G63 đóng* phía trên. Khối trên là ảnh
chụp của ngày 03/10.

### 🔧 Hai sửa theo báo của người dùng trên OnePlus (2026-10-02) — ô OTP tràn (G62), đồng bộ xong thì im

Người dùng cắm OnePlus 13R, nối backend dev qua `adb reverse tcp:3000` + bản debug trỏ `127.0.0.1` (dòng địa chỉ sửa
tạm lúc build, **không commit**), đăng ký tài khoản mới (`quangdat`, id 26; OTP đọc từ dòng `[MOCK EMAIL]` của log
backend vì dev không đặt `SMTP_USER`), rồi báo hai điều:

- **G62 — hàng sáu ô OTP tràn 6,9 px** ở 361 dp. Sáu `SizedBox(width: 45)` cứng → widget chung **`HangOOtp`**
  (`auth/presentation/widgets/`), dùng ở cả `register_otp_page.dart` lẫn `otp_page.dart`. Chi tiết ở mục G62
  `CLIENT_APP_KNOWN_GAPS.md`.
- **Đồng bộ thành công thì KHÔNG hiện toast** — *"mỗi lần đồng bộ xong không cần thông báo, chỉ thông báo khi thất
  bại"*. `AppToast._khiDayXong` bỏ viên *"Đã đồng bộ xong"*; chỉ còn *"Một số thay đổi chưa lên được máy chủ"* (khi
  `failed > 0` và không `transportFailed`). ⚠️ Lượt thành công vẫn làm **một** việc: **gỡ** câu *"chưa lên được"* đang
  hiện — `SyncEngine` phát kết quả lần đẩy đầu trước Pull rồi phát kết quả lần thử lại ở cuối, nên thất bại tạm thời
  tới toast hai lượt và lượt sau lọt thì câu ấy hết đúng. Gỡ theo **nguồn** (`_Nguon.dongBo`), không theo bậc — toast
  mất mạng mang bậc đồng bộ. Hệ quả: *"Đã kết nối lại"* không còn bị viên đồng bộ nuốt. Bảng toast ở
  `NOTIFICATION_FEATURE.md` đã sửa.

`flutter test` **5193/5193** (4 skip; +6 ca OTP, +5 ca ở `app_toast_test`; hai ca cũ viết lại và các ca thứ tự ưu tiên
đổi sang toast thất bại), `flutter analyze` 26. Schema, payload, `pubspec` không đổi. Bản `c4a9c9aa…` đã cài lên OnePlus;
⚠️ **chưa nhìn lại** màn OTP trên máy (người dùng đã đăng ký xong trước khi bản sửa tới).

### ✅ Chia sẻ biên lai từ app ngân hàng — xong trọn 11 task: nghiệm thu Realme với biên lai MB thật (2026-10-02 tối), debug + release (2026-10-03)

Chi tiết ở mục **7** `BIEN_DONG_SO_DU_FEATURE.md`; spec `specs/2026-10-02-chia-se-bien-lai-design.md` (banner đầu tệp);
kế hoạch 11 task ở `plans/` (gitignore). Commit `86b7b91` → `ebfb9d98`. Thông báo cho backend:
`backend/CAN-LAM/CLIENT_CHIA_SE_BIEN_LAI.md`.

- **Vì sao:** D1 chỉ đọc thông báo đã hiện trên máy; người dùng báo chuyển khoản ngay trong app ngân hàng thì có lần
  không có thông báo. Đo Realme cùng ngày: sáu lần chuyển từ MB Bank, **một lần không có thông báo nào**.
- **Ở đâu trên app:** màn *"Giao dịch thành công"* của app ngân hàng → *Chia sẻ* → **"Ghi vào FlowMoney"** → vẫn ở app
  ngân hàng (Toast + tóm tắt không số) → mở FlowMoney → dòng *"biến động chưa ghi"* → form điền sẵn có **ảnh biên lai
  nhỏ** → Lưu / Bỏ qua (ảnh bị xoá).
- **Kiến trúc:** `NhanBienLaiActivity` (Kotlin, `Theme.NoDisplay`, không mở `MainActivity`) chép ảnh + hàng chờ →
  `NhapBienLai` (Dart, chạy SAU `NhapBienDong`) đọc chữ bằng ML Kit qua giao diện `DocChuAnh` → `docBienLai` (mẫu riêng
  MB Bank đọc theo vị trí; luật chung cho MoMo / ZaloPay / app khác) → hàng **loại 20** (không loại mới).
- **Chốt hỏng im lặng:** chia sẻ lặp nhận ra bằng **giờ in trên biên lai** (`blt`), không bằng cửa sổ 5 phút · biên lai
  trùng tin ngân hàng thì **gắn ảnh** vào hàng tin (mỗi hàng một ảnh, hàng gần giờ nhất) · dọn ảnh mồ côi phải tính cả
  hàng chờ Kotlin vừa ghi · tên tệp ảnh đi vào deeplink nên mọi chỗ ghép đường dẫn qua `tenTepBienLaiHopLe` · đăng xuất
  xoá ảnh, hàng chờ và hàng mang ảnh.
- **Không đổi:** schema (v27), payload đồng bộ, loại thông báo. **Đổi:** `google_mlkit_text_recognition` thành gói
  chính thức (người dùng duyệt; +11,1 MB thư viện arm64, +1,3 MB mô hình); manifest thêm một activity; thẻ Sổ giao dịch
  nói *"Từ thông báo ngân hàng và biên lai…"*.
- `flutter test` **5460/5460** (7 skip), 3 phút 40 giây (đo sau Task 10); `flutter analyze` 26. +84 ca so với 5376 —
  tệp mới: `core/ocr/` bốn tệp, `core/notification/bien_lai_noi_day_test` · `nhap_bien_lai_test` · `kho_bien_lai_test`,
  `transaction/domain/doc_bien_lai_test`, `transaction/presentation/form_bien_lai_test`.
- ✅ **Task 11 xong 2026-10-03** (mục **7.7** `BIEN_DONG_SO_DU_FEATURE.md`): trên Realme bản debug — chưa đọc được ·
  xem ảnh to · Bỏ qua / Lưu xoá ảnh · gỡ khỏi Recents / force-stop rồi chia sẻ vẫn nhận · đăng xuất xoá thư mục ảnh,
  hàng chờ và 3 dòng mang ảnh · chia sẻ khi đã đăng xuất bị từ chối; bản **release** (Realme và OnePlus 13R — Thư viện OnePlus giấu đích chia sẻ sau nút *Khác*) chia sẻ qua Thư viện ảnh, ML Kit
  đọc đúng. ⚠️ **Lượt ấy lộ bản release GÃY từ 01/10** (spike C4 thêm gói ML Kit): R8 dừng ở *Missing class* của bốn hệ
  chữ plugin chỉ khai `compileOnly` → `android/app/proguard-rules.pro` bốn dòng `-dontwarn` (Flutter tự nạp) + ca test
  `test/core/ocr/ban_release_r8_mlkit_test.dart`. Sửa thêm: nút ✕ màn xem ảnh to có **nền tròn tối** (chìm trên biên
  lai nền sáng), ca test đo tương phản ≥ 3:1. Dung lượng đo trên release: 11,06 MB thư viện arm64 + 1,49 MB mô hình.
  Ba màn Stitch người dùng xác nhận. Còn mở: mẫu riêng MoMo / ZaloPay (chờ biên lai thật) · bản thiết kế thứ hai *nhắc
  ghi sau khi rời app ngân hàng* — ✅ **xong 2026-10-03**, khối riêng ở đầu nhóm 10-03 của mục này.

### ✅ Dự án C, việc đầu — gợi ý danh mục theo số tiền khi ghi chú TRỐNG: xong + nghiệm thu Realme (2026-10-02)

Chi tiết ở mục **5g** `CATEGORY_RATIONALE.md`; spec `specs/2026-10-02-du-an-c-goi-y-danh-muc-theo-so-tien-design.md`
(banner đầu tệp); kế hoạch ở `plans/` (gitignore). Commit `cf0a879` → `83b1b77`, rồi bản sửa tự cuộn cùng tối.

- **Ở đâu trên app:** màn Thêm giao dịch — ô ghi chú trống, chưa chọn danh mục, đã có số tiền → thẻ *"Gợi ý danh mục"*
  (widget của B1) với câu lý do theo bậc tiền. Thứ tự nguồn: ghi chú có chữ → B1 → từ khoá; ghi chú trống → số tiền.
- **Luật:** `category/domain/phan_loai_so_tien.dart` — Naive Bayes trên bậc tiền (thang 1·2·5) + ngày thường / cuối
  tuần + ví, chỉ mẫu cùng chiều; danh mục gợi ý phải dẫn đầu bậc tiền. Phản hồi vào bảng sẵn có, `nguon = 'so_tien'`.
  Không giờ (giờ lưu là giờ nhập). Không đổi schema, payload, `pubspec`; không gọi Gemma.
- ⭐ **Phép đo lật thiết kế:** phát lại theo thời gian trên CSDL Realme (tài khoản 10, 67 giao dịch) với ngưỡng của B1 —
  thẻ thật sự hiện 5 lần, **đúng 1**. Người dùng chốt: chỉ khi ghi chú trống · hậu nghiệm ≥ **0,8** · ≥ **5** khoản ở
  bậc. Đo lại: thẻ im hẳn trên dữ liệu hiện tại (*chưa đủ để nói*). Công cụ: `test/tool/do_goi_y_so_tien_test.dart`.
- Kèm: hàng nút của thẻ gợi ý đổi `Row` + `Spacer` → `Wrap` (tràn 157 px ở 360 × 640 trong font test).
- `flutter test` **5374/5374** (7 skip — thêm công cụ đo), 3 phút 54 giây; `flutter analyze` **26**. +77 ca: 50 ở
  `category/domain/phan_loai_so_tien_test`, 27 ở `transaction/presentation/add_transaction_goi_y_so_tien_test`.
- ✅ **Nghiệm thu Realme RMX2205 (360 dp) tối 2026-10-02** (bảng ở cuối mục 5g): thẻ, câu lý do, *Chọn*, *Bỏ qua*,
  đổi đoạn / ví / **ngày**, gõ ghi chú — đạt; phản hồi ghi đúng hai hàng `so_tien`. ❌ Một lỗi: **thẻ khuất hẳn dưới
  16 phím số** — `find.text` của bộ test mù vì `SingleChildScrollView` dựng cả phần ngoài khung nhìn. Người dùng chọn
  **form tự cuộn tới thẻ** (`_cuonToiTheGoiY`): chỉ thẻ nguồn số tiền, chỉ khi thẻ vừa hiện hoặc đổi danh mục. Đo lại
  trên máy: thẻ và hai nút nằm trọn trên bàn phím số. `flutter test` **5376/5376** (7 skip; +2 ca đo VỊ TRÍ ở 360 × 800),
  3 phút 34 giây; `flutter analyze` 26.
- ⚠️ Dữ liệu thử **giữ lại** trên Realme (người dùng cho phép): sáu khoản chi 1.000 đ *Mua sắm* ở *Ví MB Bank* — đáp án
  các bộ câu AI đo trên máy ấy phải tính lại. Lượt đo chứng minh thẻ **chạy đúng luật**, chưa chứng minh thẻ **đoán
  đúng** (dữ liệu tự dựng).

### 🧭 Dự án huấn luyện B — bộ định tuyến HỌC cho Trợ lý AI: ✅ xong trọn 9 task (2026-10-02)

Chi tiết ở mục **9.45** `AI_EDGE_FEATURE.md`; spec `specs/2026-10-02-du-an-b-mo-hinh-dinh-tuyen-cau-hoi-design.md`
(banner đầu tệp). Commit `cc729f7` → `ef48b35`.

- **Là gì:** ở màn Trợ lý AI, câu hỏi mà luật `congCuTheoCauHoi` không nhận ra nay được một mô hình nhỏ (hồi quy
  logistic trên âm tiết, Dart thuần, trọng số là tệp sinh ra 76 KB) xét: đủ tin là **câu giao dịch** (p ≥ 0,76) thì
  phiên chỉ khai tool `truy_van_giao_dich`. Luật trước, mô hình sau; mô hình học mười nhãn nhưng app **chỉ nghe nhãn
  giao dịch** (người dùng chốt *hướng 1*). Định tuyến bằng mô hình là **mềm** — không ép chạy tool.
- **Mã:** `ai_edge/domain/dinh_tuyen_hoc.dart` (đặc trưng + phép đoán) · `trong_so_dinh_tuyen.g.dart` (sinh ra) ·
  `dinh_tuyen.dart` (đường ghép) · `data/vong_lap_cong_cu.dart` (`tenEp`, dòng log `định tuyến: …`). Phép học, hai bộ
  dữ liệu và hai công cụ chạy tay ở `test/tool/dinh_tuyen/` — không vào bản app.
- **Số đo:** bộ đo khoá 62 câu, mở đúng một lần — mô hình **0 câu định tuyến sai**, 13/18 câu giao dịch được định
  tuyến (⚠️ lạc quan hơn thực tế: hai bộ cùng người soạn). Realme (CPU, debug), 35 câu đổi đường trước / sau: tổng chờ
  48,2 → **36,9 s** (−23 %, ít hơn kỳ vọng 45 → 24 s), 35/35 không tụt, SAI 0 **sau hai bản sửa**.
- **Hai bản sửa lớp chắn do lượt đo lộ ra** (lỗ hổng có sẵn, không riêng phiên một tool): bộ chỉnh **luật 11b** gỡ
  `tu_khoa` chỉ là đoạn kỳ của câu hỏi; **`kiemKy` nay xét cả lượt kỳ tự do / mọi thời gian** (`GoiSoTraCuu.kyCua` +
  `KetQuaCongCu.kyTuongDuong`) — *"Tháng này bạn đã chi…"* cho số của tháng 9 từng được hiện. ⚠️ Lỗi kỳ này chỉ lộ khi
  lịch sang tháng mới: mốc 72 câu đo ngày 28/09, khi *"tháng 9"* còn là *"tháng này"*.
- 📌 **Việc mở, người dùng chốt làm SAU dự án B:** luật `congCuTheoCauHoi` lệch nhãn — 3/18 câu nó bắt trên bộ đo,
  18/201 trên bộ huấn luyện (danh sách ở cuối mục 9.45). ✅ **Sửa 2026-10-04** (`645a7e3`, luật lệch 18 → 0; đo Realme
  cùng ngày; kèm `516d6e8` — `kiemTen` chặn oan câu *"…ngân sách, bạn sẽ thiếu…"*). ✅ **Họ D và G xong tối cùng ngày**
  (`b9d32d6`, cuối mục 9.45 `AI_EDGE_FEATURE.md`): câu định nghĩa chung → `chuDeBiChan` từ chối ngay (đo Realme: hết câu
  lạc đề 45 s); *"hạn mức"* đọc như *"ngân sách"* (`_coNganSach`, trừ thẻ tín dụng) — 11 câu bộ huấn luyện `null` → đúng,
  không câu nào khác đổi đường. Đo Realme 5 câu: D ✅ · D2 (câu số liệu *"là gì"*) ✅ lọt · G ✅ · G2 ◐ · B2 ✅. ✅ **G2 sửa cùng tối** (`4064b8a`):
  *"sắp hết"* = ngưỡng cảnh báo riêng `isNearLimit` (cùng luật thông báo *Sắp vượt*) + đã vượt, mã nội bộ `kChonSapHet`
  (không vào enum gửi mô hình); đo lại Realme G2 và A3 ✅ *"…chưa ngân sách nào sắp hết, cũng chưa vượt hạn mức"*. ✅ **Lời hệ
  thống theo phiên** cùng tối (người dùng duyệt): `heThongCho(tenDich)` — phiên sáu tool giữ đúng 2.679 ký tự, phiên giao
  dịch 2.529 (bỏ hai ví dụ tool ngân sách không được khai), tám phiên còn lại 618 (chỉ phần chung). A/B Realme 9 câu: tổng chờ
  TB **19,3 → 13,3 s**, tám câu theo luật −5,3 → −8,5 s mỗi câu, nội dung 9/9 giữ hoặc tốt hơn (cuối mục 9.45).
  ✅ **Đường nhanh câu giao dịch — XONG 2026-10-05** (spec `2026-10-02-duong-nhanh…`, mục **9.46** `AI_EDGE_FEATURE.md`;
  `1d19c96` → `91d7666`): câu giao dịch luật đọc đủ → tool chạy trước, Gemma chỉ viết câu; C6 (kể thiếu khoản) chữa bằng
  **lưới kể tên** `ke_du_ten.dart` (người dùng chọn *"Gemma viết + lưới kiểm đủ dòng"*). Đo Realme CPU 05/10: 35/35 không
  tụt, SAI 0, chờ TB ~28 → **3,9 s** ở 31 câu đường nhanh; bộ đo khoá 18 câu 15 ✅ · 2 ◐ · SAI 0.

`flutter test` **5297/5297** (6 skip — ca thứ sáu là công cụ chấm bộ đo `do_bo_do_test.dart`), `flutter analyze` 26.
Schema, payload, `pubspec`, `tools_json`, lời hệ thống không đổi. Bản trên Realme: debug + `SPIKE_C4` `e57753f8…`
(= `ef48b35`). Kế theo lộ trình: **dự án C** (học trên máy từng người).

### 🔬 Dự án huấn luyện A — spike tra cứu xong (2026-10-02), không mã

Kết luận ở mục **10.6** `AI_EDGE_FEATURE.md`. Tinh chỉnh Gemma 4 E2B → gộp LoRA → `.litertlm`: **có đường**
(`litert-torch`; công cụ `litetune` của tác giả `flutter_gemma`, khớp `flutter_gemma_litertlm` 1.8.0 / LiteRT-LM 0.17.1),
**giấy phép cho phép** (Gemma 4 là Apache 2.0), **chi phí ~0** (Colab T4; bước xuất không chạy trên Windows). Rủi ro
đúng vào chỗ app dựa nhất: issue `litert-torch` #1013 còn mở — bản tinh chỉnh xuất ra **tụt tool calling 144 → 53/144**
(một tool vẫn đúng) — và bundle tự xuất **mất ảnh / âm thanh**. Chỉ là thứ đọc được, **chưa chạy gì**. Dự án B và C
không phụ thuộc kết quả này. Phép thử thật (**A2**: xuất nguyên bản → nạp trên hai máy → đo lại 10 câu C3 + 72 câu)
**chờ người dùng quyết**.

### 💰 Đơn vị *tỷ* sau chữ số — Nhập nhanh và lệnh tạo đọc được (2026-10-02)

Việc treo *"đơn vị tỷ"* xong. Thiếu ở đúng **một** chỗ: `_mauSoDonVi` / `_mauTrieuLe` của
`transaction/domain/doc_cau_giao_dich.dart` (số viết bằng chữ — `so_bang_chu.dart` — và bộ chỉnh tham số của Trợ lý
vốn đã có *tỷ / tỉ*). Nay *2 tỷ · 1,5 tỉ · 2 ty · 1ty2 · 1ty25* đọc được; `cachDocSoTien` thêm *"1 tỷ 2"* = 1,2 tỷ;
`ngay_trong_cau._sauLaDonViTien` thêm `ty|ti` (*"thu 2 ty"* không phải thứ Hai); `laSoTien` nhận *"2 tỷ"*.
⚠️ Regex chạy trên chữ **đã bỏ dấu**, nên `_donViDungDau` so lại chữ gốc: *"2 tí kẹo"* không phải hai tỷ. Trần 13 chữ
số giữ nguyên. `flutter test` **5209/5209** (4 skip; +14 ca), analyze 26. Đo OnePlus: Nhập nhanh *"mua nha 2 ty"* →
2.000.000.000 đ; lệnh tạo mục tiêu 2 tỷ ra thẻ đúng. ⚠️ Quan sát phụ, chưa sửa: số 10 chữ số ở màn Thêm giao dịch
chạm sát hai mép màn 361 dp (không có lề ngang quanh `FittedBox`).

### 🤖 C3 lệnh tạo bằng AI — đo OnePlus (GPU) 2026-10-02: 9 ✅ · 1 ◐ · SAI 0 sau hai sửa lưới kiểm

Việc treo *"C3 AI chưa đo OnePlus"* xong. Bảng và chi tiết ở mục **9.43** `AI_EDGE_FEATURE.md`. Tài khoản 10, gõ qua
adb, chấm theo thẻ hiện ra; thẻ hiện sau **~6–7 s** (Realme CPU 13–18 s), 0 `FAILED_PRECONDITION`, 0 sập; ba câu hỏi
gần giống không mở phiên lệnh; Huỷ đạt.

- Lần đầu **8 ✅ · 2 thẻ SAI** — cùng mô hình, cùng câu mà **GPU gọi tool khác CPU** (câu 8, 9) và bịa hạn (câu 10):
  câu 9 *"nhac toi dong tien dien hang thang"* ra thẻ *Tạo mục tiêu*; câu 10 mang *hạn 01/01/2027* câu không nói.
- Sửa ở `ai_edge/domain/lenh_tao.dart`, test đỏ trước: `_loaiTheoDauHieu` thêm dấu hiệu **hoá đơn** (*đóng tiền · trả
  tiền · nộp tiền · thanh toán · nhắc tôi*, xét sau ngân sách và tiết kiệm, câu có dấu so chữ có dấu); `_cauNoiThoiGian`
  bỏ **cụm chu kỳ** (*mỗi tháng*, *500k/tháng*…) trước khi tìm chữ thời gian. Đo lại hai câu: câu 9 → *Tạo hoá đơn ·
  hằng tháng · chưa rõ tên, số tiền* (◐ — thiếu tên), câu 10 → hết hạn bịa (✅).
- `flutter test` **5195/5195** (4 skip; +2 ca ở `lenh_tao_test`), analyze 26. `tools_json` không đổi (2.024).

### 🔀 Gộp `main` @ `573969f` (2026-10-02, commit gộp `fb9e3c0`) — sửa lỗi cú pháp scheduler, uptime Admin-web

Ba commit NPBao (`1c4c584`, `959cb9d`, `b24035b`) qua ba PR #106–#108, **không xung đột**, **không đụng
`src/Client-app`** — hash cây `src/Client-app` trước và sau gộp là một (`2d6974c8…`), nên `flutter test` /
`flutter analyze` không đổi kết quả. Chín tệp: Admin-web 4, Backend 3, tài liệu 2 (`Project.md` một dòng,
`docs/Deploy/ProcessAdmin.md`). Không tệp `database/N`, không đổi `schema.prisma`, không đổi `package.json`.
`CAN-LAM/` vẫn **một** đơn `SOAT_SAU_GOP_A7C03B7.md` — backend **chưa trả lời**, lượt gộp không chạm tệp nào đơn nêu.

- ⚠️ **Bản `a7c03b7` mang lỗi cú pháp làm backend không khởi động được.** `core/scheduler.service.js` khai
  `let timerHandle` **hai lần** (dòng 34 và 280) — `node --check` trên bản ấy báo *"Identifier 'timerHandle' has already
  been declared"*; `index.js:49` nạp tệp ấy trong khối `try` của bước khởi động, nhánh `catch` gọi `process.exit(1)`.
  Tức trên nhánh này backend dev **không dựng được suốt từ commit gộp `71234eb` (2026-10-01) tới `fb9e3c0`** — kết luận
  từ đọc mã + `node --check`; bản `a7c03b7` **không** được chạy thử. `b24035b` bỏ dòng 280 và thêm
  `tests/unit/core.scheduler.test.js`; sau gộp `node --check` hai tệp `scheduler.service.js`, `socket.js` đều sạch, và
  `npm run dev` **khởi động được** (đo cùng ngày: `/health` 200, log in dòng *Scheduler: … sẽ chạy sau 15.04 giờ*;
  Redis không chạy — ba dòng `Redis error`, không chặn).
  Hệ quả cho client: phép đo *đồng bộ từ khoá lên PostgreSQL* (đề xuất từ khoá / G61) treo từ 2026-10-01 nay ✅ **đo
  xong 2026-10-02 trên máy ảo** — bốn ca đạt, kể cả ca **Chuyển** đi đúng đường `saveKeywords`; bảng ở tiểu mục *Đồng bộ
  lên PostgreSQL* mục 5f `CATEGORY_RATIONALE.md`. Chưa đo: máy thứ hai nhận từ khoá.
- `core/socket.js` thêm `joined_admin_room` (phát riêng cho socket vừa vào phòng admin) và `admin_ping` (ack) —
  chỉ cho Admin-web; **không** thêm sự kiện nào tới phòng `account_<id>`, client không đổi gì.
- Admin-web: thẻ uptime, công tắc bảo trì tách khỏi API đo tải, Audit Log tự cập nhật qua socket — ngoài phạm vi client.

Client **không đổi mã**, không đặt đơn mới.

### 🔀 Gộp `main` @ `a7c03b7` (2026-10-01, commit gộp `71234eb`) — backend trả lời bốn đơn, trung tâm vận hành Admin

Chín commit, **không xung đột**, **không đụng `src/Client-app`** (27 tệp: Backend 14, Admin-web 8, tài liệu 5).
`CAN-LAM/README.md` báo mục 27–30 *"hoàn tất 100%"* nhưng **không chuyển tệp nào**. Client soát bằng mã tại HEAD và
truy vấn chỉ đọc trên CSDL dev, chuyển cả bốn đơn sang `DA-XONG/` (mục **4b** mục lục; nay **48** tệp, đếm bằng máy),
và đặt **một** đơn mới `superpowers/backend/CAN-LAM/SOAT_SAU_GOP_A7C03B7.md`:

- **Seed `grab`** ✅ — `seed.js` + `database/14_fix_grab_keyword_category.sql` (chỉ hai hàng `Is_default`).
  ⚠️ Tệp 14 mở đầu bằng **BOM** (tệp 5–13 không có) — chạy qua gói `pg` phải bỏ ba byte đầu. CSDL dev **đã áp
  cùng ngày** theo cho phép đích danh của người dùng (trả lời *"cho phép"* cho đúng một câu hỏi về tệp này): một giao tác
  `pg` trên `PersonFinance` cục bộ, đo trước / sau — đúng **2** hàng đổi `Update_at`, bảng vẫn 188 hàng, **12** bản sao
  *Ăn uống* / *Di chuyển* của các tài khoản **giữ nguyên** bộ cũ (đúng phạm vi của đơn: chỉ tài khoản mới nhận bộ mới).
  Không cần `prisma generate`.
- **Tài liệu thông báo** — ba payload socket nay khớp mã; `user.notification` ghi rõ chưa có nguồn phát; kho người dùng
  thôi lưu `BankTransactionPending`. Chưa sửa: *"5 nhóm / 19 loại"*, các hàm / route không tồn tại, lời hứa *"offline
  dài ngày"*, và dòng *"chấm đỏ tĩnh"* — nay sai theo chiều ngược vì client **đã có số đếm**.
- **FHS — bản sửa sinh hai lỗi mới**, đã xin sửa:
  - `financial.snapshot.service.js:300-303` gom `Chi` + `Vay/no` **không xét chiều tiền**, rồi `Math.abs` + so tên:
    tiền cho vay, tiền thu nợ về, tiền vay nhận về đều thành *trả nợ* (DTI) và *tiết kiệm* (50/30/20). Đo dev: cả
    CSDL có 2 hàng `Vay/no` sống, tài khoản 10, `Cho vay` −800.000 và +500.000 → 1.300.000 "trả nợ" cho người không nợ
    ai. Ca test 8 **khẳng định** hành vi sai. Luật đúng phía client: `analytics/domain/vai_vay_no.dart`.
  - `trendVsLastMonth` trả `'+100%'` khi kỳ trước rỗng (:361-362). Mọi tài khoản dev 16–29 ngày tuổi → mọi danh mục
    top 3 "+100%". Không ca test nào gọi phép tính này.
- **Chức năng 3** ở `LogicBusinessAI.md` 🟢 (D1, không SMS, ba nguồn). `Project.md` :1645, :2757, `ORC.md:73` và
  `docs/progress/Client-app.md` §5.2, §13.5 vẫn tả SMS / gọi API phân loại.
- **Trung tâm vận hành Admin** (`/admin/system/health`, `/admin/audit-logs`, trang Broadcast, cảnh báo RAM / tỉ lệ lỗi
  mỗi 5 phút) chỉ thêm route dưới `/admin` và bộ đếm ở middleware cắt tải — **không** chạm `/sync`, `/auth`, socket
  client. Trang Broadcast nay phát `system.broadcast` thật; client không nghe (tên lạ bị bỏ qua) — đúng phần *chưa
  nhận*.

Client **không đổi mã**; chỉ sửa đường dẫn bốn đơn ở tài liệu và một chú thích (`doc_tin_bien_dong.dart`).

### 🔀 Gộp `main` @ `47c9bde` (2026-09-30 tối, commit gộp `b350d40`) — thông báo phía server, chống quá tải, đóng đơn chatbot

Ba commit NPBao (`e2621da`, `e497695`, `8c677ab`), **không xung đột**, **không đụng `src/Client-app`**. Soát bằng mã
(hai agent đọc song song + kiểm lại từng dòng nêu trong đơn), kết quả ở đơn mới
`superpowers/backend/DA-XONG/SOAT_SAU_GOP_B350D40.md`:

- **Tài liệu mới `docs/Notification/Notification_Client-app.md`** giao client nghe `account.countdown`,
  `system.broadcast`, `user.notification`, gọi `/api/notifications/*`, lưu thông báo server vào `AppNotifications`
  và đồng bộ trạng thái đã đọc.
  - Cả ba payload **lệch mã** (`daysRemaining` chứ không `daysLeft`; `message` / `createdAt` chứ không `content` /
    `broadcastAt`).
  - `user.notification` **0 chỗ phát**.
  - Broadcast nằm ở kho admin, nên `GET` của người dùng không trả nó.
  - Kho người dùng giữ `BankTransactionPending` kèm `accountNumber`.
  - Người dùng chốt **chỉ nhận số đếm trên chuông**. Phần còn lại trái quy tắc 9 (bảng cục bộ) và cam kết payload hộp
    đen, **chưa nhận**. ✅ Số đếm trên chuông **làm xong 2026-09-30 đêm** (`554eeac`, Stitch `ec9eda7c…`, Realme
    hiện 42 = SQLite) — mục 4.9 `NOTIFICATION_FEATURE.md`.
- **Đơn chatbot** `CHATBOT_AI_CON_LECH_SAU_8BBDD97.md` đóng, sang `DA-XONG/`: sáu lệnh nghiệm thu đạt, 7/8 mục đúng.
  Còn **hai lỗi mã FHS**, đã xin sửa:
  - DTI gần như luôn 0 — `financial.snapshot.service.js:298` lọc `classify === 'Chi'` trong khi Vay/nợ là `'Vay/no'`;
    fixture test gán `'Thu'`.
  - `trendVsLastMonth` hằng `'0%'` (:330).
- **Chống quá tải** (`app.js`: bảo trì / cắt tải 503, retry guard 429 sau 4 POST giống hệt trong 10 s, timeout 30 s)
  **không** chạm đồng bộ client: pull là GET, push mang `pushedAt`.
- Tài liệu AI (`LogicBusinessAI.md`, `ORC.md`) chỉ đổi tên mô hình. Commit message *"shift layers 1-2 to Client-app"*
  **không ứng với dòng diff nào**. Nhiều câu tả client cũ (SMS, v24, 7 tool, `Category.Keyword`, SyncQueue) — gom vào
  mục 5 của đơn.

### 🔀 Gộp `main` @ `422debf` (2026-09-26, commit gộp `bd17a57`) — backend trả lời bốn đơn, chatbot trực tuyến, múi giờ VN

Bốn commit NPBao cùng ngày, không xung đột, **không đụng `src/Client-app`**. Bốn đơn của client chuyển sang
`DA-XONG/` (nay 42 tệp + mục lục, đếm 2026-09-26). Client soát từng đơn bằng mã và đặt **một đơn mới**,
`superpowers/backend/CAN-LAM/CHATBOT_AI_SOAT_SAU_422DEBF.md` — nên `CAN-LAM/` lại có **một** tệp xin (README của backend
vẫn ghi 0, vì client không sửa tệp ấy) *(đóng ở `eceb6c9` ngày hôm sau, khối trên)*:

- **Đơn vòng hai `AI_EDGE_SLM_SOAT_SAU_B147FEE.md`**: ✅ **đủ 12 chỗ** — bốn lệnh nghiệm thu ra 0 dòng, B5 và D1 nói cùng một
  cửa sổ cuộn, câu G1 mới khớp `buocLamTron` của `tai_phan_bo.dart`.
- **Đơn 10 chức năng AI**: sửa đủ chữ (ba lệnh `grep` nghiệm thu ra 0 dòng); chức năng 7 **chốt lối A** (backend tự tính FHS;
  client chỉ gọi `GET /api/ai/chatbot/snapshot` — ⚠️ endpoint này backend **đã gỡ 2026-11-07**, câu là ảnh chụp 2026-09-27). **Mục 1.3 (F1 ⟷ gửi dữ liệu sang Gemini) không được trả lời trực
  tiếp**: backend dựng *Privacy Shield* — snapshot gộp theo danh mục, `maskPII` che dãy số và email — và coi thế là đủ.
  Đọc mã: tool `get_category_transactions` vẫn gửi **từng giao dịch** (số tiền không làm tròn, tên danh mục, ghi chú sau
  `maskPII`) cho Gemini. Module chatbot **không gọi hàm giải mã nào**, nên ghi chú nằm trong CSDL ở dạng nào thì đi ra ở
  dạng ấy; máy dev không đặt `DATA_ENCRYPTION_KEY` *(câu ở đây hôm qua ghi "thứ gửi đi là bản mã" — chưa đo, và sai trên
  máy dev)*. `debtToIncomeRatio` là **hằng 0,1**; 50/30/20 xếp bằng **danh sách từ khoá tên danh mục**.
- **Đơn biến động số dư trên máy**: **duyệt toàn diện** 5/5 theo mặc định client, cộng một điều bắt buộc — **màn giải
  thích + xin đồng ý** trước khi dẫn tới Cài đặt quyền thông báo. Thiết kế dừng ở Phần 1 (kiến trúc) chưa duyệt.
- **Đơn bỏ liên kết ngân hàng**: ⚠️ đóng bằng *"PO giữ nguyên mã nguồn và tài liệu làm baseline"* — năm chỗ tài liệu tả
  client có liên kết ngân hàng **vẫn nguyên** (`Project.md:992`, `docs/progress/Client-app.md`, `Rule_project.md`,
  `docs/progress/Backend.md`, `docs/Bank/Client-app.md`); đơn mới mục 8 xin xác nhận là cố ý. Đọc năm tệp ấy như ảnh chụp.
- **Mới, chờ người dùng quyết**: `docs/AI/ChatbotAI_Moblie.md` giao client dựng **chế độ trực tuyến** cho màn Trợ lý AI
  (SSE `POST /api/ai/chatbot/chat/stream`, thẻ FHS, bảng cục bộ `LocalChatMessages`, nút đổi Online/Offline, 6 tiêu chí
  AC-MOB). Client **chưa nhận**: người dùng chọn AI trên máy để dùng được khi mất mạng, và chế độ này gửi số liệu sang
  Google. ⚠️ Hợp đồng API trong tệp ấy **lệch mã** ở `meta`, `done`, mã lỗi 503 và giới hạn `history` — đơn mới mục 3.
  *(Ảnh chụp 2026-09-26. Người dùng đảo ngày 2026-10-11 — tích hợp **hỗn hợp**, thi công 2026-10-17: khối 🌐 đầu mục 14;
  năm chỗ cố ý không làm theo tệp ấy ở đơn CAN-LAM 47.)*
- 🛑 **Lỗi mã backend đo được 2026-09-26** (đơn mới mục 7; không chặn client vì client chưa gọi): khoản chi lưu **âm** trên
  PostgreSQL (truy vấn đọc: **23/23** hàng `Chi` âm, **6/6** hàng `Thu` dương) mà mã FHS cộng như số dương — quỹ khẩn cấp
  luôn **0**, 50/30/20 **âm**, top danh mục chi đảo, `compare_spending_periods` báo chi **giảm** khi chi tăng; test backend
  xanh vì fixture dựng khoản chi bằng số dương. Nhánh fallback phát **cùng một đoạn văn** cho mọi câu hỏi, dưới dạng
  `delta` bình thường, và **bịa số** khi số thật bằng 0 (`|| 70`, `|| 1.5`). Trang Copilot của Admin-web đọc
  `delta.content` trong khi server gửi `delta.text`, và gọi `GET /ai/chatbot/financial-health` — route không tồn tại.
- ⚠️ **Backend dev KHÔNG KHỞI ĐỘNG sau lượt gộp này** cho tới khi chạy `npm install` trong `src/Backend`:
  `chatbot.service.js:6` `require('@google/generative-ai')` nằm trên chuỗi nạp `api/index.js` → `ai.routes.js:9`, mà
  `require.resolve` trả `MODULE_NOT_FOUND` trên máy này. Đo đồng bộ với backend dev thì phải cài trước; đụng
  `src/Backend` nên **client không tự chạy** — cần người dùng cho phép đích danh.
- Múi giờ: backend đặt `process.env.TZ = 'Asia/Ho_Chi_Minh'` ở `index.js`, `.env.example` thêm `TZ`; Admin-web
  `dayjs.tz.setDefault`. Client không đổi gì — client vốn gửi `updated_at` ISO UTC.
- ⚠️ Tài liệu backend tự lệch trong cùng commit (đơn mới mục 2, 3, 6): `Project.md` có **hai** mục `### 11.41`; chức năng
  4 và 7 mang **bốn** trạng thái ở bốn chỗ; tên endpoint FHS là `/financial-health` ở `ChatbotAI.md` + `Project.md` §11.43
  nhưng `/snapshot` ở mã. Tài liệu backend quản, client không sửa.

### 🔀 Gộp `main` @ `c47e6e2` (2026-09-25) — bảng 10 chức năng AI của NPBao

Commit gộp `4f37653`, không xung đột, chỉ 5 tệp tài liệu backend (`Project.md` §8.5 + §11.42, `docs/AI/LogicBusinessAI.md`,
`AI_ARCHITECTURE_DIAGRAM.md` mới, `Classify.md` §1.3, `ORC.md`). Client soát bằng mã và gửi đơn
`superpowers/backend/DA-XONG/AI_PHAN_DINH_10_CHUC_NANG_SOAT_C47E6E2.md` (đóng ở `422debf`) — người dùng chốt: chatbot backend **vẫn làm**,
còn mâu thuẫn với F1 (kết quả function-calling, ảnh OCR **không che**, tầng 3 đều gửi dữ liệu cá nhân sang Gemini)
**để backend quyết**. Ba kết luận phía client, **không đổi mã**:

- **Phân loại T2 (Jaccard của `nlp.matcher.js`) KHÔNG đưa lên client.** Đo với bộ từ khoá thật của tài khoản 10: ở 11 ghi
  chú mà T1 im, T2 đoán thêm 3 và **sai 2** — *"đi chợ" → Cho vay* ("chợ" bỏ dấu thành "cho"), *"tiền nước" → Nhà cửa*.
  CSDL thật chỉ có **1** ghi chú do người dùng tự gõ nên không đo được quy mô lớn. T1 vốn đã chạy ở
  `CategorySuggestionEngine`.
- **OCR và khử trùng lặp chưa làm được ngay**: `.env` dev không có `GEMINI_API_KEY` (endpoint luôn 500
  `CONFIG_MISSING`), chưa có màn Stitch, và chống quét trùng cần mở `provider`/`bank_tran_id` qua đồng bộ — trái quy tắc
  4 hiện hành. Dedup không có nguồn dữ liệu nào khác (SMS không đọc, ngân hàng đã bỏ). *(Ảnh chụp 2026-09-25 — cùng ngày
  đơn biến động số dư được viết, và backend duyệt nó là phần client của chức năng 3; xem khối trên.)*
- **Sức khoẻ tài chính (chức năng 7)**: client đề nghị backend tự tính từ PostgreSQL; nếu giữ lối *client đóng gói* thì
  cần schema từng trường trước, và 50/30/20 cần nhãn thiết yếu/mong muốn mà cả hai đầu chưa có.

### 📋 Thứ tự làm việc mới sau cổng C (người dùng duyệt 2026-09-23 tối)

Lộ trình kiến trúc Edge AI đã đi hết phía client (chặng 1–4 xong, cổng A · B · C đạt, chặng 5
bỏ, chặng 6 là việc backend), nên người dùng duyệt một thứ tự mới, theo hai nếp đã chốt — *sửa lỗi
trước, thêm tính năng sau* và *ưu tiên giá trị người dùng*: **1a** ✅ số thu/chi Trang chủ ·
**1b** ✅ canary cho phiên có tool · **1c** ✅ tên đối tượng có chữ số qua được lớp chắn *(thêm vào
thứ tự tối muộn cùng ngày — lượt soát trước bước 2 đo ra nó là lỗi đang chạy)* · **2** hai tool đọc còn lại của đơn đặt hàng cổng B + tool tìm
giao dịch + phép đo 20 câu lệnh *(✅ spec đã duyệt —
`superpowers/specs/2026-09-23-buoc-2-ba-tool-doc-tim-giao-dich-design.md`, viết tối muộn 2026-09-23, ba chỗ
thêm lúc viết duyệt ở phiên sau (mục 1.2 hàng 11–13); mã xong task 1–8 của kế hoạch 9 task,
`BoCongCu` **bảy** tool; spike Realme đo bảy khai báo vượt trần 2048 nên `maxTokens` nay **4096** (RAM đỉnh
+0,71 GiB, vượt ngưỡng 0,5 GB — người dùng duyệt); 🛑 **cổng D chưa đạt** lần đo 1 ngày 2026-09-24 — nhóm C
13/20 tool · 5/20 tham số, nhóm A tụt (7/8), 5 câu SAI (mục 9.17 `AI_EDGE_FEATURE.md`); hướng sửa đã chốt 2026-09-24 — spec bước 2b
`superpowers/specs/2026-09-24-buoc-2b-tu-choi-giu-cho-mo-ta-tool-design.md`, đã duyệt, kế hoạch 10 task —
✅ **mã xong 2026-09-24** (`5357209` → `e0e4a98`: lượt bị từ chối thôi là đã tra cứu → mẫu câu trung thực L1b /
L2b · giá trị giữ chỗ = không lọc · `ky` của `tim_giao_dich` bắt buộc + `moi_luc` · mô tả tool mới), 🛑 **cổng D
lần 2 vẫn chưa đạt** cùng ngày (mục 9.18): năm câu SAI của lần 1 hết SAI, nhóm A 8/8, nhưng nhóm C **tụt** còn
10/20 tool · 4/20 tham số, và 1 câu SAI mới (bẫy 4.44 — tham số thừa làm hẹp bộ lọc); đòn bẩy kế tiếp (đổi tên
`chi_tieu_theo_ky`) chờ người dùng quyết. ✅ **Bước 2c mã xong 2026-09-24 chiều** (`1301de9` → `5b7b7f4`; spec
`superpowers/specs/2026-09-24-buoc-2c-luot-rong-theo-bo-loc-va-ten-snake-case-design.md`): `khopTheoTen` bậc ba
đọc `_` là dấu cách; lượt `tim_giao_dich` 0 khoản là báo cáo về bộ lọc — cổng hiện chữ đóng, mẫu câu nêu bộ lọc,
nhánh L2c. 🛑 **Cổng D lần 3 vẫn chưa đạt nhưng SAI = 0** (mục 9.19): hai bẫy đóng, lời gọi tool y hệt lần 2
(10/20 · 5/20) — đòn bẩy vẫn là đổi tên `chi_tieu_theo_ky`, chờ người dùng quyết; bẫy mới 4.46. ✅ **Đổi tên
tool cùng chiều** (`61f66ba`): `chi_tieu_theo_ky` → `tong_ket_thu_chi_ky`, mô tả giữ nguyên — 🛑 **cổng D lần 4 vẫn
chưa đạt** (mục 9.20): tool 13/20 · 6/20 nhưng SAI 2 (bẫy 4.42 hết "chặn do may": *"một triệu"* viết bằng chữ), bẫy
mới 4.47 (nhãn *Số khoản* ≠ chữ "giao dịch" của mô hình). Đổi nhãn đếm thành *Số giao dịch* (`a68a842`) — cổng D
lần 5 (mục 9.21) y hệt lần 4: bẫy 4.47 chỉ đổi chỗ (C5, C17 hiện, C8 lại bị chặn), gốc là `kiemNhan` cần nhãn có
từ đồng nghĩa — ✅ **mã xong** (`235d11f`, mục 9.22: `SoLieu.nhanKhac`, `nhanKhopAmTiet` dùng chung cho `kiemNhan`
và `theCuaCau`) — ✅ **đo lần 6 tối cùng ngày** (mục 9.23): bẫy 4.47 **đóng**, 33/34 câu y hệt lần 5, chỉ C8 lên bậc chữ mô hình; 🛑 cổng D **vẫn chưa đạt** — 13/20 · 6/20, nội dung đúng 8/20, SAI 2 (4.42); người dùng chọn 4.42 — ✅ **đóng trọn ba commit** (`b43d5ae` số viết bằng chữ + `SoLieu.nhanXungDot`; `6ca112f` xét trên câu đã bỏ tên; `986307c` nhãn chiều cho hàng `tim_giao_dich`), lần đo 7 lộ hai lỗi thật (*Chi khác* · *Kiem thu hoa don*), lần đo 8 (rạng sáng 25/09, mục 9.24) **SAI = 0**, 31/34 câu y hệt lần 6, tool y hệt bốn lần liền; 🛑 cổng D vẫn chưa đạt dòng 2–3 — người dùng chọn mô tả tool → ✅ **lát định tuyến** (`5ee1a37`, mục 9.25: ví dụ định tuyến trong lời hệ thống — lật "không few-shot" của 4b, `tim_giao_dich` lên đầu, mô tả thu hẹp), lần đo 9 (rạng sáng 25/09): tool **18/20** ✅, nội dung đúng 12/20, SAI 0, ĐC3 đạt lần đầu, nhưng tham số **9/20** ✗ (thiếu `chieu` · tên danh mục/ví vào `tu_khoa` · ngưỡng/kỳ) và B3 tụt; người dùng chọn ví dụ điền tham số → ✅ (`8a4782b`, mục 9.26), lần đo 10 chỉ 13 câu chưa đạt: gộp **B 3/4 ✅ lần đầu**, tool 19/20, tham số 13/20, nội dung 13/20, nhưng **SAI 1 — bẫy mới 4.48** (B1 nêu tên bịa "mua nhà", câu không số lọt ba lớp chắn); người dùng chọn lớp chắn tên → ✅ `kiemTen` (`ec13fdf`, mục 9.27) — lần đo 11 (8 câu) B1 bị bắt, **SAI 0**, gộp A 8/8 · B 3/4 · tool 19/20 · tham số 13/20; người dùng chọn chắn ở tầng mã → ✅ **bộ chỉnh tham số theo câu hỏi** (`chinh_tham_so.dart`, bốn commit tới `9de2d82`, mục 9.28): tham số 13 → 19/20, **cổng D ĐẠT cả năm dòng** gộp lần 13 (Realme, 34 câu) + lần 14 (OnePlus, 3 câu), SAI 0; ⚠️ chưa có mốc sạch một máy với bản cuối, ba lỗi của bộ chỉnh lộ qua ba lần đo, dữ liệu đổi trong đêm 25/09; **việc kế tiếp**: mốc sạch trên OnePlus rồi **bộ câu hỏi mới** để kiểm tổng quát — thứ tự ở cuối mục 9.28)* · **3** nhập giao dịch bằng câu · **4** tạo hoá đơn · mục tiêu ·
ngân sách bằng lệnh · **5** gắn danh mục hàng loạt · **6** giọng nói, chụp hoá đơn. Bảng đầy đủ
kèm lý do ở **đầu** `superpowers/plans/2026-09-21-ai-viec-tiep-theo.md` (thư mục `plans/` bị gitignore
nhưng tệp này **được theo dõi** từ `bdf0f81` — câu cũ ở đây ghi "(gitignore)"). ⚠️ Bước 3–4
là **chiều ghi** và **đổi bất biến ④** của `AI_AGENT_ARCHITECTURE.md` (*"không tool nào ghi"* →
*"không tool nào ghi thẳng — chỉ trả đề xuất để người dùng duyệt"*): cần brainstorm, spec, màn
Stitch và người dùng duyệt trước khi viết mã.

### ✅ Bước 1c — tên đối tượng có chữ số qua được lớp chắn (2026-09-23 tối muộn)

Lượt soát tài liệu trước bước 2 đo CSDL máy ảo (tài khoản 10, chỉ đọc): **5/9** hoá đơn và
**1/16** danh mục mang chữ số trong tên (kiểu *"Tiền nhà T9"*). Chạy thử trên mã: một câu **đúng** nêu
tên hoá đơn như thế bị **cả `kiemSo` lẫn `kiemNhan`** chặn — `trichSo` đọc chữ số của tên là một con
số không có trong gói, còn `amTietCua` tách bỏ chữ số nên âm tiết "t9" của tên không bao giờ có trong
câu. Thẻ số liệu còn lấy "9" ấy khớp nhầm *"Còn 9 ngày"* của gói khác. Hỏng theo chiều an toàn (rơi về
mẫu câu) nên không ai thấy — cổng C đo bằng hoá đơn `Kiem`. Người dùng chọn **sửa trước** bước 2.

**Cách làm:** `trichSoNgoaiTen` ở `ai_edge/domain/kiem_so.dart` — định nghĩa duy nhất của "con số
trong câu trả lời" cho `kiemSo`, `kiemNhan`, `theCuaCau` — bỏ khỏi câu các tên của gói
(`GoiSo.tenDoiTuong`, mặc định mọi `SoLieu.ten`) rồi mới trích. Bốn chốt giữ lớp chắn không bị nới:
tên phải có chữ cái · khớp trọn từ · so theo `normalizeCategoryName` · tên dài trước. Ba gói in tên
không nằm trên `SoLieu` nào tự override `tenDoiTuong` (Mục tiêu, Trang chủ, Ngân sách — tên ngân sách
thâm hụt trong câu tóm tắt kế hoạch). `amTietCua` và `tuKhoaNhan` dùng một phép tách âm tiết giữ chữ
số, nên tên có dấu gạch (`Điện/Nước`) cũng khớp được. Bẫy **4.38**, mục **9.16** `AI_EDGE_FEATURE.md`.

**Test:** 18 ca ở 7 tệp đã có; 11 bản sai có chủ ý, bản nào cũng bị bắt. Ba lớp giả `implements
GoiSo` trong test đổi sang `extends` vì `GoiSo` thêm getter. Trọn bộ **3603/3603** (3 skip), analyze
**26**. Schema, payload, `pubspec` không đổi. ✅ **Đo Realme 2026-09-24** ở buổi đo cổng D (mục 9.16
`AI_EDGE_FEATURE.md`): câu A13 nêu tên `di h0c` và câu **hiện** — trước 1c câu ấy rơi về mẫu câu; câu đo
riêng của 1c lệch câu hỏi (trả tổng còn phải trả, không nêu tên) — không phải lớp chắn chặn.

### ✅ Bước 1b — canary cho phiên có tool, lối B (2026-09-23 tối)

Bẫy **4.33** `AI_EDGE_FEATURE.md`: với gói cũ, phiên có tool sập **native** — app văng ở mọi câu
hỏi, `try/catch` vô dụng. Gói mới hết sập trên hai máy đo, nhưng máy khác chưa đo; canary là lưới
cho chúng. Người dùng chọn **lối B** trong ba lối vì dấu còn sót **không** phân biệt *sập* với *bị
giết* — Realme giết app khi vuốt khỏi Recents, và khuôn canary GPU (dấu sót = hỏng vĩnh viễn) mà áp
ở đây thì một lần vuốt app giữa lúc trả lời là mất bậc tool mãi trên máy ấy.

**Cách làm:** `domain/canary_cong_cu.dart` — dấu có mặt từ trước khi engine giải mã tới **sự kiện
đầu tiên** của mỗi lượt sinh (`quaCanary`); lúc app khởi động, dấu sót được đối chiếu với lý do
thoát của Android (`ApplicationExitInfo`, API 30+, qua kênh Kotlin mới `flowmoney/ly_do_thoat` ở
`MainActivity`) và chỉ thành "hỏng" khi lần thoát **đầu tiên sau lúc đặt dấu** là **sập native**;
Android 10 trở xuống thì tắt khi dấu sót **hai lần liền**; dấu "hỏng" ghi phiên bản app và tự xoá khi
app lên bản mới. Bậc tool bị tắt thì `moPhien` ném `BacCongCuDaTat` và màn đi thẳng bậc 1, im lặng.
⚠️ Canary GPU **cố ý chưa đổi theo** — nó mang đúng giới hạn "không phân biệt sập với bị giết" (ghi ở
bẫy 4.24), nhưng người dùng chưa gọi tên việc ấy.

**Nghiệm thu máy ảo** (mục **9.15** `AI_EDGE_FEATURE.md`): đặt dấu bằng `run-as`, làm tiến trình chết
theo ba cách rồi mở lại app — `kill -11` (Android ghi *APP CRASH(NATIVE)*) → tệp "hỏng" ghi đúng
`versionCode=1`; `am force-stop` (*USER REQUESTED / FORCE STOP*) và `kill -9` (*SIGNALED*) → chỉ xoá
dấu. Không cần mô hình, vì phép xét chạy lúc khởi động. **Chưa đo** trên máy thật có mô hình: gói
mới không còn sập để tái hiện.

**Test:** 24 ca mới ở 4 tệp — `canary_cong_cu_test` 15 · `nguon_ly_do_thoat_test` 4 ·
`canary_cong_cu_noi_day_test` 4 (đọc mã nguồn của bốn mối nối, vì `flutter test` chạy trên x86_64
nơi đường thật là vùng mù) · `vong_lap_cong_cu_test` +1. Các ca "không được tắt nhầm" xanh ngay nên
đã thử bằng năm bản sai có chủ ý. Trọn bộ **3585/3585** (3 skip), analyze **26**. Schema, payload,
`pubspec` không đổi; `MainActivity.kt` thêm một kênh.

### ✅ Bước 1a — Trang chủ, trang Phân tích và trợ lý AI nói CÙNG một con số thu/chi (2026-09-23 tối)

Thẻ thu/chi tháng ở Trang chủ từng **cộng thô theo `type`**, nên đếm cả khoản điều chỉnh số dư lẫn
khoản "Số dư ban đầu" — hai thứ `khoanVaoThongKe` cố ý loại khỏi mọi thống kê. Trên tài khoản 10:
Trang chủ *Thu nhập 15.145.000* còn trang Phân tích *Tổng thu 15.135.000*. Chỗ lệch ấy có từ
2026-09-19 (mục 7.1 `AI_EDGE_FEATURE.md`) nhưng **nặng thêm từ lát 4b**: trợ lý AI trả lời bằng
tool `chi_tieu_theo_ky`, vốn đọc `tongThuChi`, nên nó nói một số còn thẻ ngay trên Trang chủ nói số
kia — đúng điều mảng AI cam kết không xảy ra. Người dùng chốt con số của **Phân tích** là con số
đúng: tạo một ví có sẵn tiền, hay đối soát số dư, không phải có thêm thu nhập.

**Sửa một chỗ:** `home/domain/thu_chi_thang.dart` — `thuChiThangCua` nay **đi qua `tongThuChi`**
của trang Phân tích và cắt tháng bằng `Ky.thang` (biên `[from, to)`), thay vì tự cộng. Thẻ số liệu
tháng và khối Nhận xét Trang chủ cùng đọc hàm ấy nên cả hai đổi theo; không đụng widget, không đụng
gói số. ⚠️ Đừng viết lại vòng cộng trong tệp ấy — một vòng thứ hai là một định nghĩa thứ hai.

**Test:** tệp mới `test/features/home/thu_chi_thang_test.dart`, **7** ca — 4 đỏ trên mã cũ (khoản
điều chỉnh chiều thu · khoản số dư ban đầu · khoản điều chỉnh chiều chi · Trang chủ khớp
`tongThuChi` trên cùng dữ liệu); 3 ca canh xanh ngay (khoản **chưa phân loại thật** vẫn được tính ·
biên **tháng 12** sang năm mới · **29/02** năm nhuận) nên đã thử bằng **ba** bản sai có chủ ý (loại
mọi khoản trống danh mục; lùi biên cuối một ngày; nới biên cuối một ngày) — mỗi bản làm đúng các ca
ấy đỏ. Trọn bộ **3561/3561** (3 skip, 2 phút 48 giây), analyze **26**. Schema, payload, `pubspec`
không đổi.

**Nghiệm thu máy ảo** (`emulator-5554`, AVD `FlowMoney_16G`, tài khoản 10, không backend): thẻ
Trang chủ *Thu nhập 15.135.000 đ · Chi tiêu 2.141.000 đ · Thu net +12.994.000 đ*; trang Phân tích
tháng 9/2026 *Tổng thu 15.135.000 đ · Tổng chi 2.141.000 đ*; khối Nhận xét Trang chủ *"Tháng này thu
15.135.000 đ, chi 2.141.000 đ, còn lại 12.994.000 đ…"*. Tổng số dư ví vẫn **13.004.000 đ** — chênh
10.000 với "còn lại" là **đúng nghĩa**: khoản điều chỉnh đổi số dư thật nhưng không phải thu nhập.

⚠️ **Còn một chỗ lệch nhỏ, chưa vá, không thuộc bước này:** thẻ "Số dư còn lại" ở trang Phân tích in
*"Để dành 86%"* (làm tròn nguyên) cạnh khối Nhận xét in *"85,7%"* (luật G2) — mục 7.1
`AI_EDGE_FEATURE.md`, chỗ lệch 2.

### ✅ Edge AI — lát 4b XONG 9/9 task, CỔNG C ĐẠT trên cả hai máy (2026-09-23 chiều)

Màn **Trợ lý AI** nay đi **bậc tool**: mô hình chọn một trong bốn tool **chỉ đọc**
(`danh_sach_ngan_sach` · `danh_sach_hoa_don` · `danh_sach_vi` · `chi_tieu_theo_ky`), app chạy hàm
domain có sẵn và trả về **hàng có tên**, câu trả lời kiểm trên chính những hàng ấy. Chưa tool nào
chạy thì màn rơi về bậc 1 **im lặng** (L1). Commit: `4cb0b3b` (Task 5b–5d: `hangVi` ·
`hangNganSach` · `hangChiTieu`, `viDangAm` mở công khai) · `af11ce0` (Task 6: bốn adapter +
`BoCongCu` + DI, tách `viChoGoiSoTu` / `nganSachDangChay`) · `af31c7f` (Task 7: vòng lặp
`hoiBangCongCu`, trần 3 lời gọi, thang lùi L1–L4) · `863c4cd` (Task 8: nối màn, dòng chỉ báo
*"Đang tra cứu hoá đơn…"*, `onHoiBac1`; nghiệm thu máy ảo 411dp, 0 pixel `#FFFF00`) · `ace9a53`
(ba bản sửa từ lượt đo).

**Cổng C** — tám câu, APK release, tài khoản 10 (bảng ở mục **9.14** `AI_EDGE_FEATURE.md`): nhóm A
*"cái nào"* trả lời **bằng tên** Realme **4/4**, OnePlus **3/4**; câu 2 và 9 đúng; **0 câu bịa
số**; **0 lần sập**; mô hình chọn đúng tool + tham số ở 8/8 câu mỗi máy. Tổng một câu (sau khi nạp)
10–15 s Realme CPU, 4,5–8,6 s OnePlus GPU.

⚠️ **Ba lỗi thật lượt đo bắt được, 3543 ca test đều mù, cả ba chỉ OnePlus lộ ra** — người dùng chọn
sửa ngay (`ace9a53`): **4.34** thẻ số liệu gán nhầm đối tượng khi hai hàng cùng giá trị ở hai câu
khác nhau (nay xét từng câu) · **4.35** mẫu câu L3 sau ba lời gọi lặp hàng và mất nhãn kỳ (nay
theo lượt gọi, kèm chữ kỳ) · **4.36** câu trả lời dạng markdown lộ `*` (nay gỡ lúc hiện). Kiểm lại
trên Realme sau khi sửa: không hồi quy.

⚠️ **Kế hoạch sai ba chỗ nữa, sửa ở test khi thi công:** hang_chi_tieu có **6** ca chứ không 7 (Task 5
là +26 chứ không +27); fixture ngân sách "Cũ" của Task 6 dựng `recurrence: true` — ngân sách lặp lại
không đặt ngày kết thúc **không bao giờ hết hạn**, nên ca "chỉ ngân sách đang chạy" đỏ trên mã đúng;
hai ca huỷ của Task 7 đưa câu sai ở token **cuối** mà đòi `soLanHuy == 1`, trong khi `gacTheoCau`
chỉ huỷ khi câu trượt **giữa** luồng. Mỗi chỗ có bản sai có chủ ý chứng minh ca đã sửa canh thật.

Test **3554/3554** (3 skip), analyze **26**; `ai_edge` + `ai_chat` **44** tệp / **424** ca. Schema,
payload, `pubspec` không đổi so với `af2aa81`. **Còn mở, chờ người dùng quyết:** canary cho phiên có
tool (bẫy 4.33) · câu chào trên Realme mất ~23 s (giá của L1) · ĐC1 không bao giờ nói "không có dữ
liệu" · chênh 10.000 đ tổng thu (Trang chủ vs gói số). *(Tối cùng ngày: chênh 10.000 đ ✅ **đã vá**
ở bước 1a, và canary ✅ **làm xong** ở bước 1b — các khối ở đầu mục này.)*

### Edge AI — lát 4b, nửa đầu: Task 1–4 + 5a; gói cũ sập native khi phiên mang tool → nâng gói, cổng Task 4 ĐẠT (2026-09-23 trưa — ảnh chụp, khối trên là hiện trạng)

Thi công inline theo kế hoạch `superpowers/plans/2026-09-23-chang-4b-tool-calling-vong-lap.md`.
Bốn commit mã (`0c9ca1e` · `3bbc2c6` · `cd14b75` · `87ef4f3`): `HangSoLieu` + `KetQuaCongCu` (một
hàng đầy đủ), `GoiSoTraCuu extends GoiSo` (gói tích luỹ, ba lớp chắn dùng nguyên, mẫu câu thật
cho L2/L3), `CongCu` / `KhaiBaoCongCu` / bốn tên tool / `kTranGoiCongCu`, `PhienCongCu` thuần +
`PhienCongCuGia`, `DangTraCuu` / `KhongTraCuu` trong `SuKienGac`, `kPromptHeThongCongCu`, và
`SlmRuntime.moPhien` (bản thật `_PhienThat` trong `slm_runtime.dart`, test quét 16 giữ nguyên).
Lúc ấy **chưa nối vào màn nào** (nối ở Task 8, khối trên). Test **3496/3496** (3 skip), analyze
**26**; schema, payload không đổi — ⚠️ **`pubspec` CÓ đổi** (xem dưới).

🛑 **Spike Task 4 với gói cũ: engine SẬP NATIVE khi phiên mang tool, trên CẢ HAI máy** — Realme RMX2205 (CPU,
Android 13) **3/3** `SIGSEGV`, OnePlus 13R (GPU, Android 16, máy demo) **2/2** `SIGBUS`, cùng một
đường: `ConstrainedDecoder::ProcessLogits` → `CompositeLogitMask::Apply` → con trỏ hàm rác vào
`libGemmaModelConstraintProvider.so`, ngay lượt giải mã đầu, **kể cả câu "Xin chao"** không cần
tool. Phép đối chứng: đường bậc 1 (không tool) trên **cùng APK, cùng máy** trả lời đúng. Gốc nằm ở
gói: `flutter_gemma_litertlm` 1.7.0 **gắn cứng** `enable_constrained_decoding = true` hễ phiên có
tool (`litert_lm_client.dart:1080–1086`), không tham số nào tắt. Thi công dừng; người dùng chọn đo
thêm OnePlus (cũng sập) rồi chọn **nâng gói lên bản mới nhất**.

✅ **Nâng `flutter_gemma` 1.8.3 → 1.9.0, `flutter_gemma_litertlm` ^1.7.0 → 1.8.0** (`af2aa81`,
người dùng **duyệt đích danh** việc đổi `pubspec`, phá chốt "không đổi pubspec" của spec 4b và chốt
ghim 1.8.3 từ P0; gói engine nay ghim **cứng**; changelog litertlm 1.7.1: *"tool calls no longer
crash the app"*). Đo lại cùng móc spike: **6/6 không sập** trên hai máy; E2B gọi đúng `danh_sach_vi`
ở 4/4 câu cần tool, lượt gọi **0 ký tự chữ**, câu trả lời nêu đúng tên + số trong JSON; 2/2 câu chào
không gọi tool (→ L1). Câu cần tool ~9 s OnePlus / ~12 s Realme; đường bậc 1 trên cả hai máy không
đổi. Bảng đo ở mục **9.13**, bẫy **4.33** `AI_EDGE_FEATURE.md`.

✅ **Task 5a xong** (`21389ea`): `hangHoaDon` — hàng theo tên cho tool `danh_sach_hoa_don`, 8 ca, bản
sai bỏ phép chặn cuối tháng làm đúng ca "kỳ SAU bị loại" đỏ. Test **3504/3504** (3 skip), analyze
**26**. Phiên ấy dừng ở đây theo yêu cầu người dùng; 5b–5d và Task 6–9 làm xong chiều cùng ngày
(khối trên).

⚠️ **Hai chỗ spec/kế hoạch sai, lộ ra khi thi công:** (1) ca test của kế hoạch so thẳng danh sách
**record chứa `Map`** (`ketQuaDaNhan`) — đỏ trên cả mã đúng, vì record so `==` từng trường, `Map`
so bằng danh tính, matcher `equals` không so sâu vào record; Task 3 đã trải cặp thành danh sách,
Task 7 sửa ca còn lại cùng khuôn. (2) spec 3.7 bảo đo `chat.currentTokens` cho bẫy 4.29 — thuộc tính
ấy chỉ cộng token của **câu trả lời**, không đo được thứ bẫy ấy cần.

### ✅ Edge AI — dọn trước lát 4b: bảng tra nhãn một định nghĩa, và màn Cài đặt AI thôi đè lỗi cũ (2026-09-23)

Hai việc nhỏ kẹp đầu phiên, **trước** khi mở lát 4b — người dùng chốt thứ tự *sửa lỗi trước, tính
năng sau*. Mỗi việc một commit.

**`chuoiTheoNhan` — bảng tra nhãn của mẫu câu, nay một định nghĩa** (`ai_edge/domain/goi_so.dart`).
Sáu gói số từng tự dựng mỗi gói một bảng tra nhãn → chuỗi cho mẫu câu. Chỉ gói ngân sách có
`putIfAbsent` (mục **đầu** thắng — cách chữa bẫy **4.30** ở chặng 4a); năm gói kia vẫn map literal
`{for … x.nhan: x.chuoi}`, tức mục **cuối** thắng. Chưa câu nào hỏng, vì các mục danh sách chặng 4a
thêm vào cố ý mang nhãn khác nhãn tổng hợp (`Đang âm` / `Ví đang âm`, `Đã quá hạn` / `Quá hạn`) —
nhưng chú thích *"đặt CUỐI để các mục tổng hợp ở trên gặp trước"* ở gói ví và gói hoá đơn là lý lẽ
của mục-đầu-thắng, tức **nói ngược mã**. Nay cả sáu gói gọi `chuoiTheoNhan`.

⚠️ Qua API công khai của gói **không dựng được** nhãn trùng, nên ca canh nằm ở chính
`chuoiTheoNhan` (`goi_so_test.dart`; bản mục-cuối-thắng đỏ đúng `'45.000 đ' instead of '1'`). Một
gói tự viết lại map literal thì **không ca nào đỏ** — lát này không thêm test quét.

**Màn Cài đặt AI thôi đè lượt hỏng của lần trước thành "Chưa tải"** (bẫy **4.32**
`AI_EDGE_FEATURE.md`). Lúc mở màn, `_doTrangThai()` (chờ `daCo()`) và `khoiPhuc()` (chờ
`luotDangSong()`) chạy song song, và phép về **sau** thắng. Tệp dở của một lượt hỏng chưa đủ cỡ nên
`daCo()` = `false`; về sau tin khôi phục thì nó đè "Tải không xong" thành "Chưa tải" — mất nút
**Thử lại** (nối từ chỗ đứt khi nối được), còn nút **Tải**. Nay phép dò không đè `loi`, cùng ba
trạng thái nó vốn đã chừa. Cùng lượt sửa **chú thích tự mâu thuẫn** ở `_khoiLoi()`: một câu còn tả
bản cũ hứa *"phần đã tải được giữ lại"*, câu ngay dưới tả bản hiện hành không hứa. ⚠️ Mới kiểm bằng
**bộ giả**: bản thật `luotDangSong()` luôn trả `loi: null` (màn hiện câu dự phòng), và lượt hỏng có
được `taskForId` của `background_downloader` trả về hay không thì **chưa đo** — tức chưa biết máy
thật có đi tới đường này không.

Test **3470/3470** (3 skip), analyze **26**; schema, payload, `pubspec` không đổi.

📝 **Lát 4b — spec đã duyệt và kế hoạch đã viết cùng ngày** *(ảnh chụp lúc ấy: "CHƯA thi công";
nay đã thi công Task 1–4 và dừng ở cổng Task 4 — khối trên cùng mục này)*. Spec `superpowers/specs/2026-09-23-chang-4b-tool-calling-vong-lap-design.md` — ba quyết định
của người dùng trong lượt brainstorm: đích = tầng tool + **bốn** tool *"danh sách có tên"*
(`danh_sach_ngan_sach` · `danh_sach_hoa_don` · `danh_sach_vi` · `chi_tieu_theo_ky`); chấp nhận hai
lượt sinh trên cả Realme CPU lẫn OnePlus, đo thật; **hướng A — tool THAY gói số trong prompt** (B tái
hiện lỗi 4a, C không phải agent). Hình dạng: `HangSoLieu` tích luỹ vào `GoiSoTraCuu extends GoiSo`
(ba lớp chắn dùng nguyên), `PhienCongCu` thuần (bản thật chỉ trong `slm_runtime.dart`), vòng lặp tự
viết trần 3 lời gọi + thang lùi L1–L4 — **L1** (chưa tool nào chạy thì không hiện câu, rơi về bậc 1)
là chốt chặn câu bịa **không số** mà `kiemSo` mù. Mục 2 của spec ghi những điều đọc được từ mã gói
`flutter_gemma` 1.8.3 kèm dòng. Kế hoạch **9 task** ở
`superpowers/plans/2026-09-23-chang-4b-tool-calling-vong-lap.md` (thư mục gitignore): Task 4 là
**spike trên Realme** — chưa thấy `FunctionCallResponse` thì chưa dựng tầng. M3 (luật ngủ đông) không
chặn lát này: không tool nào chạm `tai_phan_bo.dart`.

### 🛑 Edge AI — chặng 4a: tên đối tượng trong gói số — CỔNG CHƯA ĐẠT (2026-09-23)

Spec `superpowers/specs/2026-09-22-chang-4a-ten-doi-tuong-goi-so-design.md`, chín task, thi công
inline. **3468/3468** pass · analyze **26** issue, 0 error · schema **không đổi** (v24) · payload
**không đổi**. Bảng đo lại ở mục **5.6** `docs/AI_AGENT_ARCHITECTURE.md`; tường thuật ở mục
**9.12** `docs/AI_EDGE_FEATURE.md`.

**Làm gì:** `SoLieu` thêm **một** trường `ten` (`String?`) — tên đối tượng, tách khỏi `nhan` vốn
là tên chỉ số. Bốn gói (ngân sách · ví · hoá đơn · phân tích) nhồi **danh sách** thay vì một mục,
trần `kToiDaMucMoiGoi = 4`. `kiemNhan` và `theCuaCau` đọc `ten`; prompt nêu tên; few-shot thêm ví
dụ dạng *"cái nào"*.

**Kết quả đo trên Realme: nhóm A 1/4** — câu *"ngân sách nào sắp hết"* nay đáp **"…là Giáo dục
với tỉ lệ 90,0%"** kèm thẻ *"Giáo dục · Tỉ lệ 90,0%"*, thay vì một con số trần. Ba câu còn lại
(danh mục nào · hoá đơn nào · ví nào) vẫn hỏng. Điều kiện 3 của cổng (SAI = 0) **đạt** sau khi
đóng một hồi quy; điều kiện 1 (≥ 3/4) **trượt**.

⭐ **Bài học trung tâm: danh sách có tên là CẦN nhưng CHƯA ĐỦ.** Một lượt log gói số thật chứng
minh cả bốn gói mang tên **đúng thiết kế**. Nhưng gói nói `Quá hạn: 1` ở một dòng và `Kiem · Phải
trả: 45.000 đ` ở dòng khác — **không chỗ nào nói Kiem LÀ cái quá hạn**. Mô hình phải **nối hai
mục rời bằng suy luận**, và E2B không làm được: nó trả lời bằng con số tổng. Ví y hệt. 🛑 Vậy ba
câu còn hỏng **không** chữa được bằng cách làm gói giàu thêm — thứ cần là **tool trả một hàng đầy
đủ** (tên + số + trạng thái trong cùng kết quả), tức việc của lát **4b**. Đừng tinh chỉnh gói số
thêm nữa.

⚠️ **Bốn lỗi thật lượt đo bắt được, 3462 ca test đều mù** — chi tiết ở bẫy **4.29–4.31** và vế
thứ ba của **8.6** trong `AI_EDGE_FEATURE.md`:

1. **Prompt vượt trần token là lỗi CỨNG, không phải chậm** — câu trả lời **rỗng**, không phải
   chậm đi như kế hoạch lường. `maxTokens` là hằng của *client* và là trần cho **tổng** input +
   output; nới 1024 → 2048. Prompt đi từ 1.704 lên ~2.280 ký tự, token đầu 4,6 s → 8,4–11,1 s.
2. **Mẫu câu ngân sách in tỉ lệ của ngân sách KHÁC** — `{x.nhan: x.chuoi}` lấy giá trị cuối, nên
   câu về Giáo dục in *"(7,1%)"* của Mua sắm. Sai **im lặng**, và ca `contains('Giáo dục')` viết
   cùng lát **xanh suốt** — cùng bài học G43. *(✅ Từ 2026-09-23 cả sáu gói tra nhãn qua
   `chuoiTheoNhan` — xem khối đầu mục này.)*
3. **Nhãn giàu hơn làm một câu SAI lọt qua `kiemNhan`**: *"Số ví đang âm: −100.000 đ"* (số ví là
   1) lọt, trong khi bản **trước** chặng 4a chặn được. Luật siết ra từ đây: mục **có tên** đòi câu
   nêu **tên**; mục không tên giữ luật cũ.
4. `debugPrint` **bị tiết lưu** nên sáu dòng log gói số bị nuốt sạch — phải `print` và mỗi mục một
   dòng ngắn. Nó đã chặn phép chẩn đoán mất trọn một lượt build.

**Việc tiếp theo:** lát **4b** — tool-calling + vòng lặp, kế hoạch viết dựa trên đơn đặt hàng sáu
tool ở mục 5.6, với hình dạng nay đã rõ hơn: **một hàng đầy đủ**, không phải nhiều mục rời.

### ✅ Edge AI — chặng 3 của lộ trình: đo bậc 1 hỏng ở đâu — CỔNG B QUA (2026-09-22 tối muộn)

**Không phải task mã** — một buổi đo có biểu mẫu. Bảng 20 hàng đầy đủ ở mục **5.6**
`docs/AI_AGENT_ARCHITECTURE.md`; đây chỉ là bản tóm.

**Đo trên Realme RMX2205** (Dimensity 1100, CPU — canary đã ghi dấu GPU sập), APK **release**,
tài khoản 10 với dữ liệu thật. Nạp mô hình **9.196 ms**, sinh câu **4,8–8,9 s**. Backend **không
cần chạy** — mọi thứ đọc từ SQLite cục bộ.

**Kết quả: ✅ 5 · rơi mẫu 3 · SAI 0 · LỆCH CÂU HỎI 12.**

⭐ **Bậc 1 không bịa — nó lệch.** Ba lớp chắn (`kiemSo`, `kiemNhan`, `kiemGiong`) giữ đúng bất
biến: **không một con số sai nào lọt ra** trong 20 câu. Nhưng hơn **một nửa** câu trả lời đúng
số, đúng nhãn, mà **không trả lời điều được hỏi**. Nếu chấm bằng hai ô *trả lời được / rơi mẫu*
như bản kế hoạch đầu, bảng này đọc thành *"8/20 hỏng"* và **bốn tool quan trọng nhất sẽ không
được đặt hàng** — cột thứ tư là thứ giữ lại kết luận đúng.

⭐ **Thứ thiếu nhất không phải con số, mà là CÁI TÊN.** Bốn câu hỏi *"cái nào"* — ngân sách nào
sắp hết · danh mục nào chi nhiều nhất · hoá đơn nào quá hạn · ví nào đang âm — hỏng theo **cùng
một kiểu**: gói số mang **giá trị** mà không mang **định danh**. Hỏi *"ngân sách nào sắp hết"*
thì nhận *"Ngân sách căng nhất là 90,0%"* thay vì *"Giáo dục"*. Và nó **rẻ để chữa**: hàm domain
vốn trả entity có tên sẵn, chỉ là `NguonGoiSo` rút lấy con số rồi bỏ tên lại.

**Đơn đặt hàng: sáu tool** (mục 5.1 đoán **mười**, trong đó **ba cái không câu nào cần tới**) —
`danhSachNganSach` · `danhSachHoaDon` · `danhSachVi` · `chiTieuTheoKy` · `duBaoMucTieu` ·
`goiYHanMuc`. Bốn cái đầu đều hình dạng *"trả về danh sách **có tên**"*, thứ mục 5.1 không dự
đoán vì nó nghĩ theo hướng "mỗi hàm domain một tool". Đây đúng là lý do lộ trình bắt **đo trước
khi dựng**.

⚠️ **Ba câu hỏng mà KHÔNG cần tool nào** (12, 14, 20): con số cần trả lời **đã nằm sẵn trong
gói**, mô hình vẫn chọn nhầm. Chữa bằng tool là chữa nhầm bệnh — thứ cần sửa là **nhãn trong
prompt** và cách chọn gói, và nên làm **trước** khi dựng tool. Nguy hiểm nhất là câu 14: hỏi tiền
trong ví (**13.004.000 đ**), nhận *"Còn lại là 12.994.000 đ"* (= thu − chi của kỳ) — hai số khác
nghĩa mà **chênh đúng 10.000 đ**, người dùng không có cách nào nhận ra.

⚠️ **Hai câu đòi vòng lặp chứ không đòi tool** (16, 17): *"có đủ trả hoá đơn không"* và *"trả hết
thì còn bao nhiêu"* cần **so sánh** và **trừ** giữa hai gói. Đúng bất biến đã khoá — **lớp AI
không tính** — nên chúng chỉ giải được ở vòng 3 bằng cách gọi hai tool rồi để **hàm domain** làm
phép tính.

⚠️ **Hai lỗi thật lượt đo bắt được, ngoài phạm vi chặng 3** — cái đầu ✅ **đã sửa ở chặng 4a**, cái
sau ✅ **đã sửa ở bước 1a** (2026-09-23 tối) *(dòng này từng ghi "chưa sửa" cho cả hai, rồi "cái sau
vẫn mở" — mỗi câu đúng tới lúc lỗi tương ứng được sửa)*:

1. ✅ **Thẻ số liệu gán nhãn của một gói khác khi hai nhãn trùng GIÁ TRỊ** — sửa ở chặng 4a Task 3
   (`20bbc05`). Câu 15 trả lời *"Ví đang âm: 1"* nhưng thẻ bên dưới hiện **"Quá hạn 1"** — nhãn của
   *hoá đơn quá hạn*. Cả hai cùng bằng **1** và `theCuaCau` khớp theo **giá trị**. Cùng họ bẫy
   **4.19** nhưng nguyên nhân khác hẳn: trùng giá trị, không phải chuỗi con. Thẻ nay ưu tiên mục mà
   câu nhắc tới — bẫy **4.27** `AI_EDGE_FEATURE.md`.
2. ✅ **Tổng thu lệch 10.000 đ giữa Trang chủ và gói số** — Trang chủ *Thu nhập 15.145.000*, gói
   phân tích *Tổng thu 15.135.000*, đo cùng lúc cùng tài khoản. Chênh ấy lan sang mọi câu trả lời
   dùng tổng thu. Dòng này từng dặn *đừng sửa bên nào trước khi chốt con số nào mới đúng*; người
   dùng chốt con số của Phân tích ngày 2026-09-23 và bước **1a** vá thẻ Trang chủ — khối ở đầu
   mục 14.

⚠️ **Một bẫy đo sẽ tái phát:** `adb shell input text` **làm hỏng chữ hoa giữa từ** — gõ `MuaXe`
ra **`Mũae`** trên màn hình. Câu hỏi chứa tên riêng phải **chụp màn kiểm lại chữ đã vào** trước
khi tin kết quả.

**Việc tiếp theo: chặng 4** — tool-calling + vòng lặp; kế hoạch viết tại cổng B, tức bây giờ.

### ✅ Edge AI — việc số 2 của lộ trình: tải mô hình chạy nền + resume (2026-09-22 tối muộn)

Kế hoạch `docs/superpowers/plans/2026-09-22-tai-mo-hinh-nen-resume.md` (7 task), spec cùng ngày; chi
tiết đo ở mục **9.10** `AI_EDGE_FEATURE.md`. `MoHinhTaiVe` thôi cầm một `Future` sống trong tiến
trình mà đứng trên **`NguonTaiNen`** — lượt tải có danh tính do hệ thống giữ (`background_downloader`,
taskId cố định), nên thoát app thì lượt vẫn chạy và mở lại thì `khoiPhuc()` hỏi được. `daCo()` kiểm
**kích thước** vì tệp dở nay được giữ; sáu trạng thái, Tạm dừng/Tiếp tục/Huỷ, hộp thoại 4G. Không
đổi schema (v24), không đổi payload; `pubspec` thêm `background_downloader` (vốn transitive), manifest
thêm `FOREGROUND_SERVICE_DATA_SYNC`. Test **3424/3424**, 3 skip, analyze 26.

⚠️ **Nghiệm thu trên máy MỚI — Realme RMX2205 (Dimensity 1100, Mali-G77, Android 13)**, người dùng
đổi máy giữa chừng. Sáu lỗi thật lộ ra, 3411 ca test mù; nặng nhất: **nạp mô hình bằng GPU sập
native** — `try/catch` quanh `getActiveModel` không bắt được gì, mỗi lần hỏi là một lần văng app.
Chữa bằng **canary** (`domain/canary_gpu.dart`): dấu ghi trước khi thử GPU, xoá trong `finally`,
mở lại thấy dấu → CPU vĩnh viễn (nạp 27 s, 7–10 s/câu trên máy ấy). Năm lỗi kia: tiến độ **âm**
của gói là mã trạng thái (màn in −400 %); `canceled` của WorkManager khi mất Wi-Fi không phải huỷ;
cleartext bị chặn ở worker native (chỉ chuyện đo qua server cục bộ); `waitingToRetry` ≠ chờ Wi-Fi;
câu "phần đã tải được giữ lại" sai ở khối chờ Wi-Fi. ⚠️ **Hai giới hạn nói ra, không vá:** Realme
UI **force-stop** app khi vuốt Recents (giết cả service nền — OEM), và sau force-stop hay dừng vì
ràng buộc thì gói **tải lại từ 0** — chỉ Tạm dừng/Tiếp tục mới giữ byte (đo: `Range: bytes=1895276544-`).
**Bước tiếp theo thứ tự đã duyệt: chặng 3 của lộ trình kiến trúc** — đo bậc 1 hỏng ở đâu (một buổi,
máy thật, 20 câu; không phải task mã).

### ✅ Edge AI — việc số 1 của lộ trình: chất lượng câu trả lời + CỔNG A QUA (2026-09-22 tối)

Thứ tự việc ở đầu `docs/superpowers/plans/2026-09-21-ai-viec-tiep-theo.md`; chi tiết ở mục **9.8**
`docs/AI_EDGE_FEATURE.md`. Sáu thay đổi, **không đổi schema** (v24), **không đổi payload**, không
thêm gói: màn Trợ lý AI **hiện chữ dần theo CÂU** (`SlmRuntime.sinhDan`/`huy` + `gacTheoCau` —
đủ câu thì kiểm rồi mới hiện, trượt thì `stopGeneration()` và không hiện; đã hiện ≥ 1 câu rồi mới
trượt thì **giữ** các câu ấy); **`kiemNhan`** lớp chắn thứ ba (số thật gán **tên** sai — chính câu
*"Tỉ lệ phân bổ là 85,4%"* đo trên máy thật là ca test); **`kiemCauTraLoi`** định nghĩa duy nhất
của "một câu được hiện" = số + nhãn + giọng, và đây là chỗ **nối `kiemGiong` vào hỏi đáp** (trước
đó chưa nối — bảng cổng A ghi "chưa đo" là sai chữ); `NguonGoiSo` gom **sáu** gói (thêm hoá đơn,
ví); bốn chip **chỉ hỏi thứ một gói có**; `promptHoiDap` có few-shot riêng, một ví dụ *không có số
liệu → không chữ số*. Test **3392/3392** (+44, bốn tệp mới) sau phần mã, **3399/3399** sau đo máy thật, analyze 26.

⚠️ Người dùng hỏi *"vậy là chỉ hỏi được thứ có sẵn thôi à"* — **đúng**: bậc này mô hình chỉ thấy gói
số (~30 con số của sáu màn). Thứ gỡ giới hạn là **function calling** (việc số 3); người dùng chốt
**giữ thứ tự** (việc này → đo chặng 3 → function calling), vì ba lớp chắn dùng lại nguyên vẹn cho
bậc sau và đo chặng 3 trên một bậc còn bịa nhãn là đo vô nghĩa.

✅ **Đo trên OnePlus 13R tối cùng ngày — CỔNG A QUA** (mục **9.9** `AI_EDGE_FEATURE.md`): câu tổng
hợp 4 câu / 429 ký tự hiện dần 1 → 3 → 4 câu; hỏi "dự báo tiết kiệm" → ba số thật đúng nhãn,
không bịa (nhưng mô hình chọn số liên quan thay vì nói "không có dữ liệu"); hỏi "có đang ổn không"
khi ngân sách 90 % → không trấn an. ⚠️ **Lượt đo bắt hai lỗi thật mà 3392 ca test mù**: câu đầu
tiên trên máy bị chặn vì token cắt con số **ngay sau dấu chấm** (`…là 2.` + `141.000`) và regex
kết câu coi cuối bộ đệm là kết câu (bẫy 4.18); thẻ số liệu so **chuỗi con** in *Số cam kết 15* cho
câu chỉ nhắc *15.135.000 đ* (bẫy 4.19, có từ P3 Task 8). Cả hai sửa + test + đo lại cùng tối.
*(Việc số 2 đã xong tối cùng ngày — khối ngay trên.)*


### ✅ Edge AI chặng 2 — P3 cắm SLM, XONG TRỌN 10 TASK (2026-09-22)

Kế hoạch `docs/superpowers/plans/2026-09-20-ai-edge-p3-cam-slm.md`. Tám tệp mã, và từ Task 9
thì **mô hình đã chạy thật trong app trên máy thật** — bảng đo ở **mục 9** `AI_EDGE_FEATURE.md`.

⭐ **Con số đáng nhớ nhất của cả mảng:** cắt sạch mạng (Wi-Fi tắt, dữ liệu di động tắt, cầu USB
gỡ; `curl` ra ngoài trả HTTP 000) rồi hỏi lại — mô hình trả lời sau **1.898 ms**, câu y hệt lượt
online, **0 dòng** log mạng. Đó đúng là lý do người dùng chọn AI trên máy.

⚠️ **Lượt nghiệm thu ấy bắt được BỐN lỗi thật mà 3.348 ca test đều mù**, và **ba trong bốn không
phải lỗi của mã P3** — chúng nằm sẵn trong dự án từ trước (mục **9.7**):

1. ⭐ **APK release không có quyền `INTERNET`** — quyền ấy chỉ khai ở `debug/AndroidManifest.xml`
   (Flutter tạo sẵn cho hot reload), nên **mọi lượt nghiệm thu máy ảo của dự án từ trước tới nay**
   dùng bản debug và che mất thiếu sót. Bản release đầu tiên không gọi được backend nào, chỉ hiện
   *"Không có kết nối mạng"* — đúng câu dùng cho lúc rớt sóng. Nay có ca test đọc thẳng manifest.
2. Thông báo lỗi tải in **nguyên URL ký hàng nghìn ký tự** → hàm thuần `cauLoiTai`.
3. ⭐ Câu *"Mô hình trên máy không chạy được"* hiện ra **khi mô hình hoàn toàn bình thường** —
   nguyên nhân thật là `AuthBloc` chưa vào `AuthSuccess` (vì `verifySession()` là lời gọi mạng,
   phải đợi hết timeout 30 s — ✅ hết từ G86, 2026-10-09: `AuthSuccess` nay phát trước `verifySession()`).
   Trớ trêu: nó rơi đúng vào ca **mất mạng**. Nay có câu riêng
   `kChuaSanSangPhien` và `debugPrint` ở cả hai nhánh — trước đó `catch` nuốt lỗi **không log gì**.
4. Tải 2,41 GB **không resume, không chạy nền** — hạng mục riêng, người dùng chốt làm sau P3.

**Bài học chung:** thứ bắt được chúng không phải một ca test nào, mà là **lần đầu chạy một bản
`--release` trên một máy thật**. Cả hai vế đều cần — bản debug che lỗi 1, máy ảo che lỗi 3 (ở đó
`10.0.2.2` luôn tới được).

| Task | Tệp | Việc |
|---|---|---|
| 1 | `domain/slm_prompt.dart` | Dựng prompt từ gói số. Bơm `SoLieu.chuoi` chứ **không** `soTho`, để câu và thẻ số liệu nói cùng con số. Mang **dòng MỨC** của hệ luật xuống prompt |
| 2 | `domain/chu_de_chan.dart` | Chặn đầu tư / chứng khoán / tiền mã hoá / vay ngân hàng / thuế. So **có dấu** (quy tắc 7) |
| 3 | `data/slm_cache.dart` | Cache theo dấu vân gói, LRU **200** mục, hai tầng bộ nhớ + JSON. Tệp hỏng thì nạp thành rỗng, không ném |
| 4 | `data/slm_runtime.dart` | Tệp **duy nhất** chạm `flutter_gemma`; **test quét thứ 16** canh |
| 5 | `data/mo_hinh_tai_ve.dart` | Bốn trạng thái, tiến độ, huỷ, xoá. Gọi `tai()` hai lần chồng nhau chỉ chạy **một** lượt |
| 6 | `data/slm_dien_giai.dart` | Bản `BoDienGiai` **thứ hai**, **sáu** nhánh lùi về mẫu câu; nạp lười, đúng một lần mỗi phiên |
| 7 | `presentation/pages/cai_dat_ai_page.dart` · `data/cong_tac_ai.dart` | Màn Cài đặt AI + route `/ai-settings` + nối DI. Bốn đăng ký **lazy** (`SlmRuntime`/`MoHinhTaiVe`/`SlmCache`/`CongTacAi`), **cố ý không đăng ký `BoDienGiai`** — lối B |
| 8 | `ai_chat/…/ai_chat_page.dart` · `ai_edge/data/nguon_goi_so.dart` · `kiemSoNhieuGoi` | Màn Trợ lý AI chạy thật, **đóng A11** |

**Task 8 — màn Trợ lý AI.** Bản cũ là **mockup tĩnh**: in *"Bạn đã chi 3.200.000đ"* và *"Ăn uống
tăng 35% (chủ yếu là Cafe & ShopeeFood)"* — những con số không đến từ dữ liệu nào — cộng **năm**
nút không có handler. Đúng loại lỗi mà thẻ "Insight AI" (A6) đã phải gỡ.

Nay bốn chip là **câu hỏi thật**, gửi đi y như khi người dùng tự gõ (một đường, không bốn nhánh
mã); hỏi tự do đi qua `chuDeBiChan` **trước** khi gọi mô hình; câu trả lời hiện **kèm thẻ số liệu**
(điều kiện 12), và thẻ chỉ gồm những con số câu ấy **thật sự nhắc tới** — không phải mọi số của cả
mọi gói (bốn lúc Task 8, **sáu** từ việc số 1 tối cùng ngày), kẻo thẻ thành tiếng ồn thay vì nguồn kiểm chứng. Ô nhập **và chip** khoá theo cùng một
điều kiện; khoá ô mà để chip hỏi được là mở một đường vòng quanh chính cái khoá ấy.

Hai thứ mới ở tầng dưới. **`ai_edge/data/nguon_goi_so.dart`** là chỗ **duy nhất** dựng gói số mà
không đứng trên state của một trang — sáu khối Nhận xét đều lấy từ trang của chúng, còn màn Trợ lý
AI không thuộc trang nào. *(Đúng tới 2026-09-23: từ lát 4b bốn adapter tool cũng tự đọc
repository; lớp này nay chỉ dựng sáu gói cho bậc 1 — nhánh lùi L1.)* ⚠️ Nó đọc **`.first`** chứ không nghe lâu dài: một câu trả lời là *ảnh
chụp tại lúc hỏi*; nghe tiếp thì câu đã hiện nói một đằng còn số liệu sau lưng nó đổi một nẻo, mà
người dùng không có cách nào biết. Và **`kiemSoNhieuGoi`** — ⚠️ **không phải `goi.any(kiemSo)`**:
viết thế là đòi cả câu nằm gọn trong **một** gói, nên một câu hoàn toàn đúng kiểu *"tháng này chi
X, mục tiêu còn thiếu Y"* bị chặn, im lặng. *(Từ tối 2026-09-22 nó là vế đầu của `kiemCauTraLoi`, cùng `kiemNhan` và `kiemGiong`.)*

⚠️ **Ba nhãn nói dối, cả ba chỉ máy ảo thấy** (sửa cùng ngày, `66b6a09`) — cùng một họ: một câu chữ
khẳng định điều không đúng với trạng thái thật, và `flutter test` mù vì mỗi ca chỉ dựng một nhánh.

1. **Băng nhắc gộp hai lý do làm một.** Ô nhập khoá vì *chưa tải mô hình* **hoặc** vì *công tắc
   đang tắt*, mà câu chỉ có một — người đã tải xong 2,41 GB rồi tự tắt công tắc sẽ đọc *"chưa có
   mô hình trên máy"* và đi tải lại thứ đang nằm sẵn trong máy. Nay là hàm thuần
   `cauKhoaHoiDap(coTep:)`.
2. **Quay lại từ Cài đặt AI thì màn Trợ lý không đọc lại trạng thái** — `initState` chỉ chạy một
   lần, `pop` không dựng lại State, nên tắt công tắc ở màn kia rồi quay về vẫn thấy chip xanh và ô
   nhập mở; bấm vào mới biết là không. **Cùng họ G48.** Nay `_moCaiDatAi()` `await` lời `push` rồi
   đọc lại; ca test phải dựng **`GoRouter` thật** vì `push`/`pop` chính là thứ cần tái hiện.
3. **Chip "Hoạt động" ở màn Cài đặt AI** vẫn xanh khi công tắc đã tắt — một lời khẳng định đặt
   ngay trên chính cái công tắc đang nói ngược lại, và người dùng tin cái chip.

⭐ **Mẹo nghiệm thu đáng giữ:** dựng trạng thái *"đã có mô hình"* bằng một **tệp giả**
(`adb shell run-as com.flowmoney.flowmoney cp <tệp bất kỳ> files/gemma-4-E2B-it.litertlm`, **xoá
sau khi đo**). Nhờ nó đo được cả những nhánh mà không tải 2,41 GB thì không bao giờ tới — và gói
`flutter_gemma` tự từ chối tệp ấy (*"too small: 354 bytes (minimum: 1048576)"*) nên **nhánh lỗi
cũng chạy thật**: chip → gói số nạp được → nạp mô hình hỏng → câu lỗi, **không màn đỏ**.

⚠️ **`pubspec` thêm HAI gói, không phải một**: `flutter_gemma: 1.8.3` (ghim **cứng** như `fl_chart`)
và `flutter_gemma_litertlm: ^1.7.0` *(nâng lên **1.9.0** / **1.8.0** ngày 2026-09-23 — bản cũ sập
native ở mọi phiên có tool; khối lát 4b đầu mục này)*. Core **không kèm engine nào** — thiếu gói thứ hai thì
`getActiveModel()` ném *"add the engine package"*, điều P1 đã đo (mục 8.5 `AI_EDGE_FEATURE.md`).

⚠️ **Ba lỗi của kế hoạch, cả ba bắt được bằng bản sai có chủ ý** — ghi lại vì chúng cùng một họ
*"ca test xanh mà không canh gì"*:

1. Bản vá `_dongMuc` (viết ở chặng 1) thiếu `import 'nhan_xet.dart'` → không biên dịch được.
2. Ca few-shot cắt khối bằng `indexOf('Số liệu:
Ngân sách')`, mà chuỗi ấy nằm **trong chính ví dụ
   1** → khối cắt ra chỉ còn cái nhãn `"Ví dụ 1."`. Nay dùng `lastIndexOf` và bỏ dòng nhãn.
3. Ca canh luật *"không bỏ dấu khi so"* dùng câu thử *"Tuần đầu tháng"* — bỏ dấu ra `tuan dau thang`,
   **không** chứa `dau tu`, nên ca **xanh cả trên bản bỏ dấu**. Chính chú thích của ca nêu ví dụ
   đúng là *"đầu tuần"* (`dau tuan` **có** chứa `dau tu`). Đã sửa, và bản sai nay làm nó đỏ.

✅ **Hai chốt quan trọng nhất đã chứng minh canh thật**: tắt `kiemSo` thì ca *"câu BỊA SỐ"* đỏ; tắt
`kiemGiong` thì ca *"câu ĐỦ SỐ nhưng SAI GIỌNG"* đỏ. Bộ kiểm giọng dựng ở chặng 1 nay có chỗ dùng.

**Màn Stitch Cài đặt AI:** `1da347e753964e15a91b10c473975923` (2026-09-22), ✅ **người dùng đã xem
và xác nhận cùng ngày**, Task 7 dựng theo nó. ⚠️ API lại ghi `DESKTOP` dù truyền `MOBILE` (lần thứ
ba), và ba trạng thái xếp dọc trong màn là để **so sánh khi thiết kế**, không phải bố cục thật —
bản Flutter dựng **một** trạng thái tại một thời điểm.

⚠️ **Ba chỗ kế hoạch P3 lệch mã thật, lộ ra khi thi công Task 7** — hai chỗ đầu sẽ tái phát ở
Task 8, nên đọc trước khi làm tiếp:

1. Kế hoạch lưu công tắc bằng `SharedPreferences`; **dự án không có gói ấy** (`pubspec.yaml`, đo
   2026-09-22). Nơi lưu tuỳ chọn của dự án là `flutter_secure_storage` — `CongTacAi` theo đúng
   khuôn `SecureStorageNotificationPrefsStore`, giữ nguyên tên khoá `ai_tren_may_bat`, **một khoá
   cho cả máy** (thứ nó gác là tệp mô hình, tài sản của *máy* chứ không của *tài khoản*).
2. Kế hoạch tải mô hình bằng `sl<Dio>()`. `AuthInterceptor.onRequest` gắn `Authorization: Bearer`
   vào **mọi** request và **không lọc host**, mà đích là `huggingface.co` — dùng chung Dio của dự
   án là **gửi access token của người dùng cho một bên thứ ba, im lặng**. Bản thi công dùng
   `Dio()` trần: tải một tệp công khai không cần thứ gì của phiên đăng nhập.
3. Ca test thứ ba của kế hoạch (`find.textContaining('không')`) **đỏ trên cả bản đúng** —
   `textContaining` phân biệt hoa thường, còn câu hứa bắt đầu bằng *"Không"*. Ca nay đòi thẳng
   câu hứa và đòi ở **cả hai** trạng thái.

**Dọn cache SLM khi đổi tài khoản** (Step 5b) nằm ở `AuthBloc._donDuLieuTaiKhoanKhac`, dùng chung
cho **cả hai** chỗ gọi `purgeDataForOtherAccounts`. ⚠️ Điều kiện là **chính số hàng hàm ấy vừa
xoá** (`removed > 0`), không phải một phép so `idaccount` thứ hai — hệ quả **cố ý**: đăng xuất rồi
đăng nhập lại **cùng** tài khoản thì cache được **giữ**, vì vứt nó là vứt tới 200 câu mà mỗi câu
đã trả 2,3 giây chạy mô hình để có. Hai ca canh hai chiều, và **cả hai đã thử bằng bản sai**: bỏ
phép dọn → ca "đổi tài khoản" đỏ; dọn vô điều kiện → ca "cùng tài khoản" đỏ.

✅ **Nghiệm thu máy ảo 411dp ngày 2026-09-22**: màn dựng đúng Stitch, **0 sọc tràn**; công tắc tắt
→ thoát trang → vào lại **vẫn tắt** (đo đầu-cuối `CongTacAi` trên kho thật). ⚠️ Lối vào lúc nghiệm
thu là **nối tạm** nút bánh răng của màn Trợ lý AI, **không commit** — nút ấy là việc của Task 8,
nên tới khi ấy `/ai-settings` mới có lối vào thật.

*(⚠️ Đoạn dưới là lịch sử của bản Dio — **đã thay** bằng `NguonTaiNen` / `background_downloader` tối 2026-09-22 (lát tải nền + resume): `DauHuy`, `taiTep` và `tai_tep_dio.dart` **không còn**; huỷ nay là `nguon.huy()` và tệp dở được **giữ** cho lượt sau. Giữ đoạn vì nó giải thích vì sao phép huỷ phải là lệnh tới engine chứ không phải một cờ.)*

✅ **Nút "Huỷ" cắt thật lượt tải — sửa cùng ngày, sau Task 7** (`f51e2d6`). Lỗi: `huy()` chỉ đặt
một cờ `bool`, còn `taiTep` vẫn được `await` tới khi tải xong **trọn 2,41 GB** rồi mới ném và xoá
tệp — người dùng bấm Huỷ thì màn quay về *"Chưa tải"* trong khi máy vẫn tải hết ở nền. Cờ chỉ trả
lời được khi **có ai hỏi**, mà `Dio.download` không hỏi: nó cần được **báo**. Nay là `DauHuy` — một
`Completer` **cho mỗi lượt tải** — và `CancelToken` ở đầu Dio. Huỷ về trạng thái `chuaTai` chứ
không `loi`: người dùng vừa chủ ý bấm nút. Phép tải thật tách sang `data/tai_tep_dio.dart` **để đo
được** — bản đầu viết inline trong `injection_container.dart`, và đó đúng là lý do không ca test
nào với tới nó suốt hai task.

⚠️ **Bài học của lượt đo ấy, dùng được cho mọi phép đo mạng: `HttpResponse.flush()` của `dart:io`
về TRƠN TRU trên cả một kết nối đã chết.** Server dựng bằng `HttpServer` để đếm *"còn gửi thêm bao
nhiêu byte sau khi huỷ"* báo **vẫn đang chảy** — 194 gói ≈ 13 MB trong 2,4 giây — và suýt nữa làm
kết luận ngược hẳn: rằng phép huỷ hỏng. Dựng lại bằng **`ServerSocket` thô**, nơi `onDone` của
luồng đọc báo đúng lúc đầu kia gửi FIN, thì con số thật là **thêm 0 gói**. Ba mức đo, hai mức đầu
nói sai. Cũng nhờ nó mà `dio.close(force: true)` bị **loại**: đo được nó chỉ bớt đúng một gói đang
bay (64 KB trên 2,41 GB).

**Mức nền:** `flutter test` **3341/3341, 2 skip**; `flutter analyze` **26**; schema **v24** không
đổi; payload không đổi; bộ `ai_edge` **25** tệp / **199** test, bộ `ai_chat` **1** tệp / **14** test.

### ✅ Edge AI chặng 1 — chặn lỗi và tài liệu trước P3 (2026-09-22) — XONG TRỌN 6 TASK

Chặng 1 của lộ trình `docs/superpowers/plans/2026-09-21-lo-trinh-edge-ai-agent-rag.md`.

**Task 1 — `kiemGiong`, bộ kiểm GIỌNG đứng cạnh `kiemSo`.** `kiemSo` chỉ hỏi *"mọi con số
trong câu có trong gói không?"*, **không** hỏi *"câu có diễn giải đúng những con số ấy
không?"*. Câu *"Bạn đang kiểm soát tốt — mới dùng 45.000 đ trên hạn mức 50.000 đ (90,0%),
còn 11 ngày"* qua được bộ kiểm số dù 90 % trong 11 ngày là **sắp vượt**. Hệ luật **đã biết**
mức (`MucNhanXet`), chỉ là chưa ai đối chiếu câu với mức. Hàm thuần ở
`ai_edge/domain/kiem_giong.dart`, 8 ca test. ⚠️ **Blocklist theo CỤM, không theo từ**, kèm
kiểm phủ định trong **ba từ** trước cụm: *"chưa kiểm soát tốt"* là cảnh báo, không phải trấn
an — blocklist theo từ đơn sẽ vứt nhầm câu đúng ấy. Bản sai (cửa sổ phủ định = cả câu) làm
đúng một ca đỏ. Bẫy **4.3b** `AI_EDGE_FEATURE.md`.

⚠️ Lỗ hổng này **chưa cắn** khi viết (P3 chưa chạy), nên phần nối khi ấy nằm ở **kế hoạch P3**
chứ không ở mã — ✅ **và đã nối thật vào mã ngày 2026-09-22**, P3 Task 6: `SlmDienGiai` gọi
`kiemGiong` ngay sau `kiemSo`, có ca canh và bản sai chứng minh. Phần dưới giữ nguyên làm hồ sơ
của quyết định: Task 1 của nó nay có `_dongMuc` (prompt chở dòng **MỨC** xuống, để mô hình thôi tự "đánh
giá" từ số), Task 6 gọi `kiemGiong` ngay sau `kiemSo`. **Sửa kế hoạch rẻ hơn sửa mã.**
⚠️ Hai lớp giả của kế hoạch ấy (`_GoiGia`, `_Goi`) cố định `MucNhanXet.binhThuong` nên phải
nhận thêm tham số `muc` — không có nó thì ca "sai giọng" **không dựng được**.

**Task 2 — giao diện NÓI RA "cần thêm N ngày dữ liệu" thay vì im.** `cuaSoNhinLai` trả `null`
dưới 14 ngày — đúng luật — nhưng giao diện gộp *"không có gì để gợi ý"* và *"chưa đủ dữ liệu
để gợi ý"* thành cùng **một sự im lặng**, và chính sự im lặng ấy đã che `suggestAmount` chết
suốt hai tuần. Hàm thuần `soNgayConThieu` + `BudgetRepository.soNgayCoDuLieu` + thẻ
`TheChuaDuDuLieu` trên trang danh sách + nhãn form. **Ngoại lệ có chủ ý** với luật *"khối rỗng
thì ẩn hẳn"* (mục 3.34 `ANALYTICS_FEATURE.md`): *"cần thêm 6 ngày"* **là** tin.

⚠️ **Bốn chỗ dễ vấp.** (1) Cubit chỉ hỏi tuổi dữ liệu khi **không** có đề xuất — bản sai
`if (true)` làm đúng một ca đỏ, và một phép đọc thừa ở mỗi lần phát lại stream là giá thật.
(2) Trường mới phải đi vào **cả hai** đường phát của `_phat` — đúng bẫy *"`_phat` thoát sớm"*.
(3) Kế hoạch viết `if (state.deXuat == null && state.soNgayConThieu case final thieu?)` —
**không biên dịch được**, `case` không kết hợp với `&&` như thế; dạng đúng là
`if (state.soNgayConThieu case final thieu? when state.deXuat == null)`. (4) Ca *"có đề xuất
thì thẻ đề xuất thắng"* dựng `thieu: null` nên **không canh** được vế `when` ấy — bỏ vế đi mà
ca vẫn xanh; nay có ca thứ tư dựng **cả hai** khác `null` (trạng thái cubit không bao giờ tạo
ra, nhưng đó chính là lớp phòng thủ thứ hai), và bản sai làm nó đỏ.

⚠️ Kế hoạch đoán **bảy** lớp giả `implements BudgetRepository` cần thêm phương thức; thực tế
**một** — sáu tệp kia dùng `noSuchMethod`. Đo bằng `flutter analyze`, đừng sửa mù theo danh
sách trong kế hoạch.

**✅ Nghiệm thu máy ảo 411dp (2026-09-22, `emulator-5554`, tài khoản 10).** Trạng thái "tài
khoản trẻ" **không tồn tại** trên máy ảo (tài khoản 10 có 19 ngày dữ liệu), nên nó được dựng
bằng cách **tạm nâng `kSoNgayToiThieu` lên 25** rồi build — không tạo tài khoản rác, không
sửa dữ liệu người dùng, và đo đúng thứ `flutter test` mù. Kết quả: thẻ nói *"Cần thêm 6 ngày
dữ liệu để gợi ý ngân sách."* đứng **dưới** thẻ "Đề xuất cân đối" và **trên** tiêu đề "Danh
mục chi tiêu"; nhãn form nói *"Cần thêm 6 ngày dữ liệu để gợi ý hạn mức."* và **không** có
nút "Dùng số này" (không có số nào để dùng); `RenderFlex overflowed` = **0** suốt phiên. Hằng
đã trả về 14 và máy ảo đã cài lại bản thật.

**Task 3 — phép kiểm chạy trên CSDL THẬT.** Bộ test **mù** với đầu vào chết: nó dựng sẵn dữ
liệu. `test/tool/kiem_csdl_that_test.dart` là một `flutter test` `skip: true` (chạy tay bằng
`--run-skipped`, cùng nếp `tao_icon_app_test.dart`) đọc một tệp SQLite **chép từ máy**, in
bảng đo rồi **thất bại có tên** khi một gói số đáng ra phải nuôi được lại rỗng.

⚠️ Đường tệp thật là **`app_flutter/flowmoney.db`** (không phải `.sqlite`), và phải chép cả
`-wal` lẫn `-shm`: đo 2026-09-22 thấy tệp chính mốc **19/09** còn WAL mốc **21/09**, tức mọi
giao dịch gần đây nằm trong WAL — chép mỗi tệp chính là phép đo báo *"thiếu dữ liệu"* **sai**
(bẫy 4.9). Lệnh đầy đủ ở mục "Lệnh hay dùng" `CLAUDE.md`.

**Phép đo đầu tiên, tài khoản 10:** tuổi dữ liệu **19** ngày · cửa sổ **19** ngày · **5/11**
danh mục chi gợi ý được (Di chuyển 570k · Giáo dục 80k · Giải trí 50k · Mua sắm 100k · Ăn
uống 80k). ⭐ Trước lát *"cửa sổ nhìn lại"* con số ấy là **0/11** trên **mọi** tài khoản, im
lặng — nên đây là **bằng chứng lát hôm qua sống thật trên dữ liệu thật**, không chỉ trong
fixture.

**Task 4 — thuật ngữ Edge AI.** Đổi ở **văn bản**, giữ tên thư mục mã `lib/features/ai_edge/`
(đổi là sửa 36 tệp import + 3 test quét để không ai ngoài nhóm thấy khác biệt). Banner đầu
`AI_EDGE_FEATURE.md`, mục 10.1 viết lại, mục **1.2** mới ở `AI_AGENT_ARCHITECTURE.md`. Câu
*"công nghệ thập niên 1980"* đã bỏ: nó đúng về kỹ thuật nhưng mời gọi cách đọc sai về cả mảng,
và người dùng đã vấp thật. ⚠️ **`grep` BỎ SÓT một dòng tiếng Việt** trong lượt soát (cụm *"hệ
chuyên gia"*), Python đọc tệp thì bắt đúng — đây là lần thứ ba công cụ lọc dòng làm sai một
kết luận trong dự án này.

**Task 5 — tài liệu cho backend.** `EDGE_AI_THUAT_NGU_VA_HAI_MAU_THUAN.md` (đặt vào `CAN-LAM/`
ngày ấy; **nay ở `DA-XONG/`** — backend đóng ở `b147fee` 2026-09-22): tên gọi,
mâu thuẫn ① (F1 *"không rời thiết bị"* vs `Standard_RAG.md:169` *"toàn bộ dữ liệu tài chính của
User"*), mâu thuẫn ② (tầng 3 classifier gửi mô tả giao dịch sang Gemini trong khi backend mã hoá
`Note` at-rest). ⚠️ Đo hôm nay **chặt hơn** bản đo 2026-09-21: `.env` **không khai** hai khoá API
ấy (16 biến), nên tầng 3 **chưa từng chạy một lần nào** — đó là lý do nó là *quyết định*, không
phải *sự cố*. ⚠️ `CAN-LAM/` khi ấy có **ba** tệp xin, đừng tin mục 0 của README. *(Cập nhật
2026-09-22 tối muộn: backend đóng **cả hai** tệp AI ở `b147fee` — tệp này và
`AI_EDGE_SLM_SUA_TAI_LIEU.md` — client kiểm lại bằng máy rồi chuyển sang `DA-XONG/`. Hai việc của
tệp này đo được là xong thật: `grep "AI Edge"` trong `docs/AI/` ra **0** dòng, và `Standard_RAG.md`
§6 đã chốt lối ① — số liệu cá nhân đi bằng function-calling, không index lên vector DB server. Tối
22/09 `CAN-LAM/` có **hai** tệp: `CLIENT_BO_LIEN_KET_NGAN_HANG.md` và đơn vòng **hai**
`AI_EDGE_SLM_SOAT_SAU_B147FEE.md` — **`ls` lại, đừng chép con số này**. Cả hai đã đóng ở `422debf` ngày 2026-09-26.)*

**Task 6 — spike RAG on-device, đo trên máy thật.** Bảng đo đầy đủ ở mục **5.5**
`AI_AGENT_ARCHITECTURE.md`. Ẩn số 1 **đạt**: `flutter_gemma_rag_sqlite` **1.3.2** tương thích
`flutter_gemma` 1.8.3, và KNN chạy **trong SQLite** qua `sqlite-vec` chứ không brute-force Dart.
Ẩn số 2 **chặn**, và đó là câu trả lời:

🛑 **M4 = KHÔNG làm RAG phía client.** Kiến thức chung chuyển sang **backend RAG** (chặng 6;
✅ backend dựng 2026-09-26 **bên trong** chatbot trực tuyến — 3 tệp JSON tĩnh, so khớp cụm từ + RRF, không embedding,
không có endpoint riêng); client gọi một endpoint, và câu *"có áp dụng RAG"* vẫn đúng, chỉ là đúng ở phía server. Ba con số
quyết định: mô hình embedding **tải tự do duy nhất là Gecko 110M English-only** → top-3 đúng
**3/5** trên câu hỏi tiếng Việt; **mọi** bản EmbeddingGemma đa ngữ trả **401** (gated), kể cả
`litert-community/embeddinggemma-300m`; truy vấn **251 ms** và index **253 ms/đoạn**, trên ngưỡng
200 ms đặt trước. RAM đỉnh 533 MB PSS, chiều vector 768, tổng tải nếu ship ~2,52 GB.

⚠️ **Ba lỗi đáng nhớ nếu ai đó mở lại hướng này.** URL Gecko trong `embedding_models.dart` của gói
trả **404** (tệp thật tên `Gecko_<seqlen>_{quant,f32}.tflite`); bảng cùng tệp khai
`needsAuth: true` cho **cả năm** mục, đúng với EmbeddingGemma nhưng **sai với Gecko**; và chữ ký
API thật khác kế hoạch spike ở ba chỗ (`RetrievalResult` mang `id`/`similarity` chứ không
`document`/`score`, entry point là `FlutterGemmaPlugin.instance`, và `install()` **đã** tự đặt
active embedder). Build app spike còn vấp `Could not close incremental caches` mà **`flutter
clean` không cứu được** — chỉ khỏi khi đặt `kotlin.incremental=false`.

**Mức nền sau trọn chặng:** `flutter test` **3268/3268, 2 skip**; `flutter analyze` **26**;
schema **v24** không đổi; payload không đổi. Máy thật **OnePlus 13R `CPH2691` đã nối `adb`**
(kiểm 2026-09-22) — điều kiện vào chặng 2 (P3) đã thoả, bẫy driver `DeviceInterfaceGUIDs`
không tái phát. ✅ **Chặng 2 đã bắt đầu cùng ngày và xong Task 1–7/10** — xem khối *"Edge AI chặng 2"* ở đầu mục 14.

### ✅ Cửa sổ nhìn lại, và thẻ "Chưa đặt ngân sách" (2026-09-21)

Spec: `docs/superpowers/specs/2026-09-21-cua-so-nhin-lai-va-de-xuat-tao-ngan-sach-design.md`
Kế hoạch: `docs/superpowers/plans/2026-09-21-cua-so-nhin-lai-va-de-xuat-tao-ngan-sach.md`

**Trọn sáu Task xong ngày 2026-09-21.** Task 1–5 là cái nền cộng hai phép
sửa cho thứ đang chạy; Task 6 là thứ người dùng nhìn thấy — thẻ *"Chưa
đặt ngân sách"*.

#### Vì sao việc này tồn tại: một giả định bị phép đo lật

Mục ④ của danh sách việc ghi *"`suggestAmount` đã có số"*. **Sai.** Đo trên CSDL
dev: **79** giao dịch sống, giao dịch **sớm nhất 02/09/2026**, **0** hàng trước
tháng 9. `suggestAmount` cộng **ba tháng lịch đã đóng**, nên nó trả `null` cho
mọi danh mục, mọi tài khoản — và sẽ còn thế tới 01/10/2026.

Hai hệ quả, cái thứ hai là **lỗi đang chạy chứ không phải việc mới**:

1. Dựng thẻ trên nền hàm ấy thì thẻ **không bao giờ hiện**, im lặng.
2. **Gợi ý hạn mức trong form tạo ngân sách chết sẵn từ 2026-09-06** — nó vẫn
   gọi `suggestAmount` ở mỗi lần chọn danh mục và vẫn luôn nhận `null`.

Lượt soát bán kính tìm ra **thành viên thứ hai** của cùng một họ:
`_thuNhap3Thang` cũng cắt ba tháng lịch liền trước → trả **0** → phép neo ngưỡng
theo thu nhập (chặng 1.1, làm **cùng ngày**) luôn rơi về sàn. **Mã đúng, đầu vào
chết.** Quét `lib/features/` cho thấy **đúng hai** thành viên, không hơn.

#### Đã làm

| Task | Commit | Nội dung |
|---|---|---|
| 1 | `f9bb768` | `cuaSoNhinLai` — hàm thuần, định nghĩa duy nhất (5 ca) |
| 2 | `6b6090d` | `getFirstTransactionDate` + `mocGiaoDichDauTien` (4 ca) |
| 3 | `5aad143` | `suggestAmount` đổi sang cửa sổ cuộn (7 ca, viết lại cả nhóm) |
| — | `8569efe` | Nhãn gợi ý thôi nói dối về cửa sổ (1 ca) |
| 4 | `238eb29` | `_thuNhapMoiThang` đổi cửa sổ + đổi tên lan sang DI, mảng AI, tài liệu |
| 5 | `05ea6c4` | `chonDeXuat` + trường state + nối cubit (10 ca) |
| 6 | — | Thẻ trên trang Ngân sách, form điền sẵn, nhãn nêu số ngày (13 ca) |

**Luật:** cửa sổ `[from, now)` với `from = max(now − 90 ngày, giao dịch đầu
tiên)`; dưới **14** ngày thì trả `null` và người gọi **im hẳn**; quy về mức tháng
bằng `tổng / số ngày × 30`. Dùng chung **cửa sổ**, **không** dùng chung phép
cộng — hai chỗ gọi cộng hai thứ khác nhau, và gộp cả phép cộng sẽ làm mờ luật
*"thu nhập không gồm tiền đi vay"* (bẫy A8 #8).

#### Bốn cái bẫy, mỗi cái một ca test

1. ⚠️ **Mẫu số là tuổi dữ liệu của TÀI KHOẢN, không phải của danh mục.** Lấy
   theo danh mục thì một danh mục phát sinh **hôm qua** có mẫu số 1 ngày và mức
   tháng phồng **hàng chục lần** — con số trông hoàn toàn hợp lý.
2. ⚠️ **Cửa sổ đóng ở đầu sau** (`to = now`). CSDL thật có giao dịch ghi **ngày
   tương lai** (khoản trích mục tiêu 10/10, 10/11); cửa sổ hở sẽ nuốt tiền
   **chưa tiêu** vào một con số nói về quá khứ.
3. ⚠️ **`_phat` của `BudgetCubit` THOÁT SỚM** khi `taiPhanBoNguon == null`. Đề
   xuất phải tính **trước** phép rẽ ấy và đi vào **cả hai** đường phát; đặt sau
   là để thẻ không bao giờ hiện ở mọi chỗ không nối nguồn Tầng 2 — và một thẻ
   không hiện trông y hệt một thẻ không có gì để nói.
4. ⚠️ **Mốc đầu tiên phải bỏ hàng đã xoá mềm**, kẻo mẫu số dài ra bằng dữ liệu
   người dùng đã bỏ đi và mọi mức tháng nhỏ đi.

#### Đã chứng minh trên máy thật

Nghiệm thu sau Task 3: danh mục **Giải trí** hiện **"50.000 đ"** kèm nút *Dùng số
này* — `30.000` chi trong cửa sổ 20 ngày → `30.000 / 20 × 30 = 45.000` → làm
tròn lên. **Lần đầu con số ấy hiện ra trên dữ liệu thật kể từ 2026-09-06.**

⚠️ Cùng ảnh chụp lộ một chỗ kế hoạch bỏ sót: nhãn vẫn nói *"3 tháng gần nhất"*.
Câu ấy **đúng trước** Task 3 và thành lời nói dối ngay sau — và không ca test nào
canh nó. Đã sửa (`8569efe`).

#### Task 6 — thẻ "Chưa đặt ngân sách"

Thẻ đứng **dưới** khối Nhận xét / thẻ kế hoạch và **trên** tiêu đề *"Danh mục chi
tiêu"*: tối đa **3** dòng (biểu tượng danh mục · tên · *"khoảng X mỗi tháng"* ·
nút **Tạo**), một chip *"N nhóm"*, và dòng phụ *"Suy từ N ngày gần nhất"* **chỉ**
khi cửa sổ ngắn hơn 90 ngày. Màn Stitch `eb872aa9a0ba44ca8bf1c92d8d53186c`.

Nút **Tạo** mở `/budget/rules?category=<id>&amount=<số>` — form tạo mới đã điền
sẵn danh mục và số tiền. **Người dùng chốt cùng ngày**: nhãn gợi ý của form cũng
**nói ra số ngày** — *"Bạn chi trung bình 50.000 đ mỗi tháng, suy từ 19 ngày gần
nhất"* — vì thẻ đã hứa như thế thì form mở ra từ nó không được lùi về một lời hứa
mơ hồ hơn. Độ dài cửa sổ đi qua `BudgetEditorReady.soNgayCuaSo`.

⚠️ **Bốn chỗ dễ vấp:**

1. **Widget không quyết định ẩn hay hiện.** `chonDeXuat` trả `null` khi không có
   gì để gợi ý, và `BudgetTabsView` không dựng thẻ. Cho widget tự nhận một danh
   sách rỗng rồi tự trả `SizedBox.shrink()` là chép luật ẩn ra chỗ thứ hai.
2. **Giá trị điền sẵn chỉ có hiệu lực ở đường TẠO MỚI.** `editing != null` thì
   ngân sách đang sửa thắng — đè lên nó là lặng lẽ đổi hạn mức đã đặt.
3. **`null` của `soNgayCuaSo` là *chưa biết*, không phải một con số để đoán** —
   nhãn im vế ấy. Phép đo độ dài cửa sổ hỏng thì form **vẫn mở**, không thành
   `BudgetError`: nó là phần phụ của một nhãn.
4. `_openEditor` dựng đường dẫn bằng **`Uri(queryParameters:)`**, không nối chuỗi
   tay — một ký tự cần thoát lọt vào thì form mở ra trống trơn, không lỗi nào.

#### Nghiệm thu máy ảo 411dp — và một phép đếm sai của chính kế hoạch

Đạt đủ năm điểm: thẻ **hiện thật**; dòng phụ nói *"Suy từ 19 ngày gần nhất"*; bấm
**Tạo** mở form đã điền *Giải trí* + `50000` kèm nhãn có số ngày; lưu xong thì
danh mục **rời khỏi thẻ** — và vì nó là ứng viên duy nhất, cả thẻ **ẩn hẳn**, đúng
luật ở mục 3.34 `ANALYTICS_FEATURE.md`; **0** sọc tràn (logcat không một dòng
`RenderFlex overflowed`). Xoá ngân sách thử thì danh mục **quay lại thẻ** — dữ
liệu thật đã trả nguyên trạng (xoá mềm, quy tắc 5; bản ghi mang `Delete_at` trên
server).

🛑 **Kế hoạch đoán thẻ sẽ có HAI dòng — sai, và một dòng mới là đúng.** *Chi khác*
đã bị **xoá mềm** từ 05/09/2026 (cả bản sao của tài khoản lẫn hàng mặc định toàn
cục), nên `getExpenseCategories` loại nó — **đúng**, không ai đặt được ngân sách
cho một danh mục đã xoá. Phép đếm của kế hoạch cộng tiền theo danh mục mà **không
hỏi danh mục ấy còn sống không**. Bài học cũ: một kỳ vọng không khớp thì phải **đo
bằng đường thứ hai** trước khi kể tên một lỗi.

`flutter test` **3249/3249, 1 skip**; analyze **26 issue, 0 error**; bộ `budget`
**28 tệp / 234 test**. **Schema không đổi**, vẫn v24; **payload không đổi**.

### ✅ Soát "khối Phân tích nào chưa tự ẩn khi rỗng" (2026-09-21)

Mục **3.34** `docs/ANALYTICS_FEATURE.md`. Đây là **bản rẻ tiền của "AI chọn khối
đáng xem"** (bảng mục 11 `AI_EDGE_FEATURE.md`): trước khi xếp hạng khối nào đáng
đọc, các khối phải tự biết im khi chẳng có gì để nói đã.

**Kết quả: 15 loại khối (16 chỗ dựng — `_KhoiVayNo` dùng hai lần; đếm bằng máy 2026-09-21), đúng MỘT khối không có chốt nào** — `_KhoiSoLieuNhanh`. Mọi
khối khác đều tự ẩn, bằng chốt ngoài ở `_than()` hoặc chốt trong chính widget.
Cả **ba** chỉ số của khối ấy đều nói về **chi**, nên một kỳ không có khoản chi
nào cho ra một thẻ gồm `0 đ` và **hai dấu `—`**.

⚠️ **Ca ấy đạt tới được và KHÔNG rơi vào nhánh `thongKe.rong`** — nhánh ấy đòi
`thu == 0` **và** `chi == 0`, nên một kỳ chỉ có thu đi thẳng vào thân trang.

**Nghiệm thu máy ảo dựng đúng trạng thái ấy**: thêm một khoản `Lương` hôm nay,
xem kỳ `21/09 – 21/09`, rồi **xoá khoản ấy qua giao diện** để cờ xoá đi đúng
đường đồng bộ (toast *"Đã đồng bộ xong"*, số liệu trở về đúng mức trước khi
thử). Thấy tận mắt: khối biến mất, và donut tự rơi về nhóm **Thu** vì nhóm Chi
rỗng.

**Và dựng được trạng thái ấy thì lỗi thứ hai cùng hiện ra**: thẻ *Tổng chi* của
trang nối dấu **bằng tay** nên in `-0 đ` — chỗ **thứ ba** của bẫy **4.13**, sau
bảng "Phân bổ theo ví" (2026-09-15) và thẻ tổng trang Sổ giao dịch (sáng cùng
ngày). Cả ba đều do **máy ảo** bắt, không phải bộ test.

**Rồi phép quét mà tài liệu vừa khuyên, khi chạy thật, ra BỐN chỗ nữa** — cùng
đúng một khuôn `cond ? formatIncome(x) : formatExpense(x)`, vốn là nghĩa đen của
`formatCoDau(x, thu: cond)` trừ ca 0. Nên luật nay **đóng bằng máy**:
`test/core/utils/dau_tien_mot_noi_test.dart`, **test quét `lib/` thứ mười bốn**,
cấm mọi lời gọi hai hàm ấy ngoài `currency_formatter.dart`. ⚠️ Nó **khác** test
quét thứ mười một: cái kia canh **ký hiệu** `đ`, cái này canh **dấu**.

`flutter test` **3210/3210, 1 skip**; analyze **26 issue, 0 error**; bộ
`analytics` **21 tệp / 579 test**. **Schema không đổi**, vẫn v24; **payload
không đổi**; **không đụng repository**.

### ✅ Nghiệm thu máy ảo 411dp cho lát sổ giao dịch (2026-09-21)

**Task 5 Step 1** của `docs/superpowers/plans/2026-09-21-so-giao-dich-pham-vi-ky-va-loc-tien.md`
— việc dở dang cuối cùng của kế hoạch ấy, nay đóng. Lát vừa rồi đụng **cả ba**
vùng mù của `flutter test` (tràn bố cục · điều hướng qua `StatefulShellRoute` ·
thứ tự giữa hai luồng bất đồng bộ), nên 3200 ca xanh không nói gì về nó.

Máy đo được `1080×2400 / density 420` = đúng **411dp**. Sáu việc phải thấy tận
mắt: lùi/tiến kỳ bằng ‹ › ✅ · nhãn **Quý** (`Quý này (Q3 2026)`) và **Năm**
(`Năm nay (2026)`) không cụt ✅ · khoảng tuỳ chọn `10/09 – 12/09` bấm ‹ ra
`07/09 – 09/09`, **đúng độ dài 3 ngày** ✅ · lọc tiền cả ba dạng
(`500.000 – 1.000.000 đ` · `Từ 500.000 đ` · `Đến 100.000 đ`) với thẻ tổng đổi
theo ✅ · gõ ngược hai ô thì nút Áp dụng **xám** kèm câu lỗi ✅ · đường tắt "Xem
giao dịch" ⚠️ (xem G48). Sheet chọn phạm vi giữ **chiều cao cố định** khi đổi
đơn vị — đúng bất biến đã chốt. Không một sọc tràn vàng nào trên hơn hai mươi
ảnh chụp.

**Một xác nhận ngoài danh sách: G43 đóng thật trên máy.** Kỳ đang xem là *Năm
nay (2026)*, tức **vượt quá hôm nay** — đúng trạng thái từng làm nút "Tuỳ chọn"
chết im lặng — và bộ chọn mở được với khoảng khởi tạo **bị kẹp** thành
`1 thg 7 – 21 thg 9`, ngày 22 trở đi vô hiệu.

**Ba chỗ lệch, chỉ hai là của lát này.** Cả hai nằm ở **kỳ rỗng**, một trạng
thái hiếm gặp khi trang còn khoá theo tháng nhưng thành ca **thường** ngay khi
trang xem được năm đơn vị:

1. Câu trạng thái rỗng vẫn nói *"Chưa có giao dịch nào trong tháng này"* — chữ
   sót lại từ thời khoá theo tháng. Người xem một quý rỗng đọc được một câu nói
   về **một khoảng thời gian khác** thứ header đang chỉ. Nay là *"trong kỳ này"*;
   không nhắc lại tên kỳ vì header ngay trên đã nói.
2. Thẻ tổng in `+0 đ` và `-0 đ`, trong khi cột *Thu net* ngay cạnh vốn đã dùng
   `CurrencyFormatter.formatCoDau` nên hiện `0 đ` trần — tức **một thẻ đang hiện
   hai quy ước**. Luật *số 0 không mang dấu* ra đời 2026-09-15 từ một lỗi y hệt ở
   bảng "Phân bổ theo ví", cũng do máy ảo bắt. Phép sửa là cho hai cột kia đi qua
   cùng hàm ấy.

Chỗ thứ ba là **G48** — đường tắt *"Xem giao dịch"* thôi lọc sẵn ví nếu tab Giao
dịch đã mở trước đó trong phiên. ⚠️ **Không phải hồi quy của lát này**: nó có từ
khi `/transactions` vào shell (nhóm D, 2026-09-19). Đo được hai đường trên cùng
một máy, cùng một ví — app mới khởi động thì **đúng**, ghé tab trước thì **sai và
im lặng**. ✅ **Đã đóng cùng ngày** — xem khối ngay dưới.

### ✅ G48 — đường tắt "Xem giao dịch" lọc sẵn ví kể cả khi trang đã sống (2026-09-21)

`/transactions` nằm trong một `StatefulShellBranch`, và Navigator của nhánh
**giữ State sống**. Lần `go('/transactions?wallet=…')` thứ hai dựng một
`TransactionPage` mới cùng kiểu ở cùng vị trí, nên Flutter **cập nhật** State cũ
thay vì tạo State mới: `initState` không chạy lại và ví mới bị bỏ qua.

**Sửa:** `didUpdateWidget`, áp ví mới khi nó **thật sự khác** lần trước. Ba lối
từng cân nhắc khác nhau ở chỗ *ai làm chủ bộ lọc*; lối đã chọn **cố ý không trả
lời** câu rộng ấy mà chỉ chốt một điều hẹp và rõ: **một lệnh điều hướng có nêu
đích danh ví thì thắng bộ lọc đang có**. Câu *"bộ lọc có nên sống sót qua một
lần ghé tab"* vẫn để ngỏ, và lối "chuyển bộ lọc lên bloc" vẫn là đường đi nếu
ngày nào cần trả lời nó.

⚠️ **Hai chốt, hỏng im lặng theo hai chiều ngược nhau:** chỉ đổi khi ví **khác
lần trước** (áp lại ở mọi lần dựng lại là người dùng bỏ lọc ra rồi nó tự giành
lại — đúng cái bẫy mà chú thích `_filter` cảnh báo từ đầu, nên **không** gán
trong `build`); và `null` **không** có nghĩa *"hãy xem mọi ví"* (coi vậy thì bộ
lọc tự bay mất mỗi lần cây widget dựng lại).

**Test:** `so_giao_dich_loc_vi_ban_dau_test.dart`, **3** ca. Ca giữa **tái hiện
cơ chế của shell mà không cần cây route thật**: dựng trang với
`initialWalletId = null` rồi dựng lại **cùng vị trí** với một ví — `pumpWidget`
giữ State vì runtimeType và key không đổi. ⚠️ Cả ba **đỏ với dáng vẻ sai** ở lần
chạy đầu (*"không tìm thấy chuỗi nào"*) vì tệp thiếu `initializeDateFormatting('vi')`:
danh sách nhóm theo ngày dựng tiêu đề bằng `DateFormat` locale `vi`, thiếu nó
thì `LocaleDataException` làm **cả cây dừng dựng** — một triệu chứng chẳng liên
quan gì tới nguyên nhân. `so_giao_dich_chon_ky_test.dart` không vấp chỉ vì danh
sách của nó rỗng.

**Nghiệm thu máy ảo** (bắt buộc — widget test tái hiện *cơ chế*, không phải
router thật): chạy đúng kịch bản từng hỏng, chip ví bật và danh sách chỉ còn ví
ấy. Cùng ảnh chụp ấy xác nhận luôn thẻ Chi tiêu nay hiện `0 đ` chứ không `-0 đ`.

`flutter test` **3205/3205, 1 skip**; analyze **26 issue, 0 error**. **Schema
không đổi**, vẫn v24; **payload không đổi**.

**Test:** `test/features/transaction/presentation/so_giao_dich_ky_rong_test.dart`
— **2** ca cho hai lỗi đã sửa. Ca thứ hai **đòi kết quả chứ không chỉ đòi vắng
mặt** (`findsNWidgets(3)` cho `0 đ`): thiếu vế ấy thì một bản sai xoá hẳn thẻ
tổng cũng làm hai kỳ vọng kia xanh — cùng bài học G43. Toàn bộ: **3202/3202
pass, 1 skip**; `flutter analyze` **26 issue, 0 error**. **Schema không đổi**,
vẫn v24; **payload không đổi**.

### ✅ Sổ giao dịch — phạm vi kỳ và lọc theo số tiền (2026-09-21)

Nửa đầu việc **2.1** của `docs/superpowers/plans/2026-09-21-ai-viec-tiep-theo.md`.
Spec: `docs/superpowers/specs/2026-09-21-so-giao-dich-pham-vi-ky-va-loc-tien-design.md`.

Trang Sổ giao dịch thôi khoá theo tháng: nó xem được **tuần · tháng · quý · năm ·
khoảng tuỳ chọn** bằng chính `Ky` và `ChonPhamViSheet` mà trang Phân tích và Xuất
báo cáo đã dùng — **ba** trang nay chung một bộ chọn. Header là ba phần: ‹ lùi một
kỳ · nhãn giữa bấm được để mở sheet · › tiến một kỳ. Cộng một chip **"Số tiền"**
trên thanh lọc, mở sheet hai ô *từ … đến …*.

⚠️ **Kế hoạch gộp "lọc theo tiền" và "lọc theo ngày" làm một việc — khảo sát lật
điều đó.** Trang nạp dữ liệu **theo từng tháng**, nên khoảng tiền có nghĩa trọn vẹn
còn khoảng ngày thì không: thêm nó vào bộ lọc mà giữ bộ chọn tháng là đặt **hai bộ
điều khiển thời gian triệt tiêu nhau** trên cùng một trang (đặt khoảng 01/08–15/08
trong khi đang xem tháng 9 cho danh sách rỗng mà không nói vì sao). Người dùng chốt
lối B: khoảng ngày **thay luôn** phép buộc-theo-tháng.

**Năm thứ dễ vấp, cả năm hỏng im lặng:**

1. **Biên đổi từ đóng sang nửa mở.** `watchByMonth` cũ dùng `[ngày 1 00:00, ngày
   cuối 23:59:59]`; `watchKhoang` dùng `[from, to)` — đúng quy ước đã ghi trong
   **chính tệp DAO ấy** cho `tuanTruoc`/`tongThuChi`. Thay hẳn chứ không thêm hàm:
   giữ cả hai là để hai quy ước biên sống chung trong một DAO, và khi ấy khoản ghi
   đúng mốc giao giữa hai kỳ bị đếm vào **cả hai**.
2. **Bỏ phép lọc lần hai trong bloc.** `_emitLoadedState` từng lọc lại theo
   `(year, month)` — thừa, vì DAO đã trả đúng kỳ. State nay còn **một** danh sách
   `giaoDich` (đo trước khi gộp: không nơi nào đọc `state.transactions`).
3. **Ngưỡng nửa đồng khi so tiền.** `amount` là `double` và khoản điều chỉnh số dư
   mang đuôi lẻ có thật, nên một khoản đúng `500.000` mà máy giữ là
   `499999.99999994` sẽ rơi khỏi bộ lọc "từ 500.000" — không exception, không log.
4. **Sheet trả BA nghĩa khác nhau**: `null` = đóng không chọn (giữ nguyên bộ lọc) ·
   `KhoangTien()` rỗng = bấm Xoá (bỏ điều kiện) · có giá trị = bấm Áp dụng. Gộp hai
   cái đầu là bấm ra ngoài sheet cũng xoá mất bộ lọc đang có.
5. **Ô tiền phải vào lưới quét bằng TÊN CONTROLLER.** Test quét thứ tám nhận diện ô
   tiền theo tên, nên đặt tên lạ thì nó **im lặng không canh gì** — hai tên mới vào
   danh sách **trước** khi dựng widget.

`KhoangTien` (`transaction/domain/khoang_tien.dart`) mang **cả phép so**, nên
`applyTransactionFilter` chỉ gọi `kt.chua(t.amount)`. Hai vế đều được phép trống:
để trống vế trên là *lớn hơn*, vế dưới là *nhỏ hơn*, cả hai là *khoảng giữa* — ba
dạng ấy phủ trọn bốn toán tử mà Monarch Money bày thành dropdown riêng. **Không**
chip gợi ý nhanh: ba mức ấy là hằng cứng cho mọi mức thu nhập.

31 ca mới ở 3 tệp mới; `flutter test` **3200/3200, 1 skip**; analyze **26/0**.
**Schema không đổi** (v24), **payload không đổi**, không đụng đồng bộ.

✅ **Đã nghiệm thu máy ảo 411dp ngày 2026-09-21** — Task 5 Step 1, xong muộn hơn
một phiên; xem khối đầu mục 14. Lát này đụng cả ba vùng mù của `flutter test`, và
lượt nghiệm thu chứng minh điều đó: nó bắt được **hai** lỗi của chính lát này mà
3200 ca đều xanh — cả hai ở **kỳ rỗng**, cả hai **im lặng** — cộng một lỗi cũ hơn
(**G48**) không thuộc lát này.

### ✅ AI Edge-SLM — chặng 0 và trọn chặng 1 (2026-09-21)

Theo `docs/superpowers/plans/2026-09-21-ai-viec-tiep-theo.md`.

**Chặng 0 — hai phép đo trên máy thật.** **NPU KHÔNG dùng**: chậm hơn GPU 3,6 lần
và tốn RAM gấp 3,4 lần, tức tệ hơn **cả CPU** — bậc thang mục 8.5 **giữ nguyên**
(hàng thứ năm ở mục **8.1**). **Ảnh và âm thanh đều chạy được** (mục **8.7**): ba
lượt ảnh đều đọc đúng tổng tiền hoá đơn, âm thanh đi thẳng qua `supportAudio`
không cần mô hình STT thứ hai. ⚠️ Cả hai đo bằng dữ liệu **dựng bằng máy**, tức
**cận trên** — chưa phải ảnh chụp thật và giọng người thật. 🛑 Không phép đo nào
mở một hạng mục.

**Chặng 1 — năm việc:**

| Việc | Kết quả |
|---|---|
| 1.1 neo ba ngưỡng tái phân bổ theo thu nhập | ✅ mục **11.5 (1)**; cả ba xoay quanh mốc **5 triệu/tháng** |
| 1.2 ví chọn sẵn theo danh mục | ✅ `transaction/domain/vi_hay_dung.dart`, mục **11.5 (2)** |
| 1.3 gói số hoá đơn + khối Nhận xét | ✅ mục **12** |
| 1.4 gói số mục tiêu mở rộng | ⚠️ **một phần** — mục **13** |
| 1.5 gói số ví + khối Nhận xét | ✅ mục **14** |

⚠️ **1.4 dừng ở một phần vì kế hoạch gộp sai ba dòng thành một việc.** Chỉ
`duBaoHoanThanh` chạy được bằng dữ liệu trang danh sách đang có; `thongKeMucTieu`
và `canhBaoViKhongDu` đòi mở thêm nguồn dữ liệu cho trang — **và cả ba đã là tính
năng sống trên trang Chi tiết mục tiêu**, nên đưa chúng sang trang danh sách là
quyết định về **trùng lặp**, không phải về năng lực.

⚠️ **Khối Nhận xét nay ở SÁU màn**, không phải bốn.

**Bước tiếp:** chặng 2, **2.1 tìm kiếm bằng câu** — ✅ **nửa đầu xong 2026-09-21**
(xem khối ngay trên đầu mục 14): `TransactionFilter` nay lọc được theo **khoảng
tiền**, và khoảng ngày thành **nguồn dữ liệu** của trang chứ không phải một trường
của bộ lọc. Còn lại nửa sau — bộ hàm cho function calling và phép đo tỉ lệ chọn
đúng hàm trên 20 câu mẫu, thứ quyết định có mở 2.2/2.3 hay không.


### 📏 AI Edge-SLM — P1 spike trên máy thật (2026-09-20)

**P1 XONG.** Người dùng cắm **OnePlus 13R** (`CPH2691`, SoC **SM8650 = Snapdragon
8 Gen 3**, arm64-v8a, RAM 10,95 GB, Android 16). Bảng đo đầy đủ — bốn tổ hợp
mô hình × backend, 52 câu sinh ra, RAM đỉnh, nhiệt — ở **mục 8**
`docs/AI_EDGE_FEATURE.md`. Mã spike nằm **ngoài repo** (`D:/flowmoney-spike`),
không commit, đúng như spec yêu cầu — ⚠️ thư mục ấy **đã xoá 2026-09-28** (giải phóng ổ D, người dùng yêu cầu).

**Kết quả lật bản thiết kế, và người dùng đã chốt:** dùng **Gemma 4 E2B cho MỌI
máy**, bỏ hẳn E4B. Bậc thang mới: arm64 + GPU → E2B/GPU · GPU hỏng → E2B/CPU ·
còn lại → mẫu câu.

Con số đứng sau quyết định ấy:

| | E4B/GPU | E4B/CPU | **E2B/GPU** | E2B/CPU |
|---|---|---|---|---|
| Sinh một câu (TB 10 lượt) | 4.668 ms | 12.675 ms | **2.329 ms** | 3.313 ms |
| RAM đỉnh | 0,97 GB | 3,27 GB | **0,96 GB** | 1,73 GB |
| Cỡ tệp | 3,41 GB | — | **2,41 GB** | — |

Tức **trên GPU hai mô hình tốn RAM bằng nhau** — nên ngưỡng "RAM thiết bị ≥ 8 GB"
của spec không phân biệt được gì, trong khi E2B nhanh gấp đôi và nhẹ hơn 1 GB.
Chất lượng tiếng Việt của E2B **không thua** (câu còn đọc trôi hơn), vì việc của
mô hình ở kiến trúc này chỉ là *diễn giải một gói số đã tính sẵn*.

⚠️ **Spec mục 4.1 vẫn ghi bậc thang cũ** — nay có banner 🛑 ở đầu. Chính spec ấy
nói *"P1 có thể đổi con số ngưỡng"*, và P1 đã đổi.

**Ba thứ nữa P1 lật, đều ảnh hưởng thẳng tới P3:**

1. `flutter_gemma` core **không kèm engine nào** — `.litertlm` đòi thêm
   **`flutter_gemma_litertlm`**.
2. **Chỉ dùng tệp `‹model›.litertlm` chuẩn.** Biến thể `-gpu.litertlm` nhẹ hơn
   0,6 GB nhưng **không nạp được** trên engine FFI Android, dù tệp nguyên vẹn
   từng byte — và lỗi nó ném (*"Model may be invalid"*) dẫn người đọc đi kiểm tra
   tải hỏng, sai hướng hoàn toàn.
3. Máy không chạy được thì bắt bằng **`try/catch` quanh `getActiveModel`**, không
   cần tự đọc ABI: gói tự nêu *"require an arm64-v8a Android device (got
   android_x64)"*. Lỗi ném ở bước **nạp**, sau khi `install()` đã thành công.

**Nhiệt không thành vấn đề:** 13 câu liên tiếp đưa CPU từ 35,2 °C lên 37,1 °C, và
ba trong bốn tổ hợp có câu thứ 10 nhanh **bằng hoặc hơn** câu đầu.

⚠️ **Bốn cái bẫy khi đưa mô hình lên máy** (mục 8.6) — đắt nhất là cái thứ hai:
`adb push` vào `/sdcard/Android/data/‹pkg›/files/` in *"1 file pushed, 0 skipped"*
kèm tốc độ và **exit 0**, mà thư mục vẫn **rỗng**. Scoped storage nuốt sạch, không
một dòng lỗi. Đường đi được là push vào `/sdcard/Download` rồi
`cat … | run-as ‹pkg› sh -c 'cat > files/…'` — 2 GB mất 12 giây.

**Bước tiếp:** ✅ **kế hoạch P3 đã viết cùng ngày** —
`docs/superpowers/plans/2026-09-20-ai-edge-p3-cam-slm.md`, 10 task. *(Ảnh chụp 2026-09-20; thi công bắt đầu **2026-09-22**, xong Task 1–7 — xem đầu mục 14. Câu "chưa thi công" ngay sau đây là của ngày viết kế hoạch.)*

⭐ **Cùng ngày còn một lượt trao đổi dài về bản chất và tương lai của mảng AI,
kết quả ghi ở mục 10 và 11 `docs/AI_EDGE_FEATURE.md`** — đọc trước khi lên kế
hoạch bất cứ việc AI nào:

- **Mục 10** gọi đúng tên mảng này: mô-đun `ai_edge` là **hệ luật + thống kê mô tả**
  (không phải học máy), SLM là **bộ sinh câu**. Kèm lý lẽ vì sao **không huấn
  luyện mô hình để cá nhân hoá** (trọng số không phải nơi chứa hiểu biết về
  người dùng; gói **không có API huấn luyện**), **mười tiêu chí cho AI chạy
  trên client** (hiện đạt 9/10 — *ô thiếu, xác nhận chiều ghi, có từ nhóm C 2026-09-29/30*), và **bốn tầng hậu quả của chiều ghi** — tầng 4
  (`auto_pay`, trích tự động) thì **AI không chạm**.
- **Mục 11** là **bản đồ khảo sát toàn hệ thống**, đếm bằng máy: 13 mảng · 43
  route · 10 bảng Drift · **66 hàm domain thuần mà AI mới dùng 4 gói số** *(con số của
  2026-09-20; từ 2026-09-21 là **6** — thêm `goi_so_hoa_don` và `goi_so_vi`)*. Tức
  phần lớn việc phía trước là **gói lại thứ đã tính**, không phải thêm năng lực
  mới. ⚠️ Hai vế cuối của câu ấy — *"`bill` 27 tệp AI chưa chạm gì, `goal` 14 hàm
  domain mới dùng 1"* — **đã lỗi thời từ 2026-09-21**: `bill` có gói số (mục 12
  `AI_EDGE_FEATURE.md`) và `goal` dùng 2 hàm (mục 13).
- **Mục 11.4** ghi bốn việc **người dùng đã chốt làm** (học mức thiết yếu từ
  phản hồi · tự đề xuất cờ Cố định · nhịp chi theo ngày · bất thường theo danh
  mục), kèm luật chung: **mỗi luật có ngưỡng mẫu tối thiểu, dưới ngưỡng thì
  im**.

### 🤖 AI Edge-SLM — P2 tầng Edge tất định + mẫu câu (2026-09-19 → 2026-09-20)

**P2 XONG.** Spec đã duyệt `docs/superpowers/specs/2026-09-19-ai-edge-slm-design.md`,
kế hoạch `docs/superpowers/plans/2026-09-19-ai-edge-p2-tang-edge-mau-cau.md`
(17 task). Tài liệu tính năng đầy đủ — quyết định kèm lý do, bẫy, bảng test,
nghiệm thu — ở **`docs/AI_EDGE_FEATURE.md`**; đây chỉ là bản tóm tắt để người
đọc mục 14 biết chuyện gì đã xảy ra.

Đo bằng máy 2026-09-20: **20 commit** kể từ P0 (`03fe03a`), **45** tệp `lib/`
đổi (+3615 / −106 dòng), `lib/features/ai_edge/` có **16** tệp,
`test/features/ai_edge/` có **14** tệp / **94** ca. Trọn bộ **3106/3106 pass,
1 skip**; `flutter analyze` **26 issue, 0 error** (mức nền).

**Một câu:** *máy tính số, mô hình kể chuyện về số.* P2 làm xong nửa đầu — tầng
tất định; P3 (mô hình trên máy) chờ P1 spike.

**Cái gì người dùng thấy:**

- **Khối "Nhận xét"** ở **sáu** màn — Ngân sách, Phân tích, Mục tiêu, Trang chủ (P2 Task 14,
  2026-09-19), **Hoá đơn và Quản lý ví** (2026-09-21, mục 12 và 14 `AI_EDGE_FEATURE.md`):
  một câu mẫu dựng từ gói số typed, cộng dải thẻ số liệu. Đóng **A6** của lượt
  UX (thẻ "Insight AI" chữ tĩnh, hứa một tính năng không tồn tại).
- **Thẻ "Đề xuất cân đối"** trên trang Ngân sách + **sheet kế hoạch chờ duyệt**:
  phát hiện ngân sách dự kiến vượt, tìm nguồn bù từ ngân sách khác, người dùng
  tick từng dòng rồi Áp dụng. Hạn mức mới đi đúng đường đồng bộ như mọi lần sửa
  tay — nghiệm thu đo tới tận PostgreSQL.
- **Công tắc "Cố định"** ở màn Thêm/Sửa danh mục: danh mục đánh dấu thì AI không
  bao giờ đề xuất cắt.
- **Thông báo `budgetRebalance`** (2026-09-20) — loại thứ **19** của enum, mục
  **5g** `NOTIFICATION_FEATURE.md`.

**Bốn luật cốt lõi, phá cái nào cũng hỏng im lặng:**

1. **Lớp `ai_edge` KHÔNG tính.** Mọi con số đến từ hàm domain đã có
   (`budgetPaceOf`, `thuNhapCua`, `tyLeTietKiem`, `phanTramSoVoi`, `duBaoCua`,
   `topKhoanChi`, `pickHomeBudget`). **Test quét `lib/` thứ 14** cấm `ai_edge/`
   chứa `'thu'`/`'chi'`/`'transfer'`/`walletId`/`transactionDao`/`.type ==`.
   Lý do: một bản định nghĩa thứ hai của "thu nhập" chính là thứ đã sinh bẫy
   A8 #8 (thu nhập gồm cả tiền đi vay — tháng nào vay tiền, con số vọt lên,
   không exception nào báo).
2. **Hai thứ của schema v24 là CỤC BỘ** — cột `categories.ai_co_dinh` và bảng
   `AiRebalancingFeedbacks`. **Không** vào `SyncEntityType`, **test quét thứ
   15** canh. Payload đồng bộ **không đổi** suốt P2.
3. **Nguồn dữ liệu Tầng 2 đặt ở `budget/data/`, không ở `ai_edge/`** — nó đọc
   bảng giao dịch để tính thu nhập 3 tháng, mà test quét 14 cấm `ai_edge/` chạm
   bảng ấy. Lớp AI chỉ nhận `DuLieuTaiPhanBo` đã dựng xong.
4. **Một kế hoạch, một định nghĩa.** Thẻ trên trang và thông báo cùng gọi
   `TaiPhanBoNguon` + `taiPhanBoCua`; bộ luật thông báo **nhận** kế hoạch chứ
   không tự tính. Hai phép tính là hai ngân sách khác nhau trên cùng màn hình.
   *(Từ 2026-09-28 phép ghép ấy là một hàm `keHoachTaiPhanBoTu`, nơi gọi thứ ba là
   tool ngân sách của Trợ lý AI.)*

**Mấy cái bẫy đắt nhất của P2** (đầy đủ ở mục 4 `AI_EDGE_FEATURE.md`):

- **Câu mẫu không được chứa chữ số ngoài gói số** — nhãn kỳ `T9 2026`, tiêu đề
  khoản chi, hằng "30 ngày" đều bị bộ kiểm số chặn. Ở P2 câu mẫu vẫn hiện bình
  thường nên **không ai thấy**, cho tới khi P3 rơi về nó và bị chặn.
- **Sheet có ba lối ra ba nghĩa**: Áp dụng và Bỏ qua ghi phản hồi, vuốt tắt
  **không ghi gì** — "chưa quyết" không phải "từ chối".
- **Đọc SQLite máy ảo phải chép cả `-wal` và `-shm`**, nếu không mọi hàng mới
  (kể cả bảng v24) vô hình và trông như migration chưa chạy.
- **Thông báo `budgetRebalance` khoá theo TUẦN**, không theo ngân sách: dự phóng
  đổi sau mỗi giao dịch, nên khoá bám vào số nào đó là mỗi lượt quét một thông
  báo mới — mà quét nổ vài lần mỗi ngày.
- ⚠️ **Thêm một giá trị vào `NotificationKind` làm hai `switch` không `default`
  ở `notification_prefs.dart` thành lỗi biên dịch, và làm ca quét "đủ mọi loại"
  của `notification_deeplink_test.dart` đỏ.** Cả hai **đúng thiết kế** — đừng
  thêm `default` để làm chúng im.

**Hai chỗ lệch có từ trước, cố ý chưa vá** (mục 7.1 `AI_EDGE_FEATURE.md`): Trang
chủ nói thu **15.145.000** còn Phân tích **15.135.000** (thẻ Trang chủ cộng thô
theo `type`, Phân tích qua `khoanVaoThongKe`) — khối Nhận xét mỗi trang cố ý
chép đúng số của trang ấy; và "để dành **86%**" trên thẻ cạnh "**85,7%**" trong
khối (làm tròn nguyên vs luật G2). Muốn khớp thì đổi `thuChiThangCua` — **hỏi
người dùng trước**. *(✅ Chỗ lệch đầu **đã vá 2026-09-23** — người dùng chốt số của
Phân tích, bước 1a ở đầu mục 14. Chỗ lệch sau — 86% vs 85,7% — vẫn mở.)*

**Bước tiếp:** ✅ cả hai đã xong trong ngày — **P1 spike** (khối 📏 ở trên) và
**kế hoạch P3** (`docs/superpowers/plans/2026-09-20-ai-edge-p3-cam-slm.md`, 10
task). ⚠️ Câu *"bậc thang E4B ≥ 8 GB → E2B 4–8 GB"* từng đứng ở đây là **ảnh
chụp trước khi đo**: P1 lật nó, và người dùng chốt **E2B cho mọi máy**. Vế
`.litertlm` chỉ arm64 thì vẫn đúng — **máy ảo luôn đi nhánh mẫu câu**.
**A11** của lượt UX (năm handler rỗng của `ai_chat_page`) đóng ở P3, Task 8.



### ⬆️ Nâng Flutter 3.41.5 → 3.47.5 — P0 của AI Edge-SLM (2026-09-19)

Người dùng gỡ lệnh hoãn mảng Edge-SLM ngày 2026-09-19 và chốt **nâng Flutter** để
dùng `flutter_gemma` 1.8.3 (đòi Flutter ≥ 3.44, Dart ≥ 3.12; bản 0.13.6 hợp 3.41
thì thiếu API mới và Gemma 4). Thiết kế đã duyệt:
`docs/superpowers/specs/2026-09-19-ai-edge-slm-design.md`; kế hoạch
`docs/superpowers/plans/2026-09-19-ai-edge-p0-nang-flutter.md` (P0) và
`…-p2-tang-edge-mau-cau.md` (P2); bản đánh giá 18/09 có banner đính chính (gói
không chạy Gemma 3 4B — bậc thang mới là Gemma 4 E4B/E2B).

P0 là **một commit, không mã tính năng**. Kết quả đo sau nâng: Flutter `3.47.5`,
Dart `3.13.4`, SDK git `6a19cca564`; `pubspec.lock` đổi **5** gói gián tiếp
(`intl` 0.20.2→0.20.3, `matcher`, `meta` 1.17→1.19, `test_api`, `vector_math`
2.2→2.4.3 — không gói nào nhảy major, `fl_chart` vẫn 1.2.0, `pubspec.yaml` không
đổi); tool tự thêm khối `analyzer: exclude` vào `analysis_options.yaml` và hai cờ
`android.builtInKotlin=false` / `android.newDsl=false` vào `android/gradle.properties`
(Flutter migrator, giữ nguyên); `android/.kotlin/` mới sinh → vào `.gitignore`; mã
Drift sinh lại **không đổi**; `flutter analyze` **26 issue, 0 error** (+1 so mức
nền: `onReorder` của `ReorderableListView` deprecated từ 3.47, `goal_page.dart:233`
— cố ý chưa sửa); `flutter build apk --debug` xanh sau 727 s, không phải nâng
Gradle/AGP/Kotlin (log có một stack trace Kotlin incremental-cache nhưng build
thành công); máy ảo `FlowMoney_16G` mở Trang chủ, Phân tích, Giao dịch, Ngân sách
(nút Back về Trang chủ), Hoá đơn, Sửa hoá đơn — **0 pixel vàng**, logcat 0
exception.

⚠️ **Một hành vi framework đổi, lượt test đầu đỏ 10 ca ở 3 tệp** —
`bill_edit_page_test` (8), `bill_auto_pay_ui_test` (1), `bill_payment_sheet_test`
(1): Flutter 3.47 thêm assertion *"ListTile background color or ink splashes may
be invisible"* khi `ListTile` nằm trong `Container` có màu mà không có `Material`
riêng ở giữa; nó báo qua `FlutterError.reportError` nên `takeException()` bắt
được, và một ca "No GoRouter found" chỉ là hệ quả dây chuyền. Sửa **tối thiểu**:
bọc cột chứa tile trong `Material(type: MaterialType.transparency)` ở
`bill_edit_page.dart` (Container trắng bo 16, ba `ListTile` ngày) và
`bill_payment_sheet.dart` (`_danhSachVi`). Không đổi gì nhìn thấy được; máy ảo
mở màn Sửa hoá đơn xác nhận. `dart format` bẻ lại vài dòng dài và tách một
`if` một dòng thành hai — phải thêm ngoặc nhọn kẻo analyze lên 27. Lượt test thứ
hai: **2960/2960 pass, 1 skip, 3 phút 2 giây**. Quét thô `lib/` bằng script không
thấy chỗ nào khác cùng khuôn trong cửa sổ 25 dòng; nhưng cửa sổ ấy hụt với
Container bao cả form (chính ca này), nên **mọi màn có `ListTile` trong thẻ màu
đều phải nghiệm thu máy ảo và đọc logcat** khi đụng tới.

Bước tiếp: **P1 spike** khi người dùng cắm máy Snapdragon 8 Gen 3; **P2** (tầng
Edge + mẫu câu) không chờ P1.

### 🎨 Lượt sửa UX/UI theo đánh giá 2026-09-19

Ngày 2026-09-19 người dùng hỏi đánh giá UX/UI. Lượt đánh giá đo trên **máy ảo
411dp với dữ liệu thật** (khoảng 30 ảnh chụp) cộng quét mã, ra **42 việc** trong
bảy nhóm — danh sách đầy đủ kèm bằng chứng ở
`docs/superpowers/plans/2026-09-19-ux-ui-danh-sach-viec.md` (gitignore, chỉ có
trên máy đã dựng). Người dùng chốt **làm theo thứ tự đề nghị**: nút chết trước,
rồi bản địa hoá và số tiền, rồi luồng nhập liệu và menu (hai nhóm sau cần Stitch
trước). Từng hạng mục ghi ở đây khi xong.

**A1 · A2 · A7 — nút chết (xong 2026-09-19).** Ba chỗ vẽ như nút sống mà bấm
không làm gì: hamburger ở tab Cá nhân (`onPressed: () {}`), icon menu ở header
Phân tích (một `Icon` trần, không bọc nút — trông hệt hamburger mở drawer của
Trang chủ), và hai mục "Bảo mật 2 yếu tố (MFA)" / "Đồng bộ dữ liệu Cloud" ở Cài
đặt với công tắc luôn bật và dấu tick luôn xanh — hứa hai tính năng không tồn
tại. Cả ba **gỡ**; cùng trang Cài đặt gỡ luôn nút "hỗ trợ" `support_agent` cũng
rỗng. **Test quét `lib/` thứ MƯỜI** — `test/core/ui/khong_co_nut_chet_test.dart`
— cấm mọi handler rỗng (`onPressed/onTap/onChanged…: () {}`, kể cả `(val) {}` và
`async {}` trải nhiều dòng; bỏ dòng chú thích vì hai tệp mục tiêu nhắc tới khuôn
ấy trong lời giải thích). Chỗ còn giữ phải **liệt kê tay kèm số chỗ và lý do**,
và mỗi mục là một quyết định **chờ chốt** chứ không phải ngoại lệ vĩnh viễn:
`ai_chat_page` 5 (D9), `login_page` 2 (Google/Apple, chưa có OAuth),
`forgot_password_page` 1 ("Liên hệ hỗ trợ"), `add_transaction_page` 1 (menu ⋮),
`profile_page` 1 (công tắc Giao diện, A3). ⚠️ Test quét lộ thêm **một nút chết
không có trong danh sách 42 việc**: "Gửi lại mã OTP" ở màn OTP quên mật khẩu là
`onPressed: () { // Resend OTP logic }` — người lỡ mất mã không có lối nào ngoài
quay lại nhập email. Nay gọi lại chính `forgotPassword(email)`, xoá sáu ô, và
hiện "Đã gửi lại mã tới …" (3 ca ở `otp_gui_lai_ma_test.dart`). Hai widget test
canh icon menu ở Cá nhân và Phân tích không quay lại. **Schema không đổi, payload
không đổi.**

**A4 · A9 — drawer Trang chủ (xong 2026-09-19).** Drawer tách thành widget riêng
`home/presentation/widgets/drawer_trang_chu.dart` nhận dữ liệu và callback,
không đọc bloc, để test dựng được một mình; `HomePage._buildDrawer` chỉ còn đọc
tên/email và nối callback. Ba lỗi máy ảo đo được, cả ba ở đây: (1) mục "Xuất
báo cáo" trỏ `/reports` — **route không tồn tại** — rồi che bằng SnackBar "đang
phát triển" dù trang ấy có từ 2026-09-09 ở `/export-report`; nay danh sách mục
là hằng công khai `kMucDrawer` và có ca test **đối chiếu từng đường với router
thật** (`router.configuration.findMatch(...).isError`), cùng họ với test quét
`bank-link`: route và lời gọi là hai chuỗi rời nhau nên `flutter analyze` im
lặng. (2) Avatar là **vòng đen trống**: chữ cái đầu tô `AppColors.primary` trên
nền `AppColors.primaryContainer` mà hai hằng ấy cùng là `#1A1A19` — nay
`onPrimaryContainer`, có ca test đòi màu chữ **khác** màu nền. (3) Thiếu "Đăng
xuất" ở đáy dù màn Stitch *"Home with Side Menu Drawer"* có — nay có, đi qua
**`xacNhanDangXuat`** (`auth/presentation/widgets/xac_nhan_dang_xuat.dart`), hộp thoại
xác nhận tách từ tab Cá nhân để hai chỗ dùng chung một định nghĩa. 5 ca ở
`drawer_trang_chu_test.dart`. **Schema không đổi, payload không đổi.**

**A8 (xong 2026-09-19).** Xoá `shared/widgets/bottom_nav_bar.dart` — bản thanh
điều hướng song song **0 chỗ gọi**, mang nhãn "Thống kê"/"Hồ sơ" khác bản đang
chạy trong `main_shell.dart` ("Phân tích"/"Cá nhân").

**B1 — bản địa hoá Flutter (xong 2026-09-19).** Máy ảo đo được hộp chọn ngày ở
màn Thêm giao dịch hiện *"Select date · Sat, Sep 19 · Cancel / OK"*, tuần bắt
đầu Chủ nhật, giữa giao diện tiếng Việt: `MaterialApp` không khai
`localizationsDelegates`/`locale` nên mọi chữ **do Flutter vẽ** (date/time
picker, nút hộp thoại, tooltip của back/menu) rơi về `en_US`. Nay có
`core/constants/app_localization.dart` — ba hằng `kNgonNguApp` (`vi`, **ghim**
chứ không theo máy vì app chỉ có một ngôn ngữ), `kSupportedLocales`,
`kLocalizationsDelegates` — và `main.dart` nối đủ cả ba (test đọc `main.dart`
canh: thiếu một là "Select date" trở lại, im lặng). Kéo theo
`flutter_localizations` (SDK) và **`intl` lên `^0.20.2`** vì gói ấy ghim
`intl 0.20.2`; 0 chỗ trong `lib/` dựng `NumberFormat`/`DateFormat` ngoài
`CurrencyFormatter` và các `DateFormat` đã có nên bộ test không đổi kết quả.
⚠️ Chuỗi tiếng Việt của Flutter viết **"Huỷ"** (dấu hỏi trên *y*), trùng cách
app đang viết ở hộp thoại đăng xuất — ca test đầu đoán "Hủy" và đỏ vì thế.
3 ca ở `app_localization_test.dart`. **Schema không đổi, payload không đổi.**

**B2 — ba thẻ Thu nhập / Chi tiêu / Thu net ở Trang chủ (xong 2026-09-19).**
Máy ảo 411dp với dữ liệu thật hiện *"14.635.0…"*, *"1.045.00…"*, *"+13.590…"*:
`TextOverflow.ellipsis` cắt con số chính của trang ngay từ 8 chữ số, và không
test nào bắt được vì `find.text` so `data` chứ không so thứ vẽ ra (bẫy 4.4).
Ba thẻ tách thành `home/presentation/widgets/the_so_lieu_thang.dart`; con số
nằm trong `FittedBox(scaleDown)` bọc bởi `SizedBox(width: infinity)` — co chữ
cho vừa ô thay vì cắt; ca test đo **`RenderParagraph.didExceedMaxLines`**, tức
thứ thật sự bị cắt, và bản giữ `ellipsis` đã làm nó đỏ đúng chỗ. Cùng lượt con
số đi qua `CurrencyFormatter.format`/`formatCoDau` ("14.635.000 đ", số 0 không
mang dấu) thay vì nối `'đ'` tay.

⚠️ **Lỗi thứ năm, tìm được khi soát lại sau báo cáo của người dùng:** nút bút
chì trên avatar tab Cá nhân là `Container` + `Icon` **trần** — không `InkWell`,
không `GestureDetector`, **không handler nào cả**. Nó vẽ như nút mà chưa bao
giờ bấm được, và trang Cài đặt cũ thì đúng nút ấy có nối vào
`/settings/edit-profile`. ⚠️ **Test quét `khong_co_nut_chet_test.dart` KHÔNG
bắt được kiểu này**: lưới của nó tìm *handler rỗng* (`onPressed: () {}`), còn
đây là nút **không có handler** — hai hình dạng khác nhau, và hình dạng thứ hai
khó thấy hơn vì mã trông hoàn toàn bình thường.

⚠️ **Lỗi thứ sáu, lộ ra ngay khi nút bút chì ấy mở được trang Thông tin cá
nhân:** avatar ở trang đó là một **vòng đen trống**. `AppColors.primaryContainer`
**chính là** `AppColors.primary` (cùng `#1A1A19`, `app_colors.dart:50`), nên
viết chữ `primary` lên nền `primaryContainer` là chữ đen trên nền đen. A9 đã
sửa đúng lỗi này ở **drawer** sáng cùng ngày nhưng **bỏ sót hai chỗ khác**:
`edit_profile_page.dart` và `settings_page.dart`. Nay có
`profile/avatar_chu_khac_mau_nen_test.dart` quét `lib/` bằng **cửa sổ 20 dòng**
sau mỗi khai báo nền `primaryContainer` — nó bắt đúng hai chỗ ấy và không dương
tính giả. **Bài học: sửa một lỗi màu thì grep cả cặp hằng, đừng sửa mỗi chỗ vừa
nhìn thấy** — và một ca quét rẻ hơn hẳn việc nhớ. *(Câu "Trang chủ từng là chỗ duy nhất viết
không cách" ghi ở đây lúc đầu là **sai** — B3 cùng ngày đếm được 20 chỗ ở 7
tệp, xem đoạn B3/B4 dưới.)* Có ca thử với **13 chữ số** (trần G45/G46) để bố cục
được thử với giá trị lớn nhất. 3 ca ở `the_so_lieu_thang_test.dart`. **Schema
không đổi, payload không đổi.**

**B3 · B4 — một quy ước cho ký hiệu `đ` (xong 2026-09-19).** Máy ảo cho thấy
**hai** quy ước sống chung: Trang chủ, Sổ giao dịch, Thêm giao dịch và Phân tích
viết *"13.590.000đ"* (gọi `formatSoThoi()` rồi nối `'đ'` tay), còn Ví, Ngân
sách, Mục tiêu, Hoá đơn và tệp xuất viết *"13.590.000 đ"* (`format()`). Test
quét cũ chỉ cấm dựng `NumberFormat`, nên lối "số thô + `đ` tay" đi vòng được.
Nay **test quét `lib/` thứ MƯỜI MỘT** — `core/utils/ky_hieu_tien_mot_noi_test.dart`
— cấm `đ` đứng ngay sau chữ số, sau `}` nội suy, hoặc sau nội suy trần `$ten`
(Dart chỉ nhận ASCII trong định danh nên `'$moneyđ'` là `$money` rồi `đ` — và
`transaction_row_content.dart` viết đúng thế, lọt mọi `grep` `}đ`). Bản đầu đỏ ở
**20 chỗ / 7 tệp**: `analytics_page` (`_dong`), `home_page`, `transaction_page`
(4), `transaction_row_content` (2), `add_transaction_page` (7), `bill_add_page`
(2, kể cả `placeholder: '0đ'`), `goal_add_page` (3, hai `hint` mẫu và câu tóm tắt
trích). Tất cả về `CurrencyFormatter.format` / `formatIncome` / `formatExpense`
/ `formatCoDau`; nhánh chuỗi có dấu chấm ở bàn phím tự vẽ nối bằng hằng
`CurrencyFormatter.kyHieu`. Hai chuỗi cố định của màn mockup (`ai_chat_page`
"3.200.000đ", `bill_delete_page` "260.000đ") nằm ở danh sách chờ chốt của test,
kèm số chỗ. **25 khẳng định** ở 6 tệp test đổi theo ("…000đ" → "…000 đ"); một
ca đo mép phải của Phân tích phải đổi finder sang `.last` vì thẻ "Tổng thu" và
dòng ví nay đọc **cùng một chuỗi** — trước đó chúng khác nhau chỉ vì thẻ tổng
nối tay. ⚠️ **Chọn quy ước có cách ("13.590.000 đ")** vì đó là thứ `format()`
đã in ở 2/3 app và trong PDF; màn Stitch Home vẽ *không* cách ("-55.000đ") —
nay mọi chỗ đi qua một hàm nên đổi ý là **sửa một dòng** ở `format()`, đó chính
là lý do gom về một chỗ. **Schema không đổi, payload không đổi.**

> ⚠️ Lộ ra ngoài phạm vi khi làm B3 — ✅ **đã sửa 2026-09-19**, xem khối
> **"A12"** bên dưới. (Ảnh chụp lúc phát hiện: bàn phím tự vẽ của màn Thêm giao
> dịch có phím `.` sinh dấu thập phân, màn hiện *"12.5 đ"*, nhưng
> `_saveTransaction` lưu bằng
> `double.tryParse(_amountString.replaceAll('.', ''))` — tức **12.5 thành 125**,
> im lặng.)

**C1–C5 — màn Thêm giao dịch theo Stitch (xong 2026-09-19).** Máy ảo 411dp:
màn đầu chỉ thấy hai hàng phím 7-8-9 / 4-5-6, phải cuộn mới tới 1-2-3, 0, 000,
✓, và cuộn tới thì con số đang gõ trôi khỏi màn. Lượt đối chiếu Stitch lộ ra
**hai chỗ bản Flutter đi lệch thiết kế** chứ không phải thiếu thiết kế: màn gốc
`20700200…` vẽ thanh **"Chi tiêu · Thu nhập · Chuyển khoản"** (bản chạy chỉ có
"Giao dịch / Chuyển khoản" từ 2026-09-05), và màn "Chọn danh mục" `acab2a45…`
vẽ **hàng lá trần** (bản chạy có chevron ">" và icon tag xanh chung). Chỉ bố cục
bàn phím là chưa có, nên đưa lên Stitch trước: `edit_screens` trả về **màn
mới** `acf6f17e65b84132ae6b18bba16a606a` *"Thêm giao dịch - Bàn phím neo đáy"*
(tạo màn mới thay vì sửa tại chỗ; ảnh trả về đúng yêu cầu — thanh chọn, số tiền
cố định, thẻ form cuộn ở giữa, 16 phím neo đáy, ✓ là nút lưu, không còn nút
"Lưu giao dịch"). Bản Flutter: (1) `body` là `Column` — thanh chọn + số tiền
**cố định**, `Expanded(SingleChildScrollView(thẻ form))`, bàn phím **neo đáy**
với `mainAxisExtent: 50` (không `childAspectRatio`: ở khung test 800dp tỉ lệ
cho phím cao gấp đôi, nuốt hết chỗ thẻ form); (2) phím ✓ gọi `_saveTransaction` (nay `ThemGiaoDichCubit.chuanBiLuu`)
— **từng là phím chết**, `themPhimSoTien` trả nguyên chuỗi với `'done'`; nút
"Lưu giao dịch" bỏ; (3) `_selectedSegment` (0/1) thành **`_huong`** (nay `ThemGiaoDichState.huong`)
`'chi'|'thu'|'transfer'`, key `transaction-type-<huong>`, màu đoạn theo Stitch
(đỏ/xanh/đen). ⚠️ **Luật 2026-09-05 giữ nguyên**: `type` vẫn suy từ danh mục;
đoạn Chi/Thu chỉ là **lối vào** — đặt tab bảng danh mục mở, bỏ danh mục đang
chọn nếu thuộc chiều kia, và **nhảy theo** khi chọn danh mục; với vay/nợ đoạn
chính là công tắc "Chiều tiền" (hai chỗ luôn cùng giá trị). Phép kiểm "quyết
định có chủ ý" đã làm: lý lẽ 2026-09-05 là *sự thật nằm ở danh mục* — thanh
mới không đụng vào đó. (4) `AddTransactionPage.huongBanDau` + route `/add`
nhận `extra` là `String` → ba nút tắt Trang chủ đặt sẵn `'thu'|'chi'|'transfer'`
(trước đó cả ba đều `push('/add')` trần). (5) `_buildChildTile` của bảng chọn
bỏ chevron và icon. Test: tệp mới `add_transaction_bo_cuc_test.dart` (7 ca, đo
ở **411×914**: mọi phím và con số nằm trong màn, ✓ lưu thật, ba đoạn, đoạn
nhảy theo danh mục, `huongBanDau`, hàng lá trần); 4 tệp cũ đổi theo — `luu()`
tap `Icons.check`, key `transaction-type-transfer`, và **`ensureVisible`
trước khi chạm "Danh mục"** vì thẻ form nay nằm trong vùng cuộn hẹp ở khung
test 600dp. **Schema không đổi, payload không đổi.**

**E5 · E7 · E8 — ba việc nhỏ (xong 2026-09-19).** (E5) Thẻ tổng của tab Ngân
sách tô thanh **xanh** ở mức đã dùng 90% trong khi thẻ danh mục ngay dưới tô
**đỏ** cùng con số: thẻ tổng chỉ biết hai màu vượt / chưa vượt, thẻ danh mục đi
qua `budgetHealthOf`. Nay thang bốn màu tách thành **`budgetHealthOfRatio`**
(`budget_visuals.dart`) cho một tỉ lệ bất kỳ, `budgetHealthOf` gọi lại nó, và
thẻ tổng dùng **tỉ lệ thô** `totalSpent / totalAmount` chứ không `percentSpent`
(đã cắt trần 1.0). 3 ca ở `budget_overview_card_test.dart`. (E7) Trang Danh
mục in "Danh mục" ở thanh trên rồi "Quản lý danh mục" ngay dưới — màn Stitch
`583f8232…` chỉ có tiêu đề ở thanh; bỏ dòng lặp. ⚠️ FAB "+" **vẫn** đè lên nút
⋯ của hàng cuối khi danh sách vừa chớm dài hơn khung — Stitch cũng đặt FAB
nổi, và `padding` đáy 96 chỉ có tác dụng khi cuộn tới cuối; **để nguyên**, ghi
lại là giới hạn của khuôn FAB nổi. (E8) **Lỗi thật, cùng họ G41 → G47, mở và
đóng cùng ngày**: 2/3 thẻ hoá đơn hiện "Danh mục đã xoá" vì `BillPage`,
`BillDetailPage` và `BudgetLocalDataSourceImpl.getAllCategories` (nuôi
`lookupFor` của ngân sách) dựng bảng tra tên từ `categoryDao.getAll` — hàm lọc
`idaccount = accountId` và `deletedAt IS NULL`, nên hàng mặc định toàn cục
(`idaccount = 0`) và hàng đã xoá mềm đều mất tên. Cả ba về
**`getBangTraTen`**, định nghĩa duy nhất từ G41. Test mới
`bill_page_ten_danh_muc_mac_dinh_test.dart` (2 ca, CSDL trong bộ nhớ: một danh
mục `idaccount = 0` + `isDefault`, một danh mục xoá mềm; thẻ phải hiện tên cả
hai, và `getAllCategories` phải trả cả hai). ⚠️ Ca đầu viết với tên "Hóa đơn"
**xanh oan** vì `textContaining` bắt trúng **tiêu đề trang** — đổi tên mẫu sang
"Nhà cửa" và đòi cả thẻ "Tiền điện" dựng được (họ G43). **Schema không đổi,
payload không đổi.**

**G1 — tooltip cho nút chỉ có icon (xong 2026-09-19).** Đếm được **45**
`IconButton` không có `tooltip` (28 nút Quay lại, 7 mắt ẩn mật khẩu, 2 Đóng,
⋮, lịch tháng trước/sau, Sửa, Xoá, Gửi, Ghi âm, Cài đặt…) — không nhãn nào cho
TalkBack/VoiceOver và không nhãn nào hiện khi nhấn giữ. `tooltip` của
`IconButton` cho cả hai thứ cùng lúc, nên đây là phần rẻ nhất của G. **Test
quét `lib/` thứ MƯỜI HAI** — `test/core/ui/icon_button_co_tooltip_test.dart` —
đòi `tooltip:` trong 8 dòng sau mỗi `IconButton(`; chèn bằng script Perl theo
tên icon. ⚠️ Bản chèn đầu **hỏng mã hoá** ("Quay láº¡i"): script Perl đọc
nguồn không `use utf8` rồi ghi qua lớp `:encoding(UTF-8)` → mã hoá hai lần;
sửa bằng `decode(encode(latin1))` trên đúng các dòng vừa chèn. Nút dựng qua
widget khác (`NotificationBell`, `GestureDetector` của thanh dưới) **không**
nằm trong phép quét — G2 (cỡ chữ lớn) cũng chưa làm. **Schema không đổi,
payload không đổi.**

**E3 — Back không thoát app ngay (xong 2026-09-19).** Máy ảo: Back ở tab Trang
chủ đưa thẳng ra launcher, không cảnh báo — app không có `PopScope` nào (trong
lượt đánh giá tôi cũng mất app hai lần vì thế). Nay `MainShell` bọc thân bằng
**`ThoatHaiLan`** (`shared/widgets/thoat_hai_lan.dart`): Back ở tab khác thì
**về Trang chủ**; ở Trang chủ thì toast *"Nhấn lần nữa để thoát"*, nhấn lại
trong **2 giây** mới `SystemNavigator.pop()` *(⚠️ đổi 2026-10-21, **G100**: lần
nhấn thứ hai nay đưa cả task **xuống nền** qua kênh `flowmoney/xuong_nen` →
`moveTaskToBack(true)`, chỉ rơi về `SystemNavigator.pop()` khi kênh không làm
được — đóng activity là huỷ Flutter engine trong khi tiến trình còn sống, và
bản mô hình Gemma của isolate cũ nằm lại; `CLIENT_APP_KNOWN_GAPS.md`)*. Luật là lớp thuần
`LuatThoatHaiLan` (test bằng đồng hồ giả; về tab đầu **không mồi** cho lần
thoát kế); widget test giả kênh `SystemChannels.platform` để bắt lời gọi thoát.
Chỉ can thiệp khi route của shell ở trên cùng — trang đẩy lên root navigator
(Thêm giao dịch, Sổ giao dịch…) Back vẫn pop như thường. Câu báo đi qua
**`ThongBaoNhanh`** (`core/ui/thong_bao_nhanh.dart`, đăng ký ở
`injection_container`): kênh chữ tự do một dòng, và `AppToast` nhận nó làm
**nguồn thứ tư** (`thongBaoNhanh`, mặc định rỗng nên ba tệp test cũ không đổi;
bậc thấp nhất, nguồn riêng). Lý do không dùng `SnackBar`: nếp đã chốt là
thông báo tạm thời phải là **viên nhỏ** chứ không phải dải kín ngang màn — app
đã có đúng viên ấy, chỉ thiếu lối đẩy chữ tự do vào; kênh này cũng là nền cho
E4 (thay 176 `SnackBar`) về sau. 7 ca ở `thoat_hai_lan_test.dart` (1 ca đọc
`main_shell.dart` canh việc bọc), 1 ca ở `app_toast_thong_bao_nhanh_test.dart`.
**Schema không đổi, payload không đổi.**

> ⚠️ **Nghiệm thu máy ảo lật một lỗi mà 8 ca trên đều mù** (cùng ngày): Back
> ở tab **Phân tích thoát app ra launcher** thay vì về Trang chủ. Cơ chế, đọc từ
> `navigator.dart`/`app.dart`: máy ảo Android 16, app `targetSdk 36` nên
> **predictive back bật mặc định**; khi bật, Android chỉ giao Back cho Flutter
> nếu lời gọi `SystemNavigator.setFrameworkHandlesBack` **cuối cùng** là
> `true`. `Navigator` gốc phát đúng (`navigatorCanPop || routeBlocksPop`, có
> tính `PopScope`), nhưng **navigator của nhánh** `StatefulShellRoute` mới dựng
> phát `canHandlePop: false`, và listener của navigator gốc chỉ hỏi `canPop()`
> — không hỏi `PopScope` — nên **cho qua nguyên vẹn** → `WidgetsApp` gọi
> `setFrameworkHandlesBack(false)` → logcat `setTopOnBackInvokedCallback: null`
> đúng lúc chuyển tab → lần Back kế Android tự đóng activity. Test bằng
> `MaterialApp` trần không thấy vì nó đi đường `Navigator.maybePop`.
> **Sửa:** `android:enableOnBackInvokedCallback="false"` trong
> `AndroidManifest.xml` — Back đi đường `KEYCODE_BACK → popRoute →
> GoRouterDelegate.popRoute → root.maybePop → PopScope`, đúng đường mà test
> mới `shared/widgets/main_shell_back_test.dart` (6 ca) canh: dựng **`MainShell`
> trong một `GoRouter` thật** với `StatefulShellRoute` hai nhánh và một trang
> đẩy lên root, giả `SystemChannels.platform` để bắt `SystemNavigator.pop`;
> một ca đọc thẳng manifest (vùng mù 7.11). Bản tái hiện đầu (ghi lời gọi
> `setFrameworkHandlesBack`, phải đặt app `resumed` vì `WidgetsApp` bỏ
> notification khi chưa gắn) đỏ đúng chỗ máy ảo đỏ, rồi thay bằng ca manifest
> khi chốt lối sửa. Đây là ví dụ **thứ hai** của *loại lỗi thứ hai* mà
> `flutter test` không bắt được.

**F1 · F2 · F3 — nhận diện app (xong 2026-09-19).** Máy ảo: nhãn dưới icon và
trong khay thông báo là *"flowmoney"* chữ thường, icon là logo Flutter mặc
định, splash là nền trắng với logo Flutter — thứ đầu tiên người chấm nhìn thấy,
và không lệnh nào của Flutter nói gì về nó. Nay: nhãn **"FlowMoney"** ở
`AndroidManifest.xml` và `Info.plist` (cả `CFBundleName`); icon là **ô đen
#1A1A19 bo góc với glyph ví trắng** — dáng `Icons.account_balance_wallet` mà màn
Đăng nhập dùng làm nhãn hiệu — sinh bằng `flutter_launcher_icons` (kèm adaptive
icon `mipmap-anydpi-v26`, iOS bỏ alpha); splash **nền ấm #EDEDE9 với ô icon ở
giữa** sinh bằng `flutter_native_splash` (Android ≤ 11, Android 12+, iOS
storyboard, và cả `web/index.html`). Ảnh nguồn ở `assets/icon/` (**không** đưa
vào `flutter.assets`, chỉ để sinh lại) do **`test/tool/tao_icon_app_test.dart`**
vẽ ra — một widget test `skip: true`, chạy tay với `--run-skipped` — vì máy
không có Python/ImageMagick còn `flutter test` thì có Skia. ⚠️ **Glyph phải vẽ
bằng `CustomPainter`**: `flutter test` không nạp font MaterialIcons (và chữ là
font Ahem), nên bản đầu dùng `Icon(Icons.account_balance_wallet)` sinh ra một
**ô vuông rỗng**, chỉ lộ khi mở ảnh ra xem. `test/core/nhan_dien_app_test.dart`
(4 ca) đọc thẳng tệp Android: nhãn, MD5 của `ic_launcher.png` khác bản
`flutter create`, có `mipmap-anydpi-v26`, `launch_background.xml` trỏ
`@drawable/splash`, ba ảnh nguồn tồn tại. Hai gói vào `dev_dependencies`.
**Schema không đổi, payload không đổi.**

**A12 — số tiền có phần lẻ bị nhân mười (xong 2026-09-19).** Lỗi lộ ra khi làm
B3, sửa ở lượt sau. `_amountString` là chuỗi **thô** đang gõ — phép ngăn nghìn
chỉ áp ở `_getFormattedAmount` — nhưng `_saveTransaction` đọc nó bằng
`double.tryParse(_amountString.replaceAll('.', ''))`, tức **coi dấu chấm là dấu
ngăn nghìn** theo thói quen Việt Nam. Một chuỗi có dấu thập phân mất dấu chấm
rồi đọc tiếp: `12.5` lưu xuống thành **125**, không exception, không log. (Từ 2026-10-11 chuỗi ấy là `chuoiSoTien` của `ThemGiaoDichState`, còn `_saveTransaction` là `ThemGiaoDichCubit.chuanBiLuu`.)

⚠️ **Lỗi này có HAI cửa, và quyết định "bỏ phím `.`" chỉ đóng một.** Cửa thứ
hai là **chế độ sửa**: `initState` điền `_amountString` bằng
`editing.amount.toString()` khi số tiền không tròn đồng, nên chuỗi có dấu chấm
vào được **dù bàn phím đã hết phím `.`** — và số lẻ có thật, `transaction."Amount"`
là `numeric(15,2)` còn `dieu_chinh_so_du_service` sinh khoản bù với ngưỡng nửa
đồng. Cửa ấy **nặng hơn** vì nó nhân mười một khoản **đã có trong sổ**: người
dùng mở một giao dịch cũ ra xem rồi bấm lưu là số tiền tự đổi. Nên chốt nằm ở
**`_saveTransaction`** (nay `ThemGiaoDichCubit.chuanBiLuu`; `double.tryParse(_amountString)`, thôi strip), còn bỏ
phím là lớp thứ hai.

Ba chỗ đổi: (1) `themPhimSoTien` giữ nhánh **vô hiệu** cho `'.'` cùng họ với
`'done'`/`'+'`/`'-'` — phím có quay lại lưới cũng không phá được; (2) lưới 4×4
thay `'.'` bằng **`'00'`** chứ không để trống, vì thiếu một ô thì hàng cuối còn
ba ô và cả bàn phím lệch cột — nhánh cụm số 0 nay nhận cả `'00'` lẫn `'000'` và
**kẹp theo `conCho`**, thiếu phép kẹp thì `'00'` đẩy chữ số thứ 14 qua trần và
giao dịch kẹt hàng đợi đẩy vĩnh viễn (cùng vòng lặp G31/G14/G46); (3)
`_getFormattedAmount` thôi in chuỗi thô cho số lẻ mà đi qua
**`CurrencyFormatter.formatCoLe`** — nửa *hiển thị* của cùng một lỗi, vì "12.5 đ"
đọc theo quy ước Việt Nam là một con số khác hẳn, ngay cạnh nút lưu.

Người dùng chốt **bỏ phím** (2026-09-19) thay vì đọc đúng thập phân: app làm
tròn về đồng chẵn ở mọi chỗ hiển thị (`CurrencyFormatter.format`), nên phím ấy
không có việc gì để làm. Lệch màn Stitch đúng một phím — cả hai màn Thêm giao
dịch đều vẽ `.`. Bốn ca ở tệp mới
`test/features/transaction/presentation/so_tien_thap_phan_test.dart` (⚠️ phải
dựng trong `GoRouter` **thật** vì lưu xong trang gọi `context.pop()`) cộng bốn
ca `'00'` ở `ban_phim_so_tien_test.dart`. **Schema không đổi, payload không
đổi.**

### 🧭 Nhóm D — cấu trúc menu theo lối B (xong 2026-09-19)

Spec: `docs/superpowers/specs/2026-09-19-nhom-d-cau-truc-menu-design.md`. Kế
hoạch thi công: `docs/superpowers/plans/2026-09-19-nhom-d-cau-truc-menu.md`.

App có **hai hệ điều hướng chồng nhau** — drawer mở từ Trang chủ và thanh tab ở
đáy — với bốn trên chín mục drawer lặp lại đúng thứ thanh tab đã có, và tab Cá
nhân chứa thêm một nhóm module lặp drawer lần nữa. Người dùng chốt **lối B**
(giữ drawer làm menu) vì màn drawer đã có sẵn trên Stitch. Nguyên tắc:
**thanh dưới = việc hằng ngày, drawer = mọi thứ còn lại, không đích nào xuất
hiện ở cả hai chỗ.**

Kết quả: thanh dưới thành **Trang chủ · Phân tích · [+] · Giao dịch · Cá nhân**;
`/budget` rời shell về drawer; drawer còn **bảy** mục; tab Cá nhân gộp trang
Cài đặt; Trang chủ bỏ slogan, nút hero và "Xem báo cáo" (còn **bốn** lối vào
màn Thêm giao dịch thay vì năm). **D4, D8, D9 tự tan** theo — không còn hai tên
cho một đích, không còn glyph heo đất mang hai nghĩa, và "Trợ lý AI chỉ vào từ
drawer" đúng là thiết kế mong muốn khi drawer *là* menu.

⚠️ **Hai quả mìn tìm được trong lúc THIẾT KẾ, cả hai `flutter test` mù:**

1. `/transactions` thành nhánh shell làm hai lời gọi `push` sẵn có ở
   `wallet_list_page` — một trang **ngoài** shell — chết màn đỏ
   (`!keyReservation.contains(key)`). Chốt: một route duy nhất, bốn chỗ gọi đổi
   động từ. Đánh đổi đã chấp nhận: Back từ sổ đã lọc theo ví về **Trang chủ**
   chứ không về màn Ví (luật E3).
2. Hằng **`nhanhThanhTab`** giữ đồng bộ **tay** với router và đang liệt kê
   `/budget`. Quên đổi thì thông báo *khoản chi lớn* (deeplink `/transactions`)
   **chết màn đỏ**, còn thông báo ngân sách `go` tới một route ngoài shell làm
   **thanh tab biến mất**. Sửa một dòng là cả hai tự đúng.

⚠️ **Và nghiệm thu máy ảo bắt được BA lỗi hồi quy nữa, cả ba do chính lượt này
sinh ra, cả ba đi lọt qua toàn bộ bộ test:**

1. **Hai nút `+` chồng nhau** ở trang Sổ giao dịch — trang có FAB riêng, mà
   shell cũng có FAB tròn ở giữa; trước đây trang nằm ngoài shell nên không
   đụng. Gỡ FAB của trang an toàn vì danh sách là **stream**.
2. **Trang Ngân sách thành ngõ cụt.** `automaticallyImplyLeading: false` **đúng**
   hồi nó là một tab (tab không có gì để pop) và sai ngay khi nó thành route
   chồng. Tệ hơn: `_EmptyScaffold` và `_ErrorScaffold` **không có `AppBar` nào
   cả** — tài khoản chưa có ngân sách nào rơi vào một màn trắng không lối ra, và
   đó đúng là màn người dùng mới gặp trước tiên.
3. **"Vùng nguy hiểm" rơi vào giữa** trang Cá nhân vì `NoiDungCaiDat` gói sẵn
   nó — nút xoá tài khoản nằm ngay trên một dòng cài đặt vô hại. Nay widget ấy
   có khe `giua` để mỗi trang tự xếp thứ tự.

**Bài học chung của cả ba:** một cờ hay một widget có thể **đúng ở vai này và
sai ở vai kia**, và đổi vai của một route là đổi ngữ cảnh của mọi thứ nó mang
theo. `flutter test` không dựng cây route thật nên ở đó cả ba đều vô hại.

⚠️ **Lỗi thứ tư, và người dùng là người tìm ra — trang Quản lý danh mục mất
hẳn lối vào.** Bỏ nhóm "QUẢN LÝ TÀI KHOẢN" khỏi tab Cá nhân đưa ba trong bốn
mục về drawer, nhưng **"Danh mục tùy chỉnh" thì chưa bao giờ có ở drawer**: nó
sống ở tab Cá nhân nên drawer cũ không cần, và danh sách sáu mục của spec —
dựng bằng cách lấy drawer cũ trừ ba mục trùng thanh dưới — **thừa hưởng đúng
chỗ thiếu ấy**. Lối vào duy nhất còn lại là một nút chôn trong bảng chọn danh
mục của màn Thêm giao dịch, tức phải mở màn thêm giao dịch mới quản lý được
danh mục. Drawer nay **bảy** mục. **Bài học: chuyển một nhóm menu đi thì phải
soát TỪNG MỤC xem đích đến đã có cửa nào chưa**, đừng suy từ việc danh sách
nhận "đã có sẵn phần lớn"; và `flutter analyze` im lặng vì route vẫn tồn tại,
chỉ là không ai trỏ tới. Ca test `MỌI trang tính năng đều vào được từ menu` nay
canh bằng **luật** (`kMucDrawer ∪ nhanhThanhTab`) chứ không bằng danh sách chép
tay.

⚠️ **Phép canh chia ba lớp** sau khi bản đầu thất bại: dựng router thật kéo theo
cả `GetIt` (`AppDatabase`, `WalletCubit`, `AnalyticsCubit`…), và một ca test
phải dựng nửa cái app là ca giòn. Theo khuôn `main_shell_back_test.dart`:
**cấu hình** (`nhanhThanhTab` khớp router, đọc thẳng tệp nguồn) + **chỗ gọi**
(quét động từ điều hướng) + **thanh dưới** (`MainShell` thật trong một shell
cùng hình dạng, trang giả). Lớp thứ tư là máy ảo. ⚠️ Bẫy **4.4** lại vấp một
lần nữa: ca đo `size.height` của nhãn đỏ ngay ở **"Trang chủ"** — nhãn đang chạy
tốt trên máy thật — vì font Ahem của bộ test rộng gấp đôi nên **mọi** nhãn ngắt
hai dòng; đổi sang bất đẳng thức ở **tầng thuần**, cùng lối nhãn quý `Q3 2026`.

⚠️ **Nhãn tab là "Giao dịch" (9 ký tự), không phải "Sổ giao dịch" (12):** ô nhãn
rộng **cố định 72dp** và mọi nhãn đang chạy được đều ≤ 9 ký tự. Icon
`list_alt_outlined` chứ không `receipt_long` — `receipt_long` đã là "Hóa đơn &
Dịch vụ" ở drawer, và một glyph hai nghĩa đúng là lỗi D8 vừa gỡ cùng ngày.

Stitch (gửi **trước** khi chạm mã): drawer `250229e651a74a83a85c6e9e7091f321`,
Cá nhân `580ee88c6e81472297b523618137ba6a`, Trang chủ
`93501c8554934d15a773bd456a0160ba`. ⚠️ Lượt gọi màn thứ ba trả về **`timeout`**
và `list_screens` ngay sau đó không thấy màn nào mới — rồi chừng một tiếng sau
**cả ba đều có**. Timeout **không phải thất bại**; gọi lại là lãnh thêm một màn
trùng.

**Schema không đổi (v23), payload không đổi.**

**A11 phím `+` `−` — bàn phím làm phép tính thật (xong 2026-09-19).** Hai phím
ấy có trên **cả hai** màn Stitch và vẽ như phím sống, nhưng `themPhimSoTien`
trả nguyên chuỗi cho cả hai — nút chết, đúng như `done` từng bị trước nhóm C.
⚠️ **Test quét `khong_co_nut_chet_test.dart` KHÔNG thấy chúng**: `onTap` trỏ
tới `_onKeyPress`, một hàm thật; chỉ đọc hàm thuần mới lộ ra. Bài học: **một
nút có thể chết ở tầng dưới nút**, và test quét chỉ bắt được cái chết ở đúng
tầng nó quét. Người dùng chốt làm phép tính thật (Money Lover và MISA đều có).

**Văn phạm cố ý hẹp**: chuỗi giữ nhiều nhất **một** phép toán đang chờ —
`"50000"`, `"50000+"`, `"50000+30000"`. Bấm toán tử khi đã đủ hai vế thì **rút
gọn trước** rồi mới nối toán tử mới (nếp máy tính bỏ túi). Nhờ vậy không cần bộ
phân tích biểu thức và không có thứ tự ưu tiên toán tử để hiểu sai. Bốn hàm
thuần mới ở `domain/ban_phim_so_tien.dart`: `ketQuaBieuThuc`, `coToanTu`,
`coPhepToanDangCho`, `nhanBieuThuc`.

⚠️ **Năm chỗ hỏng im lặng:** (1) **trần số chữ số đếm theo TỪNG VẾ** — đếm cả
chuỗi thì vế trước đã ăn hết suất và vế sau bị chặn sớm hơn thật tới 12 chữ số;
(2) **kết quả cũng phải kẹp trần** — hai vế 13 chữ số cộng lại ra **14**, vượt
`numeric(15,2)`, đúng vòng lặp G31/G14/G46; trần suy thẳng từ
`kSoChuSoToiDaSoTien` chứ không ghi cứng; (3) **hiệu được phép ÂM**, không kẹp
về 0 — `ThemGiaoDichCubit.chuanBiLuu` đã có chốt `amount <= 0` báo ra màn hình, kẹp ở đây
thì lời nhắn ấy chẳng ăn nhập với thứ người dùng vừa gõ (phía âm **không** cần
kẹp: hai vế đều không âm nên hiệu nhỏ nhất đúng bằng âm trần — ghi lại để đừng
ai thêm phép kẹp thứ hai chẳng chặn được gì); (4) `ThemGiaoDichCubit.chuanBiLuu` phải **rút
gọn**, vì `double.tryParse("50000+30000")` trả `null` rồi rơi về 0 và chốt
`amount <= 0` từ chối một con số vừa gõ đúng; (5) **`coToanTu` và
`coPhepToanDangCho` không thay nhau được** — với `"50000+"` thì cái đầu đúng,
cái sau sai: một cái quyết định dòng số hiện dạng biểu thức hay dạng số tiền,
cái kia quyết định có hiện dòng kết quả không.

⚠️ **Lưới Stitch không có phím `=`**, nên ✓ vừa rút gọn vừa lưu trong một nhịp.
Để người dùng không bấm lưu một con số chưa từng nhìn thấy, dòng dưới con số
đổi từ nhãn `VNĐ - VIỆT NAM ĐỒNG` sang **`= 80.000 đ`** khi có phép toán đủ hai
vế — đây là chỗ duy nhất tổng hiện ra được trước khi ghi. Dòng số chính hiện
**biểu thức, không kèm ký hiệu tiền** (một biểu thức chưa phải một số tiền), và
phép trừ hiện bằng **dấu trừ thật `−` (U+2212)** ở cả lưới lẫn dòng số — gạch
nối ASCII đứng ngay trước một con số đọc như dấu âm. Giá trị nội bộ vẫn là
`'-'`. Nghiệm thu máy ảo: `50.000 +` giữ nhãn tiền tệ, `50.000 + 30.000` cho
`= 80.000 đ`, bấm `−` rút gọn thành `80.000 − 5.000` → `= 75.000 đ`.

Một ca cũ ở `ban_phim_so_tien_test.dart` phải sửa: *"phím điều khiển không đổi
gì"* từng liệt kê cả `'+'` và `'-'` — chính nó là bằng chứng hai phím ấy là nút
chết. Nay ca ấy chỉ còn `'done'` và `'.'`. 26 ca mới ở hai tệp mới. **Schema
không đổi, payload không đổi.**

**A3 — gỡ công tắc sáng/tối (xong 2026-09-19).** Mục "Giao diện" ở tab Cá nhân
vẽ một công tắc hai ô trông như đang chọn được, nhưng `onTap` rỗng và
`AppTheme` chỉ có `lightTheme` — không có `darkTheme` nào để chuyển sang. Người
dùng chốt **gỡ** thay vì làm dark mode (việc cỡ L). Mục này rút khỏi danh sách
chờ chốt của `khong_co_nut_chet_test.dart` — test quét ấy **hai chiều**, nên để
lại mục thừa cũng đỏ. ⚠️ Gỡ xong thì `_ProfileItem.trailing` không còn ai dùng
và `flutter analyze` lên **26** issue (`unused_element_parameter`) — mức nền là
**25**, nên tham số ấy gỡ theo; đây đúng nếp "quét API có 0 chỗ gọi trước khi
commit". 2 ca ở `profile_page_menu_test.dart`. **Schema không đổi, payload không
đổi.**

### 🏦 Gỡ phần client của liên kết ngân hàng (2026-09-18)

**Nhóm chốt bỏ tính năng liên kết ngân hàng.** Đây là quyết định sản phẩm, không
phải hoãn: đừng lên kế hoạch lại cho nó, và đừng coi các cột phục vụ nó là điều
kiện tiên quyết của việc khác.

Phần client của nó **chưa bao giờ chạy thật**. `bank_link_page.dart` là một màn
mockup tĩnh: số điện thoại `0912345678` và sáu ô OTP điền sẵn **ghi cứng trong
`initState`**, nút "Xác nhận" không gọi một endpoint nào. Nhưng nó vẫn nối vào
router và vẫn có một thẻ "LIÊN KẾT NGÂN HÀNG" dẫn tới nó ở màn Quản lý ví, nên
người dùng chạm vào là gặp một biểu mẫu giả vờ đăng nhập ngân hàng.

**Đã gỡ:** hai tệp (`bank_link_page.dart` 448 dòng, `bank_header_row.dart` 114
dòng), hai route `/wallets/bank-link` và `/bank-link` cùng import, khối
`_buildBankIntegrationSection` ở màn Quản lý ví, và
`RealtimeEvent.giaoDichNganHang` cùng nhánh `'bank_transaction.incoming'` của
`realtimeEventFromName`. Backend **vẫn phát** sự kiện ấy (SePay webhook →
`bank.worker.js`), nhưng tên không dịch được đã trả `null` từ trước nên client
chỉ bỏ qua nó êm thấm — nay nó rơi vào đúng nhánh ấy như mọi tên lạ.

⚠️ **Ba thứ GIỮ NGUYÊN, cố ý:** enum `WalletType.banking` (server có thể trả về
nó cho tài khoản từng liên kết, và `tuKhoa` phải đọc được), ba cột SQLite
`provider`/`bank_tran_id`/`bank_casso_id`, và phép loại ví `banking` khỏi
`tinhLaiSoDu`. Cả ba bảo vệ **hàng cũ kéo về**, không phải tính năng. **Schema
không đổi** (vẫn v23), **hợp đồng payload đồng bộ không đổi**.

⚠️ **Chú thích "hộp đen" phải viết lại, ở hai tệp.** Lý lẽ cũ của nó dựa vào
việc `bank_transaction.incoming` được phát từ hai chỗ với hai hình dạng — ví dụ
ấy nay không còn. Cam kết thì **giữ nguyên**: một tên sự kiện đi qua EventBus
vẫn không bảo đảm một hình dạng payload. Mất ví dụ không phải mất lý lẽ.

**Test:** tệp mới `lien_ket_ngan_hang_da_bo_test.dart`, ba ca. Ca đáng giá nhất
là ca **quét `lib/`** cấm mọi tham chiếu tới đường `bank-link`: route và lời
`context.push` là **hai chuỗi rời nhau**, gỡ một bên mà quên bên kia thì
`flutter analyze` không nói gì và lỗi chỉ hiện ra khi người dùng chạm đúng nút.
Ca thứ hai đòi trang **còn dựng được**, vì ca thứ nhất chỉ đòi vắng mặt một
chuỗi nên nó cũng xanh khi cả trang chết — cùng bài học **G43**. Bản sai có chủ
ý đã làm ca `bank_transaction.incoming` đỏ đúng chỗ.

Nhóm test `BankHeaderRow` của `no_overflow_test.dart` **mất theo widget** — đó
là chỗ tràn nặng nhất từng đo được trên máy thật (21px), nên tệp ấy nay canh hai
hàng chứ không ba.

⚠️ **Màn Stitch của Quản lý ví vẫn vẽ thẻ liên kết** — bản thi công nay lệch
Stitch đúng một thẻ, và đó là lệch **có chủ ý**.

**Nghiệm thu máy ảo 411dp:** màn Quản lý ví dựng sạch, danh sách ví kết thúc ở
nút "Thêm ví mới", không còn thẻ liên kết, không sọc tràn.

**Mức nền:** `flutter test` **2853/2853**, `flutter analyze` **25 issue / 0
error**.

### 🔢 Trần số chữ số thiếu ở bốn mảng còn lại — G46 (2026-09-18)

Lượt soát nối tiếp G45, lần này quét **cả app**. Kết quả: lỗ hổng vừa vá ở ô số
dư ví **không phải chuyện riêng của ví**. Đo trên CSDL cùng ngày, **tám** cột
tiền đều là `numeric(15,2)`, và **bốn mảng còn lại** đều không giới hạn số chữ
số: giao dịch, hoá đơn, mục tiêu, ngân sách. Bàn giao ở **G46**
`docs/CLIENT_APP_KNOWN_GAPS.md`.

**Nặng nhất là màn Thêm giao dịch**: người dùng ghi giao dịch **hàng ngày**, bàn
phím ở đó là **tự vẽ** chứ không phải `TextField` nên `inputFormatters` không
với tới, và nó có phím **`000`** — ba chữ số vào một lúc. Nay phép gõ tách thành
hàm thuần **`themPhimSoTien`**, và ⚠️ phím `000` **cắt bớt cho vừa trần** thay
vì bỏ cả cụm: bỏ cả cụm thì người dùng bấm mà không thấy gì xảy ra.

**Thêm test quét `lib/` thứ tám** (`o_nhap_tien_co_tran_test.dart`). Lý do cần
nó: thiếu trần **không gây lỗi nào** lúc gõ — ô vẫn nhận, màn vẫn lưu, SQLite
vẫn ghi. Chỉ hàng đợi đẩy là hỏng, và nó hỏng ở nơi không ai nhìn.

⚠️ **Lần thứ BA trong cùng một ngày** một trần số chữ số biến giá trị lớn nhất
thành **hợp lệ đạt tới được** rồi lộ ra một bố cục chưa từng được thử với giá
trị ấy. Ở cỡ chữ 48 trên 411dp, `9.999.999.999.999đ` **ngắt thành hai dòng**,
chữ "đ" rơi xuống dòng dưới và đẩy cả màn xuống. Đây **không phải tràn**: không
sọc vàng, không `FlutterError`, `takeException()` trả `null` — `Text` chỉ lặng
lẽ ngắt dòng. Nên ca test phải đo **chiều cao thật**; bản sai cho 207px so với
ngưỡng 80. Sửa bằng widget `SoTienLon`.

⚠️ **`FittedBox` dùng được ở đây mà không dùng được ở ô số dư ví**: nó đo con ở
ràng buộc **vô hạn** rồi mới thu nhỏ, mà `Text` có bề rộng tự nhiên xác định
dưới ràng buộc ấy còn `TextField` thì không. Đó là lý do `OSoDuVi` phải đi đường
khác (`Flexible` + bậc thang cỡ chữ).

**Mọi ràng buộc khác đã kiểm và an toàn, không phải sửa gì**: số tiền phải dương
ở bốn mảng; ngưỡng phần trăm 1–100; ngày kết thúc sau ngày bắt đầu; tiến độ mục
tiêu không âm được; loại giao dịch và phân loại danh mục đều được normalizer
dịch; bảy ô nhập tên đều có giới hạn độ dài.

**Nghiệm thu máy ảo:** bấm phím số 20 lần ở màn Thêm giao dịch thì dừng đúng 13
chữ số, hiện **một dòng**, cỡ chữ đã co.

**16 ca test mới**, `flutter test` **2854/2854**, `flutter analyze` 25 issue / 0
error. **Không đổi schema** (vẫn v23), **không thêm trường đồng bộ**.

### 👛 Sáu lỗ hổng của mảng ví — G45, mở và đóng cùng ngày (2026-09-18)

Không đến từ báo lỗi nào. Người dùng hỏi mảng ví *đã đầy đủ chưa, có lỗ hổng gì,
có ràng buộc nào cần bổ sung*, và lượt soát đối chiếu **từng ràng buộc
PostgreSQL với chốt tương ứng phía client**. Sáu chỗ hở, tất cả hỏng **im
lặng**. Bảng đầy đủ ở **G45** `docs/CLIENT_APP_KNOWN_GAPS.md`.

**Nặng nhất là số dư không giới hạn chữ số.** `wallet."Balance"` là
`numeric(15,2)`, tức 13 chữ số phần nguyên. Tràn cho SQLSTATE **`22003`**, mà
`sync.service.js` **không có nhánh nào** cho mã ấy nên nó rơi về `DB_ERROR`; và
`_permanentCodes` của `GuiLoDongBo` là **danh sách trắng**, `DB_ERROR` không nằm
trong đó. Kết quả: ví bị **gửi lại ở mọi chu kỳ đồng bộ**, không lỗi, không log,
chỉ một hàng đợi càng lúc càng chậm. Đúng vòng lặp mà G31 và G14 sinh ra để
chặn, chỉ khác cột.

**Năm cái còn lại:** `softDelete` không chặn ví đang gắn **hoá đơn** (server để
`fk_bill_wallet` là `ON DELETE RESTRICT`, và đo trên dữ liệu thật thấy **một ví
xoá được ngay lúc ấy** trong 26 hoá đơn đang gắn ví); phép đếm giao dịch bỏ sót
**khoản chuyển đến** vì `getByWallet` chỉ lọc cột `walletId`; thông báo "điều
chuyển số dư về 0đ trước khi xóa" **dẫn tới ngõ cụt** từ sau G37; `currency` là
cột CHECK **duy nhất** chưa được `walletForPush` che; và thiếu chốt cấm đặt ví
**đã lưu trữ** làm ví mặc định.

⚠️ **Hai lỗi NỮA do chính lượt vá sinh ra, cả hai chỉ máy ảo thấy.** Giới hạn 13
chữ số biến một trạng thái vốn vô nghĩa thành **hợp lệ đạt tới được**, và ở cỡ
chữ 40 trên 411dp thì `9.999.999.999.999` tràn bố cục **70px**. Sửa bằng widget
mới `OSoDuVi` — rồi widget ấy lộ lỗi thứ hai: nó là `StatelessWidget` đọc
`controller.text` **một lần** lúc dựng, nên cỡ chữ không co khi người dùng gõ và
số dài bị **cuộn khuất mất chữ số đầu**. Bố cục vẫn lành nhờ `Flexible` nên
**không có sọc vàng nào để nhìn thấy**.

⚠️ **Một bản sai lật kết luận, đáng nhớ nhất của lượt này.** Thứ chặn tràn là
**`Flexible`** bọc `IntrinsicWidth`, **không phải** bậc thang cỡ chữ: ép cỡ chữ
về 40 cố định mà hai ca bố cục **vẫn xanh**. Hai thứ làm hai việc — `Flexible`
giữ bố cục không vỡ, `coChuSoDu` giữ con số đọc được hết — nên ca test của bậc
thang đo **thẳng giá trị trả về**, không đo bề rộng. Cùng họ bài học G43: một ca
xanh chỉ đáng tin sau khi bản sai làm nó đỏ.

**Nghiệm thu máy ảo:** gõ 18 chữ số chỉ nhận `9.999.999.999.999`, hiện trọn vẹn,
cỡ chữ đã co; xoá ví "test" hiện đúng thông báo mới và ví không bị xoá.

**21 ca test mới**, `flutter test` **2838/2838**, `flutter analyze` 25 issue / 0
error. **Không đổi schema** (vẫn v23), **không thêm trường đồng bộ** (payload ví
vẫn 13 trường), **không xin backend gì**.

**Ba chỗ cố ý không làm:** không thêm nút "đưa số dư về 0 rồi lưu trữ" (tính
năng mới); không ép màn Sửa ví dùng `OSoDuVi` (bố cục riêng, `Expanded` nên vốn
không tràn — nhưng khối `onChanged` chèn dấu chấm vẫn còn **hai bản**); không
xoá `bienThang` dù nó đã 0 chỗ gọi.

### 🗓️ Trang Xuất báo cáo dùng chung bộ chọn kỳ với trang Phân tích (2026-09-18)

Trang Xuất báo cáo nay xuất được theo **tuần** và **năm** — thứ bốn chip cứng cũ
(*Tháng này · Tháng trước · Quý này · Tùy chỉnh*) không làm được, dù
`tongThuChi` và `getExpenses` bên dưới vốn nhận khoảng bất kỳ. Nút chọn kỳ mở
thẳng `moChonPhamVi`, cùng bottom sheet của trang Phân tích. `PhamViThoiGian`
và `khoangCuaPhamVi` **bỏ hẳn**. Bàn giao ở mục **3.33**
`docs/ANALYTICS_FEATURE.md`.

**Người dùng chốt KHÔNG đưa khối nào của trang Phân tích vào tệp xuất**, sau một
lượt khảo sát bảy app thị trường: **0/7** app xuất cả màn phân tích ra một tệp,
**6/7** chỉ xuất CSV thuần dữ liệu. PocketSmith ghi thẳng là họ không làm nút in
trong app, và riêng trang Calendar của họ in ra không đọc được — đúng khối Lịch
chi tiêu của mục 3.29. Khi app muốn cho mang hình đi, họ cho **một** biểu đồ
(Monarch: PNG; Copilot: slide), không gói cả trang.

⚠️ Cộng một lý do kỹ thuật: gói `pdf` **không dùng lại được `fl_chart`**, nên
mỗi biểu đồ đưa vào PDF là bản thi công **thứ hai** của cùng phép vẽ.

**Bốn chỗ dễ vấp:** (1) `Ky.tuyChon` **không** tự cộng một ngày vào biên phải
còn `khoangCuaPhamVi` thì có — thiếu vế ấy là báo cáo hụt đúng ngày cuối cùng
người dùng chọn, im lặng, và đường vào của thông báo **Tổng kết tuần** đi qua
đúng chỗ này; (2) nhãn nút phải đi qua **`nhanRong`** chứ không `nhanOChon`;
(3) **mất khả năng xuất kỳ chứa ngày tương lai** — sheet chặn ở hôm nay theo
luật G43, chấp nhận có chủ ý để hai trang nói cùng một luật; (4) "Tháng trước"
và "Quý này" **không** mất đi vì bộ chọn liệt kê 12 tháng và 8 quý gần nhất.

⚠️ **`nhanRong` là hàm nhãn THỨ HAI, và nó sinh ra từ một lỗi chỉ máy ảo thấy.**
Sau khi chạm dòng *"Tuần 37 (07/09 – 13/09)"*, nút hiện **"Tuần 37" trần** —
mất khoảng ngày, ngay trước lúc người dùng xuất báo cáo theo đúng khoảng ấy.
`nhanOChon` rơi về nhãn ngắn khi kỳ không chứa hôm nay, vì nó sinh ra cho **ô
header hẹp** của trang Phân tích (chỗ đã tràn 53px một lần). Hai chỗ có bề ngang
khác hẳn nhau và **cả hai lựa chọn đều đúng ở chỗ của nó**, nên câu trả lời là
một hàm thứ hai chứ không phải sửa hàm cũ. Nó cũng **thay một bản chép tay**:
`ChonPhamViSheet._dong` vốn tự viết lại đúng biểu thức ấy. Bộ test mù trước lỗi
này vì **cả hai chuỗi đều hợp lý**.

**Chín ca test mới**, bảy ca của `khoangCuaPhamVi` bỏ theo hàm. `flutter test`
**2817/2817**, `flutter analyze` 25 issue / 0 error. Không đổi schema (vẫn v23),
không thêm trường đồng bộ, không đụng repository.

Màn Stitch **`4a12791ff0eb49abb627be187eb6ba85`** *"Xuất báo cáo - FlowMoney"*
(lượt gọi **không** timeout) — nó khớp bản thi công ở mọi điểm, và chính nó chỉ
ra nhãn phải là *"Tháng này (T9 2026)"* chứ không *"T9 2026"*.

⚠️ **`bienThang` nay 0 chỗ gọi trong `lib`** — chỗ gọi cuối cùng là
`khoangCuaPhamVi`. `Ky.thang` làm đúng việc ấy. Giữ lại vì ngoài phạm vi lượt
này và vẫn có bốn ca test riêng; ứng viên dọn cho lần sau.

### 🧾 Kỳ rỗng thì tệp xuất thôi in khối Ngân sách — G44 đóng (2026-09-18)

Lỗ hổng cuối cùng còn mở mà **không** phải "hoãn có chủ ý" — nay chỉ còn G18 và
G23, cả hai đều là quyết định chứ không phải việc. Bàn giao đầy đủ ở **G44**
`docs/CLIENT_APP_KNOWN_GAPS.md`.

**Chiều đã chốt (người dùng): tệp theo màn.** Kỳ không có giao dịch nào thì tệp
PDF/CSV bỏ hẳn bảng *Ngân sách kỳ này*, đúng như màn Xem trước vẫn làm. Lý lẽ:
"đã chi" của một ngân sách đếm theo kỳ của **chính nó**, nên đặt bảng ấy trong
tệp báo cáo của một kỳ rỗng là chở một con số thuộc khoảng thời gian khác — và
người cầm tờ PDF không có chỗ hỏi lại.

**Luật nay có một chỗ:** vị từ thuần `inKhoiTheoKy(BaoCao)` ở
`analytics/domain/bao_cao_xuat.dart`, **ba** chỗ cùng đọc — `csvBaoCao`,
`pdfBaoCao`, và nhánh rỗng của `report_preview_page.dart`. Khối *Số liệu nhanh*
vốn gác bằng `!bc.rong` kèm chú thích *"cùng luật với màn Xem trước"*; nay chú
thích ấy thành mã. Cùng khuôn `khoanVaoThongKe` / `viTinhVaoTong` /
`billPayStatus`. **Không đổi schema** (vẫn v23), **không thêm trường đồng bộ**,
không đụng repository.

⚠️ **Ngân sách là khối duy nhất cần vế ấy** — mọi khối khác tự rỗng theo một kỳ
rỗng, nên `isNotEmpty` của chúng đã trùng khớp sẵn với màn. Vế `inKhoiTheoKy`
đứng **cạnh** `isNotEmpty` chứ không thay nó.

⚠️ **Ở nhánh PDF phải chặn tại nguồn hàng**, không bọc quanh `_pdfBang`: hàm ấy
tự bỏ cả bảng khi danh sách hàng rỗng, nên truyền danh sách rỗng là đủ và tránh
một nhánh `if` thứ hai phải giữ đồng bộ.

⚠️ **Lượt sửa đính chính chính tiêu đề cũ của G44.** Câu *"màn Xem trước giấu
**mọi** khối"* sai: kỳ rỗng thì màn vẫn hiện đầu báo cáo, khối **Dòng tiền** và
**ba thẻ tổng** — và tệp cũng in đúng ba thứ ấy, nên hai bên lệch **đúng một
khối**. Chỗ này đáng nhớ vì nó quyết định chiều sửa: nếu màn thật sự giấu mọi
thứ thì "tệp theo màn" sẽ cắt cả số dư đầu/cuối kỳ, một thông tin có nghĩa
ngay cả với kỳ rỗng.

⚠️ **Ca test cho nhánh PDF phải so ĐỘ DÀI tệp, không tìm chuỗi** — PDF nén luồng
nội dung nên `String.fromCharCodes(bytes).contains('NGÂN SÁCH KỲ NÀY')` không
bao giờ khớp, và một ca như thế sẽ **xanh trên cả bản sai**. Phép đo dùng được:
hai tệp của cùng một kỳ rỗng, một bản có ngân sách một bản không, độ dài phải
bằng nhau. Bản sai có chủ ý làm nó đỏ với chênh lệch **2 847 byte**.

**Năm ca test mới**, `flutter test` **2815/2815**, `flutter analyze` 25 issue /
0 error.

> ⚠️ **Ngoài phạm vi G44, nhưng cùng lượt:** ba ca của
> `test/core/notification/os/os_notifier_native_test.dart` ghi **cứng** mốc
> `DateTime(2026, 9, 17, 21, 30)` (hai ca) và `DateTime(2026, 9, 20, 8)` (một
> ca). `flutter_local_notifications` gọi `validateDateIsInTheFuture` và **ném**
> với mốc đã qua, nên hai ca đầu **đỏ từ sáng 18/09** — một quả mìn hẹn giờ ở
> vùng chẳng ai vừa đụng vào, và nó làm cả bộ test đỏ trong khi lỗi chẳng liên
> quan gì tới thứ vừa sửa. Nay cả ba dùng mốc **tương đối** (`DateTime.now()`
> cộng một/hai ngày). Giờ **21:30 giữ nguyên**: đó là thứ ca đầu dùng để bắt
> lỗi neo `TZDateTime` vào UTC — lệch 7 tiếng ở Việt Nam, không lỗi nào báo ra
> (bẫy 7.3) — nên một mốc tròn giờ sẽ làm ca ấy yếu đi.

### 📄 Ba khối cuối vào tệp xuất báo cáo — và một lỗi glyph có từ 2026-09-09 (2026-09-17)

Tệp PDF/CSV nay mang **so với kỳ trước**, **số liệu nhanh** và **top 5 khoản
chi** — ba khối mà màn Xem trước đã hiện từ 2026-09-09 còn tệp thì không. Cả ba
đã nằm sẵn trong `BaoCao`, nên cả hạng mục gói trong **một** tệp `lib`:
`features/analytics/domain/xuat_tep.dart`. **Schema không đổi** (vẫn v23),
**không thêm trường đồng bộ**, không đụng repository. Lý do đầy đủ ở mục
**3.31 `docs/ANALYTICS_FEATURE.md`**. 16 test mới, tất cả ở `xuat_tep_test.dart`
(**không** thêm tệp). `flutter test` **2810/2810** · `flutter analyze`
**25 issue, 0 error**.

> ⚠️ **Lượt này bắt được một lỗi đã chạy trong app từ 2026-09-09.** Bản Roboto
> nhúng cho PDF **không có** khối Mũi tên (U+2190…) lẫn khối Hình học
> (U+25A0…), và gói `pdf` **bỏ ký tự thiếu glyph đi** rồi chỉ in một dòng ra
> console. Nên dòng dòng tiền của **mọi tệp PDF app từng xuất** đều mất dấu
> `→`, im lặng — đúng họ với lỗi "rơi về Helvetica" mà mục 3.17 đã dựng hàng
> rào, chỉ khác là bản font **đúng** vẫn dính. Nay là `»`.
> Nó lộ ra vì bản thiết kế đầu định dùng `▲`/`▼` cho dòng phần trăm của PDF —
> hai ký tự ấy **cũng** thiếu. Phần trăm nay là `+12,5%` / `-3,0%`, màu vẫn nói
> tốt/xấu.
> Phép canh là một ca test quét **chuỗi hằng của chính `xuat_tep.dart`** rồi
> đòi mọi ký tự ngoài ASCII có mặt trong `charToGlyphIndexMap` của cả hai tệp
> Roboto (`TtfParser` là API công khai của gói `pdf`). Chữ của *người dùng* thì
> không chặn trước được — giới hạn cố ý.
> ⚠️ Hai bẫy im lặng nữa, đều có ca test riêng: `_tiLe` nhân 100 còn
> `phanTramSoVoi` đã nhân rồi (dùng nhầm là in `1250.0`), và ô phần trăm của
> CSV phải **rỗng** chứ không `—` vì đó là cột số Excel sắp cộng.
> **Đã kiểm trên `emulator-5554`** (tài khoản 10, dữ liệu thật): xuất CSV và
> PDF tháng 9, cộng một khoảng **rỗng** có kỳ trước **không** rỗng (08–17/09)
> để chạm cả hai nhánh phần trăm; kéo tệp về đọc bằng `adb pull` + `pypdf`.
> ⚠️ Bố cục PDF chỉ kiểm được qua **thứ tự văn bản** — máy này không có
> poppler/ghostscript để dựng ảnh raster.
> ⚠️ Một chỗ lệch **có sẵn**, không phải do hạng mục này: kỳ rỗng thì màn Xem
> trước giấu mọi khối, còn tệp vẫn in khối **Ngân sách kỳ này** (ngân sách tồn
> tại độc lập với giao dịch). Chưa rõ bên nào đúng — mở thành **G44**
> `docs/CLIENT_APP_KNOWN_GAPS.md`, hoãn có chủ ý.
> ✅ **G44 đã đóng 2026-09-18** theo chiều *"tệp theo màn"* — xem khối 🧾 ở đầu
> mục 14. ⚠️ Và câu "màn Xem trước giấu **mọi** khối" ngay trên là **sai**, đo
> lại khi sửa: màn vẫn hiện đầu báo cáo, khối Dòng tiền và ba thẻ tổng.

### 💳 Ví được phép âm — G27 đóng (2026-09-17)

Lỗ hổng cuối cùng còn mở mà **không** phải "hoãn có chủ ý". Ví đánh dấu cho
phép âm — thẻ tín dụng, ví theo dõi nợ — thôi bị nhắc "ví âm" mỗi ngày, và màn
Quản lý ví thôi tô đỏ nó. Bàn giao ở **G27** `docs/CLIENT_APP_KNOWN_GAPS.md`.

Chỗ bám là một **cờ** (`Wallets.allowNegative`, **schema v23**) chứ không phải
một loại ví: chuỗi `'debt'` chết ngày 2026-09-09 vì nó vỡ `chk_wallet_type` của
PostgreSQL và làm ví kẹt hàng đợi đẩy vĩnh viễn — khôi phục nó là tái hiện đúng
sự cố ấy. Migration chỉ `addColumn`; mặc định `false` **chính là** hành vi trước
bản này, nên không bản cài nào đổi hành vi lặng lẽ.

⚠️ **Cột CỤC BỘ** — payload ví vẫn **13 trường**, và có **test quét `lib/` thứ
bảy** canh cờ không lọt vào đường đồng bộ. Đó là bài học ngược chiều của G28:
khi `wallet.status` còn cục bộ, **ba** chú thích ở ba tệp khác vẫn nói nó đi ra
máy khác. Chữ thì trôi, test quét thì không.

**Hai bẫy chỉ bản sai và máy ảo mới lộ, và cả hai là lỗ hổng trong chính bộ
test vừa viết:** ca "cờ cũng tắt cảnh báo sắp cạn" dựng ví số dư **âm**, mà
nhánh ấy chỉ chạy khi `balance >= 0` — nó **không canh gì** (họ G43); và ca
datasource đặt **sai tiền đề** — quên cột trong `_toCompanion` không làm cờ tự
tắt mà làm cờ **không đổi được**, vì `write(companion)` chỉ ghi cột có mặt.

Máy ảo còn bắt được một chỗ **nửa việc**: bản đầu chỉ đổi màu biểu tượng, con
số `-100.000 đ` vẫn đỏ chói — mà đó mới là thứ mắt đọc trước.

Nghiệm thu: migration v23 chạy sạch trên CSDL đang có (33 giao dịch nguyên
vẹn), cờ sống sót qua `force-stop` + khởi động lại. `flutter test` **2794/2794**,
`flutter analyze` **25 issue, 0 error**.

### 🔔 Khoản chi lớn — loại thông báo thứ 18 (2026-09-17)

Mục **#7** của khảo sát app thị trường lần hai, và là mục **cuối cùng** của bảng
ấy — khảo sát nay **đóng**. Bàn giao đầy đủ ở mục **5f**
`docs/NOTIFICATION_FEATURE.md`.

⚠️ **"Bất thường" ở đây là NGƯỠNG người dùng đặt, không phải thống kê theo danh
mục** như Rocket Money. Phép đo quyết định lối này: tài khoản thật có **8 ngày**
dữ liệu và danh mục đông nhất chỉ **5** giao dịch (đo 2026-09-17), nên một luật
thống kê sẽ im hàng tháng rồi bắt đầu nổ bừa ngay khi vừa đủ mẫu. Một con số do
người dùng đặt thì chạy từ ngày đầu và **không thể báo động giả** — điều đáng
giữ nhất, vì ai tắt thông báo vì phiền sẽ mất luôn 17 loại kia.

`nguongChiLon` mặc định **0 = tắt**, bản sao đúng khuôn `nguongSoDuThap`. Xếp
vào **nhóm Ngân sách** nên không thêm chip, không đụng ca canh
`NotificationGroup.values.length + 2`.

**Ba chốt hỏng im lặng:** "chi" đi qua `khoanVaoThongKe` (loại khoản chuyển,
điều chỉnh số dư và **mở sổ**); khoá `bigSpend:<idGiaoDich>` **không chở
`walletId`** — chở nó thì đổi ví của một khoản chi đẻ thông báo thứ hai, nên
deeplink là `/transactions` trần; và `createdAt` là **ngày giao dịch**, nếu
không thì `silenceBefore` mất tác dụng ở lần bật đầu tiên.

Nghiệm thu máy ảo: đặt 500.000 → **một** hàng đúng ngày giao dịch, lượt quét thứ
hai **0 hàng mới**, chạm mở Sổ giao dịch, đặt lại Tắt thì im. Không đổi schema
(vẫn **v22**), không thêm trường đồng bộ. `flutter test` **2774/2774**,
`flutter analyze` **25 issue, 0 error**.

### 💰 Tổng tài sản theo thời gian (2026-09-17)

Mục **#5** của khảo sát app thị trường lần hai — đường thứ **ba** của bộ sáu kỳ
trên trang Phân tích, đứng ngay sau *Dòng tiền tự do*: một con số lớn (tổng tài
sản hiện tại), một đường sáu điểm, và khi cần thì một câu nói thẳng rằng đoạn
đầu đường chưa có gì để dựa vào. Bàn giao ở mục **3.30**
`docs/ANALYTICS_FEATURE.md`; màn Stitch `b0a3344924d246f9b6322fb75a3309e4`.

⚠️ **Tên đổi khỏi "tài sản ròng"** mà bảng khảo sát mượn của Monarch: app không
có mô hình công nợ (A8 #9 đã bỏ hẳn), nên tiền **đi vay** nằm trong ví sẽ làm
"tài sản ròng" **tăng lên** đúng lúc người dùng mắc nợ thêm. Người dùng chốt đo
đúng thứ tính được — tổng số dư các ví được tính vào tổng.

**Suy ngược được là nhờ G37**: từ 2026-09-13 `wallets.balance` là **cache của
một công thức** trên sổ giao dịch, nên số dư tại mọi thời điểm suy lại được.
Mục 3.16 nói "không lưu lịch sử số dư → chịu" là ảnh chụp trước G37. Đây là lần
thứ **tư** bài học *"chặn vì thiếu con số nào?"* trả tiền, sau A8 #4, #5 và #8.

⚠️ **Phép đo lật giả định của mục 3.25**: vách do khoản neo *"Số dư ban đầu"*
ghi ngày vá **không tồn tại** trên dữ liệu thật (đo 2026-09-17: cả bốn ví có
`Balance` khớp đúng tổng sổ, không khoản neo nào). Giới hạn thật — lớn hơn — là
mọi mốc **trước giao dịch đầu tiên** cho một con số vô nghĩa; khối nói ra điều
ấy bằng một câu dưới biểu đồ, và **ẩn** dòng thay đổi thay vì in một khoản tăng
bịa.

🔑 **Một phát hiện để dành, cố ý không thi công**: server có
`wallet.Create_at` (`schema.prisma`, `@default(now())`) và đường pull **đã trả
nó về rồi** — `getWalletsByAccount` là `findMany` **không `select`**. Client chỉ
là chưa đọc. Nó cho biết ngày tạo ví thật, nhưng thứ nó vá là một vách đo được
là không tồn tại.

Cùng lượt, **`daiTrucDuBao` bị siết lại**: `dải/2` là một phép **trừ hao** làm
trần rộng gấp đôi mức cần với dải bắt đầu từ 0 (13,59M → trần 30M, đường dí sát
đáy máy ảo), nay là `dải/3` cộng phép kiểm đúng. Khối Dự báo **không đổi** —
dải hẹp quanh số lớn cho cùng một bước ở cả hai công thức. Vế **thứ ba** của
bẫy **4.21**.

Không đổi schema (vẫn **v22**), không thêm trường đồng bộ, không nguồn stream
mới. `flutter test` **2743/2743**, `flutter analyze` **25 issue, 0 error**.

### 📅 Lịch chi tiêu (2026-09-16)

Mục **#6** của khảo sát app thị trường lần hai. Lưới **lịch tháng** trên trang
Phân tích, ô đậm nhạt theo tổng chi của ngày; chạm một ô thì thẻ tóm tắt hiện
ngay dưới lưới (ngày, số khoản, tổng chi, khoản lớn nhất). Khối **chỉ hiện khi
đơn vị đang xem là Tháng** — chốt đặt ở **hai lớp**. Bàn giao ở mục **3.29**
`docs/ANALYTICS_FEATURE.md`; màn Stitch `9020ff8b5c5d49c4914442dcd02fa540`.

**Không đổi schema** (v22), **không thêm trường đồng bộ**, **không có nguồn
stream mới**: `soLieuNhanhCua` đã dựng sẵn một map theo ngày bên trong nhưng
không lộ ra, nên việc chính là **tách nó thành hàm dùng chung** `lichChiTieuCua`
và cho hàm cũ gọi lại. `flutter test` **2702/2702** · `flutter analyze` **25
issue, 0 error** (đếm bằng máy).

⚠️ **Thang màu neo vào TRUNG BÌNH, không vào ngày lớn nhất** — neo vào max thì
một ngày mua sắm lớn làm phẳng cả tháng và lưới trông như tháng không tiêu gì.

⚠️ **Hai thứ bộ test không thấy được nếu không thử bản sai:** `_tieuDeKhoi` là
`SizedBox(width: double.infinity)` nên đặt trần vào `Row` làm **66/74** ca của
trang đỏ cùng lúc; và ca "chưa chạm thì chưa có thẻ tóm tắt" **ban đầu không
canh được gì** — nó chỉ cấm chữ "khoản", trong khi bản sai hiện thẻ cho một ngày
không chi nên thẻ nói "Không chi". Cùng bài học với G43: ca test phải đòi **kết
quả**, không chỉ đòi vắng mặt thứ mình nghĩ tới.

### 🛠️ G43 — nút "Tuỳ chọn" chết im lặng (2026-09-16)

Lỗi **có sẵn từ P1** (2026-09-15), tìm được khi nghiệm thu máy ảo cho mục #2.
Chạm "Tuỳ chọn" trong bộ chọn phạm vi thì **không có gì xảy ra**:
`showDateRangePicker` ném assertion vì `initialDateRange` thò ra ngoài
`[firstDate, lastDate]` — kỳ "Tháng này" kết thúc 30/09 trong khi `lastDate` là
hôm nay 16/09. Đó là exception **bất đồng bộ không ai bắt**, nên không toast,
không màn đỏ, chỉ một dòng logcat người dùng không bao giờ thấy. Nó nổ ở đúng
**trạng thái mặc định** của trang (Tuần này · Tháng này · Quý này · Năm nay).

Phép kẹp nay là hàm thuần `khoangKhoiTaoBoChonNgay` (`analytics/domain/
pham_vi_ky.dart`), trả `null` khi kỳ không giao với dải cho phép. Bốn ca widget
mới chạm **thật** vào nút và đòi `DateRangePickerDialog` hiện ra — "không ném"
một mình vẫn xanh với một nút chết. Chi tiết: **G43**
`docs/CLIENT_APP_KNOWN_GAPS.md`.

⚠️ **Vì sao bộ test mù suốt một ngày:** `chon_pham_vi_sheet_test.dart` có **10** ca
nhưng **không ca nào chạm vào chip ấy**. Lỗi nằm sau một cú chạm không ai thực
hiện — cùng họ với bài học "test xanh không chứng minh đường đi được chạy".

`flutter test` **2679/2679** · `flutter analyze` **25 issue, 0 error**.

### 🔁 So cùng kỳ năm trước (2026-09-16)

Mục **#2** của khảo sát app thị trường lần hai. Hai thẻ tổng trang Phân tích nay
có **hàng hai chip** — *"So với kỳ trước"* · *"Cùng kỳ năm trước"* — và dòng
"so với …" đổi theo chip. Chip trái bật sẵn nên người dùng cũ không thấy gì đổi.
Bàn giao ở mục **3.28** `docs/ANALYTICS_FEATURE.md`; màn Stitch
`6333b8e24aab4f92bd73b1282c56b17c`.

**Không đổi schema** (v22 giữ nguyên), **không thêm trường đồng bộ**, **không có
nguồn stream thứ tám** — `watchKy` vốn nạp toàn bộ giao dịch của tài khoản nên
kỳ năm trước chỉ là một lời gọi `tongThuChi` nữa. `flutter test` **2670/2670** ·
`flutter analyze` **25 issue, 0 error** (đếm bằng máy 2026-09-16).

⚠️ **Phép đo lật ngược bản thiết kế đã duyệt.** Thiết kế nói tuần phải neo vào
*ngày dương lịch* năm trước chứ đừng lùi 52 kỳ. Đo trên **3131 tuần của 60 năm**:
lối neo thứ Hai cho kỳ so sánh chồng lấp ít nhất **1 ngày**, còn `lui(ky, 52)`
cho **5 ngày** và trùng khít lối neo vào **thứ Năm** (ngày định danh tuần ISO) ở
**cả 3131 tuần**. Bài học: một ca test đỏ có thể đang tố cáo **bản thiết kế**
chứ không phải bản thi công — đo trước, đừng sửa bên nào cho xanh.

⚠️ Lượt nghiệm thu máy ảo của lát này lộ ra **G43** — một lỗi **có sẵn**, không
thuộc lát này: nút "Tuỳ chọn" của bộ chọn phạm vi ném assertion và không làm gì,
hoàn toàn im lặng.

### 🛑 Bảng A8 ĐÓNG — bỏ hẳn #9 và #11 (2026-09-16)

Người dùng chốt **bỏ hẳn** hai ô cuối của bảng A8 (mục **7.1**
`docs/ANALYTICS_FEATURE.md`): **#9** (biến động khoản vay) và **#11** (Sankey).
Nguyên văn: *"bỏ biến động khoản vay với Sankey đi không cần thiết nữa"*. Cùng
lượt, mục **#3** của bảng khảo sát thị trường lần hai (mục 3.25 — chính là
Sankey) cũng bỏ.

Đây là quyết định về **phạm vi sản phẩm**, không phải hoãn. Hệ quả cần nhớ:

- **Đừng lên kế hoạch cho hai mục ấy nữa**, kể cả khi thấy bảng A8 còn ô trống.
- **Đừng mở lại hàng đợi `docs/superpowers/backend/CAN-LAM/`** để xin dư nợ gốc
  / lãi suất / kỳ hạn — mục duy nhất cần những cột ấy đã bị bỏ. *(Chữ "đang
  rỗng" đứng ở đây tới 2026-09-22 là ảnh chụp của 2026-09-16 và đã sai từ
  2026-09-18; thư mục ấy có **hai** tệp xin tới 2026-09-22, rỗng sau gộp `422debf`, rồi lại có **một**
  — `CHATBOT_AI_SOAT_SAU_422DEBF.md` — cùng ngày 2026-09-26. Lời dặn thì vẫn nguyên: đừng
  mở lại hàng đợi **cho việc này**.)*
- Kế hoạch `docs/superpowers/plans/2026-09-15-con-lai-mang-phan-tich.md` và
  `2026-09-15-ke-hoach.md` (cả hai gitignore) nay **không còn hạng mục nào**.

Bài học chung: **một ô trống trong bảng theo dõi không đồng nghĩa với một việc
phải làm.** Khi chỉ còn những mục khó hoặc bị chặn bởi mô hình dữ liệu, hỏi
người dùng có còn cần không trước khi lên kế hoạch, thay vì mặc định phải lấp
cho đầy bảng.

⚠️ Mảng Phân tích đóng không có nghĩa **mảng Báo cáo** cũng vậy: đo ngày
2026-09-16, **tệp PDF/CSV tải về thiếu ba khối** mà chính màn Xem trước ngay
trên nút "Tải xuống" đang hiện — % so với kỳ trước (`tongTruoc`), số liệu nhanh
(`soLieu`), và top 5 khoản chi (`topChi`). Cả ba trường **đã nằm sẵn** trong
`BaoCao` nhưng `analytics/domain/xuat_tep.dart` không đọc (grep ba tên trường
trong tệp ấy: **0** kết quả). ✅ **Khoảng lệch thứ nhất đã đóng ngày
2026-09-17** — mục **3.31 `docs/ANALYTICS_FEATURE.md`**, và lượt ấy còn lôi ra
một lỗi glyph đã chạy từ 2026-09-09 (khối 📄 ở đầu mục 14). **Khoảng lệch thứ
hai vẫn còn.** Và **16 khối** của trang Phân tích *(đếm lại bằng máy 2026-09-17, sau khi thêm Tổng tài sản theo thời gian; mốc **15** là của cuối ngày 2026-09-16, sau khi thêm Lịch chi tiêu; con số **14** viết sáng cùng ngày là ảnh chụp trước đó — `_KhoiDuBao` xuất hiện hai lần trong mã nhưng là **một** khối người dùng thấy, còn `_KhoiVayNo` hai lần là **hai** khối thật)* thì không có
đường xuất tệp nào — `pdfBaoCao`/`csvBaoCao` chỉ có **một** chỗ gọi, ở
`report_preview_page.dart`. Chưa ai chốt làm gì với khoảng lệch **thứ hai** ấy.

> ✅ **Đã chốt 2026-09-18: KHÔNG lấp khoảng lệch ấy** — người dùng quyết định
> sau một lượt khảo sát bảy app thị trường (**0/7** app xuất cả màn phân tích ra
> một tệp; **6/7** chỉ xuất CSV thuần dữ liệu). Tệp cố ý gọn hơn màn hình: màn
> là nơi *tương tác*, tệp là nơi *chốt số*. Thay vào đó, trang Xuất báo cáo nhận
> **kỳ linh hoạt** dùng chung với trang Phân tích — xem khối 🗓️ đầu mục 14 và
> mục **3.33** `ANALYTICS_FEATURE.md`.
>
> ⚠️ Con số **16 khối** ở trên **đếm sai**. Đếm lại bằng máy 2026-09-18 từ chính
> `analytics_page.dart`: **14 tên khối**, trong đó `_KhoiDuBao` dựng hai lần mà
> chỉ **một** khối hiện, còn `_KhoiVayNo` dựng hai lần và hiện **cả hai** — tức
> **15** khối người dùng thấy. Cách đếm ấy đúng như chú thích trong ngoặc mô tả,
> nên chỗ sai nằm ở phép cộng chứ không ở luật đếm.

### 🔮 Dự báo dòng tiền 30 ngày tới (2026-09-16)

Mục **#4** của khảo sát app thị trường lần hai, người dùng chốt làm trước
Sankey. Khối mới trên trang Phân tích, **ngay sau thẻ tổng**: ba con số (số dư
hiện tại → **còn tiêu được** → *nếu tiêu đúng ngân sách*), cảnh báo ví thiếu,
biểu đồ **bậc thang** 31 điểm, danh sách cam kết thu gọn 5 dòng. Spec
`docs/superpowers/specs/2026-09-16-du-bao-dong-tien-design.md`, bàn giao ở mục
**3.27** `docs/ANALYTICS_FEATURE.md`, màn Stitch
`732587777370466098aa98d17bd0cbd4`.

⚠️ **Cố ý không có thu nhập trong dự báo** — app không lưu nó ở đâu cả, và suy
từ lịch sử là một con số **đoán** ngồi cạnh những con số thật. Chỉ chiếu thứ đã
có luật chạy thật: hoá đơn lặp, trích tự động, ngân sách.

Đi kèm một lượt **tách hàm thuần**: phép tính ngày của kỳ kế tiếp hoá đơn rời
`BillRepositoryImpl._nextPeriodOf` thành **`kyKeTiepCua(Bill)`** ở
`bill/domain/bill_ky_ke_tiep.dart`, và `_nextPeriodOf` gọi lại nó — dự báo chiếu
kỳ tương lai bằng đúng luật trả tiền. `watchKy` nay gộp **bảy** nguồn *(tám từ 2026-09-29 — phản hồi B2 cho tầng 3, B4)*.

**Nghiệm thu máy ảo lật hai thứ mà 2633 ca test đều mù**, cả hai về trục biểu
đồ: trục từ 0 làm đường nằm phẳng (cam kết chỉ bằng 2,8% số dư), và bước lẻ làm
hai nhãn "13.6M" in đè nhau. Sửa bằng trục **co theo dữ liệu** + bước **tròn**
(bẫy **4.21**). `flutter test` **2643/2643**, `flutter analyze` **25 issue, 0
error**, schema giữ **v22**, **không thêm trường đồng bộ**.

### 🧹 Ví đã xoá mềm phình "số dư cuối kỳ" — G42 (2026-09-16, mở và đóng cùng ngày)

Lượt soát tài liệu của hạng mục trên lộ ra một lỗi **có sẵn**:
`analytics_repository_impl.dart` đọc ví bằng truy vấn thẳng **không lọc
`deletedAt`** — cố ý, vì bảng tra tên ví cần hàng đã xoá — rồi cộng `balance`
qua `viTinhVaoTong`, hàm khi ấy chỉ hỏi `includeInTotal` và trạng thái lưu trữ.
Nên **"số dư cuối kỳ" của khối Dòng tiền và thác nước cộng cả ví người dùng đã
xoá**; ca tái hiện đo **17.000.000 thay vì 10.000.000**.

⚠️ Hẹp hơn lần báo đầu: `bao_cao_repository_impl.dart:84` và
`wallet_repository_impl.dart:115` **không sai** — cả hai đi qua
`walletDao.getAll`, hàm ấy có lọc. Sửa bằng cách đưa vế `isDeleted` **vào chính
`viTinhVaoTong`** (mặc định `false`) chứ không vá ở chỗ gọi: tệp test của hàm ấy
mở đầu bằng *"tồn tại để không có bản thứ năm"*, và đây đúng là bản thứ năm.
`flutter test` **2643/2643**.

### 🏷️ Danh mục mặc định toàn cục mất tên — G41 (2026-09-15)

Máy ảo lộ ra khi nghiệm thu hạng mục khác: khối "Xu hướng 6 tháng" hiện **hai
chip cùng mang tên "Danh mục đã xoá"**. Truy vấn PostgreSQL cho ra **đúng hai**
danh mục bất thường ở tài khoản ấy — `Chi khác` và `Làm thêm`, cả hai
`Create_by = 1`, `is_default = true`, bị backend xoá mềm hôm 2026-09-07.

⚠️ **Gốc rễ:** `sync_engine` (nay `ApDuLieuKeoVe`) quy `is_default = true` thành **`idaccount = 0`**
(`sync_engine.dart:733` — số dòng của tệp cũ), nên hàng mặc định toàn cục **không mang mã tài khoản
nào** — nhưng cả hai repository tra danh mục đều lọc
`t.idaccount.equals(idaccount)`. Hai bản chép tay của cùng một truy vấn, cả hai
cùng thiếu vế `isDefault`.

Ảnh hưởng **rộng hơn cái chip**: cùng bảng tra ấy nuôi donut, cột thác nước và
danh sách danh mục cuối trang. Chip chỉ tình cờ là chỗ **hai** cái trùng nhau
nằm cạnh nhau nên mắt bắt được.

Nay có **một** định nghĩa `CategoryDao.getBangTraTen` / `watchBangTraTen` lọc
theo **cờ** `isDefault` — cùng khuôn `getNamesInUse` vốn đã đúng từ trước. Chi
tiết ở **G41** `docs/CLIENT_APP_KNOWN_GAPS.md`.

**Bài học:** hai bản chép tay của một truy vấn là chỗ lỗi sống lâu nhất — sửa
một bên thì bên kia vẫn sai, và chú thích đúng ở cả hai chỗ khiến không ai nghi.
Khi một luật có hai nơi thi hành, đưa nó về DAO **trước** rồi mới sửa.

### 💰 Tỉ lệ tiết kiệm (2026-09-15)

Một dòng trong thẻ "Số dư còn lại": *"Để dành 93% thu nhập"*. Mục **#1** của
lượt khảo sát app thị trường lần hai (mục **3.25** `ANALYTICS_FEATURE.md`);
người dùng chốt làm nó rồi tới **dự báo dòng tiền**, và **bỏ** hai mục thiếu
trường đối tác.

⚠️ **Mẫu số là THU NHẬP, không phải `tong.thu`** — cùng bẫy A8 #8 nhưng dễ vấp
hơn vì công thức sách vở là `(thu − chi)/thu`; lấy `tong.thu` thì tháng nào
người dùng vay tiền, tỉ lệ tiết kiệm lại **đẹp lên**. Phép tính thu nhập nay
tách thành **`thuNhapCua()`** và `dongTienTuDo()` gọi chính nó — một định nghĩa
duy nhất, có ca test canh hai chỗ trả cùng một con số.

**Trả nợ tính là TIÊU** (người dùng chốt) để con số khớp "Số dư còn lại" ngay
trên nó. Tính là *để dành* thì đúng hơn về kế toán, nhưng hai con số cạnh nhau
nói hai chuyện khác nhau thì người đọc chỉ kết luận được là một trong hai sai.

`null` khi thu nhập **không dương** thì **ẩn hẳn dòng** — chia cho mẫu số âm ra
tỉ lệ **đảo dấu**, và thu nhập âm xảy ra thật khi kỳ chỉ có tiền đi vay. Mục
**3.26** `ANALYTICS_FEATURE.md`.

**Không đụng schema** (v22 giữ nguyên), **không đụng đường đồng bộ**.
`flutter test` **2573/2573** · `flutter analyze` **25 issue, 0 error**.

### 💵 Dòng tiền tự do — A8 #8 (2026-09-15)

Một đường, sáu kỳ, đứng ngay sau khối "Xu hướng" và trả lời tiếp đúng câu hỏi
khối trên vừa đặt: *thu về bấy nhiêu thì thực sự còn lại bao nhiêu*. Chi tiết ở
mục **3.24** `docs/ANALYTICS_FEATURE.md`.

⚠️ **Hai chữ "thu nhập" KHÔNG phải `tong.thu`** — đây là chỗ đắt nhất, và nó chỉ
lộ ra khi hỏi trước lúc gõ. `TongThuChi.thu` là **mọi** khoản `type = 'thu'`,
nên nó đã gồm cả tiền **đi vay** và tiền **thu nợ**; cả hai đều không phải thu
nhập (một là tiền mượn, một là vốn cũ quay về). Lấy nguyên `tong.thu − traNo`
thì tháng nào người dùng vay tiền, đường này lại **vọt lên** — đúng tháng tình
hình của họ xấu đi, và không có exception nào báo. Luật đúng:

> **thu nhập = tổng thu − mọi khoản tiền VÀO thuộc nhóm Vay/nợ**
> (`diVay`, `thuNo`, **và** `khacVao`), rồi mới trừ `traNo`.

Đo trên máy ảo: thêm một khoản `Đi vay` **+5.000.000** (tiền vào) thì con số của
khối **không đổi** — vẫn `14.625.000đ`, không nhảy lên 19.625.000đ.

Phép tính nằm trọn ở hàm thuần `dongTienTuDo()` (`analytics/domain/dong_tien_tu_do.dart`),
ghép `chuoi` và `chuoiVayNo` **theo chỉ số** và **ném `ArgumentError`** khi hai
chuỗi lệch độ dài hoặc lệch kỳ. Không đụng repository — cả hai chuỗi đã có sẵn
trong `ThongKeKy` từ lát #4/#5.

⚠️ **Máy ảo bắt được một lỗi `flutter test` mù hẳn:** biểu đồ có phần âm nên
biên trên tính bằng `san + 3 * buoc`, sai số dấu phẩy động cho ra chừng `-1e-16`
ngay tại vị trí lẽ ra là 0, và `rutGon` in nhãn trục thành **`-0`**. Đã sửa tại
`rutGon` chứ không tại khối gọi nó — `-0` không bao giờ là nhãn đúng, và đây
đúng là luật `CurrencyFormatter.formatCoDau` đã có: **số 0 không mang dấu**. Bẫy
**4.20** `ANALYTICS_FEATURE.md`.

**Không đụng schema** (v22 giữ nguyên), **không đụng đường đồng bộ**.
`flutter test` **2559/2559** · `flutter analyze` **25 issue, 0 error**.

Với hạng mục này, bảng A8 còn đúng **một** ô trống — **#9** (biến động khoản
vay), và nó **không phải việc client**: nó cần dư nợ còn lại, thứ không bảng nào
ở hai đầu lưu. *(🛑 Ảnh chụp 2026-09-15: ô ấy **không còn là việc** — người dùng
chốt bỏ hẳn #9 và #11 ngày 2026-09-16, xem khối đầu mục 14.)*

### 🪜 Thác nước "Tiền đi đâu" — A8 #10 (2026-09-15)

Số dư đầu kỳ → cộng thu → trừ dần từng nhóm chi → số dư cuối kỳ. Chín cột, mỗi
nhóm chi là một khối **nổi** nối tiếp nhau như bậc thang. Chi tiết ở mục **3.23**
`docs/ANALYTICS_FEATURE.md`.

⚠️ **Người dùng từng chốt KHÔNG LÀM mục này rồi đổi ý cùng ngày**, và xin thêm
một đường trung bình. Mọi câu "🛑 P3 không làm" ở tài liệu cũ hơn — kể cả kế
hoạch `2026-09-15-ke-hoach.md` — là ảnh chụp của quyết định đầu.

**Phép cân là thứ đắt nhất:** `đầu kỳ + thu − Σ nhóm chi` phải ra đúng `cuối kỳ`,
lệch thì bậc thang hở một khe im lặng. Nên hàm thuần **không tự tính** `cuoiKy`
mà nhận con số khối "Dòng tiền trong kỳ" đang hiện, và nhóm chi mượn `topVaKhac`
— cùng hàm mà vòng tròn cơ cấu dùng.

⚠️ **Đường trung bình không thể là một đường ngang.** Dựng tới tầng vẽ mới lộ ra:
các khối chi nổi ở vùng 13,6–14,6 triệu còn mức trung bình là 174 nghìn, nên
đường ngang ở đó không cắt cột nào. Mắt so **độ cao** khối, đường ngang so **vị
trí**. Nay nó là một **vạch trên từng cột chi** — phần trong mức nhạt, phần vượt
đậm. Người dùng chốt cách này sau khi thấy vấn đề.

**Hai lỗi máy ảo bắt được:** chín nhãn trục hoành dính thành một chuỗi không đọc
được (ô nhãn 46dp rộng hơn 36dp mỗi cột — nay 32dp), và các khối chi chỉ chiếm
~7% chiều cao nên vạch hai sắc độ gần như vô hình. Lỗi thứ hai người dùng xem
ảnh rồi chốt **giữ nguyên**: chi thật sự chỉ bằng 7% số thu trong kỳ ấy, bóp méo
trục là vẽ sai sự thật.

Không đổi schema (vẫn **v22**), không thêm trường đồng bộ. Mức nền:
**2540/2540** test, analyze **25 issue / 0 error**.

### 💸 Hai biểu đồ cột vay/nợ — A8 #4 và #5 (2026-09-15)

"Cho vay & Thu nợ" và "Đi vay & Trả nợ", mỗi kỳ một **cặp cột chồng nhau**: cột
sau rộng và mờ, cột trước hẹp và đậm vẽ đè lên chính giữa. Chi tiết ở mục
**3.22** `docs/ANALYTICS_FEATURE.md`.

⚠️ **Câu "A8 #4/#5 bị chặn bởi mô hình dữ liệu" là quá chặt.** Đúng là không đầu
nào có bảng khoản vay, nhưng hai biểu đồ này chỉ vẽ **dòng tiền** — không cần dư
nợ gốc, lãi suất hay kỳ hạn. Riêng **#9** (biến động khoản vay) thì vẫn chặn
thật vì nó cần dư nợ còn lại.

⚠️ **Bài học đắt nhất của hạng mục: tên danh mục là QUAN HỆ nợ, chiều tiền mới
là VAI.** Màn Thêm giao dịch hiện ô "Chiều tiền" cho danh mục Vay/nợ, nên
`Cho vay` + tiền vào chính là *thu nợ*. Bản đầu coi đó là "tên nói dối" và xếp
vào `khac` — hậu quả là hai cột *Thu nợ* và *Trả nợ* **không bao giờ có số**,
im lặng, vì biểu đồ vẫn vẽ ra và vẫn có cột đỏ. **Chỉ chạy thật trên máy ảo mới
thấy** — `flutter test` không bắt được loại lỗi "hiểu sai mô hình dữ liệu của
chính app".

Điều ấy còn nặng hơn vì đo trên CSDL dev thì tài khoản thật **chỉ có hai** danh
mục Vay/nợ: `Cho vay` và `Đi vay` (13 bản mỗi tên); `Trả nợ` và `Thu nợ` đã bị
xoá mềm khi backend thu bộ khuôn về 13 UUID. Với luật đúng thì hai danh mục ấy
đủ ghi cả bốn vai.

**Màn Stitch:** `6e9007f7653749a893c88e3de535afa5` *"Thống kê - Biểu đồ Cho vay
& Đi vay"* — đo được ngày 2026-09-15; **không ghi ai tạo ra nó**, vì một màn mới
xuất hiện không chứng minh lượt gọi nào sinh ra nó. Hai khối và trục sáu kỳ khớp
bản thi công. ⚠️ Stitch vẽ thêm **hai thẻ tổng** (*số kỳ hạn*, *số kỳ còn lại*,
*% tiến độ*) mà bản thi công **cố ý bỏ**: cả ba đòi dư nợ gốc và kỳ hạn — đúng
thứ không có — nên vẽ chúng là bịa một con số người dùng sẽ tin. Ngược lại, khối
thứ ba *"Vay/nợ chưa xếp được vai"* thì Stitch không có mà bản thi công thêm
vào, vì giấu nó đi là im lặng đánh rơi tiền.

Không đổi schema (vẫn **v22**), không thêm trường đồng bộ. Mức nền:
**2511/2511** test, analyze **25 issue / 0 error**.

### 📈 Bốn khối mượn từ trang Báo cáo — P2 (2026-09-15)

Trang Phân tích nay có **dòng tiền · số liệu nhanh · phân bổ theo ví · top 5
khoản chi**, thứ tự khối chép đúng trang Xuất báo cáo. Chi tiết ở mục **3.21**
`docs/ANALYTICS_FEATURE.md`.

**Một định nghĩa, hai nơi dùng:** bốn phép tính vốn nằm inline trong
`dungBaoCao`, nay là hàm thuần ở `bao_cao_xuat.dart`. 44 ca test của trang Báo
cáo vẫn xanh **không sửa dòng nào** — bằng chứng lượt tách không đổi hành vi.
Repository Phân tích nhận **nguồn thứ tư là ví** (⚠️ đúng tại 2026-09-15; từ 2026-09-16 là **bảy** nguồn — xem khối dự báo dòng tiền ở đầu mục này; **tám** từ 2026-09-29, B4).

⚠️ Hai điều đáng nhớ: khối dòng tiền **luôn** kèm câu "Suy ngược từ số dư hiện
tại của các ví" (app không lưu lịch sử số dư — mục 3.16), và `dongTienCua` phải
nhận **toàn bộ** giao dịch chứ không phải phần đã cắt theo kỳ, nếu không đầu kỳ
bằng cuối kỳ một cách im lặng.

Máy ảo bắt **ba** lỗi: `-0 đ` ở ví chỉ có thu (luật "số 0 không mang dấu" nay là
`CurrencyFormatter.formatCoDau` dùng chung); test của trang thiếu
`initializeDateFormatting` nên khối Top 5 làm **cả cây dừng dựng**; và ⚠️ **cột
số tiền không thẳng mép phải** — người dùng bắt được, đo trong widget test thấy
lệch **26,5px**. Gốc rễ: `Flexible` mang `flex: 1` mặc định nên được chia một
nửa chỗ trống như `Expanded`, nhưng để con giữ bề rộng tự nhiên, và
`MainAxisAlignment.start` đẩy phần thừa về **cuối hàng** — mỗi hàng thừa một
kiểu. Bẫy **4.19** `ANALYTICS_FEATURE.md`.

**Màn Stitch sinh sau:** `afe1c3fdee43464c90ddadc508eaa599` — *"Thống kê - 4 Thẻ
Dòng Tiền & Kế Toán"*. Bốn khối này thi công bằng cách dùng lại khuôn màn Xuất
báo cáo nên lúc làm chưa có thiết kế riêng; màn sinh sau để tài liệu thiết kế
khớp app. Nội dung khớp từng nhãn và từng con số. ⚠️ Nó mang `deviceType:
DESKTOP` dù lượt gọi truyền `MOBILE` — nhưng thân trang dựng trong
`max-w-[430px]` căn giữa, nên bố cục vẫn là một cột điện thoại; đừng suy ra
thiết kế đã đổi sang desktop. Lượt gọi cũng **trả về timeout** và mãi lượt kiểm
thứ ba mới thấy màn, đúng như lần sinh màn bộ chọn phạm vi.

Mức nền: **2488/2488** test, analyze **25 issue / 0 error**.

### 📐 Cột số tiền của trang Xem trước báo cáo — G40 (2026-09-15)

Trang **Xem trước báo cáo** mang đúng khuôn `Flexible` vừa gây lỗi ở trang Phân
tích. G40 mở ra để ghi mối nghi ấy mà **chưa sửa**, vì chưa nhìn tận mắt. Mở
trên máy ảo cùng ngày thì lỗi có thật, và **nặng hơn**: khối "Chi theo danh mục"
lệch **93px**, "Phân bổ theo ví" lệch 56px — trong khi trang Phân tích chỉ
26,5px.

⚠️ **Và không phải hai khối mà sáu.** G40 đoán theo tên hai khối người dùng báo;
đếm bằng máy thì tệp ấy có **sáu** chỗ cùng khuôn — thêm ngân sách, thu/chi theo
danh mục, danh sách giao dịch, và hàng "Thay đổi trong kỳ" của khối dòng tiền.
Khi một lỗ hổng mô tả lỗi bằng *tên khối*, hãy `grep` khuôn mã trước khi tin con
số nó ghi.

Sáu `Flexible` → `Expanded`. Đo lại trên máy ảo: **0px** lệch ở mọi khối.

⚠️ **Sáu ca test mới suýt vô dụng**: viết ở khổ 411dp thì ba ca xanh ngay từ đầu
dù máy ảo đo được 93px — font "Ahem" rộng gấp đôi nên mọi chuỗi đều tràn suất và
`FittedBox` co chúng lại lấp đầy, che đúng thứ cần đo. Phải chạy ở khổ **gấp
đôi** (822dp). Chi tiết ở bẫy **4.19** `ANALYTICS_FEATURE.md`.

Mức nền: **2517/2517** test, analyze **25 issue / 0 error**.

### 🗓️ Phạm vi thời gian cho trang Phân tích — P1 (2026-09-15)

Trang Phân tích thôi khoá cứng theo tháng: nay xem được theo **tuần · tháng ·
quý · năm · khoảng tuỳ chọn**. Spec
`docs/superpowers/specs/2026-09-15-pham-vi-thoi-gian-trang-phan-tich-design.md`
(gitignore), chi tiết ở mục **3.20** `docs/ANALYTICS_FEATURE.md`.

**`Ky` là định nghĩa duy nhất** của một kỳ (`analytics/domain/pham_vi_ky.dart`):
một `DonViKy` cộng biên `[from, to)`. Nó thay `(nam, thang)` ở `ThongKeKy`,
`watchKy`, `AnalyticsLoading`, `chonKy`. Làm **hai bước**: bước 1 đổi mô hình mà
hành vi không đổi (bộ chọn vẫn chỉ dựng `Ky.thang`) — app chạy y hệt là bằng
chứng mô hình đúng; bước 2 mở bộ chọn và cho chuỗi xu hướng đi theo đơn vị.

⚠️ **Một kết luận sai đã phải rút lại ngay trong ngày:** kế hoạch và bản đầu
của các tài liệu này ghi rằng P1 "gỡ chặn cho thông báo Tổng kết tuần". **Sai**
— thông báo ấy làm xong từ **2026-09-09** (mục 5d `NOTIFICATION_FEATURE.md`), và
điều kiện của nó đóng bằng phạm vi tuỳ chỉnh của trang Xuất báo cáo. Nguồn của
nhầm lẫn: ghi chú 2026-09-08 trong spec Tổng kết tuần nói "còn thiếu màn phạm vi
tuần" — đúng **vào ngày ấy**, và khối "✅ Đã đủ" nằm ngay dưới nó. Bài học cũ,
vấp lại: `grep` một cụm chữ rồi kết luận, thay vì đọc trọn mục.

⚠️ **Nhãn quý sửa lại cùng ngày, sau khi người dùng báo ô header cụt.** Bản đầu
để `nhanNgan` của quý là `Quý 3 2026`, làm nhãn ô header `"Quý này (Quý 3 2026)"`
dài hơn `"Tháng này (T9 2026)"` **đúng một ký tự** — và máy ảo cắt nó thành
`"Quý này (Quý 3 20…"`, mất cả con số năm. Nay là **`Q3 2026`**, trùng cách viết
mà trục biểu đồ đã dùng (`Q3/26`), nên không đẻ ra quy ước thứ hai.

Bất biến rút ra, nay có ca test canh: **không nhãn nào được dài hơn nhãn tháng**
— đó là chuỗi duy nhất đã được máy thật chứng minh là vừa. Phép canh đặt ở
**tầng thuần** (so độ dài chuỗi) chứ không phải widget test đo bề rộng: font
"Ahem" của bộ test rộng gấp đôi ngoài đời (bẫy 4.4 `ANALYTICS_FEATURE.md`) nên ở
411dp chuỗi nào cũng cụt, và một ca đo bề rộng sẽ đỏ cả với nhãn tháng vốn không
sao.

**Hệ quả thật của P1:** trang Phân tích tự nó có phạm vi tuần, và mọi khối thống
kê thêm về sau không còn thừa hưởng giới hạn "chỉ tháng". Và ⚠️ **ngân sách chỉ
gắn vào dòng danh mục khi đơn vị là Tháng**:
`BudgetView.spent` đếm theo kỳ của *chính ngân sách ấy*, nên vẽ thanh "% ngân
sách" cạnh số liệu một tuần là đặt hai kỳ khác nhau lên cùng một tỉ lệ — sai im
lặng, con số trông rất hợp lý.

**Hai lỗi bắt được trong lúc làm, cả hai đều thuộc họ đã biết:** widget test bắt
nhãn trục quý `Q3` xuất hiện **hai lần** trên cùng một trục (sáu quý trải qua
một năm rưỡi → nhãn thành `Q3/26`, cùng họ G39); và nghiệm thu máy ảo bắt sheet
**co theo số dòng** nên hàng chip trượt xuống dưới ngón tay khi đổi đơn vị, cú
chạm kế rơi vào lớp phủ (→ chiều cao cố định, có ca test canh).

Không đổi schema (vẫn **v22**), không thêm trường đồng bộ.

**Thiết kế Stitch của bộ chọn:** màn `83993fc9f5de4c5f8fba6940480c164a` —
*"Thống kê - Chọn phạm vi thời gian"*, do lượt gọi `generate_screen_from_text`
của phiên này tạo (người dùng xác nhận 2026-09-15). ⚠️ Lượt gọi ấy **trả về
timeout** và `list_screens` ngay sau đó không thấy gì; hơn một tiếng sau màn mới
hiện. Timeout **không phải** thất bại — đừng gọi lại.

### 📊 A8 #3, #7 — cơ cấu theo danh mục và xu hướng nhiều danh mục (2026-09-14)

Hai mục của bảng **A8. Analytics & Reporting** (`Project.md:1028-1041`) đã đóng.
Spec `docs/superpowers/specs/2026-09-14-thong-ke-phan-loai-va-xu-huong-danh-muc-design.md`
(đọc kèm banner đầu tệp), chi tiết ở mục **3.19** `docs/ANALYTICS_FEATURE.md`.

⚠️ Đây là **bản thi công lần hai**. Bản đầu đóng **ba** mục (#2, #3, #7) và đã
bị revert cùng ngày — người dùng xem xong rồi chốt lại phạm vi: **bỏ #2**, và
đổi hình dạng cả #3 lẫn #7. Tài liệu cũ hơn bản này nói về "mức gốc ba lát",
"drill-down", "dropdown chọn một danh mục" là tả **bản đầu**.

- **#3** — khối **"Cơ cấu theo danh mục"**: ba chip *Chi · Thu · Vay-nợ* chọn
  nhóm, vòng tròn vẽ danh mục **bên trong** nhóm ấy. Nhóm Chi **mở sẵn**. Chip
  chỉ hiện cho nhóm có phát sinh, thứ tự cố định theo `kCategoryClassifies`
  (không theo số tiền — chip đổi chỗ khi số đổi là người dùng bấm nhầm nhóm).
  Danh sách danh mục cuối trang **đi theo** cùng chip.
- **#7** — khối "Xu hướng …" có **hàng chip cuộn ngang, chọn nhiều**: tập
  rỗng là hai đường Thu/Chi, bật tới **5** danh mục thì mỗi cái một đường mang
  màu và tên của nó. Đủ trần thì chip chưa bật bị **khoá nhìn thấy được**; chốt
  thật ở cubit, khoá ở widget chỉ để nhìn thấy.

**Luật phân loại có một định nghĩa duy nhất** ở
`analytics/domain/phan_loai_dong_tien.dart`. ⚠️ App có **hai** thứ dễ nhầm là
một: `transaction.type` là **chiều tiền**, `category.classify` là **phân loại
danh mục** — khoản *Trả nợ* mang `type='chi'` nhưng `classify='vay_no'`. Luật
lấy `classify`, **rơi về `type`** khi không tra được danh mục (đo 2026-09-10:
server có 17 hàng giao dịch trống danh mục thật). `theoPhanLoai()` **giữ lại**
dù vòng tròn ba lát đã bỏ — nó là nguồn duy nhất cho biết nhóm nào có phát
sinh, tức khối hiện chip nào.

⚠️ **Hệ quả cố ý:** nhóm "Chi" **không bằng** "Tổng chi" ở thẻ đầu trang — ba
nhóm phải rời nhau thì tỷ trọng mới có nghĩa. Đừng "sửa" cho khớp.

> ⚠️ **Đính chính 2026-09-15:** đoạn dưới là kết luận của ngày 2026-09-14, và
> nay **chỉ còn đúng với #9**. **#4 và #5 KHÔNG bị chặn** — chúng chỉ vẽ *dòng
> tiền*, và đã làm xong (mục **3.22** `ANALYTICS_FEATURE.md`). **#8** (dòng tiền
> tự do) cũng **không bị chặn**, và nay **đã làm xong** — mục **3.24**, cùng
> ngày. ⚠️ Công thức thì **không** phải `Σ thu − Σ traNo` như dòng này từng
> ghi: `tong.thu` đã gồm cả tiền **đi vay** và tiền **thu nợ**, và cả hai đều
> không phải thu nhập — đọc mục 3.24 trước khi động vào. Chỉ **#9** chặn thật,
> vì nó cần **dư nợ còn lại** và không bảng nào ở hai đầu lưu con số ấy.
>
> Bài học: một mục bị xếp "chặn bởi mô hình dữ liệu" thì phải hỏi **chặn vì
> thiếu con số nào**, chứ đừng gộp cả nhóm theo cái tên "vay/nợ". Câu gộp ấy đã
> giữ #4, #5 nằm ngoài phạm vi suốt một ngày, và suýt giữ cả #8.

**Bốn mục A8 còn lại bị chặn bởi mô hình dữ liệu, không phải bởi biểu đồ.** Đếm
bằng máy 2026-09-14: client có **9** bảng Drift, backend có **13** model
Prisma, **không đầu nào có bảng khoản vay**. Không có dư nợ gốc, lãi suất, kỳ
hạn, hay liên kết giữa một khoản vay với các lần trả nợ. Mục **#4** (Cho vay +
Thu nợ), **#5** (Đi vay + Trả nợ), **#8** (dòng tiền tự do), **#9** (biến động
khoản vay + lãi vay) đều cần ít nhất một trong những thứ ấy → cần mô hình mới ở
**cả hai đầu**, tức phải xin backend. Mục **#10** (thác nước) và **#11**
(Sankey) làm được với thu/chi nhưng để đợt sau. *(Đính chính 2026-09-15: #4, #5
và #8 **không** cần mô hình mới — xem khối "Bốn mục A8 bị chặn" ở trên; và
**#10 và #8 đều đã làm xong** cùng ngày — mục 3.23 và 3.24. 🛑 **Đính chính
2026-09-16: #9 và #11 bỏ hẳn** — người dùng chốt; bảng A8 không còn ô nào là
việc, xem khối đầu mục 14.)*

**Không đụng schema** (v22 giữ nguyên), **không đụng đường đồng bộ**.
`flutter test` **2409/2409** · `flutter analyze` **25 issue, 0 error**.
**Đã nghiệm thu trên `emulator-5554`** (411dp) đủ bảy điểm — mục 3.19
`ANALYTICS_FEATURE.md` liệt kê từng điểm. ✅ Lượt ấy tìm ra **G39** — nhãn trục tung
của khối Xu hướng in đè lên nhau ở một số dải giá trị, lỗi **có sẵn từ lát 2b**
— và **đã sửa cùng ngày** (`maxY = buoc * 3`, có ca test tái hiện). ✅ **Stitch đã có màn khớp**: `c8567243…` (xem ngay dưới).

**Thiết kế Stitch:** màn `c8567243df704268ac766aa60ffa5036` — *"Thống kê - Cơ
cấu danh mục & Xu hướng 6 tháng"*, khớp bản lần hai đang chạy.

⚠️ **Hai** màn cũ vẫn còn trong dự án Stitch và đều đã lỗi thời:
`c2a2b615…` *"Thống kê - Xu hướng 6 tháng & Cơ cấu dòng tiền"* (tả A8 #2 đã bỏ —
mức gốc ba lát, drill-down, dropdown chọn một) và `a228fa69…` *"FlowMoney
Analytics Dashboard"*. ⚠️ **`edit_screens` không nghiệm thu được bằng API.** Lượt gọi ngày
2026-09-14 trả về thành công kèm `dom_operations` khẳng định đã sửa tại chỗ,
nhưng **không đổi gì cả**; màn khớp bản lần hai là do **người dùng** bảo Stitch
tạo. Nên: kết quả trả về không chứng minh công cụ đã làm gì, và một màn mới xuất
hiện cũng không chứng minh lời gọi của mình tạo ra nó. Hỏi người dùng.

### 🔐 Xác thực phiên đăng nhập

`checkAuthStatus()` **chỉ** kiểm tra chuỗi token có rỗng hay không — không gọi mạng, không giải mã JWT, không kiểm hạn. Vì vậy có thêm một bước xác minh thật:

- **`AuthRepository.verifySession()`** gọi `GET /auth/profile` — endpoint **duy nhất** thật sự truy vấn CSDL. Cố ý **không** dùng `/auth/me` vì endpoint đó chỉ echo lại payload JWT nên vẫn trả 200 cho tài khoản đã bị xoá.
- Trả về `SessionStatus { valid, invalid, unknown }`. Chỉ **401/404** mới là `invalid`; mọi mã khác kể cả 5xx và mất mạng đều là `unknown` → **không** đăng xuất, giữ cam kết offline-first.
- Việc phân loại lỗi nằm ở **repository**, không phải bloc, vì dự án có **hai class `NetworkException` trùng tên** ở hai file khác nhau — bắt lỗi theo kiểu ở tầng trên rất dễ import nhầm.
- Hai đường phát hiện phiên chết: **lúc mở app** (`_onAuthCheckRequested`) và **đang chạy** (tín hiệu `sessionInvalidStream` từ SyncEngine khi đẩy dữ liệu vỡ khoá ngoại `fk_*_account`).
- `purgeDataForOtherAccounts(idAcc)` xoá dữ liệu cục bộ của tài khoản khác (giữ nguyên danh mục mặc định `idaccount = 0`). Chạy ở **cả hai** đường vào: đăng nhập (`auth_bloc.dart:106`) và khôi phục phiên lúc mở app (`auth_bloc.dart:134`).
- **Không còn fallback `?? 1` ở bất kỳ đâu** *(⚠️ sai tới 2026-09-11 — còn ba chỗ ở màn quản lý danh mục; gỡ nốt cùng ngày, G35, kèm test quét `lib/`)* — `idaccount = 1` là tài khoản admin THẬT, không phải giá trị "chưa biết". Đã gỡ khỏi AuthBloc, `sync_engine.dart` (6 chỗ, G8) và 4 trang UI của bill/goal (G4, nay dùng `core/auth/current_account.dart` *(nay ở `features/auth/presentation/bloc/current_account.dart`, dời 2026-10-10)* trả `int?`).

### ✅ Đã hoàn thành
- Schema PostgreSQL aligned với New_Database.md (migration đã apply)
- SQLite schema (Drift) aligned với backend schema — `schemaVersion` nay là **21** (2026-09-12 tối, cột `Bills.periodEnd` — ân hạn hoá đơn; dòng này từng đứng ở 12 rất lâu; con số đúng luôn nằm ở `AppDatabase.schemaVersion`, đừng chép từ đây)
- Sync engine: thứ tự batch đúng, nhóm danh mục đẩy trước danh mục con
- FK violation fix: `_resolveCategoryId` + step 1b
- Category dedup trong UI
- Ownership mismatch fix
- `repairPendingTransactionsCategoryId` (cat_food → UUID) — **chạy TRƯỚC** dedup
- **Đồng bộ nhóm danh mục hai chiều** (`isGroup` / `idgroup`)
- **Pull không còn ghi đè nguyên hàng**: cả 6 DAO dùng `insertAllOnConflictUpdate`
- **Checkpoint đồng bộ bền vững** giữa các lần mở app, lấy theo `update_at` lớn nhất *(từ G67, 2026-10-08: theo `maxSince` giờ-server)*
- **Đồng bộ định kỳ 15 phút**
- **Phân loại lỗi đẩy dữ liệu** + phát hiện phiên chết
- **Dọn dữ liệu tài khoản khác chạy cả khi khôi phục phiên** *(G6)*
- **Pull đọc cờ xoá của danh mục**, không còn hồi sinh danh mục đã xoá *(G7)*
- **Trạng thái kết thúc phản ánh kết quả thật**: thêm `SyncStatus.authExpired`; chu kỳ còn thao tác hỏng kết thúc ở `error` *(G1)*
- **Giãn cách luỹ tiến** 30s → 1p → 5p → 15p → 60p sau các chu kỳ hỏng liên tiếp *(G2)*
- **Trạng thái thất bại theo từng bản ghi**: `syncRetryCount` / `syncError` / `syncBlockedUntil` trên cả 6 bảng; lỗi vĩnh viễn bị chặn theo THỜI GIAN chứ không loại vĩnh viễn *(G3)*
- **Không còn `?? 1` ở bất kỳ đâu** *(⚠️ sai tới 2026-09-11 — còn ba chỗ ở màn quản lý danh mục; gỡ nốt cùng ngày, G35, kèm test quét `lib/`)*: `_collectPendingOps` dùng thẳng tham số `idaccount` *(G8)*, và 4 trang UI đổi sang `core/auth/current_account.dart` *(nay ở `features/auth/presentation/bloc/current_account.dart`, dời 2026-10-10)* trả `int?` *(G4)*
- **Bỏ mọi nhánh đọc không lọc tài khoản ở tầng UI** và `isLocalDbEmpty` tính theo tài khoản hiện tại *(G4/G5)*
- **`conflict` được giải quyết**: LWW đã phân xử, server thắng → đánh dấu đã đồng bộ thay vì đẩy lại vô hạn *(G9)*
- **Migration `isLocalOnly`** (v7→v8): nhóm danh mục tạo trước 2026-09-02 quay lại được hàng đợi đẩy *(G11)*
- **`AuthInterceptor` không còn xoá token trong im lặng**: phát `sessionExpiredStream`, AuthBloc nghe song song với SyncEngine *(G12)*
- **Hẹn lại chu kỳ đồng bộ bị giãn cách từ chối** *(G13)* — trước đây nhánh chặn chỉ `return`, thay đổi ghi trong lúc giãn cách phải chờ tới lần mở app sau
- **Danh mục cá nhân không còn sinh trùng trên máy mới** *(G14)* — tạo sau lần pull đầu tiên thay vì trước, kèm bước khử trùng lặp dọn hậu quả trên máy đã lỡ tạo
- **Ngân sách hai tab, thang bốn màu, chu kỳ chọn được và "Ngày cụ thể"** (2026-09-04) — migration v11→v12; chi tiết ở mục "💰 Ngân sách" bên dưới
- **Thoát hai vòng lặp đẩy dữ liệu vô hạn** (2026-09-04, commit `71ffc08`)
- **Từ khoá phân loại của backend nay xuống tới client** (2026-09-04) — pull đọc cột `keyword`, tách CSV, gieo vào `CategoryKeywords`; **chỉ gieo khi trống** để không hồi sinh từ khoá người dùng đã xoá
- **Bộ gợi ý danh mục so khớp được tiếng Việt không dấu** (2026-09-04) — NFC + vòng dự phòng bỏ dấu, khớp còn dấu luôn thắng
- **Vi phạm ràng buộc UNIQUE (23505) là lỗi vĩnh viễn** (2026-09-04) *(G16)* — trước đây rơi vào `transient` và đẩy lại ở mọi chu kỳ
- **Ô ghi chú có debounce 300ms và đọc từ khoá bằng một truy vấn gộp** (2026-09-04) — trước đây mỗi ký tự gõ sinh 1+N truy vấn SQLite
- **Hai loại giao dịch (Giao dịch / Chuyển khoản) + tab Vay/nợ ở bảng chọn danh mục** (2026-09-05; ⚠️ thanh đầu màn trở lại **ba đoạn Chi tiêu · Thu nhập · Chuyển khoản** ngày 2026-09-19 theo Stitch — nhưng chỉ là lối vào, luật "chiều tiền suy từ danh mục" dưới đây **giữ nguyên**, xem mục C1–C5 đầu mục 14) — chiều tiền suy từ `classify` của danh mục thay vì từ segment; danh mục vay/nợ có hàng "Chiều tiền" trên form, gợi sẵn theo tên (`suggestDebtDirection`). SQLite **vẫn** lưu `type = chi/thu/transfer` nên hợp đồng đồng bộ, DAO và thống kê không đổi; vay/nợ tính vào tổng thu/chi như thu/chi thường (quyết định có chủ ý, tách ra để dành cho Analytics). Danh sách classify gom về `core/category/category_classify.dart` *(nay ở `features/category/domain/category_classify.dart`, dời 2026-10-10)* thay cho 5 bản chép tay. Kèm sửa 11.11
- **Sổ giao dịch chặn vuốt xoá khoản của mục tiêu và hoá đơn** (2026-09-06) — nguyên tắc: chỉ xoá được ở sổ khi giao dịch là nguồn sự thật duy nhất của hệ quả nó gây ra; khoản nạp/rút mục tiêu còn `current_amount`, khoản trả hoá đơn còn cờ Payed + kỳ kế tiếp, xoá rời chỉ hoàn ví (đã thấy tiến độ MuaXe đứng nguyên sau khi xoá hai khoản nạp). Nhận diện ở `features/transaction/domain/transaction_owner.dart` (`goalId` cục bộ, hoặc tiền tố ghi chú vì hàng kéo từ server không có `goalId`; kể cả dạng cũ "Tích lũy nhận từ …"); hàng tách thành `TransactionListRow` với `confirmDismiss` + SnackBar chỉ đường. Hoá đơn chưa có luồng hoàn tác thanh toán — muốn cho xoá thì phải làm luồng ấy trước
- **Sổ giao dịch hiện danh mục + tên ví** (2026-09-06) — theo bố cục Stitch màn Home: tiêu đề = ghi chú (không có thì tên danh mục), dòng phụ "Danh mục • Ví" hoặc "Ví nguồn → Ví đích" với khoản chuyển, icon/màu của danh mục. Trước đó dòng phụ in thẳng UUID ví và không có danh mục ở đâu. Nội dung dòng tính ở hàm thuần `buildTransactionRowContent()` (`transaction_row_content.dart`), tên tra qua `TransactionLookup` dựng từ `walletDao.watchAll` + `categoryDao.watchAll`. **Phát hiện kèm:** seed backend lưu tên icon ngữ nghĩa (`food`, `bill`, `lend`…) còn ba mapper client chỉ hiểu tên Material → danh mục mặc định kéo về toàn rơi về icon mặc định; nay gom về **một** mapper `core/category/category_visuals.dart` *(nay ở `features/category/presentation/widgets/category_visuals.dart`, dời 2026-10-10)* hiểu cả hai bộ tên, `budget_visuals` và `category_page` uỷ quyền về đó (`category_add_page` còn bản riêng cho bộ chọn icon, chưa gộp)
- **Sổ giao dịch: chi tiết + sửa + lọc/tìm** (2026-09-06). Bấm dòng → `TransactionDetailSheet` (đọc đủ; Sửa/Xoá chỉ với giao dịch thường, khoản mục tiêu/hoá đơn chỉ đọc theo cùng quy tắc `transactionOwnerOf`). Sửa dùng lại `AddTransactionPage` với `initial: EditTransactionArgs` qua `extra` của route `/add` (cùng `id`, `UpdateTransactionEvent`); `TransactionRepositoryImpl.updateTransaction` = hoàn trọn hệ quả cũ rồi áp trọn hệ quả mới lên ví (một đường `_applyBalances(sign)` dùng chung cho thêm/xoá/sửa), ghi đè hàng và đặt lại `pending` + `updatedAt` (LWW server). Lọc: `TransactionFilter` + `applyTransactionFilter` thuần Dart trên danh sách **của kỳ đang xem** (loại, ví — khoản chuyển khớp cả nguồn lẫn đích —, danh mục, tìm ghi chú bỏ dấu, và **khoảng số tiền** từ 2026-09-21); `TransactionFilterBar` chỉ phát filter, trang giữ trạng thái; thẻ tổng tính trên tập đã lọc. ⚠️ Câu này từng ghi *"danh sách tháng của bloc"* — đúng tới 2026-09-21, khi trang bỏ phép buộc-theo-tháng và nguồn dữ liệu thành `watchKhoang(from, to)` với biên `[from, to)`; xem khối đầu mục 14. Trang chủ "Giao dịch gần đây" dùng chung `buildTransactionRowContent`
- **Ngân sách: nhịp chi, trang chi tiết riêng, lịch sử sáu kỳ** (2026-09-06, `0467ffd`). Thẻ trong danh sách thêm dòng "Nên chi X/ngày · còn N ngày" (`domain/budget_pace.dart`: ngày còn lại làm tròn **lên**, tối thiểu 1 khi còn trong kỳ; nhịp chi so với thời gian đã trôi, biên ±5 điểm phần trăm; mọi mốc lấy từ `currentPeriod` nên tháng ngắn và năm nhuận đúng theo). Trang **`/budget/detail/:id`** thay bottom sheet cũ: nhịp chi, sáu cột lịch sử (`domain/budget_history.dart` — `recentPeriods` đi lại đúng phép cắt của `currentPeriod`, kỳ cuối trùng kỳ hiện tại, các kỳ liền nhau không hở), và các khoản chi của kỳ dùng lại `buildTransactionRowContent` + `TransactionDetailSheet` của sổ (Sửa/Xoá đi qua `TransactionBloc`, **không** có đường xoá thứ hai). Đường dẫn là `/budget/detail/` chứ không phải `/budget/:id` vì `/budget/rules` sẽ bị tham số nuốt; đặt **ngoài** shell như trang cấu hình. Kèm sửa lỗi biên: `getExpenses` cắt `date < to` (biên **mở**) dù DAO lấy `<= to`, vì bộ chọn ngày trả 00:00 và khoản ghi ngày đầu kỳ sau từng bị đếm vào cả kỳ trước — đừng "tối ưu" bằng cách gọi DAO trực tiếp
- **Thẻ ngân sách trang chủ đọc dữ liệu thật** (2026-09-06, `13bbd9f`) — trước là placeholder cứng "Ăn uống · Chưa thiết lập". Theo Stitch màn Home: **một** ngân sách, đã dùng / hạn mức, phần trăm, thanh bốn màu, dòng nên chi/ngày. `pickHomeBudget` (hàm thuần, test riêng) chọn ngân sách **đang chạy** có **tỉ lệ** đã chi cao nhất — so tỉ lệ chứ không so số tiền, và bỏ qua ngân sách hết hạn. Bấm thẻ `go('/budget')` vì cùng shell. `home_budget_card_test.dart` là test **đầu tiên** của feature `home`, dựng ở 411dp và bắt tràn bằng `takeException`
- **Lựa chọn "Chặn" (`OverSpending = Stop`) có tác dụng thật** (2026-09-06, `91bde24`) — tồn tại trên form từ 03/09 nhưng không nơi nào đọc. Người dùng chốt: "Chặn" = **hỏi xác nhận** trước khi ghi khoản làm vượt, **không bao giờ từ chối ghi** (tiền đã tiêu thật, không ghi thì ví lệch); "Cảnh báo" = ghi luôn rồi báo. `domain/budget_impact.dart` là nơi **duy nhất** đọc `OverSpending`; ở chế độ sửa trừ số cũ ra trước, không thì báo vượt oan; khoản ngoài kỳ hiện tại không tính. `chuanBiLuu` của `ThemGiaoDichCubit` (trước 2026-10-11: `_saveTransaction` của form) nay **async** (tra `budgetLookup` tiêm được, DI chưa có hoặc tra hỏng thì vẫn ghi) — widget test phải `pumpAndSettle`. Hộp thoại xác nhận nêu số vượt; snackbar sau lưu **không có con số** (banner tối giản)
- **Gợi ý hạn mức** (2026-09-06, `f746a32`; **đổi cửa sổ 2026-09-21**) — form hiện "Bạn chi trung bình X mỗi tháng" dưới ô hạn mức sau khi chọn danh mục, nút "Dùng số này" điền số thô. `BudgetRepository.suggestAmount`: mức chi trung bình **mỗi tháng** của danh mục, suy từ `cuaSoNhinLai` (cửa sổ **cuộn** ≤ 90 ngày, ngắn lại theo tuổi dữ liệu), làm tròn lên bội 10.000; `null` khi cửa sổ không có khoản chi nào **hoặc** tài khoản trẻ hơn 14 ngày — và `null` thì **không hiện gì** vì "trung bình 0 đ" tệ hơn không gợi ý. 🛑 **Bản đầu cắt ba tháng dương lịch đã đóng, và nó CHƯA TỪNG hiện một con số nào trên dữ liệu thật**: giao dịch sớm nhất trong toàn bộ CSDL là 02/09/2026, nên cửa sổ ấy rỗng trên mọi tài khoản suốt từ 2026-09-06. ⚠️ Nhãn cũng đổi theo — nó từng nói *"3 tháng gần nhất"*, câu ấy **đúng trước** lượt sửa và thành lời nói dối ngay sau, và **không ca test nào canh** (chỉ có một ca canh vắng mặt); máy ảo bắt được trên một tài khoản 20 ngày tuổi. Nay nhãn không nêu cửa sổ cố định nào — và từ Task 6 nó còn **nói ra số ngày thật** khi cửa sổ ngắn hơn 90 ngày (*"…mỗi tháng, suy từ 19 ngày gần nhất"*), vì thẻ "Chưa đặt ngân sách" đã hứa đúng câu ấy; cả hai vế đều có ca canh. Form nhận `suggestFor` là callback (form không đọc cubit), có số thứ tự `_generation` chống hai lần tra chồng nhau; `BudgetCubit.suggestAmount` không đổi state để lỗi nhỏ không thay cả trang bằng `BudgetError`
- **Hai giới hạn có chủ ý của đợt ngân sách 06/09:** (1) **Lịch sử kỳ dùng hạn mức HIỆN TẠI cho cả kỳ cũ** (`BudgetPeriodSummary.amount`) — không có nơi nào lưu hạn mức cũ, muốn đúng phải có bảng lịch sử hạn mức ở backend; đổi hạn mức là các cột cũ đổi vạch theo. (2) **Stitch chưa có** màn chi tiết ngân sách, và màn Home lẫn màn danh sách cũng chưa vẽ dòng "nên chi/ngày" — người dùng chọn làm theo design system trước, vẽ Stitch sau; không tạo màn Stitch bằng MCP
- **Hoá đơn: gỡ lời hứa suông, bốn nhãn trạng thái đúng nghĩa, hai tab** (2026-09-06). Form Thêm có công tắc "Tự động tạo giao dịch — Thanh toán khi đến hạn" **bật sẵn** gắn vào một biến không lưu ở đâu: không cột, không bộ chạy nền — đã gỡ hẳn (làm thật là quyết định sản phẩm, không phải việc dọn lỗi). Danh sách sai bốn chỗ cùng lúc: hoá đơn **đã quá hạn** mang nhãn "SẮP ĐẾN HẠN" với vạch màu **xanh lá của khoản thu**, hoá đơn thật sự sắp đến hạn không có nhãn nào, thanh tiến độ là hằng số `0.66`, và tổng tiền gộp cả kỳ tháng sau (máy thật hiện 183.000 đ trong khi tháng này chỉ nợ 60.000 đ). Bốn trạng thái suy ở `domain/bill_status.dart`, ngưỡng "sắp đến hạn" **dùng lại `billLeadDays`** của bộ luật thông báo (⚠️ từ 2026-09-12 là **năm** — thêm `skipped`; xem khối "Bỏ qua kỳ hoá đơn" bên dưới). Thêm hai tab (mỗi kỳ là một hàng mới nên lịch sử đã trả trôi lẫn vào giữa hoá đơn đang chờ), dòng "Danh mục • Ví" kèm icon danh mục, và ví của hoá đơn được gợi sẵn khi trả
- **Hoá đơn: `payStatus = 'Overdue'` gỡ được** (2026-09-06). `markOverdue` chỉ có chiều Pending → Overdue; form Sửa đẩy hạn ra tương lai thì cờ ở lại vĩnh viễn, và cột này **có đi đồng bộ** nên Admin-web đọc sai — dữ liệu thật 06/09 có hai hoá đơn mang 'Overdue' với hạn ở tương lai. Nay đi cả hai chiều, mỗi chiều vẫn có điều kiện trạng thái để không tạo vòng lặp đẩy
- **Hoá đơn: trả theo số tiền thật của kỳ, và hoàn tác được** (2026-09-06, **schema v16**). Bảng thanh toán hỏi số tiền (điền sẵn số của hoá đơn) rồi mới chọn ví; giao dịch, ví và bản ghi hoá đơn cùng nhận số đó, kỳ kế tiếp kế thừa nó. `undoPayment` hoàn trọn ba hệ quả trong một transaction: trả tiền về **đúng ví đã trừ với đúng số đã trừ** (đọc từ giao dịch, không từ hoá đơn), xoá mềm khoản chi, gỡ kỳ kế tiếp. Hai cột **cục bộ** mới `transactions.billId` và `bills.generatedFromBillId` là hai đầu của sợi dây ấy — không suy dữ liệu cũ từ tiền tố ghi chú, vì đoán trượt nghĩa là hoàn tiền bằng một khoản chi **khác** của người dùng; khoản trả ghi bằng bản cũ bị từ chối kèm lý do rõ
- **Ba trang hoá đơn có widget test lần đầu** (2026-09-06). Tầng dưới có chín tệp test còn ba trang thì không có gì — đó là lý do công tắc giả và bốn nhãn sai sống lâu như vậy. Dựng ở 411dp làm lộ ngay **sáu chỗ tràn bố cục** chưa ai từng thấy (bốn ở form Thêm, hai ở danh sách), vì bộ test và skill `chay-app` đều chạy Chrome 1280px
- **Một thanh chọn chu kỳ dùng chung** (2026-09-06, `4127f39` + `3564948`). `SegmentedChoice<T>` ở `shared/widgets/segmented_choice.dart` thay ba bộ chọn viết tay: form Thêm **và** form Sửa hoá đơn (form Sửa bỏ `DropdownButtonFormField`), form ngân sách (từng là `Wrap` hai ô mỗi hàng; nay năm ô một hàng, "Ngày cụ thể" = `null` có key `budget-cycle-null`), hai thanh của form mục tiêu (giữ màu thu). Hình dạng theo Stitch "Thêm Mục Tiêu Tiết Kiệm"; Stitch ngân sách vẽ ô viền rời và Stitch "Chỉnh sửa Hóa đơn" vẽ chip tròn — cả hai được thay bằng thanh phân đoạn để đồng nhất, **có chủ ý**. Lỗi "`Container` có `alignment` mà không có kích thước thì giãn hết ràng buộc" nay chỉ còn một chỗ để tái phát, có test canh ở widget. Đã xem cả bốn form ở 411dp trên máy ảo
- **Dữ liệu: hai hoá đơn tài khoản 10 trỏ danh mục đã xoá mềm** — đã sửa 2026-09-06 **qua form Sửa trên máy ảo** (trỏ lại "Chi khác" mặc định) để đi đúng đường đồng bộ, không UPDATE thẳng PostgreSQL; truy vấn đọc xác nhận cả hai trỏ vào hàng còn sống
- **Hoá đơn: tự động thanh toán** (2026-09-06 chiều, **schema v17**). Người dùng chọn bản đầy đủ thay vì nút "Trả ngay"; ba lựa chọn đã chốt: trừ từ **ví thanh toán của hoá đơn** (một cột cục bộ `bills.autoPayEnabled`, không cần cột ví hay "lần chạy cuối" — mỗi kỳ là một hàng, cờ đã trả là chốt chống trả hai lần), mở app muộn thì **trả bù trần 3 kỳ/hoá đơn/lượt**, trả **bất kỳ lúc nào trong ngày đến hạn**. `BillAutoPayRunner` chạy trong `NotificationScanner.scan()` sau `markOverdue` và trước khi nạp hoá đơn, đi qua `payBill` hiện có với `occurredAt = dueDate` (khoản bù mang ngày của kỳ) nên hoàn tác vẫn chạy. Hai loại thông báo `billAutoPaid`/`billAutoPayFailed` nhóm `bill`, khoá theo kỳ, `createdAt` = lúc quét. Công tắc **tắt sẵn** trên cả hai form. ⚠️ Dòng phụ dưới nó từng là "chỉ nên bật trên một thiết bị", vì cột khi ấy **cục bộ** nên hai máy cùng bật, cùng offline là **hai** khoản chi. ✅ **Hết từ 2026-09-13 (bước 12):** `auto_pay` đi qua đồng bộ nên công tắc là thuộc tính của *hoá đơn*, và rủi ro hai khoản chi đóng bằng ba mảnh — `auto_pay` đồng bộ + `chanTraHaiLan` phía server + `BillPaymentConflictResolver` phía client; xem khối "Bước 12" cuối mục này. Đã kiểm trên máy ảo: hoá đơn hạn hôm nay được trả ngay ở lượt quét sau khi lưu, thông báo và PostgreSQL khớp. Spec: `docs/superpowers/specs/2026-09-06-bill-auto-pay-design.md` (thư mục bị gitignore, đã `git add -f`)
- **Hoá đơn: ngày trả, ghi chú lần trả, trang chi tiết** (2026-09-06 tối, `77a70bc`…). Năm việc chốt sau khi so với Money Lover/Wallet, làm theo thứ tự: (1) tab "Đã thanh toán" (⚠️ đổi tên thành **"Lịch sử"** ngày 2026-09-12) ghi "Trả dd/MM/yyyy" từ khoản chi (`BillLoaded.payments`, không đoán khi thiếu) và chạm mở `TransactionDetailSheet`; (2) bảng thanh toán hỏi **ngày trả** (chặn tương lai) → `payBill(occurredAt:)`; (3) **trang chi tiết `/bills/:id`** với "Lịch sử các kỳ" theo `generatedFromBillId` (`chuoiKyCua`), nút trả/hoàn tác/sửa/xoá, mở từ dòng chưa trả; (4) "bỏ qua kỳ này" **chưa làm** lúc ấy, viết việc E xin backend nhận `Pay_status = 'Skipped'` (✅ 2026-09-11 backend nhận; ✅ **client xong 2026-09-12** — khối "Bỏ qua kỳ hoá đơn" bên dưới); (5) ghi chú riêng mỗi lần trả nối SAU tiền tố `kGhiChuTraHoaDon`. Nhãn/màu trạng thái và ba luồng thao tác tách ra `widgets/bill_status_visuals.dart`, `widgets/bill_actions.dart`. **Bẫy đắt nhất:** `watchBills().asyncMap(...)` dưới FakeAsync nuốt `done` → `bloc.close()` treo → widget test đứng 10 phút/test; đã thay bằng `emit.onEach` + đọc riêng (mục 6.6 `BILL_DOCUMENTATION.md`)
- **Bảng thanh toán hoá đơn bố cục lại theo ý người dùng** (2026-09-06 tối): khối thông tin hoá đơn ở trên, dưới cùng một nút "Thanh toán bằng <ví của hoá đơn>" kèm "Chọn ví khác" (ví mặc định = ví của hoá đơn → ví có cờ mặc định → ví đầu danh sách), thay cho danh sách ví phải chọn; khối thông tin sau đó mở rộng đủ như trang chi tiết (trạng thái, còn/quá hạn N ngày, kỳ, chu kỳ, danh mục, ví, nhắc trước, tự trả, ghi chú) vì người dùng thấy bản đầu "khá ít". Đã xem trên máy ảo 411dp
- **Thông báo: sáu việc sửa sau một lần kiểm toàn diện** (2026-09-06 tối muộn). Bản kiểm so hệ thống hiện có với Money Lover, MISA, YNAB, Rocket Money và Monarch; sáu chỗ hỏng được sửa, xếp theo mức nghiêm trọng:
  1. **Vòng quét bị buộc vào một sự kiện MẠNG trong một app offline-first** (`6b8194b`). `NotificationScanner` chỉ quét khi `SyncEngine` phát trạng thái `isTerminal`, nhưng khi mất mạng `_runSync()` thoát sớm ở `SyncStatus.pending` — **không** phải trạng thái kết thúc. Cả một phiên offline vì thế không sinh thông báo nào, `markOverdue` không chạy, và vì hai bộ tự chuyển tiền nằm **bên trong** `scan()` nên **hoá đơn bật tự trả cũng không được trả**. Nay có ba mốc, hai trong ba không cần mạng: `start()` quét ngay, `AppLifecycleState.resumed`, và mốc đồng bộ cũ. Nguồn vòng đời là `core/notification/app_lifecycle_watcher.dart` — file duy nhất trong vùng này chạm `WidgetsBinding`
  2. **Chạm thông báo hệ điều hành không đi đâu cả** (`72c86ef`) — `onDidReceiveNotificationResponse` là callback **rỗng**. Nay `deeplinkTuDedupeKey()` suy route từ chuỗi khoá (bản sao có chủ ý của cột `deeplink`, vì ở **cold start** hàng chưa tồn tại trong SQLite), `NotificationTapRouter` là nơi duy nhất điều hướng, chặn trùng đúng một lần khi Android đẩy cùng cú chạm bằng cả hai đường, và **giữ lại** cú chạm nếu chưa đăng nhập. `FlowMoneyApp` thành `StatefulWidget` — tiện thể sửa một lỗi sẵn có: `createRouter()` bị gọi trong `build()` nên mỗi lần dựng lại là một `GoRouter` mới
  3. **Tắt nhóm làm im luôn cảnh báo tiền rời ví** (`dfb8721`). Bốn loại `billAutoPaid`/`billAutoPayFailed`/`goalAutoDeposited`/`goalAutoDepositFailed` nay đi qua `luonBao()` bất kể công tắc nhóm — "đừng nhắc tôi hoá đơn sắp tới hạn" và "đừng cho tôi biết app vừa rút tiền của tôi" là hai câu khác nhau. Lối thoát vẫn là công tắc tổng
  4. **Giờ im lặng, gộp thông báo Android, hoàn tác vuốt xoá** (`8c91c32`, schema không đổi). Giờ im lặng **tắt sẵn**, lưu bằng số phút từ nửa đêm nên khoảng vắt qua nửa đêm đúng; chỉ chặn bước bắn ra ngoài. Gộp: `khoaNhom` + bản tóm tắt id **âm** (`osScheduledId` luôn trả 0..2³¹−1), **chỉ Android**. `NotificationDao.khoiPhuc()` + SnackBar hoàn tác — cần thiết vì hàng đã xoá vẫn giữ chỗ chống trùng nên vuốt nhầm là mất vĩnh viễn
  5. **Công tắc quyền nói dối** (`0a4d3c2`). Quyền bị thu hồi trong Cài đặt máy thì công tắc vẫn sáng. `OsNotifier.daCoQuyen()` là câu **hỏi**, khác câu **xin**; hiển thị là `osBat && _coQuyenOs` nhưng `osBat` trong kho **giữ nguyên**, nên cấp lại quyền là chạy lại ngay
  6. **Một dòng nhật ký cho mỗi lượt quét** (`63a043e`) — trước đó vòng quét im lặng hoàn toàn, không phân biệt được "đã quét, không có gì" với "không quét lần nào"
  > Đã kiểm trên `emulator-5554`: quét chạy trong chế độ máy bay, chạm thông báo mở đúng màn cho cả route trong shell (`go`) lẫn ngoài shell (`push`), hoàn tác đưa hàng trở lại, công tắc quyền đúng cả hai chiều. **Việc còn lại phần lớn là thuần client** — bảng `AppNotifications` cục bộ và không nằm trong `SyncEntityType`, nên chỉ có cảnh báo giao dịch ngân hàng/OCR và thông báo bảo mật là thật sự chờ backend. ⚠️ Câu trong ngoặc ở bản trước — "kênh Socket.io chưa xác thực" — **đã lạc hậu**: backend sửa 2026-09-07, client nối 2026-09-09
- **Thông báo: ba việc treo cuối cùng nay đã nhìn tận mắt** (2026-09-07, chỉ kiểm và cập nhật tài liệu, không đổi mã). (1) **`khoaNhom`** — bằng chứng quyết định là bảng nhóm→tóm tắt của hệ điều hành trỏ vào bản tóm tắt **id −1 của app**, tức nhóm do app cầm chứ không phải `AUTOGROUP_SUMMARY` của Android 16; `mSoundNotificationKey` trỏ về thông báo thật nên `GroupAlertBehavior.children` chạy đúng. (2) **Nổ khi app đóng hoàn toàn** — tiến trình bị `am kill`, `pidof` rỗng, rồi `ActivityManager: Start proc … for broadcast {…ScheduledNotificationReceiver}` với **0 dòng `I/flutter`**. (3) **Giờ im lặng** có đối chứng: cùng luật `walletNegative`, bật thì 2 hàng vào app / **0** thông báo hệ điều hành, tắt thì 1 hàng / **1** thông báo. Ba cái bẫy mới ghi vào `NOTIFICATION_FEATURE.md` mục 8: lịch dùng `inexactAllowWhileIdle` có **cửa sổ trễ 1 giờ** nên nhảy đồng hồ tới đúng giờ hẹn thì **không nổ**; `am force-stop` huỷ sạch lịch nên phải dùng `am kill`; và trước khi nhảy đồng hồ phải đối chiếu mốc ấy với hạn hoá đơn + kỳ trích mục tiêu, vì `scan()` chạy ngay khi app quay lại tiền cảnh (tổng số dư trước/sau đều 8.890.081đ)
- **Thông báo: cảnh báo số dư ví thấp, và ví nợ ra khỏi cảnh báo ví** (2026-09-07, `80fa0cb` + `2a88dc6`, **schema không đổi**). ⚠️ **Vế "ví nợ ra khỏi cảnh báo" đã bị GỠ ngày 2026-09-09** cùng lúc với việc thu loại ví về ba — loại `debt` không còn thì chốt ấy không còn chỗ bám; xem mục ngay dưới và bẫy ở `NOTIFICATION_FEATURE.md`. Trước bản này app chỉ báo khi ví đã **âm** — tức là đã muộn. Loại thứ 14 `walletLowBalance`, nhóm `system`, khoá theo ngày như `walletNeg`. Ngưỡng là `NotificationPrefs.nguongSoDuThap` (đơn vị đồng, **cục bộ**, không đồng bộ), và **`0` vừa là ngưỡng vừa là công tắc**: một cặp công tắc-cộng-số biểu diễn được trạng thái vô nghĩa "bật nhưng ngưỡng bằng 0", còn một con số thì không. Mặc định `0` để mọi bản ghi có sẵn — vốn đều thiếu trường này — rơi về **tắt**, cùng lý lẽ với giờ im lặng. Giao diện là **danh sách chọn sẵn** (Tắt · 50k · 100k · 200k · 500k · 1tr · 2tr) chứ không phải ô nhập tiền, theo đúng lý lẽ đã ghi sẵn ở `_hangSoNgay`: gõ tay mở đường cho những giá trị mà `NotificationPrefs` lặng lẽ quy về `0`, và người dùng chỉ thấy con số của mình biến mất. **Đổi hành vi có chủ ý:** ví loại `debt` nay không sinh cảnh báo ví nào cả, kể cả `walletNegative` — ví nợ mang số dư âm là đúng bản chất của nó, trước đây nó bị nhắc lại mỗi ngày cho tới khi trả hết nợ. Thứ tự loại trừ trong `_walletCandidates` là thứ giữ cho mỗi ví ra **một** thông báo: số dư âm cũng thoả điều kiện "dưới ngưỡng". Đã xem trên `emulator-5554` ở 411dp
- **Kiểm lại danh sách việc thông báo còn lại** (2026-09-07). Một mục hoá ra **đã xong từ trước**: "ngưỡng cảnh báo ngân sách chỉnh được" — giao diện có sẵn ở `budget_form.dart:320-346`, nạp/lưu/kiểm hợp lệ đủ, vào được từ `/budget/rules` cả khi tạo lẫn khi sửa, và có `budget_form_threshold_zero_test.dart`. Con số "cứng 70/90%" mà danh sách nhắc tới là **thang màu** `_cautionAt`/`_criticalAt` ở `budget_visuals.dart`, do người dùng chốt 2026-09-04 và cố ý toàn cục — hai việc khác nhau bị gộp nhầm. ⚠️ **Đính chính 2026-09-07 (chiều):** bản trước của dòng này viết rằng khoá chống trùng dùng `budgetHealthOf().name` là "một chỗ hỏng chưa ai ghi" — **sai cả hai vế**. Việc leo lên một bậc mới sinh thêm thông báo là **thiết kế có chủ ý** và có test canh (`notification_rules_test.dart`, ca *"ĐỔI khi leo lên một bậc mới"*), với lý lẽ *"mỗi bậc được nhắc đúng một lần trong kỳ; không phân biệt bậc thì người dùng chỉ được báo ở mốc 70% rồi im lặng cho tới lúc vượt hẳn"*. Vế "không test nào phủ ngưỡng dưới 70%" cũng sai: chính ca test ấy dùng `nguongPhanTram: 60` (dòng 131–134). Bài học: mã sản phẩm cho biết code **làm gì**, chỉ test mới cho biết nó **định làm gì** — đọc mã test trước khi kết luận là lỗi
- **Danh mục mặc định thành bản sao riêng của từng tài khoản** (2026-09-07, `2c1055e`…`5120b16`, **schema không đổi**). Trước đây mọi tài khoản dùng chung 18 hàng mặc định của backend; chúng không đồng bộ và không thuộc về ai, nên người dùng **không sửa, không đổi tên, không xoá** được. Nay `DefaultCategorySeeder` chạy **sau mỗi lần pull** và tạo bản sao cho từng danh mục mặc định mà tài khoản **chưa từng** có bản cùng (tên chuẩn hoá, `classify`) — **tính cả hàng đã xoá mềm**. Ba chữ ấy là khác biệt **duy nhất** với `ensureMissing()` cũ, thứ đã sinh ra G16; bỏ chúng đi là danh mục vừa xoá mọc lại ở mỗi lần mở app. Bản sao mang `isDefault = false`, UUID mới, giữ icon/màu, **chép cả từ khoá**, và **không** kế thừa nhóm. Dữ liệu cũ trỏ vào bản mặc định được **dời trước**, ẩn sau (lỗi 11.6). Năm truy vấn hiển thị bỏ nhánh `idaccount = 0`; **`getNamesInUse` vẫn đếm** hàng mặc định (quy tắc trùng tên) và **`purgeDataForOtherAccounts` vẫn giữ** chúng (đó là cái khuôn). `foldIntoBackendDefaults()` bị gỡ vì chạy ngược chiều. Từ khoá nay **đẩy được lên backend** — cột `Keyword` và `/sync/push` đã sẵn từ trước, thiếu đúng payload phía client. **G10 đóng theo** mà backend không phải làm gì. Đã kiểm trên `emulator-5554`: tạo 13 bản sao, đẩy `36/36 succeeded`, server có 15 danh mục riêng kèm từ khoá, bộ mặc định vẫn nguyên 18. ⚠️ Máy ảo bắt được một lỗi mà bộ test không thấy: sau khi seed **không ai hẹn đồng bộ**, hàng nằm `pending` tới lần khởi động nguội sau — đã sửa (`5120b16`). ⚠️ Hai giới hạn còn: bản sao chỉ đầy đủ khi **bộ mặc định cục bộ** đầy đủ (pull tăng dần — server 18, máy kiểm tạo 13), và **màu không có cột trên server** (`CATEGORY_COLOUR_COLUMN.md`) — ⚠️ 2026-09-11: server nay có cột `category.Color`, nhưng màu vẫn không đi qua đồng bộ vì client gửi và đọc khoá `colour` còn server dùng `color` (G24) — ✅ sửa cùng ngày, khối "Sửa khoá màu danh mục" mục 14
- **Trung tâm thông báo: lọc, phân trang, đánh dấu chưa đọc** (2026-09-07 tối, **schema không đổi**, chỉ hai file mã). Trước bản này trang `/notifications` đọc thẳng `watchFeed(idaccount)` với mặc định 50 hàng và không có bộ lọc nào — thông báo thứ 51 không xem lại được trong khi bảng giữ dữ liệu 90 ngày. Nay `watchFeed` nhận thêm `kinds` và `chiChuaDoc`, trang có dải sáu chip (Tất cả · Chưa đọc · Hoá đơn · Ngân sách · Mục tiêu · Hệ thống) cuộn ngang, tải 20 hàng một lần kèm nút "Tải thêm", và **nhấn giữ** một mục để đảo cờ đã đọc — đường quay lại cho nút "Đọc tất cả", vốn đọc hộ cả những mục người dùng chưa kịp xem. Lý do của từng quyết định (vì sao DAO nhận `List<String>` chứ không phải `NotificationGroup`, vì sao `null` khác danh sách rỗng, vì sao không dùng truy vấn `COUNT`) ở **mục 4.6 `docs/NOTIFICATION_FEATURE.md`**. Đã xem trên `emulator-5554` ở 411dp: dải chip không tràn và cuộn tới được cả sáu, lọc "Hoá đơn" thu 6 mục xuống 2, nhấn giữ đảo đúng cả hai chiều. ⚠️ **Phân trang chưa nhìn tận mắt** — tài khoản kiểm thử chỉ có 6 thông báo còn trang đầu tải 20, nên nút "Tải thêm" không có cớ xuất hiện; nó chỉ được phủ bằng widget test. ⚠️ Bẫy mới, đã ghi vào **7.10 mục 4**: `longPress` kích hoạt luôn `onTap` khi widget chưa có `onLongPress`, nên một test nhấn giữ chỉ kiểm trạng thái CSDL có thể **xanh giả**
- **Thông báo: nhắc ghi chép hằng ngày** (2026-09-07 tối, **schema không đổi**). Loại nhắc duy nhất trong app suy từ việc **không có** dữ liệu — và cố ý **không phải** một `NotificationKind` nào cả. (Lúc viết dòng này bảng có 14 loại; nay là **16** — `goalMilestone` thêm 2026-09-08, `weeklySummary` thêm 2026-09-09. Con số đổi, lý lẽ dưới đây thì không.) Lý do: mười bốn loại kia là *bản ghi* một việc đã xảy ra và người dùng đọc lại chúng trong trung tâm thông báo, còn lời nhắc này chỉ có nghĩa khi họ **đang không mở app**; lúc mở ra xem thì nó đã hết lý do tồn tại. Nên nó **không sinh hàng nào** trong `AppNotifications` và sống hoàn toàn trong `ReminderScheduler` — nguồn ứng viên **thứ ba** bên cạnh hoá đơn và mục tiêu. Mỗi lượt `resync()` đặt **ba lịch rời** (hôm nay + hai ngày kế) vào giờ người dùng chọn, **bỏ qua hôm nay nếu đã có giao dịch**. Ba lịch rời chứ không phải một lịch lặp `DateTimeComponents.time`: lịch lặp chỉ tốn một suất nhưng **không bỏ qua được ngày nào**, nên nó nhắc cả những hôm người dùng đã ghi rồi. Ba ngày vì trần 50 tính trên **tổng mọi** nguồn (ba lúc ấy; **bốn** từ 2026-09-09, khi Tổng kết tuần thêm vào) và phép cắt sắp theo thời gian — lịch hằng ngày luôn gần nhất nên nó *thắng* nhắc hoá đơn, mà hoá đơn là tiền còn nhắc ghi chép là thói quen. Đầu vào mới: `TransactionDao.getLastTransactionDate()`; `null` = chưa từng ghi = **vẫn nhắc**. Ba trường mới trong `NotificationPrefs` (**cục bộ**, không đồng bộ), **mặc định TẮT**, giờ **riêng** mặc định **20:00** — không dùng chung `gioNhac` (08:00, của hoá đơn), và giờ im lặng **không chặn** nó. Chạm vào mở thẳng **`/add`**. Lý do đầy đủ ở **mục 4.7 `docs/NOTIFICATION_FEATURE.md`**. 28 test mới. **Đã đo trên `emulator-5554`** (đồng hồ máy ảo 21:34): bật → đúng hai lịch 20:00 cho 08/09 và 09/09, lịch hôm nay bị bỏ vì đã trôi qua; tắt → cả hai biến mất; bật lại → cả hai trở về; bốn lịch hoá đơn 08:00 nguyên vẹn suốt ba lượt. ⚠️ **Đổi tuỳ chọn không đặt lại lịch ngay** — lịch chỉ theo kịp ở lượt quét sau; đây là hành vi **có sẵn**, đúng vậy với `gioNhac` từ trước, nhưng trên máy thật nó trông hệt một lỗi
- **Thông báo: nút hành động trên thông báo hệ điều hành** (2026-09-07 tối, **schema không đổi**). Hai nút trên nhắc hoá đơn: **"Trả ngay"** mở thẳng trang chi tiết hoá đơn ấy, **"Hoãn 1 ngày"** dời lịch 24 giờ **hoàn toàn trong isolate nền**, không mở app. ⚠️ **Cố ý KHÔNG có nút "Đã trả"**: `payBill` chuyển tiền thật (tạo giao dịch, trừ ví), và chạy nó trong isolate nền là chuyển tiền ở nơi không có giao diện, không xác nhận ví, không chỗ báo lỗi — đi ngược đúng nguyên tắc đã chốt cho hai chỗ tự chuyển tiền còn lại. Ai muốn một chạm là trả thì đã có `autoPayEnabled`. Mọi phép quyết định nằm ở `notification_actions.dart` (file thuần, không import plugin — bẫy 7.7 cộng với việc `flutter test` không dựng được isolate nền). Lý do đầy đủ ở **mục 4.8 `docs/NOTIFICATION_FEATURE.md`**. 23 test mới.
  > **Ba lỗi chỉ máy thật mới thấy, cả ba đều im lặng** — đây là ví dụ mạnh nhất từ trước tới nay cho quy tắc "đụng giao diện/điều hướng thì phải chạy máy ảo":
  > 1. **Thiếu `ActionBroadcastReceiver` trong `AndroidManifest.xml`.** Nút hiện đúng, `dumpsys notification` báo `actions=2` với `PendingIntent` đúng kiểu, nhưng không tiến trình nào nhận. Plugin **không tự khai báo** receiver này. Nay có `android_manifest_receivers_test.dart` canh **cả ba** receiver — vùng mà `flutter test`, `flutter analyze` và `flutter build apk` đều không nhìn thấy. Xem bẫy **7.11**.
  > 2. **`resync()` huỷ mất lịch vừa hoãn.** Lý lẽ "cùng khoá nên sống sót" **sai**: nhánh bỏ qua ấy chỉ chạy cho lịch resync *muốn*, mà hoá đơn chỉ được muốn khi mốc nhắc còn ở tương lai — trong khi chỉ hoãn được **sau khi** thông báo đã nổ. Sửa bằng tập `khongHuy` trong `resync()`.
  > 3. **"Trả ngay" ở cold start mở nhầm danh sách.** Một cú bấm có **hai** đường vào; `payloadKhoiDong()` *(tên cũ — B5a 2026-09-29 đổi thành `chamKhoiDong()`)* đọc `payload` mà bỏ qua `actionId`. Nay cả hai gọi chung `khoaSauChamNut()` *(từ B5a: gọi ở router, `NotificationTapRouter._thucHien`)*.
- **Thông báo: badge số trên icon app** (2026-09-08, **schema không đổi**). `BadgeUpdater` nghe `watchUnreadCount` rồi đẩy sang `OsNotifier.datBadge()`; `NotificationScanner` **sở hữu** vòng đời của nó (`auth_bloc` đã có bốn chỗ start/stop, một lối song song là bốn chỗ nữa phải nhớ). Hai method mới trên interface: `activeIds()` và `datBadge()`. ⚠️ **Huỷ CHỌN LỌC, tuyệt đối không dọn sạch khay**: chỉ huỷ id suy từ `dedupeKey` của hàng đã đọc/đã xoá mềm, vì lịch hoá đơn nổ lúc app đóng và nhắc ghi chép hằng ngày **nằm trên khay mà bảng không biết** — số chưa đọc bằng 0 KHÔNG có nghĩa là khay phải trống. Và **không bao giờ `cancelAll()`**: nó cuốn theo cả lịch đang chờ trong AlarmManager. Lý do đầy đủ ở **mục 4.9 `docs/NOTIFICATION_FEATURE.md`**. 11 test mới.
  > ⚠️ **Đo trên máy thật đã sửa lại chính lời hứa ban đầu:** con số **gần như không bao giờ hiện trên Android** — nó nằm trên bản tóm tắt nhóm, mà Android **tự gỡ bản tóm tắt khi nhóm chỉ còn một thông báo con**, và một là số lượng thường gặp nhất. Khay trống thì `datBadge(6)` chạy trót lọt mà không hiện gì cả. Nên trên Android badge thực chất là **chấm**, suy từ *thông báo đang trên khay* chứ không từ số chưa đọc; con số chỉ có nghĩa cho iOS và cho launcher nào vẽ được. Phần người dùng thấy vẫn đúng: **đọc hết trong app thì chấm tắt**.
  > **Bằng chứng** (`emulator-5554`, Pixel Launcher): tạo hoá đơn tuần hạn 10/09 → `[BadgeUpdater] badge=7, khay=2, đã huỷ=0` và **icon có chấm**; bấm "Đọc tất cả" → `badge=0, khay=1, đã huỷ=1`, `dumpsys notification` còn **0** record của app, **chấm tắt**.
  > Bài học kèm theo: `catch` **câm** ở `dongBo()` suýt dẫn tới kết luận sai rằng code không chạy — mất một vòng dựng lại APK. Nay nó ghi `debugPrint`, và chính dòng log ấy phân định được "không chạy" với "chạy đúng nhưng Android không vẽ".
- **Mục tiêu: lịch sử tích luỹ cắt 5 dòng, phần còn lại vào bảng có bộ lọc** (2026-09-08, **schema không đổi**). Người dùng hỏi phần lịch sử có quá dài không. Đo: 11 khoản cuộn hết trong **2 cú vuốt** — chưa dài, nhưng danh sách **không có trần** (`itemCount: txs.length`), và một mục tiêu trích hàng ngày chạy hai năm là **730 dòng**. Nửa kỹ thuật không nhìn màn hình mà thấy được: `shrinkWrap` + `NeverScrollableScrollPhysics` trong `SingleChildScrollView` của cả trang tức **dựng mọi dòng cùng lúc, không ảo hoá** — trên một trang mà từ hôm nay vẽ lại mỗi lượt đồng bộ. Nay trang giữ **5 dòng**, phần còn lại vào một **bottom sheet** có vùng cuộn riêng, kèm **hai bộ lọc giao nhau**: chiều tiền và khoảng thời gian. 18 test mới.
  > Nút **"Xem tất cả"** từng bị gỡ ngày 2026-09-06 vì nó có `onPressed: () {}`. Lý lẽ ấy nói về một nút **rỗng**, không nói rằng danh sách phải hiện hết mãi mãi — nay nút quay lại và **làm thật**. Đây là ca đúng mẫu bài học đã lưu: một quyết định có chủ ý chỉ chứng minh ai đó đã cân nhắc MỘT tình huống.
  > ⚠️ **Không có bộ lọc "tay / tự động"**, và đó là giới hạn của **dữ liệu**: `GoalAutoDepositRunner` gọi đúng `depositToGoal` với đúng tiền tố ghi chú của khoản nạp tay nên hai loại giống hệt nhau trên mọi cột. Sự giống nhau ấy **có chủ ý** (mục 3.12) — nhờ nó `laKhoanRutKhoiMucTieu` đọc đúng chiều cho cả hai. Muốn phân biệt phải thêm **cột mới**; **đổi tiền tố ghi chú là cách sai**, nó đâm thẳng vào bẫy 4.2.
  > ⚠️ Bảng là **bottom sheet chứ không phải trang mới**: mọi route mới đều phải trả lời câu hỏi *có nằm trong `StatefulShellRoute` không* (bẫy 7.8), còn bottom sheet không đụng router.
  > **Một test xanh oan đã bị bắt.** Ca "biên tính theo ngày" viết lần đầu **không thật sự canh điều nó nói** — chỉ lộ ra khi dựng bản sai có chủ ý, và bản sai ấy chạy qua nó trót lọt. Đã viết lại để test đúng ca *khoản lúc rạng sáng ngày biên*. Đây là lần thứ hai trong ngày kỹ thuật này lộ ra test vô dụng.
  > **Đã kiểm trên `emulator-5554`**: trang chi tiết còn đúng 5 dòng kèm nút "Xem tất cả"; bảng mở ra hiện **"11 khoản · đã gửi 2.201.000 đ"**, hai dải chip, 0 pixel vàng; chọn "Đã rút" ra rỗng kèm câu giải thích (MuaXe thật sự không có khoản rút nào), và "Đã rút" + "30 ngày" giao nhau đúng.
- **Mục tiêu: hộp dự báo hết ngoại suy, và khối "Cấu hình" trên trang chi tiết** (2026-09-08, **schema không đổi**). Người dùng báo trang chi tiết **thiếu nội dung**. Đo lại thì phát hiện **một lỗi thật** nằm ngay trên màn hình ấy: mục tiêu `MuaXe` tạo 05/09, xem 08/09, đã tích 1.101.000 đ, chu kỳ tháng → hộp dự báo hiện *"đang tích **11.010.000 đ** mỗi tháng"* — gấp mười lần tổng đã tích được cả đời mục tiêu — kèm dự báo hoàn thành ngay tháng ấy cho một mục tiêu hạn 2028. Số học đúng (`1.101.000 / 3 ngày × 30`), cái sai là **ngoại suy**: phép chặn cũ chỉ có `soNgayDaQua <= 0`, tức chỉ đỡ phép chia cho 0 chứ không đỡ việc bịa ra một nhịp. `_duCuaSo` nay đòi **ít nhất nửa chu kỳ**, và ngưỡng tính **theo chu kỳ** chứ không phải một số ngày cứng. 20 test mới.
  > Còn lại thì trang **không thiếu dữ liệu — nó thiếu chỗ hiển thị**. Bốn thứ của khối `GoalConfigCard` đều nằm sẵn trên `GoalEntity`: hạn chót + `daysLeft` (**không nơi nào gọi** trước đó), `isBehindSchedule` (chỉ dùng cho thông báo), tên ví tích luỹ (chỉ dùng cho hộp thoại), và **trích tự động** (không hiện ở đâu).
  > ⚠️ **Dòng trích tự động là chỗ nghiêm trọng nhất:** app tự chuyển tiền mỗi kỳ mà trang chính của mục tiêu không nói gì, phải mở trang Sửa mới biết. Với một tính năng chuyển tiền lúc người dùng vắng mặt thì đó là chỗ im lặng không chấp nhận được.
  > **Đã kiểm trên `emulator-5554`**: hộp dự báo nay hiện *"CHƯA ĐỦ DỮ LIỆU ĐỂ DỰ BÁO"* kèm lý do đúng (thiếu **thời gian**, không phải thiếu số lần nạp — câu cũ nói sai hướng); khối Cấu hình hiện `27/04/2028 · Còn 597 ngày`, `Đang đúng nhịp`, `Tiết kiệm`, và **`100.000 đ mỗi tháng từ test`** — tức mục tiêu ấy vẫn đang tự trừ tiền, thứ trước bản này màn hình không hề nói. 0 pixel vàng ở khổ 411dp.
- **Trang chủ: bỏ khối thông báo, thêm khối mục tiêu** (2026-09-08, **schema không đổi**). Hai thay đổi đi cùng nhau vì cái sau lấy đúng chỗ cái trước để lại. **Gỡ `NotificationPanel`** theo yêu cầu người dùng: thông báo chỉ xem khi bấm vào chức năng đó, tức cái chuông ở thanh tiêu đề. **Thêm `HomeGoalCard`**: trước đó mục tiêu chỉ vào được qua **một dòng trong drawer**, trong khi ngân sách đã có hẳn một khối — một tính năng có trích tự động, dự báo và cột mốc mà bị chôn ba lớp. Phép chọn `chonMucTieuTrangChu` **gọi `chiaMucTieu`** chứ không tự lọc và tự sắp: thứ tự mục tiêu có đúng MỘT định nghĩa, và viết lại ở đây là bản sao thứ hai chờ ngày lệch (bài học mục 3.6 và 3.18). 12 test mới.
  > ⚠️ **Cả hai thay đổi đều đi LỆCH thiết kế Stitch màn Home**, nơi khối thông báo nằm ngay đầu trang và **không có** phần mục tiêu nào. Lệch có chủ ý theo yêu cầu người dùng; ghi ở cả hai chỗ trong mã để lần sau đối chiếu Stitch thì biết đây không phải bỏ sót.
  > `NotificationPanel` **vẫn còn** trong mã nguồn dù nay không nơi nào dựng nó: hai trang thông báo trích dẫn nó làm **mẫu** cho lối *"trang không tự đi hỏi `AuthBloc`"*, và test 97 dòng của nó canh đúng lối ấy. Gỡ luôn là làm hỏng hai chú thích và mất một phép canh, đổi lấy đúng 157 dòng.
  > ⚠️ Chạm thẻ đi `/goals` bằng **`push`**, không phải `go`: `/goals` nằm NGOÀI `StatefulShellRoute` (bẫy 7.8 `NOTIFICATION_FEATURE.md`). `_buildBudgetSection` ngay bên cạnh thì dùng `go` vì `/budget` ngược lại, nó **thuộc** shell — hai dòng cạnh nhau, hai cách gọi khác nhau, và cả hai đều đúng.
  > **Đã kiểm trên `emulator-5554`**: trang chủ không còn khối thông báo, chuông vẫn ở thanh tiêu đề; thẻ mục tiêu hiện **MuaXe** — cái có `priority` 100 — dù MuaDT hạn gần hơn (05/09/2027 so với 27/04/2028), tức ưu tiên đã thắng hạn định trên máy thật; chạm vào mở `/goals` kèm nút quay lại. Cụm pixel vàng duy nhất trên ảnh là **bóng đèn thẻ Insight AI** (34×50 px), không phải sọc tràn.
- **Mục tiêu: trang chi tiết nghe dòng dữ liệu** (2026-09-08, **bẫy 4.5 đóng**). `GoalDetailPage` vốn gọi `getGoalById` đúng một lần trong `initState` rồi tự giữ `_goal` trong `State`, nên đồng bộ kéo về một thay đổi của mục tiêu **đang mở** thì màn hình vẫn hiện số cũ — không lỗi, không log, chỉ phát hiện khi thoát ra vào lại. Bán kính vừa rộng thêm vì `priority` nay cũng đi qua đường đồng bộ. Nay trang đăng ký `watchGoals` và huỷ ở `dispose()`. 3 test mới.
  > Ba quyết định: nghe **cả tài khoản** chứ không riêng mục tiêu này (vì `_canhBaoVi` cộng dồn mọi mục tiêu trỏ vào cùng ví, nên một mục tiêu *khác* nạp tiền cũng làm câu cảnh báo đổi); lấy mã tài khoản từ **chính mục tiêu vừa đọc** chứ không từ `AuthBloc` (hàm chạy sau một `await` nên `context` có thể đã tháo — đọc phiên ở đó là mở lại đúng cửa G17 vừa đóng); và **không đụng `_isLoading`** ở đường stream (đây là cập nhật nền, bật cờ tải làm cả trang nháy về vòng quay mỗi lần đồng bộ xong).
  > ⚠️ Hàng có thể **biến mất** khỏi danh sách vì vừa bị xoá mềm ở máy khác; khi ấy giữ nguyên những gì đang hiện. `firstWhere(orElse: () => throw)` ở đó là màn đỏ ngay giữa một lượt đồng bộ nền — có test canh riêng ca này.
- **Mục tiêu: thông báo cột mốc 25/50/75%** (2026-09-08, **schema không đổi**). Trước bản này app chỉ lên tiếng về một mục tiêu ở **hai** thời điểm — đạt 100% (`goalCompleted`) và chậm tiến độ (`goalBehind`) — nên người dùng đi ba phần tư chặng đường mà không được ghi nhận gì. `goalMilestone` là `NotificationKind` **thứ mười lăm**. Ba quyết định: vượt nhiều mốc cùng lúc thì chỉ báo **mốc cao nhất** (nạp một phát từ 10% lên 80% vượt cả ba; ba tin cho một thao tác là ồn); khoá chống trùng theo khuôn `goalCycle:` **chứ không** khuôn `goalDone:` vì mục tiêu **lặp lại** phải được báo lại mỗi vòng; và luật phải đứng **TRƯỚC** phép kiểm `isBehindSchedule`, nếu không chỉ mục tiêu đang trễ mới được ghi nhận quãng đã đi. Lý do đầy đủ ở **mục 3.21 `docs/GOAL_FEATURE.md`**. 10 test mới.
  > Dựng **bản sai có chủ ý** để kiểm cái bẫy thứ ba (dời luật xuống sau `isBehindSchedule`): **3 test đỏ**. Test xanh sẵn không chứng minh gì — đây là lần thứ năm kỹ thuật này đáng công trong dự án.
  > ⚠️ Hai test cũ phải sửa, và **cả hai đều là lưới an toàn hoạt động đúng**: phép canh *"phủ đủ cả 14 loại"* của `notification_deeplink_test` đỏ vì nay có 15 (và phải dựng thêm một mục tiêu 50% — hàng 20% cũ không sinh cột mốc); còn *"đi đúng nhịp thì im lặng"* dùng `expect(ra, isEmpty)` cho một mục tiêu **70%**, tức một phép canh **rộng hơn** điều nó muốn nói. Thu hẹp về đúng `goalBehind` thay vì nới luật.
  > **Đã kiểm trên `emulator-5554`**: `dumpsys notification --noredact` cho `android.title=(Đã đi được 50% chặng đường)` trên mục tiêu `MuaXe` 1.101.000/2.000.000 = 55%.
- **Mục tiêu: thứ tự ưu tiên kéo thả** (2026-09-08, **schema v19**). Danh sách vốn sắp cứng theo hạn gần nhất nên người dùng không nói được *"quỹ khẩn cấp quan trọng hơn cái laptop"*. Cột `Priority Int?` phía backend có từ 2026-09-07 — đây là việc **duy nhất** mà backend đã làm xong phần của họ mà client chưa nhận. Quy ước giá trị lấy **nguyên** từ `DA-XONG/2026-09-05-backend-goal-priority.md` mục 4, không phát minh lại: số **cách nhau 100**, `NULL` xếp **cuối**, trùng số rơi về `targetDate`. `uuTienSauKhiKeo` có **hai chế độ** — còn khe thì ghi **một** hàng, hết khe hoặc còn hàng `null` thì đánh số lại cả danh sách; lần kéo đầu luôn rơi vào chế độ hai và đó là *một* lần trong đời danh sách. Chỉ tab "Đang theo đuổi" dùng ưu tiên. Payload mục tiêu nay **22 trường** (đếm lại 2026-09-08; dòng này từng ghi "18 → 19" vì cộng dồn mà quên ba cột `auto_deposit_*`). Lý do đầy đủ ở **mục 3.22 `docs/GOAL_FEATURE.md`**. 24 test mới.
  > ⚠️ **`ReorderableListView.onReorder` trả `newIndex` tính trên danh sách CÒN NGUYÊN phần tử đang kéo**, nên kéo *xuống* thì con số ấy lớn hơn vị trí cuối cùng đúng một đơn vị. `viTriThaThucTe` là chỗ duy nhất sửa việc đó, và nó có test riêng — dùng thẳng `newIndex` là mục tiêu rơi lệch một ô, im lặng.
  > ⚠️ Migration v19 **cố ý không suy giá trị** cho hàng cũ, khác hẳn `anchorDay` của v18: ở đó ngày đến hạn là ý định người dùng đã đưa ra và chỉ cần đọc lại, còn ở đây mọi thứ tự bịa ra đều sai với người đã sắp tay. Cùng lập luận đã dùng cho v15 và v17.
  > ⚠️ Hai test migration hoá đơn (v17, v18) đỏ vì bản dựng thử của chúng chỉ có bảng `bills`, mà v19 `ALTER TABLE goals`. Sửa ở phía **bản dựng thử** — một CSDL v17 thật luôn có bảng ấy — chứ không bọc `try/catch` quanh migration.
  > **Đã kiểm trọn vòng trên `emulator-5554`**: kéo `MuaXe` (hạn 27/04/2028) lên trên `MuaDT` (hạn 05/09/2027) → đổi ngay, **sống qua khởi động nguội**, và truy vấn thẳng PostgreSQL thấy `Priority` **100 / 200** — tức lần kéo đầu đánh số lại cả danh sách và cả hai hàng đã lên tới server. 0 pixel vàng ở khổ 411dp.
- **Hoá đơn: ngày gốc thay cho quy tắc đoán cuối tháng** (2026-09-08, **schema v18**). Người dùng báo: đăng ký hoá đơn định kỳ vào 28/02 thì ô "Ngày đến hạn" (chỉ đọc) hiện **31/03** thay vì 28/03. Nguyên nhân: `nextBillDueDate` áp quy tắc *"mốc rơi đúng ngày cuối tháng thì kỳ sau cũng rơi vào ngày cuối tháng"* — một phép **đoán ý định từ dữ liệu**, đúng cho chuỗi bắt đầu 31/01 nhưng sai cho người chọn 28/02. Nay cột cục bộ `Bills.anchorDay` lưu **ngày người dùng thật sự chọn** và được chép sang từng kỳ, nên hai chuỗi cùng đi qua 28/02 vẫn tách được nhau: gốc 31 → 28/02 → **31/03** → 30/04; gốc 28 → 28/02 → **28/03** → 28/04. Đây đúng mô hình `advancePeriodFrom(anchor, steps)` mà ngân sách dùng từ đầu, nên ba vùng ngày tháng nay nhất quán. Lý do đầy đủ ở **mục "Ngày gốc" `docs/bill/BILL_DOCUMENTATION.md`**; xin cột đồng bộ ở `docs/superpowers/backend/DA-XONG/BILL_ANCHOR_DAY.md` (✅ 2026-09-11: server đã có cột `bill.Anchor_day`; phía client cột vẫn cục bộ). 22 test mới.
  > ⚠️ **Ba chốt chặn, cả ba đều hỏng âm thầm nếu sai:** (1) migration suy ngày gốc từ **ngày đến hạn**, không phải ngày bắt đầu — hoá đơn `bắt đầu 28/02, hạn 31/03` phải ra gốc **31**, lấy ngày bắt đầu là hạ nó xuống 28 vĩnh viễn mà người dùng không bấm gì; (2) `BillSchedule.fromBill` **không** suy lại ngày gốc từ ngày bắt đầu, nếu không mở form Sửa rồi lưu là đổi hạn của kỳ giữa chuỗi; (3) đổi ngày bắt đầu trên form thì ngày gốc **đi theo** — giữ gốc cũ là hoá đơn vừa đổi sang ngày 15 vẫn đến hạn ngày 31.
  > **Đã kiểm trên `emulator-5554`**: form Thêm hoá đơn định kỳ, chọn 28/02/2026 → ô hạn hiện **28/03/2026**. Migration v17→v18 chạy êm trên CSDL thật đang có dữ liệu.
  > Đã cân nhắc và **loại RRULE (RFC 5545)**: đặc tả bỏ qua occurrence rơi vào ngày không tồn tại, nên `FREQ=MONTHLY;BYMONTHDAY=31` **không sinh kỳ nào cho tháng Hai** — hoá đơn biến mất. Lý lẽ đầy đủ ở mục 5 tài liệu xin backend.
  > Bài học quá trình: lần đầu điều tra tôi tìm thấy quy tắc ấy được ghi là "đánh đổi có chủ ý, quyết định 2026-09-04" mô tả **đúng** ca người dùng gặp, nên kết luận đây không phải lỗi. Sai. Lý lẽ biện minh cho nó (*"chuỗi mất mốc gốc để neo"*) **không thành lập ở kỳ đầu tiên**, nơi mốc gốc chính là ngày người dùng vừa chọn. Một quyết định có chủ ý chỉ chứng minh ai đó đã cân nhắc **một** tình huống, không chứng minh nó đúng ở **mọi đường dẫn** tới đoạn mã ấy.
- **Mục tiêu: nhịp trích tự động neo vào mốc gốc, không còn trôi** (2026-09-08, **schema không đổi**). Cùng bệnh với hoá đơn, phát hiện khi rà soát: `cacKyDenHan` và `kyKeTiep` bước **từng kỳ một** từ mốc trước đó, nên mốc "ngày 31" bị kẹp về 28/02 rồi bước tiếp *từ 28* — nhịp tụt xuống 28 vĩnh viễn, im lặng. Nay mọi mốc tính từ mốc gốc qua `mocThuN(goc, chuKy, n)`: `31/01 → 28/02 → 31/03 → 30/04`. Mốc gốc là `timeCycleTakeMoney`; mục tiêu bật trước khi có ô chọn ấy thì gốc rơi về `autoDepositLastRun`, giữ nguyên hành vi cũ. Lý do ở **mục 3.12 `docs/GOAL_FEATURE.md`**. 7 test mới.
  > Chú thích cũ ở cột `Goals.timeCycleTakeMoney` ghi *"client chưa bao giờ ghi"* — **sai từ lâu**: `GoalRepositoryImpl` ghi nó ở cả đường tạo lẫn đường sửa khi bật trích tự động. Đã sửa lại chú thích; nó từng là lý do tin rằng mốc neo không dùng được làm gốc.
  > Mức nghiêm trọng thấp hơn hoá đơn có chủ ý được ghi lại: trích tự động chỉ chuyển tiền giữa hai ví **của chính người dùng**, sớm vài ngày không lỡ cam kết với ai. Hoá đơn thì "ngày trả tiền nhà" là ngày với người khác.
- **Phân tích: lát 2c‑1 — trang Xuất báo cáo đọc số thật, thêm màn Xem trước** (2026-09-09, **schema không đổi**). Trang này là chỗ số cứng cuối cùng của mảng Phân tích: chip ví ghi "Techcombank"/"Tiền mặt" bịa ra, khối "Lịch sử xuất gần đây" ghi hai tên tệp bịa, nút xuất chỉ hiện snackbar. Nay ví/danh mục/thời gian lấy từ CSDL qua `BaoCaoRepository`, và nút mở màn **Xem trước báo cáo** dựng theo màn Stitch sinh cùng ngày. Tầng thuần mới `bao_cao_xuat.dart` **mượn nguyên** `tongThuChi`/`chiTheoDanhMuc` của `thong_ke_thang.dart` nên hai trang không thể nói hai con số khác nhau về cùng một tháng. Ba khối bịa đã bỏ hẳn, cùng ô `.xlsx`. Người dùng chốt hướng "xem trước rồi mới tải xuống", nên nút **Tải xuống để `onPressed: null`** cho tới lát 2c‑2 — có test canh đúng chỗ ấy. Lý do đầy đủ ở **mục 3.13 và 3.14 `docs/ANALYTICS_FEATURE.md`**. 46 test mới (4 tệp).
  > Hai **bản sai có chủ ý** ở tầng thuần, mỗi bản đúng một test đỏ: lấy thẳng ngày cuối người dùng chọn làm biên `to` (mất trọn ngày cuối), và sắp nhóm ngày tăng dần. Một bản nữa ở repository: tra tên danh mục bằng `categoryDao.getAll` (lọc hàng đã xoá mềm) → dòng báo cáo mất tên thật.
  > ⚠️ **Bẫy mới, mức trắng-cả-trang:** theme của app đặt `minimumSize: Size(double.infinity, 52)` cho mọi `ElevatedButton`. Nút đặt trần trong một `Row` đòi bề ngang vô hạn, Flutter bỏ layout **cả khung hình** — trang chỉ còn AppBar trên nền trơn, **không màn đỏ và không một dòng nào trong `adb logcat`**. Bộ test không thấy vì nó dựng bằng `MaterialApp` **trần**. Cách sửa: widget test phải dựng bằng `AppTheme.lightTheme`; làm vậy là test đỏ ngay, rồi mới bọc `Expanded`. Ghi ở bẫy **4.11 `ANALYTICS_FEATURE.md`**.
  > Màn Xem trước **không có trong Stitch cũ**, nên đã **sinh vào chính dự án Stitch** (`f0a0d1457401478596753a48531bc097`, design system "Kinetic Finance") rồi mới dựng Flutter theo nó. ⚠️ `generate_screen_from_text` **báo timeout hai lần nhưng cả hai đều thành công**, và `list_screens` cập nhật chậm hơn `get_project` nhiều phút — đừng dùng `list_screens` để kết luận "sinh hỏng". Hậu quả: dự án có một màn trùng phải xoá tay, MCP không có lệnh xoá màn.
  > **Đã kiểm trên `emulator-5554`** (tài khoản 10): chip ví hiện đúng ba ví thật (Tiết kiệm / Tiền mặt / test); báo cáo tháng 9 ra 14.625.000 − 1.045.000 = 13.580.000, **khớp từng đồng với trang Phân tích**; "Tháng trước" ra `01/08/2026 – 31/08/2026` với trạng thái rỗng; 0 pixel vàng ở khổ 411dp.
- **Phân tích: lát 2c‑1b — báo cáo chi tiết theo chuẩn app thị trường** (2026-09-09, **schema không đổi**). Người dùng xem bản 2c‑1 rồi nói *"chỉ có các thông tin cơ bản, hãy tham khảo các app quản lý tài chính cá nhân tương tự"*. Khảo sát Money Lover, MISA MoneyKeeper, Copilot, PocketSmith → tờ báo cáo từ **bốn khối lên mười**: dòng tiền (số dư đầu/cuối kỳ, kiểu Money Lover), phần trăm **so với kỳ liền trước** (Copilot), **thu theo danh mục** đối xứng với chi (PocketSmith, lối bảng lãi–lỗ cá nhân), biểu đồ thu chi trong kỳ, số liệu nhanh, **ngân sách kỳ này** (chỗ FlowMoney mạnh hơn Money Lover), phân bổ theo ví, top 5 khoản chi. `chiTheoDanhMuc` nhận thêm tham số `loai` để dựng cả hai chiều — **một định nghĩa**, không viết bản sao. Lý do đầy đủ ở **mục 3.15 và 3.16 `docs/ANALYTICS_FEATURE.md`**. 38 test mới.
  > **Dòng tiền là số suy ngược** từ số dư ví hiện tại, và có hai giới hạn đã ghi thẳng lên màn hình: **biến mất khi lọc theo một ví** (chiều tiền của `transfer` không suy được từ vị trí ví — bẫy mục 3.2 `GOAL_FEATURE.md`), và **lệch khi có ví tạo giữa kỳ** (số dư ban đầu của ví không phải một giao dịch — đã kiểm mã `lib/features/wallet`).
  > `khoangKyTruoc` lùi **theo tháng** khi khoảng trùng khít tháng dương lịch, không trừ số ngày: tháng 9 dài 30 ngày nên trừ 30 ngày ra `02/08–01/09`, lệch một ngày và phần trăm sai mà không ai thấy. Ba **bản sai có chủ ý** đã chứng minh test bắt được: bỏ nhánh lùi theo tháng (**3 test đỏ**), bỏ bước trừ phần sau kỳ của dòng tiền, và sắp nhóm ngày tăng dần.
  > ⚠️ Trang dài ra làm hỏng lối viết test cũ: `ListView` **không dựng** hàng ngoài khung nhìn, và một con số nay xuất hiện ở nhiều khối. Test phải `scrollUntilVisible` rồi tìm **trong phạm vi** một khối bằng `Key` — bẫy **4.12**.
  > **Đã kiểm trên `emulator-5554`** (tài khoản 10): ngân sách hiện *"Di chuyển 285.000/50.000 — Vượt 235.000 đ"* và *"Giáo dục 45.000/50.000 — Còn 5.000 đ"*; phân bổ ba ví thật; số dư đầu kỳ ra **âm** và đó là số thật (thu tháng 9 nhiều hơn tổng số dư hiện có). 0 pixel vàng ở khổ 411dp trên bốn ảnh chụp.
- **Phân tích: lát 2c‑2 — nút "Tải xuống" sinh tệp PDF/CSV thật** (2026-09-09, **schema không đổi**). Giao diện đã bày hai ô định dạng nên làm **cả hai**; bày một ô rồi không làm là đúng cái kiểu "lời hứa suông" mà 2c‑1 vừa dọn. Thêm hai phụ thuộc: `pdf` dựng tài liệu, `share_plus` đưa tệp ra sheet chia sẻ/lưu của hệ điều hành (**nay chỉ còn là đường lùi** — xem mục ngay dưới). CSV tự viết chuỗi, không cần thư viện. Lý do đầy đủ ở **mục 3.17 và 3.18 `docs/ANALYTICS_FEATURE.md`**. 19 test mới.
  > ⚠️ **Quyết định về NƠI LƯU của mục này đã bị mục ngay dưới thay thế trong cùng ngày** — đọc tiếp trước khi tin. Bản đầu ghi tệp vào thư mục tạm rồi mở sheet chia sẻ, vì ghi vào bộ nhớ chung cần `WRITE_EXTERNAL_STORAGE` (Android ≤ 9) hoặc `MediaStore` qua kênh nền tảng (Android 10+); nay chính `MediaStore` ấy đã được làm, và sheet chia sẻ chỉ còn là đường lùi.
  > ⚠️ **Font PDF phải nhúng.** Font mặc định của gói `pdf` là Helvetica — không có glyph tiếng Việt và **mất dấu im lặng** (tệp vẫn mở được, chỉ là "Ăn uống" thành ô trống). Nay nhúng `Roboto` (Apache 2.0) ở `assets/fonts/`, **thư mục assets đầu tiên của dự án**. Test canh bằng cách cấm chuỗi "Helvetica" xuất hiện trong tệp sinh ra. ⚠️ **Đính chính 2026-09-17:** nhúng đúng font vẫn **chưa đủ** — bản Roboto ấy không có khối Mũi tên lẫn khối Hình học, nên `→` ở chính dòng dòng tiền của mục này bị gói `pdf` bỏ đi **im lặng** suốt từ hôm ấy tới 2026-09-17. Nay là `»`, và có ca test quét glyph canh; xem mục **3.31 `docs/ANALYTICS_FEATURE.md`**.
  > ⚠️ **CSV cho Excel tiếng Việt có ba luật, cả ba hỏng im lặng:** BOM UTF-8, dòng `sep=;` (Excel dùng dấu phân cách theo locale máy), và số tiền là **số nguyên thô mang dấu** (Excel vi-VN đọc `1.045.000` thành một phẩy không bốn năm). PDF thì ngược lại — là tài liệu để đọc nên có phân cách nghìn và ký hiệu `₫`.
  > Một test **suýt không canh gì cả**: phép kiểm "chi mang dấu âm" tìm `;-50000` trong cả tệp, nhưng con số ấy cũng nằm ở dòng "Tổng chi" và bảng danh mục nên bản sai có chủ ý **đi lọt**. Đã siết lại thành khẳng định trên trọn dòng — bẫy **4.15**.
  > **Đã kiểm trên `emulator-5554`** (ở bản đầu, khi tệp còn đi qua sheet chia sẻ): bấm Tải xuống mở đúng sheet với tên `BaoCao_01-09-2026_30-09-2026.pdf`; kéo tệp về bằng `adb exec-out` (⚠️ `adb shell cat` chèn `
` làm hỏng tệp nhị phân — bẫy 4.16) rồi trích chữ: **2 trang, đủ dấu tiếng Việt và ký hiệu tiền, có cả biểu đồ** (lần kiểm ấy thấy `₫`; từ 2026-09-09 app in `đ`). Tệp CSV cũng đúng: BOM, `sep=;`, CRLF, `Tổng chi;-1045000`.
- **Phân tích: tệp báo cáo lưu THẲNG vào thư mục Tải về** (2026-09-09, **schema không đổi**). Người dùng xem bản 2c‑2 rồi nói *"tôi muốn nó sẽ tải xuống lưu vào máy"* — sheet chia sẻ là một bước thừa. Nay tệp đi qua `MediaStore` và nằm luôn ở `/sdcard/Download`. Kênh `flowmoney/luu_tep` với **mã Kotlin trong `MainActivity`** — đây là **chỗ mã gốc đầu tiên do dự án tự viết** (trước đó mọi thứ gốc đều đến từ plugin). 6 test mới.
  > **Vì sao phải có mã gốc:** đặt một tệp vào bộ nhớ chung mà không xin quyền chỉ làm được qua `MediaStore` (Android 10+). `WRITE_EXTERNAL_STORAGE` đã bị thu hồi tác dụng từ chính bản ấy, còn hộp thoại chọn thư mục (SAF) thì bắt người dùng bấm thêm. `IS_PENDING` bật trong lúc ghi rồi mới tắt, để ứng dụng khác không đọc phải tệp dở; MediaStore tự đổi tên khi trùng (`BaoCao (1).pdf` — đã thấy trên máy ảo).
  > **Android ≤ 9 lùi về sheet chia sẻ** (minSdk của app là 24). Đường lùi ấy **không kiểm được ở đây** vì máy ảo là API 36, nên cố ý giữ nguyên đường cũ đã chạy thật thay vì viết thêm luồng xin quyền chưa ai chạy bao giờ.
  > ⚠️ Hai đường trả về hai thứ khác nhau và giao diện phải nói đúng: `xuat()` trả đường dẫn khi lưu thật, trả `null` khi chỉ mở sheet. Nói "Đã lưu" cho cả hai ca là đẩy người dùng đi tìm một tệp không tồn tại — có test canh.
  > **Đã kiểm trên `emulator-5554`**: sau khi bấm Tải xuống, `ls /sdcard/Download` cho `BaoCao_01-09-2026_30-09-2026.pdf` (24.101 byte) và `.csv` (2.270 byte, còn nguyên BOM); banner hiện *"Đã lưu vào Tải về/BaoCao_01-09-2026_30-09-2026.pdf"*.
- **Mục tiêu: biểu đồ tiến độ theo thời gian** (2026-09-09, **schema không đổi**). Khối "TIẾN ĐỘ THEO THỜI GIAN" trên trang chi tiết: đường **thực tế** (tích luỹ) và đường **kế hoạch** (nét đứt, tuyến tính từ `startDate` tới `targetDate`), cộng một dòng chú thích nói chậm / bám sát / vượt kèm **số tiền**. Lý do từng quyết định ở mục **3.26** `docs/GOAL_FEATURE.md`. Thiết kế sinh vào **chính màn Stitch** *"Chi tiết mục tiêu - FlowMoney"* trước khi dựng Flutter. 32 test mới.
  > **Chỗ neo là quyết định lớn nhất:** chuỗi dựng **đi lùi** từ `currentAmount` chứ không cộng xuôi từ 0, vì lịch sử **không** bảo đảm cộng lại bằng số tiền đang giữ (mục 3.4 — tiến độ cố ý không tự hoà giải). Đo thật: "MuaXe" của tài khoản 10 có **11 khoản, tổng 2.201.000 đ**, trong khi mục tiêu giữ **1.101.000 đ**. Cộng xuôi là điểm cuối biểu đồ cãi nhau với vòng phần trăm ngay phía trên. Điểm gốc âm sinh ra từ phép đi lùi bị **kẹp ở 0** khi đem vẽ.
  > **Một dòng dữ liệu nuôi cả biểu đồ lẫn danh sách:** `StreamBuilder` của `watchGoalTransactions` được dời lên bọc cả hai khối. Dòng thứ hai là chạy cùng câu truy vấn hai lần và mở cửa cho hai bản dữ liệu lệch nhau trên một màn hình.
  > **Đã kiểm trên `emulator-5554`, và máy thật bắt được HAI lỗi bộ test không thấy** — cả hai nay là bẫy **4.17** và **4.18** `ANALYTICS_FEATURE.md`: (1) `fl_chart` mặc định **không cắt** vùng vẽ (`clipData` là `FlClipData.none()`) nên điểm âm kéo đường xanh tràn khỏi thẻ, đè lên trang — không exception, không log, `takeException()` vẫn xanh; (2) fl_chart vẽ nhãn trục ở **cả hai biên** cộng thêm mốc theo `interval`, nên "08/27" in đè "09/27". Kiểm lại sau khi sửa: hai mục tiêu, **0 pixel vàng** (sọc cảnh báo tràn).
- **Mục tiêu: ba con số tổng hợp và chuỗi kỳ liên tiếp** (2026-09-09, **schema không đổi**). Thẻ ba ô ngay dưới biểu đồ: số lần nạp, trung bình mỗi lần, và chuỗi kỳ nạp liên tiếp kèm biểu tượng ngọn lửa. Đếm từ lịch sử đã có — không cột mới, không truy vấn mới. Lý do ở mục **3.27** `docs/GOAL_FEATURE.md`. 20 test mới.
  > **Kỳ cắt bằng `mocThuN` neo vào `startDate`** — chính phép bước kỳ mà bộ trích tự động dùng, cùng khuôn với `advancePeriodFrom` bên ngân sách và `anchorDay` bên hoá đơn. Bản thứ tư của cùng một luật là bản duy nhất không có test năm nhuận. **Kỳ hiện tại chưa nạp không phá chuỗi** (nó đang dở); kỳ rỗng ở giữa thì cắt thật. Khoản rút bị loại khỏi cả ba con số và không phá chuỗi.
  > ⚠️ **Bài học kiểm thử đắt hơn tính năng:** hai test "năm nhuận" và "tháng ngắn" viết lần đầu **không canh gì cả** — thay `mocThuN` bằng phép cộng tháng thô vẫn xanh, vì bộ ngày tôi chọn cho ra cùng một chuỗi ở cả hai cách cắt. Chỉ **bản sai có chủ ý** mới lộ ra. Cùng loại với bẫy 4.15 `ANALYTICS_FEATURE.md`; chi tiết ở cuối mục 3.27 `GOAL_FEATURE.md`.
  > **Đã kiểm trên `emulator-5554`**: "MuaXe" hiện *11 lần nạp · 200.091 đ · 1 tháng liên tiếp* (khớp 2.201.000 / 11 đo được ở bảng lịch sử), "MuaDT" hiện *1 · 700.000 đ · 1*; **0 pixel vàng** ở cả hai màn.
- **Thông báo: Tổng kết tuần** (2026-09-09, **schema không đổi**). Loại thông báo **thứ 16**, nhóm **mới** `summary`, và là loại thứ hai đi qua `ReminderScheduler` (nổ được khi app đã đóng). Bàn giao ở mục **5d** `docs/NOTIFICATION_FEATURE.md`; spec kèm lý do bốn quyết định ở `docs/superpowers/specs/2026-09-07-weekly-summary-notification-design.md`. **39** test mới (đếm bằng máy: 1760 → 1785 ở lát 1-2, → 1799 ở lát 3-4).
  > **Giờ do người dùng chọn**, không phải mốc cố định — người dùng chốt phương án tốn hơn vì lịch đặt trước không đi qua giờ im lặng. Công tắc **mặc định TẮT**, cùng lý lẽ với `nhacGhiChepBat`; chính nó giữ cho 30 test cũ của `ReminderScheduler` không phải sửa kỳ vọng.
  > **Số tuần ISO tự viết** — Dart không có sẵn, và năm ISO khác năm dương lịch ở cả hai chiều (31/12/2025 là 2026-W01, 01/01/2021 là 2020-W53).
  > **Đã kiểm trên `emulator-5554`**: thẻ "TỔNG KẾT TUẦN" mặc định tắt, bật lên hiện đúng hai hàng *Ngày trong tuần: Thứ Hai* và *Giờ nhắc: 08:00*, bộ chọn thứ đủ bảy dòng; **0 pixel vàng**.
- **Soát tài liệu sau ba hạng mục 2026-09-09** — bắt **chín** chỗ lạc hậu (đếm loại thông báo 14/15 → 16, "bốn nhóm" → năm, "tổng ba nguồn" của trần lịch → bốn, số tệp test notification 20 → 22, và bảng ở mục 3 `NOTIFICATION_FEATURE` **thiếu hẳn hàng `weeklySummary`**), một **mâu thuẫn nội bộ** (`PROJECT_CONTEXT` vừa nói Tổng kết tuần đã xong vừa nói nó là việc kế tiếp), và **một khuyết tật thật**: trung tâm thông báo có năm nhóm nhưng dải chip chỉ có bốn. Hai bẫy mới: **7.12** (lưới canh `nhomCua` không canh chip) và **7.13** (thiếu `dongTrang()` là **treo cả tệp test**, không phải một test đỏ).
- **Test: 1876/1876 pass** (~200 giây) — đều đã `git add -f` (đếm lại 2026-09-09 sau loại ví + định dạng tiền; 1843 là mức nền sau Socket.io, 1801 trước đó)

- **Loại ví thu về ba, và một lỗi kẹt hàng đợi im lặng được đóng** (2026-09-09, **schema v20**). Giao diện cũ cho chọn `ewallet` và `debt` — hai giá trị mà `chk_wallet_type` của PostgreSQL **không nhận** — nên ví tạo bằng chúng vỡ CHECK ở mọi lần đẩy và nằm lại trong hàng đợi vĩnh viễn, không một dòng nào báo ra. Nay `lib/features/wallet/domain/wallet_type.dart` là **nguồn duy nhất**, thay cho bốn danh sách không khớp nhau. `banking` đọc được nhưng không tạo được. ⚠️ Hệ quả người dùng thấy: chốt "ví loại NỢ đang âm thì không nhắc" (2026-09-07) mất chỗ bám vì `debt` không còn — ai theo dõi thẻ tín dụng sẽ bị nhắc "ví âm" mỗi ngày; chữa được thì phải thêm khái niệm "ví được phép âm", xem G26.

- **Định dạng tiền gộp về một chỗ** (2026-09-09). `CurrencyFormatter` đã tồn tại từ lâu nhưng **21 tệp vẫn tự dựng `NumberFormat`, sáu kiểu, 45 chỗ** — hậu quả là app hiện **hai ký hiệu tiền** cùng lúc (`đ` ở 18 chỗ, `₫` ở phần còn lại). Nay `lib/` không còn chỗ nào dựng `NumberFormat` ngoài chính tệp ấy, và có test quét cả `lib/` để canh. Quy tắc: chấm ngăn nghìn, phẩy cho thập phân, ký hiệu `đ`; `format()` **làm tròn về đồng chẵn** (bản đầu hiện phần lẻ và bộ test lộ ra ngay: mọi số tính ra đều thành `7.927.272,73 đ`), `formatCoLe()` mới hiện phần lẻ.

- **Sáu lỗi vùng quản lý ví, tìm ra bằng một lượt khảo sát đối chiếu app thị trường** (2026-09-09, **schema không đổi**). Lượt khảo sát đi bốn trục — mô hình dữ liệu, luồng quản lý, số liệu, tính năng sản phẩm — và đối chiếu Money Lover, Sổ Thu Chi MISA, Wallet by BudgetBakers, Spendee. Nó tách được **lỗi đang chạy** khỏi **thiếu tính năng**; đây là phần lỗi, làm trước theo yêu cầu người dùng.
  > 1. **`include_in_total` đẩy lên nhưng không kéo về.** Cờ nằm trong hợp đồng đẩy (12 trường) và `upsertWallet` phía backend ghi nó đầy đủ, nhưng mapper pull không đọc — máy thứ hai giữ mặc định `true` của Drift và **không bao giờ** biết ví nào bị loại khỏi tổng. Phép đọc có chốt khoá-vắng-mặt, mượn nguyên bài học `idgoal`: `doiSangBool(null)` trả `false` nên đọc thẳng sẽ *tắt* cờ chứ không *giữ* nó.
  > 2. **Hai ví cùng làm mặc định, và câu đọc nổ khi gặp trạng thái ấy.** Chỉ đường THÊM giữ bất biến, đường SỬA ghi thẳng; mà `getDefault` dùng `getSingleOrNull()` — ném `StateError` khi có hơn một hàng (`Bad state: Too many elements`, đo được bằng test đỏ). Không unique index nào chặn ở SQLite (⚠️ câu cũ ở đây ghi "cả hai đầu" — sai; server có `uq_wallet_default_active`, đo lại `pg_indexes` 2026-09-10 — xem mục "Hai ràng buộc ví của server" bên dưới). Chốt chuyển xuống `WalletLocalDataSourceImpl` (chỗ **cả hai** đường đi qua) dựa trên `WalletDao.clearDefaultExcept`; vế đọc thêm thứ tự xác định + `limit(1)`, vì hai hàng mặc định **đến được từ server** qua `upsertAll`.
  > 3. **Cờ "Ví mặc định" không có tác dụng nào.** Trang thêm giao dịch lấy `_wallets.first`, mà `getAll` sắp theo `updatedAt` giảm dần → ví chọn sẵn là ví *vừa bị đổi gần nhất*. Ngoài vùng ví, `getDefault` không được gọi ở đâu trong `lib/`. Luật tách ra `transaction/domain/vi_chon_san.dart` (hàm thuần). **Ví đích phải đổi cùng lúc**: luật cũ lấy chỉ số 1 cứng, nên chỉ sửa ví nguồn là khoản chuyển có nguồn trùng đích khi ví mặc định nằm giữa danh sách.
  > 4. **Thứ tự danh sách ví xáo lại mỗi lần ghi chép**, vì mọi giao dịch đều bump `updatedAt` của ví. Nay: ví mặc định trước, rồi `lower(name)` — `lower()` để tên viết hoa không dồn thành khối riêng (phép so nhị phân của SQLite đặt `'Z'` trước `'v'`); nó chỉ chuẩn hoá ASCII nên dấu tiếng Việt vẫn xếp sau, chấp nhận được vì thứ cần sửa là tính **ổn định**. Bảng `wallets` **không có `createdAt`**, nên tên là mốc ổn định duy nhất hiện có. ⚠️ `walletDao.getAll` được gọi từ **14 chỗ**, nên đây là đổi thứ tự **mọi** bộ chọn ví trong app — có chủ ý.
  > 5. **Tổng tài sản sai một nhịp sau khi thêm ví**: `WalletCubit` tự `fold` mọi ví, không lọc `includeInTotal` — một bản thứ hai của luật "tổng tài sản", và bản này thiếu đúng phép lọc (1.050.000đ thay vì 150.000đ khi có ví 900.000đ bị loại). Bỏ hẳn bản thứ hai, hỏi `getTotalBalance`.
  > 6. **Hai điều khiển chết trên màn Quản lý ví.** Nút "SẮP XẾP" có `onTap` thân rỗng; công tắc trên hàng ví **nhận thao tác rồi bỏ đi** (`_walletSwitches` chỉ là `Map` trong `State`). Công tắc còn kéo theo một khuyết tật chưa từng ghi: nó hiện **thay chỗ** `PopupMenuButton` khi `type == 'bank'`, nên ví ngân hàng không có "Chỉnh sửa" lẫn "Xóa ví" nào. Cả hai đều là tính năng **thật** trong thiết kế Stitch — màn "Quản lý ví" có nút sắp xếp, và đoạn JS của nó log `'Wallet activated'`/`'Wallet deactivated'` cho công tắc, tức cột `status`. Gỡ để màn hình không còn hứa suông; chúng quay lại cùng hai tính năng ấy, và khi ấy công tắc nằm **cạnh** menu chứ không thay chỗ.
  > **Bản sai có chủ ý lại lộ ra một test rỗng nghĩa** — lần thứ tư của dự án theo đúng khuôn mục 5.1 bàn giao. Ca "lưu ví không mặc định thì không đụng ví khác" tuyên bố canh câu `WHERE` của `clearDefaultExcept`, nhưng luồng ấy **thoát sớm** ở `_giuMotViMacDinh` nên không bao giờ chạy tới câu `WHERE`; gỡ `isDefault.equals(true)` đi lọt. Đã tách thành hai ca cho hai luật.
  > **20 test mới**, nền `flutter test` **1876 → 1896**, `flutter analyze` giữ nguyên **25 issue / 0 error**. **Đã kiểm trên `emulator-5554`** ở 411dp: nút SẮP XẾP biến mất, cả ba hàng ví đều có menu ba chấm mở đủ "Chỉnh sửa"/"Xóa ví", ví mặc định *Tiết kiệm* lên đầu kèm nhãn MẶC ĐỊNH, trang thêm giao dịch chọn sẵn đúng *Tiết kiệm*, tab Chuyển khoản có ví nguồn **khác** ví đích (*Tiết kiệm* → *test*), **0 pixel vàng** ở mọi màn.
  > ⚠️ **Phần "thiếu tính năng" của lượt khảo sát chưa làm**, xếp theo giá trị: ~~**lưu trữ ví (archive)**~~ — ✅ **làm xong 2026-09-10**, xem mục ngay dưới. ⚠️ Câu *"không cần một dòng backend nào"* viết ở đây đã **bị bác bỏ**: `upsertWallet` xử lý `status` thật, nhưng cột `wallet."Status"` là `varchar(7)` còn `'Inactive'` dài 8 ký tự, nên nó **chặn ở backend** (G28 — CSDL dev đã nới cột tối 2026-09-10, client chưa mở lại); **điều chỉnh số dư** (Money Lover sinh một giao dịch bù và loại nó khỏi thống kê); **sắp xếp ví**; **xem giao dịch của một ví** (`TransactionFilter.walletId` đã có, thiếu đường vào); **hạn mức thấu chi** (bản có nguyên tắc của G27, theo khuôn BudgetBakers); **đa tiền tệ** (`chk_wallet_currency` cho `VND | USD`, entity và repository đã mang `currency`, nhưng `WalletCubit.addWallet` bỏ tham số và không màn nào cho chọn).

- **Lưu trữ ví (archive)** (2026-09-10, **schema không đổi** — cột `status` đã có sẵn trong SQLite từ trước, mặc định `'active'`). Tính năng đầu tiên của đợt "thêm phần mới" sau khi đóng sáu lỗi vùng ví. Lưu trữ là **đóng băng**, không phải xoá: ví lưu trữ biến khỏi mọi bộ chọn ví, thôi cộng vào tổng tài sản, và hai bộ chạy tự động bỏ qua nó — nhưng lịch sử giao dịch cũ không đụng tới, và **mọi con số cũ quay lại nguyên vẹn** khi bỏ lưu trữ, vì phép loại khỏi tổng là *suy ra* chứ không ghi đè `includeInTotal`. Đây là lối thoát cho ba ràng buộc xoá ví (còn số dư / đã có giao dịch / đang gắn mục tiêu) khiến ví dùng thật gần như không bao giờ xoá được.
  > **Hai tệp thuần mới.** `wallet_status.dart` giữ ba phép ánh xạ phải khớp nhau (khoá cục bộ chữ thường, khoá gửi lên chữ hoa, phép đọc ngược), cùng khuôn với `wallet_type.dart`. `vi_tinh_vao_tong.dart` là **định nghĩa duy nhất** của "ví nào được cộng vào tổng tài sản" — luật ấy vốn có **bốn** bản chép tay không khớp nhau, và **ba** trong số đó quên hẳn phép lọc `includeInTotal`: trang chủ và "số dư cuối kỳ" của báo cáo đều cộng `fold` trần trên mọi ví (bản thứ tư, `WalletCubit.addWallet`, đã đóng ở `6fd2ce9`). Cả ba nay đi qua một hàm; đó là lỗi có sẵn, sửa kèm vì nó nằm đúng trên dòng phải đụng.
  > **Hai phép đọc danh sách ví, không còn một.** `getActive`/`watchActive` cho **bộ chọn ví**; `getAll`/`watchAll` giữ nguyên nghĩa cũ cho những chỗ phải thấy ví lưu trữ (màn Quản lý ví, bảng tra tên ví của sổ giao dịch và báo cáo, đường đồng bộ). Chọn nhầm **không gây lỗi nào**: bộ chọn gọi `getAll` thì ví lưu trữ hiện lại như chưa cất đi, còn bảng tra tên gọi `getActive` thì dòng giao dịch cũ hiện "Ví đã xoá". `wallet_picker_sources_test.dart` quét cả `lib/` và bắt mọi chỗ gọi phải được phân loại **tay** kèm lý do — chính nó bắt được ba tệp đổi nhầm ở lượt đầu (`bill_page`, `bill_detail_page`, `budget_local_data_source` dựng `TransactionLookup` chứ không phải bộ chọn).
  > *(⚠️ "ba ràng buộc của xoá" là ảnh chụp 2026-09-10. Nay là **bốn** — G45 thêm chốt cho hoá đơn ngày 2026-09-18. Và chốt "không lưu trữ ví mặc định" cùng ngày có thêm **chiều ngược lại**: không đặt ví đã lưu trữ làm mặc định.)*
  > **Hai chốt chặn, khác hẳn ba ràng buộc của xoá:** không lưu trữ ví **mặc định** (nó được chọn sẵn mỗi lần ghi giao dịch), và không lưu trữ **ví hoạt động cuối cùng**. Hai chốt **độc lập** nhau — một tài khoản có thể không có ví nào mang cờ mặc định, vì trạng thái ấy đến được từ server. Cả hai chỉ canh chiều lưu trữ. Ví còn số dư, đã có giao dịch, hay đang gắn mục tiêu thì **vẫn lưu trữ được**; hộp thoại xác nhận nói thẳng rằng trả hoá đơn và nạp mục tiêu tự động sẽ dừng.
  > ✅ **CẬP NHẬT 2026-09-14 — `status` nay ĐI QUA ĐỒNG BỘ hai chiều** (G28 đóng, schema **v22**, payload ví **13 trường**; khối "Lưu trữ ví qua đồng bộ" ở dưới). Hai dòng ⚠️ ngay sau đây ghi trạng thái **khi tính năng được làm**, giữ vì chúng giải thích vì sao mã có hình dạng hôm nay.
  >
  > ⚠️ **`status` là cột CỤC BỘ, không đi theo chiều nào của đồng bộ** — nay là cột cục bộ **duy nhất** còn lại của nhóm này — `bills.anchorDay` mở đường đồng bộ ngày 2026-09-12, `bills.autoPayEnabled` ngày 2026-09-13. Lý do là một con số đo thẳng trên PostgreSQL ngày 2026-09-10: cột `wallet."Status"` là **`varchar(7)`** còn giá trị cần gửi là `'Inactive'` — **8 ký tự**. Bản đầu có đẩy lên, và trên máy ảo nó **kẹt hàng đợi đẩy**, thử lại ở mọi chu kỳ. Nhánh **kéo về** phải im lặng cùng lúc: client không đẩy cột này nên server giữ `'Active'` cho mọi ví của tài khoản còn dùng (chỉ ví của tài khoản đã bị xoá hẳn mới bị `scheduler.service.js` đặt `'Inactive'`), nên một bản chỉ gỡ nhánh đẩy sẽ khiến ví vừa lưu trữ tự bỏ lưu trữ sau đúng một chu kỳ. Tài liệu xin backend nới cột: `docs/superpowers/backend/DA-XONG/WALLET_STATUS_COLUMN_WIDTH.md`. Hệ quả trong lúc chờ: lưu trữ chỉ có hiệu lực trên **máy đã bấm**. ✅ CSDL dev **đã nới** lên `varchar(20)` tối 2026-09-10 (áp tệp 7); client chưa mở lại — người dùng chốt để sau.
  > ⚠️ **Lược đồ PostgreSQL tự mâu thuẫn ở đúng cột này.** `chk_wallet_status` cho phép `ARRAY['Active','Inactive']`, nhưng kiểu cột là `varchar(7)` còn `'Inactive'` dài **8 ký tự** — CHECK tuyên bố hợp lệ một giá trị mà cột không chứa nổi, nên trên thực tế cột này là **một hằng số** chứ không phải một trạng thái. **Hai** cột còn lại của bảng có CHECK kèm chuỗi thì không vướng: `Type` là `varchar(7)` và chuỗi dài nhất CHECK cho phép là `'Banking'` — vừa khít; `Currency` là `varchar(3)` với `VND`/`USD`. Vì thế **"lưu trữ ví không cần một dòng backend nào" (bàn giao 2026-09-09) là kết luận sai**: nó đọc `upsertWallet` — đúng, hàm ấy xử lý `status` ở cả hai nhánh — mà không đo độ rộng cột. ⚠️ **Cập nhật cùng ngày, sau khi gộp `main`:** câu "lược đồ tự mâu thuẫn" nay chỉ đúng với **CSDL dev**, không còn đúng với **mã nguồn** backend — `schema.prisma` đã `VarChar(20)` và tệp `database/7_…sql` có sẵn bước nới cột từ 2026-09-09, và **đã áp lên CSDL dev tối 2026-09-10** — nay câu ấy không còn đúng trên máy này. Xem mục "Đo đầu-cuối rủi ro từ đợt gộp `main`" ngay dưới.
  > **Thiết kế Stitch.** Công tắc bật/tắt ví đã nằm trong thiết kế từ đầu ở cả ba màn ví; nhưng **mục "Đã lưu trữ" là khối mới**, nên nó được thiết kế trên Stitch trước — màn `2c950ea26ebf4a4590a26d0742d2a7dd` (*"Quản lý ví - có mục Đã lưu trữ"*), tạo **mới** chứ không sửa màn đã duyệt. Design system của vùng ví là **`Zenith Wallet`** (`assets/75bae118…`), **không** phải `Kinetic Finance` của dự án — khớp bằng chính màu trong HTML của màn ví hiện có. Màn **Thêm ví** cố ý không có công tắc, dù Stitch vẽ: tạo một ví rồi lưu trữ nó ngay trong cùng một biểu mẫu không có nghĩa gì.
  > **52 test mới**, nền `flutter test` **1896 → 1948**, `flutter analyze` giữ nguyên **25 issue / 0 error**, schema Drift **không đổi** (v20). **Đã kiểm trên `emulator-5554`** ở 411dp, đủ vòng: lưu trữ ví *test* (−10.000đ) → tổng nhảy 8.890.081 → **8.900.081**, hiện dòng "Không gồm 1 ví đã lưu trữ" và mục "ĐÃ LƯU TRỮ (1)" → **khởi động lại app** → **một chu kỳ đồng bộ đầy đủ** (đẩy 1/1, "Đã đồng bộ xong") → trạng thái vẫn còn → bỏ lưu trữ đưa ví về đúng chỗ cũ và tổng về đúng số cũ. Chính máy ảo là nơi bắt được lỗi `varchar(7)`; `flutter test` xanh suốt vì hợp đồng đồng bộ được canh bằng adapter giả, không bằng CSDL thật.
  > **Hai lỗi bắt được trong lúc làm:** `_buildSwitchTile` của màn Sửa ví có `Text` trần trong `Row` nên nhãn dài là **tràn bố cục ở 411dp** (bọc `Expanded`; bắt được vì widget test mới dựng ở khổ 411dp thay vì 800×600); và `ctx.pop` trong hộp thoại ném *"No GoRouter found in context"* — hộp thoại nằm ngoài cây route, phải dùng `Navigator.pop`.
  > **Một test rỗng nghĩa, lần thứ năm của dự án.** Ca "ghi entity trở lại không làm mất trạng thái" đi theo chiều `inactive → inactive`, mà `update_` chỉ ghi những cột companion **có mang** nên cột vắng mặt được giữ nguyên — bản thiếu hẳn dòng `status` vẫn xanh. Đã đổi sang chiều `active → inactive`, chiều duy nhất phân biệt được hai cách cài đặt.
  > ⚠️ **Một phép đo sai trong chính phiên này, ghi lại để không lặp.** Lượt đo `pg_constraint` đầu tiên kết luận bảng `wallet` "không có CHECK constraint nào" và bốn `chk_wallet_*` đã bị sửa nhầm ở `CLAUDE.md` lẫn mục này. Câu truy vấn đúng, nhưng tôi lọc output qua `tail -25` nên **bốn dòng CHECK nằm ở đầu danh sách bị cắt mất**. Đo lại đầy đủ: bảng có **18** ràng buộc, đủ cả bốn CHECK — tài liệu cũ vẫn đúng. Bài học: **đừng lọc output của một phép đo qua `head`/`tail` khi chưa biết nó dài bao nhiêu**; lọc bằng `grep` theo dấu hiệu từng dòng, hoặc in ra tệp rồi đọc. Đây là lần thứ hai của dự án bị output cắt làm sai kết luận (lần trước: `grep` qua rtk, bàn giao 2026-09-09 mục 5.5).

- **Điều chỉnh số dư ví (đối soát)** (2026-09-10, **schema không đổi**). Người dùng đếm ví ngoài đời rồi nhập **số dư thực tế**; app sinh một khoản bù để lịch sử giao dịch khớp lại với số ấy, và khoản bù **nằm ngoài thống kê** — nó là phép *sửa sổ*, không phải thu nhập hay chi tiêu. Khuôn của Money Lover.
  > **Lỗ nó bịt là một lỗ đang chảy.** Ô số dư ở màn Sửa ví vốn **ghi thẳng** vào cột `balance` qua `updateWallet`: cộng hết giao dịch của ví ra một số, ví hiện một số khác, và không màn nào nói vì sao. Đó cũng là thứ khiến "số dư cuối kỳ" của báo cáo — vốn **suy ngược** từ số dư hiện tại (mục 3.16 `ANALYTICS_FEATURE.md`) — không đối chiếu được với gì cả. Nay ô ấy là đường **đối soát**, và có một dòng chú thích ngay dưới nói rõ nó sẽ tạo một khoản trong sổ.
  > **Khoản bù là `thu`/`chi`, KHÔNG phải `transfer`** — dù `transfer` vốn đã bị loại khỏi thống kê nên thoạt nhìn tiện hơn. Lý do: `TransactionRepository._applyBalances` **cố ý không động vào ví nào** khi khoản chuyển thiếu ví đích ("đừng trừ một nửa"), nên khoản bù kiểu ấy sẽ không đổi số dư và **xoá cũng không hoàn lại**. Đi qua `addTransaction` với `thu`/`chi` thì cả phép cộng trừ lẫn phép hoàn lại khi xoá đều có sẵn và đúng cả hai chiều — có test canh đúng ca xoá.
  > **Nhận dạng bằng CẶP điều kiện, cả hai đều đồng bộ được.** Chân ghi chú (tiền tố `Điều chỉnh số dư`) **sửa được** — `TRANSACTION_NOTE_ENCODING.md` nói thẳng đánh đổi ấy — nên có chân thứ hai mang tính cấu trúc: khoản bù **không mang danh mục**, thứ giao diện thêm giao dịch không tạo ra được vì nó **bắt buộc chọn danh mục** (`add_transaction_page.dart:496`). ⚠️ Riêng chân danh mục thì **không đủ**: giao dịch kéo về từ server có thể trống danh mục — **17 hàng** như thế đã có trên CSDL, đo 2026-09-10 — nên loại theo mỗi cột ấy là giấu mất chi tiêu thật.
  > **Gom một trùng lặp đã có, không mở rộng phạm vi.** Luật "`transfer` không phải thu/chi" bị chép tay ở **năm** chỗ (bốn trong `bao_cao_xuat.dart`, một trong `thong_ke_thang.dart`). Cả năm nay đi qua `analytics/domain/khoan_vao_thong_ke.dart`, và vế loại khoản điều chỉnh chỉ thêm vào **một** chỗ. Hai kiểu thuần `DongGiaoDich` và `KhoanThuChi` nhận thêm trường `ghiChu` **không bắt buộc** — để `null` là "nơi gọi chưa điền", và khi ấy hàng được **TÍNH**: mặc định an toàn, vì giấu nhầm một khoản chi thật tệ hơn đếm nhầm một khoản bù.
  > **Ba chốt chặn.** Chênh lệch **bằng 0** thì không ghi gì — `chk_transaction_nonzero_amount` của PostgreSQL bắt `Amount <> 0` (đo 2026-09-10), nên một khoản 0đ là bản ghi vỡ ở tầng CSDL rồi kẹt hàng đợi đẩy. Có **ngưỡng nửa đồng**: số dư là `double` nên mọi phép cộng dồn để lại đuôi lẻ, và không có ngưỡng thì một ví "đúng" vẫn đẻ ra khoản bù `0,0000001đ` — thứ CHECK kia cho đi qua vì nó khác 0 thật. Và **ví lưu trữ thì từ chối**: đóng băng nghĩa là không ghi giao dịch mới.
  > **Đồng bộ: không đổi gì.** Payload giao dịch vẫn **12 trường**. Đo thẳng trên PostgreSQL trước khi làm: `Idcategory` **nullable** thật, `Note` là `text` không giới hạn, `chk_transaction_type` nhận `Transaction | Transfer` nên `thu`/`chi` vẫn ánh xạ đúng.

- **Đo đầu-cuối rủi ro từ đợt gộp `main` 2026-09-10** (**không đổi mã client**, schema không đổi). Bàn giao phiên trước để lại ba rủi ro "chưa ai kiểm đầu-cuối"; đo xong thì cả ba đều thật, và thêm một điều không ai ngờ về G28. Hai tài liệu xin backend mới.
  > **Ghi chú bị server viết lại rồi đè lên máy — G29.** `/sync/push` nay chạy mọi `note` qua `filterSensitiveNote()` trước khi mã hoá. Thêm một khoản qua giao diện trên máy ảo với ghi chú `… STK 1903 4567 8901 23 mat khau wifi`: server lưu `… STK [THÔNG TIN THẺ ĐÃ ĐƯỢC LƯỢC BỎ] Mật khẩu: [ĐÃ LƯỢC BỎ]`, và **cùng giây** lượt kéo về đè lên SQLite (`synced`, không lỗi). Mắt xích đè là **chủ ý** của backend (`Client-app.md` 13.9), nên chỗ sửa là **độ chính xác** của hai biểu thức — số thẻ cộng gộp các số rời nhau và không kiểm Luhn; từ khoá mật khẩu không đòi dấu `:` nên nuốt từ đứng sau, kể cả `(tự` của hậu tố `(tự động)`. Phác thảo sửa kèm theo đã chạy đúng 15/15 ca. Chưa hỏng dữ liệu thật (26 ghi chú đang có, chỉ khoản thử bị viết lại). Tài liệu: `DA-XONG/SYNC_NOTE_FILTER_REWRITE.md`. ✅ 2026-09-11: bộ lọc mới của `main` @ `cc65f4f` (kiểm Luhn, từ khoá mật khẩu đòi `:`/`=`) chạy đúng 15/15 ca theo mã — **G29 đóng**; còn khoá mã hoá viết cứng (CAN-LAM 18 §2.6).
  > ~~**CSDL dev chưa áp `database/7`–`11`.**~~ ✅ **Đã áp cả năm tệp tối 2026-09-10** theo yêu cầu đích danh của người dùng: 7–10 bằng `pg`, mỗi tệp một giao tác; 11 bằng `scripts/apply_migration_11.js` với **khoá mặc định** (người dùng chọn — 1 số điện thoại được mã hoá); rồi tắt cả cây `npm run dev`, `prisma generate`, chạy lại. Đo lại đủ mọi dấu hiệu mục 5 của tài liệu; `getAccountValidity(10)` trả hàng thật, không `WARN`; socket trên máy ảo nối lại. Còn lại cho backend: mục 4.2 và 4.3 (⚠️ 2026-09-11: 4.3 xong ở HTTP — lỗi lược đồ ở `authenticate` nay trả 503; 4.2 một phần, tệp `)2` còn xoá cứng — CAN-LAM 18 §2.4). Ảnh chụp trước khi áp: 5 và 6 đã áp; 7–11 không bước nào có mặt. Backend vẫn chạy chỉ vì Prisma Client trong `node_modules` cũng cũ (sinh 2026-09-07) — nên `middleware/auth.js` vỡ ở mọi request vì chọn trường `reason_inactive` và **cho qua** (tài khoản bị khoá vẫn dùng được API), còn đường xoá / huỷ xoá tài khoản client gọi thì hỏng. ⚠️ `prisma generate` trước khi áp 8–9 sẽ tắt đăng nhập — cột `Reason_Inactive`/`Countdown` đo ra `42703`. Tài liệu: `DA-XONG/DEV_DB_MIGRATIONS_7_11.md`.
  > **G28 dời chỗ chặn từ mã sang CSDL.** Tệp 7 (`7523c8c`, 2026-09-09) có sẵn bước nới `wallet."Status"` lên `varchar(20)` và `schema.prisma` đã khai `VarChar(20)` — backend làm xong phần mã **một ngày trước** khi `WALLET_STATUS_COLUMN_WIDTH.md` được viết, chỉ là trên `main` chưa gộp về (đo bằng `git show 53a370f:` và `bef37d3:`). Mục 4b của tài liệu ấy (tạo migration `varchar(16)`) nay đã bị thay, vì nó sẽ đè lên `varchar(20)`. Người dùng vẫn chốt việc phía client **để sau**. ✅ Tệp 7 đã áp lên CSDL dev tối 2026-09-10 — chỗ chặn phía server của G28 đã hết trên máy này.
  > **Ba điểm cùng gốc, không chặn client:** khoá mã hoá đang là chuỗi mặc định viết trong mã (`.env` không có `DATA_ENCRYPTION_KEY`), và `decrypt()` hỏng thì trả nguyên `enc:…`; `dedup.repository.js` so khớp trên ghi chú đã mã hoá; `bank.worker.js` ghi ghi chú dạng rõ. ⚠️ 2026-09-11: hai điểm sau đã sửa, khoá mã hoá viết cứng vẫn còn (CAN-LAM 18 §2.6).
  > **Hai sai lầm trong chính phiên đo, ghi lại để không lặp.** (1) Tạo một tệp script đo **bên trong `src/Backend`** — vi phạm quy tắc 1 dù chỉ để đọc, và nodemon theo dõi mọi `.js` ở đó; xoá ngay, chuyển sang `node -e`. Script đo đặt ở thư mục tạm hoặc chạy nội tuyến. (2) Kết luận vội rằng lỗi `prisma.account` là do **CSDL** thiếu cột, trong khi thông báo `Unknown field … for select statement` là lỗi **kiểm tra của Prisma Client** — truy vấn trần không `select` vẫn chạy. Phân biệt được hai loại là thứ quyết định cảnh báo "đừng `generate` trước".

- **Hai ràng buộc ví của server — client chặn trước** (2026-09-10, **schema không đổi**). Lượt rà soát CSDL sau khi gộp `main` đo `pg_indexes` (không phải `pg_constraint`) và thấy bảng `wallet` có **bốn** partial unique index từ migration 2026-09-01 — trong khi ba tài liệu client (`CLAUDE.md`, mục 14 ở trên, `Rule_project.md` 2.1) và một test ghi *"không unique index nào chặn ở cả hai đầu"*. Sai vì partial index không hiện ở `pg_constraint`. Hai trong bốn index là thứ client đang **vi phạm được**: `uq_wallet_account_name_active` (tên ví duy nhất trong tài khoản — client không kiểm trùng tên) và `uq_wallet_saving_active` (**một ví Tiết kiệm mỗi tài khoản** — client tạo sẵn "Tiết kiệm" cho tài khoản mới rồi vẫn cho chọn lại loại ấy). Vi phạm là 23505 → `UNIQUE_VIOLATION` → ví xếp vĩnh viễn, giao dịch trong ví vỡ FK và thử lại mãi — im lặng, cùng lớp với `ewallet`/`debt`.
  > **Một định nghĩa, ba tầng.** `wallet/domain/rang_buoc_vi.dart` (thuần) giữ cả hai luật, so tên bằng `normalizeCategoryName` — **siết hơn** server (server so chính xác), có chủ ý để dự án chỉ có một phép "hai tên là một". Chốt ở `WalletLocalDataSourceImpl._kiemRangBuocServer`, gọi **trước** khi ghi ở cả `insert` lẫn `update` (cùng chỗ với chốt ví mặc định). Màn Thêm ví khoá ô "Tiết kiệm" kèm một dòng giải thích và báo trùng tên ngay lúc bấm Lưu. Ba điều cả hai luật cùng theo, vì index theo đúng thế: ví đã xoá mềm không giữ chỗ; ví **lưu trữ vẫn giữ** (index không nhìn `Status`); chỉ trong một tài khoản.
  > **Luật "một ví Tiết kiệm" là TẠM.** Nó chỉ có ở SQL (bản 2026-08-26), không có trong `Rule_project.md`, và app thị trường cho nhiều ví tiết kiệm. Người dùng chốt: xin backend bỏ index **và** chặn tạm trong lúc chờ. Tài liệu xin: `DA-XONG/WALLET_SAVING_INDEX.md` (kèm xin mã lỗi `WALLET_NAME_DUPLICATE`/`WALLET_DEFAULT_DUPLICATE`). Khi backend xác nhận, gỡ `viTietKiemDaCo` và hai chỗ gọi; luật trùng tên ở lại. ✅ 2026-09-11: `database/12` đã bỏ index (CSDL dev đã áp) và hai mã `WALLET_*_DUPLICATE` đã có; chốt tạm phía client gỡ cùng ngày (G30 đóng — khối "Gỡ chốt một ví Tiết kiệm" dưới).
  > **Bịt luôn một lỗ có sẵn ở màn Thêm ví:** trang dựng `WalletCubit` **riêng** qua `BlocProvider`, không ai nghe `WalletError` của nó — mọi lỗi datasource khi thêm ví (kể cả ba ràng buộc xoá, nếu có ngày chúng áp cho đường thêm) đều **im lặng**: trang pop, ví không có. Nay trang đọc lại state sau `addWallet`; lỗi thì hiện và ở lại.
  > **Test:** 11 ca thuần (`domain/rang_buoc_vi_test`), 9 ca datasource (`wallet_unique_constraints_test`), 4 widget test ở 411dp qua `GoRouter` thật (`wallet_add_guard_ui_test`). Đã **gỡ chốt rồi chạy lại** để chắc test đỏ: 7 ca đỏ. Lượt đỏ đầu tiên đỏ vì lý do sai — test gõ tên vào `TextField` **đầu tiên**, mà ô đầu là ô số dư — nên phải tìm ô tên theo `hintText`.

- **Rà soát CSDL mới sau khi gộp `main` — bốn tài liệu xin backend** (2026-09-10, **không đổi mã client**, schema không đổi). Đọc toàn bộ `docs/Rule_Project/`, `schema.prisma`, `database/*.sql`, module đồng bộ và xác thực của backend, rồi đo lại trên CSDL dev. Thêm mục **13–16** vào `CAN-LAM/README.md`, nâng tổng lên **mười lăm** (⚠️ 2026-09-11: sau khi gộp `main` @ `cc65f4f` và viết mục 19, `CAN-LAM/` còn **3** tài liệu — mục 17, 18 và 19; bốn tài liệu của khối này đã sang `DA-XONG/`).
  > **Body 401 không mang `code` / `reason_inactive`.** `ResponseHandler.unauthorized` nhận hai tham số, nên đối số thứ ba từ `middleware/auth.js:89` rơi mất — đo bằng cách chạy nó với một `res` giả. JSON mẫu ở `Rule_project.md` 11.3 và `docs/progress/Client-app.md` 10.3/11.3 chưa từng được sinh ra, và handshake socket còn gắn `ACCOUNT_DELETED` cho cả tài khoản bị khoá. Hệ quả: nhánh HTTP của cưỡng chế đăng xuất chưa có gì để đọc; nhánh socket thì client làm được ngay. `DA-XONG/AUTH_401_BODY_CODE.md`. ⚠️ 2026-09-11: body 401 HTTP nay mang `code`, `idaccount`, `reason_inactive`; nhưng bắt tay socket và `/auth/refresh` từ chối mọi tài khoản (CAN-LAM 17 A), và lời từ chối ở socket không mang mã (CAN-LAM 18 §2.1).
  > **`goal.Priority`: `null` thành `0` — tái hiện đầu-cuối.** `mapEntityFields('goal')` gọi `Number(m.priority)`, mà `Number(null) === 0`. Tạo mục tiêu "ThuUuTien" trên `emulator-5554` cạnh hai mục tiêu đã sắp: một giây sau khi lưu nó đứng **cuối**; 16 giây sau, qua một chu kỳ đẩy rồi kéo, nó đứng **đầu** và server mang `Priority = 0`. Client không bao giờ tự sinh giá trị ≤ 0 (`goal_priority.dart:101-104`). Mở **G32**; `DA-XONG/GOAL_PRIORITY_NULL_TO_ZERO.md`. Câu dọn dữ liệu trong tài liệu ấy cố ý **không** đổi `Update_at`: đổi thì sửa đổi ngoại tuyến của người dùng thua luật ghi-sau-thắng và mất. ✅ 2026-09-11: push giữ `null`, nhánh tạo mặc định `null`, tệp 12 đưa hàng `<= 0` trên CSDL dev về `NULL` — **G32 đóng**.
  > **Ánh xạ lỗi `/sync/push`.** Prisma 6.19.3 dịch `22001` thành `P2000` và không nhánh nào bắt, nên tên mục tiêu/hoá đơn dài hơn 100 ký tự hoặc tên danh mục dài hơn 200 thành `DB_ERROR` → client xếp tạm thời → gửi lại mãi. Bốn form ví, mục tiêu, hoá đơn, danh mục **không có `maxLength` nào** (đo trước bản vá — phía client đóng ở khối ngay dưới). Thêm nữa, `sync.validation.js` trả 400 **cả lô** khi một giá trị sai, và client coi 400 cả lô là lỗi đường truyền nên giữ lại **mọi** thao tác. Mở **G31**; `DA-XONG/SYNC_PUSH_ERROR_MAPPING.md`. ✅ 2026-09-11: `22001`/`P2000` và `23502` nay thành `CONSTRAINT_VIOLATION` (client xếp vĩnh viễn), lỗi từng thao tác vào `results[i]` thay vì 400 cả lô — **G31 đóng**.
  > **Tài liệu backend nói ngược mã và CSDL.** Bản đo chiều ghi 31 chỗ chia bốn nhóm; ✅ tối cùng ngày đo lại sau khi áp CSDL và viết lại `RULE_PROJECT_DOC_DRIFT.md` thành hướng dẫn sửa theo dòng — **56 chỗ** ở bốn tệp (25 mục cũ nhóm A/C cộng 13 chỗ mới), ba việc sửa mã (thêm `Provider` `'ORC'`/`'OCR'` tự mâu thuẫn), và danh sách các dòng client từng viết thẳng vào tài liệu backend. Nội dung đo buổi chiều: Đáng chú ý: `New_Database.md` thiếu năm cột client đang đồng bộ và ghi sai unique index của `category`, `wallet`, `transaction`; `Rule_project.md` tự mâu thuẫn hai lần (thứ tự đồng bộ còn nhắc hai bảng nhóm đã DROP; câu "dùng trigger chặn trùng tên với danh mục mặc định" nằm cùng tệp với câu "trigger ấy đã gỡ"); `docs/progress/Backend.md` mục 9 không nhắc mục CAN-LAM nào, và năm script test "100% PASS" ở mục 10 không có trong repo vì `.gitignore` bỏ qua `Test/` có chủ ý. `DA-XONG/RULE_PROJECT_DOC_DRIFT.md`. ⚠️ 2026-09-11: sau `7675b35` mới 11/56 chỗ sửa đúng; `'ORC'` phần lớn đã về `'OCR'`, còn sót ở `sync.repository.js:308` (CAN-LAM 18 §2.8 và §3).
  > **Ba bẫy đo trong phiên, ghi lại để không lặp.** (1) `grep` qua rtk trả **rỗng, không báo lỗi** cho một mẫu có dấu `(` dù tệp có khớp — đo lại bằng script Python ở thư mục tạm. Đây là lần thứ ba của dự án output công cụ làm sai một phép đo. (2) Một lệnh `cd` làm thư mục làm việc của **các lệnh chạy song song sau đó** trôi theo, nên đường dẫn tương đối cho ra "không có kết quả" thay vì báo lỗi — dùng đường dẫn tuyệt đối. (3) Script đếm mục của README đếm ra 16 thay vì 15 vì cụm "không đếm riêng nữa" bị **ngắt dòng** giữa chừng; phải gom khoảng trắng trước khi so chuỗi.

- **Giới hạn độ dài tên ở client — đóng G31 phía client** (2026-09-10, **schema không đổi**). Bảy ô tên — Thêm ví, Sửa ví, Thêm/Sửa mục tiêu, Thêm hoá đơn, Sửa hoá đơn, Thêm/Sửa danh mục, Nhóm danh mục — đi qua bộ lọc mới `GioiHanDoRong` ở `lib/core/utils/gioi_han_do_dai.dart`. `DoRongCot` ở cùng tệp giữ độ rộng cột đo trên PostgreSQL: 100 cho tên ví, mục tiêu, hoá đơn; 200 cho tên danh mục.
  > **Vì sao không dùng `maxLength`.** PostgreSQL đếm `varchar(n)` theo **code point**, còn `maxLength` đếm theo **cụm grapheme** — chữ gõ ở dạng tách dấu (một chữ "ề" là 3 code point) và emoji (emoji gia đình là 5) lọt qua rồi vẫn vỡ `P2000`. `maxLength` còn vẽ bộ đếm "0/100" mà thiết kế Stitch của cả bảy ô đều không có (dò HTML bảy màn). Bộ lọc cắt theo trọn cụm grapheme, và theo đúng chính sách của Flutter về việc cắt lúc bộ gõ đang ghép chữ: Android cắt ngay — nên bấm Lưu khi chữ cuối chưa chốt vẫn không lọt — còn iOS và web chờ ghép xong.
  > **Test:** 12 ca thuần (`core/utils/gioi_han_do_dai_test.dart`) và 7 widget test, mỗi ô một ca: sáu ca gắn vào tệp test sẵn có của từng màn, một tệp mới cho màn Thêm/Sửa mục tiêu (`goal_add_name_limit_test.dart` — màn này trước đó chưa có widget test nào). Lượt đỏ có 15 ca đỏ, đều vì thiếu tính năng. Nền `flutter test` **2000 → 2019**, `flutter analyze` giữ **25 issue / 0 error**.
  > **Kiểm trên `emulator-5554` ở 411dp:** gõ 120 ký tự vào ô tên mục tiêu, ô dừng ở **100**. Cuộn hết form Thêm mục tiêu từ đầu tới nút tạo: **0** pixel vàng trên mọi ảnh chụp.
  > **Hai bẫy khi dựng test màn Thêm mục tiêu, ghi lại để không lặp.** (1) Ảnh đầu trang là `NetworkImage`, mà `flutter test` trả 400 cho mọi request nên ảnh ném `NetworkImageLoadException` và làm đỏ test. Móc có sẵn `debugNetworkImageHttpClientProvider` nhận một `HttpClient` giả trả PNG trong suốt — và phải **đặt lại null ngay trong thân test**, vì bộ test kiểm biến debug của painting trước cả `tearDown`. (2) Ở 411dp bộ test báo tràn 35px và 157px ở hai hàng chữ, trong khi máy ảo cùng bề rộng **không** tràn: font của bộ test rộng hơn ngoài đời (bẫy 4.4 `docs/ANALYTICS_FEATURE.md`). Test ô tên vì thế dựng khổ rộng; đừng đọc hai con số ấy như lỗi bố cục thật.
  > **Fixture Unicode phải viết bằng escape.** Chuỗi tách dấu gõ thẳng vào tệp test không chắc còn ở dạng tách sau khi qua công cụ ghi tệp, nên hai fixture của tệp test thuần được ghi lại bằng escape Unicode của Dart và in code point ra kiểm trước lượt đỏ — đúng bài học ở mục 7 `CATEGORY_RATIONALE.md`.

- **Đọc `priority <= 0` là chưa sắp — đóng G32 phía client** (2026-09-10, **schema không đổi**). Backend ép `null` thành `0` (`Number(null)` ở `mapEntityFields('goal')`; ✅ 2026-09-11: backend đã sửa — giữ `null` — nên phép đọc dưới đây nay là lớp phòng thủ cho dữ liệu cũ và bản client cũ), và lượt tái hiện ở khối "Rà soát CSDL mới" bên trên cho thấy mục tiêu chưa sắp nhảy lên đầu sau 16 giây. Client không bao giờ tự sinh `priority <= 0`, nên đọc mọi giá trị ấy như `null` là không đoán nhầm.
  > **Một định nghĩa, ba ranh giới.** `goal/domain/uu_tien_hop_le.dart` (thuần Dart, không import gì) áp ở `GoalEntity.fromDrift` — mọi đường đọc mục tiêu, nên hàng `0` đã nằm sẵn trong SQLite cũng về đúng chỗ — ở nhánh kéo về của `SyncEngine` (lưu `NULL`), và ở payload đẩy lên (gửi `null`, để hàng tự lành khi backend sửa). **Không** chỉ vá chỗ sắp xếp: `_mocChenDuoc` coi `0` là một số thật, nên kéo một mục tiêu xuống sau hàng mang `0` sẽ tính ra `0 + 100` và nó không về cuối — danh sách và phép kéo thả thấy hai giá trị khác nhau.
  > **Test:** 4 ca thuần (`goal/uu_tien_hop_le_test.dart`), 1 ca repository (hàng mang `0` đọc ra `null` ở cả hai đường đọc), 1 ca payload đẩy trong `sync_payload_contract_test.dart`, và tệp mới `sync_pull_goal_priority_test.dart`. Lượt đỏ có 5 ca đỏ, đều vì `0` chưa được đổi. Nền `flutter test` **2019 → 2026**, `flutter analyze` giữ **25 issue / 0 error**.
  > **Kiểm trên `emulator-5554`:** cài bản vá, mục tiêu thử "ThuUuTien" — kéo về từ trước bản vá và đang đứng đầu — về **cuối** danh sách ngay khi mở trang, không cần đồng bộ lại. Sau đó xoá mềm nó qua giao diện.
  > **Bẫy khi chèn test vào tệp có sẵn:** neo chèn bằng một chuỗi tiếng Việt không khớp dù nhìn giống hệt — dạng Unicode của chữ có dấu trong tệp khác với chuỗi tự gõ. Neo bằng chuỗi ASCII (tên hàm, dấu `}` cuối tệp) thì khớp.

- **Cưỡng chế đăng xuất và tài khoản chờ xoá — spec chờ duyệt; áp CSDL mới** (tối 2026-09-10, **chưa đổi mã client**, schema không đổi; ✅ spec duyệt 2026-09-11 — khối "Duyệt spec cưỡng chế đăng xuất" cuối mục này). Mở hạng mục 5 của lượt rà soát (`docs/progress/Client-app.md` mục 10–12). Spec `docs/superpowers/specs/2026-09-10-cuong-che-dang-xuat-va-cho-xoa-design.md` (`645d1f2`) ghi năm quyết định đã chốt với người dùng — dùng tiếp 30 ngày kèm thẻ nhắc đóng được; bị khoá thì giữ SQLite, bị xoá thì dọn; lý do hiện bằng hộp thoại "Đã hiểu"; một cửa vào `AuthBloc` — cùng ba màn Stitch mới: `657d29a8…` (Trang chủ có thẻ nhắc), `13a6c1f6…` (Cài đặt đang chờ xoá), `97dd48e7…` (hộp thoại bị vô hiệu hoá).
  > **Tìm ra một lỗi đang chạy — G33.** Trang Xoá tài khoản hứa *"đăng nhập lại là tự khôi phục"* theo đặc tả 2026-08-17, trong khi backend chạy theo đặc tả mục 12 (`pendingDeleteCancelled` luôn `false`). Người tin lời hứa sẽ mất tài khoản sau 30 ngày mà không được báo. Hai tài liệu thiết kế cũ ở `docs/superpowers/auth/` đã được gắn dòng "bị thay một phần". ✅ Sửa cùng ngày (2026-09-11) — khối "Sửa G33 — tài khoản chờ xoá dùng tiếp 30 ngày" dưới (G33 đóng).
  > **Áp `database/7`–`11` lên CSDL dev** theo yêu cầu đích danh của người dùng — chi tiết ở khối "Đo đầu-cuối rủi ro từ đợt gộp `main`" bên trên và banner đầu `DA-XONG/DEV_DB_MIGRATIONS_7_11.md`. Sau khi áp, mọi tình huống của spec dựng được trên backend thật, **trừ** body 401 có mã (CAN-LAM 13; ⚠️ 2026-09-11: sau gộp `main` và áp tệp 12, body 401 HTTP đã có mã, nhưng bắt tay socket và `/auth/refresh` từ chối mọi tài khoản — CAN-LAM 17 A, spec §7.3).
  > **Ba bẫy Stitch trong phiên.** (1) `edit_screens` và `generate_screen_from_text` **hết thời gian chờ** ở mô hình mặc định nhưng chạy xong ngay với `modelId: GEMINI_3_8_FLASH`. (2) Màn sinh ra từ hai lệnh ấy **không hiện** trong `list_screens` lẫn `get_project` trong nhiều phút sau (màn `13a6c1f6…` có thật, mở được bằng `get_screen`) — nên không dò được màn do lần hết giờ sinh ra, và canvas có thể có **bản trùng**. (3) Stitch tự áp design system khác ("Kinetic Clarity") cho màn sửa, và dựng hộp thoại ở khung **máy tính** dù yêu cầu mobile — spec ghi rõ lấy màu và cỡ chữ theo Kinetic Finance.

- **Soát `7675b35` trên `main` — CAN-LAM 17** (2026-09-11, **không đổi mã client**, schema không đổi). Đầu phiên, `origin/main` đã có thêm `7675b35 fix backend 3` (NPBao, 23:15 ngày 10/09), gộp **sau** khi nhánh này vào `main` ở PR #71 — một commit tự nhận làm xong mọi tài liệu CAN-LAM, kèm `database/12`. Nó sửa đúng những tệp spec cưỡng chế đăng xuất dựa vào, nên spec được soát lại theo `main` cùng ngày trước khi trình duyệt lại — §3.3 đổi cách interceptor xoá token (server thu hồi refresh token trước khi trả 401 có mã), và thêm §3.6b *không dọn SQLite khi `daXoa` đến từ nhánh làm mới* (đề xuất mới; ✅ duyệt 2026-09-11). Lúc soát, nhánh này **chưa gộp** commit ấy (✅ gộp cùng ngày — khối "Gộp `main` @ `cc65f4f`" ngay dưới); lúc ấy CSDL dev **chưa áp** tệp 12 (đo chỉ đọc: không cột nào của tệp 12, `uq_wallet_saving_active` còn, `chk_bill_pay_status` chưa có `'Skipped'`; ✅ áp cùng ngày — khối "Áp `database/12`" dưới). `CAN-LAM/FIX_BACKEND_3_REGRESSIONS.md`.
  > **Hồi quy A — `accountRejection` không bao giờ trả `null`.** Đo bằng cách lấy hàm ra từ `git show origin/main:…` rồi chạy với `{valid: true, status: 'Active'}`: vẫn trả lý do từ chối "tài khoản đã bị xoá". Bắt tay socket và `/auth/refresh` gọi nó không điều kiện, nên kênh thời gian thực không nối được, người dùng bị đăng xuất khi token 7 ngày hết hạn, admin sau mỗi 15 phút (`axios-client.js` của Admin-web làm mới hỏng là về `/login`). Hàm ấy chép gần nguyên văn đề xuất của **chính client** ở `AUTH_401_BODY_CODE.md` 4.2 — bản đề xuất cũng không trả `null`. Kèm một ca phải đi riêng: lỗi lược đồ (`errorType: 'SCHEMA_ERROR'`) mà lọt vào hàm ấy là thành `ACCOUNT_DELETED`, tức lý do để client **dọn dữ liệu trên máy**.
  > **Hồi quy B — chốt trả hai lần đặt nhầm chỗ.** `upsertBill` từ chối mọi lần đổi `'Payed'` sang trạng thái khác, nên hoàn tác thanh toán (`undoPayment` gửi `'Pending'`) kẹt hàng đợi đẩy, trong khi hai khoản chi của hai máy vẫn lọt. Kèm bẫy thứ tự: trong một lô, `getOperationWeight` xử lý **xoá** giao dịch (60) **sau** **ghi** giao dịch (40), và client đẩy giao dịch đã xoá mềm bằng thao tác `delete` — nên cả chốt đặt đúng chỗ cũng từ chối nhầm ca "hoàn tác rồi trả lại trước khi đồng bộ", nếu không loại trừ giao dịch đang bị xoá trong lô.
  > **C — mã lỗi.** Ba mã mới (`BILL_ALREADY_PAID`, `WALLET_NAME_DUPLICATE`, `WALLET_DEFAULT_DUPLICATE`) lúc soát chưa nằm trong `_permanentCodes`, nên gộp `main` là chúng rơi xuống `transient`; tài liệu backend lại ghi chúng "ánh xạ thành `CONSTRAINT_VIOLATION`". ⚠️ Hai mã `WALLET_*` là **client xin** (`WALLET_SAVING_INDEX.md` 4.2). ✅ Client đã thêm cả ba mã vào `_permanentCodes` cùng ngày — khối ngay dưới.
  > **Bẫy trong phiên: quy lỗi cho đội khác trước khi soát yêu cầu của chính mình.** Lượt báo đầu tiên xếp "lệch mã lỗi" vào lỗi của `7675b35`; chỉ khi đọc lại tài liệu CAN-LAM của client mới thấy cả `BILL_ALREADY_PAID` lẫn hai mã `WALLET_*` đều là tên client đề xuất, và hàm ở hồi quy A là hàm client viết. Trước khi quy một chỗ lệch cho backend, `grep` tên ấy trong `docs/superpowers/backend/` trước.

- **Ba mã lỗi mới của `7675b35` vào `_permanentCodes`** (2026-09-11, **schema không đổi**). `WALLET_NAME_DUPLICATE`, `WALLET_DEFAULT_DUPLICATE` (client tự xin ở `WALLET_SAVING_INDEX.md` 4.2) và `BILL_ALREADY_PAID` đã có trên `main`. Tập mã vĩnh viễn là **danh sách trắng**, nên thiếu chúng thì ngày gộp `main` bản ghi dính các mã ấy bị gửi lại ở mọi chu kỳ, và giãn cách luỹ tiến kéo chậm cả hàng đợi. Nay chúng bị chặn theo thời gian (`sync_engine.dart:1631-1648`). Làm trước khi gộp, vì việc này không phụ thuộc backend.
  > **Không sửa được hoàn tác hoá đơn.** Xếp `BILL_ALREADY_PAID` vĩnh viễn chỉ ngăn việc gửi lại vô ích; chốt ở `upsertBill` của `main` vẫn từ chối hoàn tác (hồi quy B, CAN-LAM 17) — việc ấy của backend. ✅ Backend bỏ chốt ấy (gộp `cbbeeb4` 2026-09-12), hoàn tác đã lên server — nhưng chốt mới ở `upsertTransaction` khi ấy chưa có (✅ có từ `7779999`, gộp tối muộn cùng ngày — khối "Gộp `main` @ `7779999`…" dưới).
  > **Test:** 3 ca mới ở `core/sync/sync_failure_handling_test.dart`, cùng khuôn các ca mã sẵn có — `SyncEngine` thật, chỉ giả tầng HTTP, kiểm `syncBlockedUntil`. Lượt đỏ đúng 3 ca đỏ, cả ba `Expected: DateTime:<2026-09-03 08:00:30.000>`, `Actual: <null>`. Nền `flutter test` **2026 → 2029** (155 giây), `flutter analyze` giữ **25 issue** — đọc thẳng log: 20 info, 5 warning, 0 error.
  > **Bẫy đo trong phiên:** dòng `warning` của `flutter analyze` in sát lề, không thụt đầu dòng như `info`, nên đếm theo mẫu `^\s+warning - ` ra **0** dù có 5 — chỉ lộ ra vì tổng theo mức (20) lệch dòng tổng kết (25). Đếm theo mức thì đối chiếu lại với dòng tổng kết.

- **Gộp `main` @ `cc65f4f` về nhánh này** (2026-09-11, theo yêu cầu người dùng; **không đổi mã client**, schema Drift không đổi). Mang về `7675b35` (mã backend, `database/12_Can_Lam_Align_Schema_Fixes.sql`, `scripts/apply_migration_12.js`), `f8ab027` (chuyển 15 tài liệu `CAN-LAM/` → `DA-XONG/`, viết lại đầu `CAN-LAM/README.md` thành "15/15 mục đã hoàn tất", thêm mục 11.36 vào `Project.md`) và `f9d13c9` (chỉ `docs/Rule_Project/Data_Security.md`). Một xung đột, ở `CAN-LAM/README.md`: giữ nguyên văn tiêu đề và khối 🎉 của backend, thay banner cũ bằng banner "đã gộp, client chưa soát từng mục", trỏ 17 liên kết của mục 1–2 sang `../DA-XONG/`. Sửa thêm 7 liên kết hỏng vì chuyển tệp ở `DA-XONG/` và `TRANSACTION_NOTE_ENCODING.md`, và các câu "chưa gộp" ở `CLAUDE.md`, `CLIENT_APP_KNOWN_GAPS.md`, `FIX_BACKEND_3_REGRESSIONS.md`, spec cưỡng chế đăng xuất và khối ngay trên. Sau gộp, `git diff origin/main -- src/Backend` rỗng và `src/Client-app` không đổi so với `9f57342`.
  > **Lúc gộp, máy này chưa theo kịp mã đã gộp:** CSDL dev chưa áp `database/12` và Prisma Client chưa sinh lại, nên chạy backend từ nhánh này là đồng bộ vỡ (mã đọc/ghi `category.Color`, bốn cột mới của `bill`, `transaction.Idbill`) — ✅ cả hai xong cùng ngày, khối kế tiếp. Dù áp xong, bắt tay socket cùng `/auth/refresh` vẫn từ chối mọi tài khoản cho tới khi backend sửa CAN-LAM 17 mục A — nên nhánh socket của spec cưỡng chế đăng xuất **không còn kiểm đầu-cuối được** trên máy này (spec §7.3). ✅ 2026-09-12: gộp `cbbeeb4`, bắt tay nối được — kiểm lại được.
  > **Chưa làm (việc riêng, chờ người dùng):** đối chiếu 15 mục backend tự nhận xong với mã và CSDL; viết lại mục 1–2 của `CAN-LAM/README.md`; và **59** chỗ ở **19** tệp (đếm bằng máy 2026-09-11, trừ tài liệu backend) còn ghi đường dẫn `CAN-LAM/<tệp đã chuyển>` dạng chữ — không phải liên kết nên không hỏng khi bấm, nhưng chỉ sai chỗ. ✅ Cả ba làm cùng ngày: mục 1–2 của `CAN-LAM/README.md` viết lại theo phép đối chiếu (chi tiết ở mục 18 `VERIFY_7675B35_REMAINING.md`), và đường dẫn chữ đã đổi sang `DA-XONG/` trong tài liệu và mã client (còn sót ở `docs/Rule_Project/` — chỉ đọc — và `plans/`, gitignore).

- **Áp `database/12` lên CSDL dev + `prisma generate`** (2026-09-11, **không đổi mã client** — chỉ chú thích, schema Drift không đổi). Người dùng yêu cầu đích danh *"hãy chạy để cập nhật database mới nhất"*. Đọc tệp trước khi chạy: không xoá cứng, chỉ `ADD COLUMN IF NOT EXISTS`, đổi hai CHECK, thêm hai FK và hai index, `DROP INDEX uq_wallet_saving_active`, một `UPDATE goal`. Đích đo trước là `localhost:5432/PersonFinance`. Áp bằng gói `pg` từ `src/Backend`, bọc `BEGIN`/`COMMIT` tường minh: 18 câu, `UPDATE` đổi 1 hàng, `COMMIT`. Backend tắt sẵn, 14 tiến trình `node` đều là MCP server nên `generate` không vướng khoá engine.
  > **Đo trước/sau (chỉ đọc):** đủ bảy cột mới — `category.Color` varchar(9), `transaction.Idbill` varchar(36), `bill.Previous_bill_id`, `Period_end`, `Auto_pay` (NOT NULL DEFAULT false), `Anchor_day`; `fk_transaction_bill` và `fk_bill_previous_bill` là SET NULL; `chk_bill_anchor_day` 1..31; `chk_bill_pay_status` nhận thêm `'Skipped'`; `uq_wallet_saving_active` mất. `goal.Priority`: 1 hàng `<= 0` trước, 0 sau (hàng ấy nay `NULL`). Số hàng bảy bảng không đổi (account 3, wallet 5, category 58, transaction 44, bill 14, goal 3, budget 6). Prisma Client sinh lại đọc được cả bảy cột.
  > **Lệch còn lại** (`prisma migrate diff --from-schema-datasource … --to-schema-datamodel …`, chỉ đọc — trước 11 câu, sau 6): `budget.Threshold_Warning_Percent` **vẫn mặc định `0`** trong CSDL — `Project.md` 11.36 ghi đợt này bỏ mặc định ấy nhưng tệp 12 không có bước nào cho `budget`, nên phía CSDL của việc (D) chưa xong; `idx_bill_previous_bill` / `idx_transaction_bill` tạo dạng partial (`WHERE … IS NOT NULL`) mà Prisma vẫn báo thiếu — vô hại; `account_Email_key`, `user_Email_key`, `idx_transaction_goal` đã lệch từ **trước** tệp 12.
  > **Chưa làm:** chạy lại backend để kiểm đầu-cuối; gỡ chốt tạm "một ví Tiết kiệm" phía client (G30 — ✅ làm cùng ngày). Chú thích ở `rang_buoc_vi.dart`, `wallet_add_page.dart` và `rang_buoc_vi_test.dart` đã sửa theo.

- **Soát toàn bộ tài liệu sau khi gộp `main` và áp `database/12`** (2026-09-11, **không đổi hành vi mã client** — chỉ chú thích và chuỗi `reason:`, schema Drift không đổi). Người dùng yêu cầu *"kiểm tra toàn bộ các tài liệu đã được cập nhật chưa"* rồi *"hãy làm đi"*. Backend tự báo "15/15 mục đã hoàn tất" (`f8ab027`), nên lượt này đối chiếu **từng tài liệu** với mã HEAD `src/Backend` và CSDL dev thay vì tin báo cáo — bốn agent kiểm chứng chỉ đọc (chạy hàm thuần bằng `node -e`, truy vấn chỉ đọc, `prisma migrate diff`), một agent kiểm kê câu mô tả trong tài liệu client, rồi năm agent sửa theo nhóm tệp tách rời, dùng chung một bảng sự thật; phiên chính tự đo lại những kết luận nặng nhất trước khi ghi.
  > **Kết quả phía backend:** sáu tài liệu xong trọn, bảy còn một phần, hai chưa — bảng ở mục 2 `CAN-LAM/README.md`, việc còn lại gom vào tài liệu mới `CAN-LAM/VERIFY_7675B35_REMAINING.md` (**mục 18**; spec cưỡng chế đăng xuất đổi `AUTH_PROFILE_COUNTDOWN.md` thành mục 19). Ngoài ba hồi quy đã biết (mục 17), đo thêm được: bắt tay socket đọc `rejection.code` thay vì `rejection.data.code`; `bank_transaction.incoming` nay **phát hai lần** mỗi giao dịch; giao dịch SePay ghi `type` `'Chi'`/`'Thu'` vỡ `chk_transaction_type` (suy từ mã, có từ trước); khoá mã hoá rơi về chuỗi viết cứng; tệp `database/)2_can_lam_all_migrations.sql` còn `DELETE FROM "category"`; `budget.Threshold_Warning_Percent` vẫn `DEFAULT 0` trên CSDL; và tài liệu backend còn **45/56** chỗ chưa đúng.
  > **Kết quả phía client:** **G29, G31, G32 đóng** (backend sửa trong `7675b35`; lớp phòng thủ phía client — bộ lọc ô nhập, đọc `priority <= 0` — vẫn giữ). **G24 đổi bản chất**: server đã có cột `category.Color` với khoá `color`, nhưng client gửi và đọc `colour` cho danh mục (`categoryForPush` không đổi khoá như `walletForPush`), nên màu danh mục vẫn không đi — nay là lỗi client, sửa được, **chưa sửa, chờ duyệt** (✅ sửa cùng ngày — khối "Sửa khoá màu danh mục" dưới). **G34 mới**: backend đã phát `sync.completed` nhưng `realtime_event.dart` chỉ khai ba sự kiện.
  > **Đã sửa:** `98fb5d8` (tài liệu backend: README, mục 18, banner ở chín tài liệu `DA-XONG/`), `2f81b04` (56 đường dẫn chữ `CAN-LAM/<tệp đã chuyển>` → `DA-XONG/`), và commit này (31 tệp): `CLAUDE.md`, `CLIENT_APP_KNOWN_GAPS.md`, khối này và dòng tóm tắt các G, tài liệu tính năng (mục tiêu, danh mục, hoá đơn), ba spec, ghi chú backend của client, chú thích ở 16 tệp mã và `app_database.g.dart`. Kèm các câu **sai từ trước đợt gộp** tìm ra trong lúc quét: `goalId` bị gọi là cột cục bộ ở bốn chỗ (đồng bộ từ 2026-09-07), Casso là nhà cung cấp hiện hành (SePay), `2026-08-10-backend-sync-spec.md` "CHƯA IMPLEMENT", số test ở mục 3 `CLIENT_APP_KNOWN_GAPS.md` (1529 → 2029).
  > **Bẫy trong phiên — kết luận của agent phải đo lại trước khi ghi.** Agent kiểm lược đồ báo `walletForPush`/`categoryForPush` đều không đổi khoá màu; đọc lại thì `sync_payload_normalizer.dart:82-83` **có** đổi, nhưng chỉ cho ví — kết luận về danh mục vẫn đúng, còn nếu tin nguyên câu thì đã viết sai về ví. Cùng lượt, một grep không trúng dòng nào trên `bank.worker.js` suýt thành kết luận "không phát hai lần"; đọc thẳng tệp mới thấy `:231-243`.
  > **Chưa làm (chờ người dùng):** sửa khoá màu danh mục (G24 — ✅ làm cùng ngày); nghe `sync.completed` (G34); gỡ chốt tạm ví Tiết kiệm (G30 — ✅ làm cùng ngày); mở đồng bộ các cột hoá đơn và `wallet.status` (G28); chạy lại backend để kiểm đầu-cuối. Việc backend nằm ở mục 17 và 18.

- **Kiểm đầu-cuối sau khi gộp `main` và áp `database/12`** (2026-09-11, **không đổi mã**, schema không đổi). Việc 1 trong thứ tự người dùng duyệt. Backend của nhánh chạy nền với log chuyển hướng ra tệp (morgan in từng request), máy ảo `FlowMoney_16G` giữ sẵn phiên tài khoản 10, APK debug build lại lúc 12:40 rồi `adb install -r`.
  > **Chạy đúng:** `GET /api/auth/profile` 200; `GET /api/sync/pull` 200 — kéo về 2 ví, 2 giao dịch, 1 mục tiêu, không lỗi lược đồ nào dù mã backend đọc các cột mới của tệp 12. Đẩy một khoản chi thử 5đ (ví Tiền mặt, ghi chú `E2E 2026-09-11 password manager`): `POST /api/sync/push` 200; hàng server `Amount = -5`, `Type = Transaction`, `Note` lưu dạng `enc:…` và giải mã ra đúng chuỗi gốc — bộ lọc mới giữ nguyên ca "password manager"; số dư ví trừ đúng. Xoá khoản ấy qua giao diện: đẩy 200, `Deleted_at` có giá trị, số dư hoàn đúng 6.799.081. Backend publish `sync.completed` sau mỗi lần đẩy (log `[Notification Module] Received sync.completed`). Số hàng các bảng của tài khoản 10 chỉ thêm đúng một giao dịch đã xoá mềm.
  > **Hỏng đúng như đo trên mã:** bắt tay Socket.io từ chối tài khoản 10 đang `Active` với `Authentication error: Account no longer exists or has been deleted`, `data` không có `code` (CAN-LAM 17 A, 18 §2.1); kênh thử nối lại theo giãn cách 2s → 5s → 15s (✅ hết 2026-09-12: sau gộp `cbbeeb4`, cùng máy ảo nối được ngay). G24 thấy tận mắt: SQLite `colour = '#FF5722'`, server `Color = NULL`.
  > **Phát hiện kèm:** (1) bước 1b của `_collectPendingOps` (`sync_engine.dart:1078`) cố ý đẩy kèm danh mục người dùng mà giao dịch chờ trỏ tới, nên mỗi lần đẩy một giao dịch có danh mục thì server trả một xung đột "bản server mới hơn" — vô hại; và bước ấy cũng gửi `colour` (`:1109`), nên sửa G24 phải chạm cả chỗ này. (2) Bộ chọn ví ở màn Thêm giao dịch hiện **khoá thô** `saving`/`cash` dưới tên ví (`add_transaction_page.dart:392` in thẳng `wallet.type`) thay vì nhãn của `WalletType` — lỗi hiển thị nhỏ, **chưa sửa** (✅ sửa cùng ngày — khối "Nhãn loại ví ở bảng chọn ví" dưới). (3) Bàn phím số nằm trong vùng cuộn (`add_transaction_page.dart:679-691`), nên ở 411dp hàng `1 2 3` và `. 0 000 ✓` chỉ hiện sau khi vuốt — chủ ý, không tràn.
  > **Không kiểm:** hoàn tác hoá đơn (vỡ `BILL_ALREADY_PAID` theo 17 B và để máy lệch server — ✅ hết từ `cbbeeb4` 2026-09-12), đẩy ngân sách/mục tiêu/hoá đơn, đăng nhập tài khoản khác (sẽ dọn dữ liệu cục bộ của tài khoản 10 trên máy ảo).

- **Sửa khoá màu danh mục — đóng G24** (2026-09-11, **schema không đổi**). Việc 2 trong thứ tự người dùng duyệt. TDD: ba ca đỏ đúng lý do trước khi sửa — normalizer (`color` là `null`), tập khoá danh mục trong contract test (thiếu `'color'`), kéo về (`#ABCDEF` của server bị thay bằng màu dựng sẵn `#FF5722`) — cộng một ca xanh sẵn canh "server chưa có màu thì màu cục bộ còn nguyên". Mã: `categoryForPush` đổi `colour` → `color` (một chỗ phủ cả bước 1b, vì mọi thao tác danh mục đi qua normalizer ở bước POST), nhánh kéo về đọc `c['color']`. `flutter test` 2031/2031, `flutter analyze` 25 issue — khớp mức nền.
  > **Kiểm trên máy ảo:** APK build lại, mở "Ăn uống" ở Quản lý danh mục, lưu lại không đổi gì → `POST /api/sync/push` `1/1`, không xung đột → `category.Color` từ `NULL` thành `#FF5722`, kéo về vẫn `#FF5722`, không bảng nào còn hàng chờ.
  > ⚠️ **Danh mục đã `synced` từ trước chỉ lên màu khi được lưu lại** — đẩy cùng mốc `update_at` thì server trả xung đột và giữ bản của nó, nên bước 1b không tự bổ sung màu. Chưa bổ sung hàng loạt: đổi `updatedAt` của mọi danh mục để đẩy lại là thay đổi dữ liệu, chờ người dùng quyết.
  > **Tìm ra kèm — G35:** đọc `category_add_page.dart` để biết màn sửa có giữ màu cũ không thì thấy getter `_accountId` rơi về `1`; quét `lib/` bằng regex nhiều dòng ra ba chỗ, cả ba ở màn quản lý danh mục. Hai dòng "Không còn `?? 1` ở bất kỳ đâu" ở mục trên và mục 3 của `CLIENT_APP_KNOWN_GAPS.md` sai — đã gắn dấu. ✅ Sửa cùng ngày — khối "Gỡ `?? 1` ở ba màn danh mục" ngay dưới.
  > **Nhận xét giao diện (không sửa):** bảng màu của màn sửa danh mục chỉ có sáu màu, không có màu dựng sẵn của danh mục mặc định (ví dụ `#FF5722`), nên mở sửa thì không chấm nào được đánh dấu; lưu lại vẫn giữ đúng màu cũ.

- **Gỡ `?? 1` ở ba màn danh mục — đóng G35** (2026-09-11, **schema không đổi**). Người dùng chọn sửa G35 trước G30. TDD: `test/core/auth/khong_du_phong_admin_test.dart` quét `lib/` bằng regex nhiều dòng, đỏ đúng ba vị trí (`category_page.dart:42`, `category_group_page.dart:57`, `category_add_page.dart:85`); `category_no_session_test.dart` dựng ba màn dưới `AuthInitial` — đỏ vì màn Danh mục đọc cây của tài khoản 1 và hai màn còn lại ghi `savedChild`/`savedGroup`. `FakeCategoryRepository` thêm `accountIdsDoc` ghi mã tài khoản của mọi lời gọi đọc. Mã: getter thành `widget.accountId ?? currentAccountIdOrNull(context)`; chưa có phiên thì `CategoryPage` không mở luồng đọc và hiện câu báo, hai màn kia dừng lượt nạp, lưu/xoá chặn kèm SnackBar. Đường đọc không dùng `?? 0` như trang ví, vì `idaccount = 0` là bộ khuôn danh mục mặc định toàn cục. `flutter test` 2035/2035, `flutter analyze` 25 issue — khớp mức nền; test nay 192 tệp.
  > **Kiểm trên máy ảo:** có phiên thì màn Quản lý danh mục vẫn hiện đủ nhóm và danh mục. Ca chưa có phiên không dựng được trên máy thật mà không đăng xuất (sẽ dọn dữ liệu cục bộ) — chỉ kiểm bằng widget test.
  > **Bẫy khi kiểm trên máy ảo:** chạm ngay sau `am start` rơi vào lúc app còn nạp — ảnh chụp hiện tổng số dư 0đ và thao tác không tới được màn nào, trông như mất dữ liệu. `logcat` cho thấy app cần ~11 giây từ lúc máy ảo Dart khởi động tới khi có dữ liệu; SQLite vẫn đủ hàng. Chờ dòng `[SQLite DB Log] Wallets count` khác 0 rồi hãy chạm.

- **Gỡ chốt "một ví Tiết kiệm" — đóng G30** (2026-09-11, **schema không đổi**). Việc 3 trong thứ tự người dùng duyệt, làm sau G35. TDD: `wallet_unique_constraints_test.dart` thay nhóm "một ví Tiết kiệm" bằng "nhiều ví Tiết kiệm — G30" — thêm ví saving thứ hai và đổi loại sang saving đỏ đúng lý do (`CacheException` "Mỗi tài khoản chỉ có một ví Tiết kiệm" từ `_kiemRangBuocServer`), cộng một ca xanh sẵn canh luật trùng tên vẫn chặn hai ví saving cùng tên; `wallet_add_guard_ui_test.dart` đỏ vì dòng giải thích còn hiện. Mã: gỡ `viTietKiemDaCo`, `thongBaoMotViTietKiem`, khối chặn ở datasource, khoá ô và dòng giải thích ở màn Thêm ví (bỏ lớp `Opacity`); nhóm test của hàm đã xoá bỏ theo. `flutter test` 2028/2028 (bớt 7 ca), ví 19 tệp / 106 test, `flutter analyze` 25 issue; test nay 192 tệp.
  > **Kiểm trên máy ảo:** tài khoản 10 có ví Tiết kiệm mặc định; màn Thêm ví hiện ô "Tiết kiệm" đậm như các ô khác, chạm vào thì được chọn, không còn dòng giải thích — rời màn không lưu, không tạo dữ liệu thử.
  > ⚠️ **Máy chủ nào chưa áp `database/12` vẫn còn index** — ví Tiết kiệm thứ hai tạo trên app sẽ bị từ chối (`UNIQUE_VIOLATION`, vĩnh viễn) và kẹt hàng đợi đẩy. CSDL dev đã áp; môi trường khác tuỳ backend.
  > **Hai bẫy khi kiểm trên máy ảo:** (1) sau `adb install -r` rồi `am start`, launcher có thể nằm trên app — tiến trình app vẫn sống, bộ đệm crash trống — nên cú chạm rơi vào launcher; `dumpsys activity activities` (`topResumedActivity`) cho biết ai đang ở trên, `am start` lần nữa là xong. (2) Tiến trình `adb logcat` chạy nền ngừng ghi vào tệp sau khi cài lại APK; đọc log bằng `adb logcat -d` thay vì tin tệp ấy.

- **Duyệt spec cưỡng chế đăng xuất và tài khoản chờ xoá** (2026-09-11, **không đổi mã**, schema không đổi). Người dùng duyệt bốn điểm còn treo của `docs/superpowers/specs/2026-09-10-cuong-che-dang-xuat-va-cho-xoa-design.md`: **§3.3** (401 có mã, kể cả 401 của `/auth/refresh`, thì interceptor tự xoá token và không phát `sessionExpiredStream`); **§3.6b** (`daXoa` đến từ nhánh làm mới vẫn đăng xuất nhưng **không** dọn SQLite — `ThongBaoBuocDangXuat` thêm trường `nguon`); **ba màn Stitch** ở §5, dựng theo chữ và màu ghi trong spec; và đưa **hai lỗi làm mới token có sẵn** (mất mạng hoặc 5xx lúc làm mới cũng đăng xuất; hai 401 cùng lúc làm mới hai lần và vấp *Token Reuse Detection*) từ "Ngoài phạm vi" vào phạm vi — nay **§3.8** (✅ sửa cùng ngày — khối "Sửa hai lỗi làm mới token — spec §3.8" dưới), làm trước Phần 1 vì cùng `auth_interceptor.dart`. Tài khoản thử: **tài khoản 11**, người dùng cho dùng — thông tin đăng nhập **không** ghi vào repo; kiểm trên Chrome để không dọn dữ liệu tài khoản 10 trên máy ảo (⚠️ chiều cùng ngày máy ảo đã ở phiên tài khoản 11 — khối "Nhãn loại ví ở bảng chọn ví" ngay dưới).
  > **Đối chiếu trước khi trình (chỉ đọc):** `auth_interceptor.dart` vẫn kế thừa `Interceptor`, gặp 401 nào cũng làm mới và `_tryRefreshToken` nuốt mọi lỗi thành `null` (`:88-119`) (✅ 2026-09-11: `_lamMoi()` thay `_tryRefreshToken`, chỉ 400/401 là phiên chết — vẫn kế thừa `Interceptor`, có chủ ý); `auth.service.js` thu hồi refresh token trước khi ném 401 có mã (`:411`) và gặp token đã thu hồi thì thu hồi mọi token của tài khoản (`:380-389`); `auth.controller.js:77` đưa lỗi không mang `statusCode` về 500; `accountRejection` (`middleware/auth.js:60-74`) không bao giờ trả `null`, và đường làm mới không tách lỗi lược đồ như `authenticate` (`:105-108`). Spec còn khớp mã. Ba màn Stitch (`get_screen`) khớp §5; màn Trang chủ có thêm biểu tượng đồng hồ cạnh tiêu đề thẻ — ghi bổ sung vào §5.2.
  > **Sửa kèm trong spec:** §7.3 ghi tài khoản 10 "không có mật khẩu" — sai: đo bảng `account` (chỉ đọc) thì cả ba tài khoản (1 admin, 10, 11) đều `Active` và có mật khẩu. §8 bỏ hai mục vừa đưa vào phạm vi; §3.5 bước 3 và §7.2 bỏ chữ "nếu được duyệt"; §7.2 thêm các ca của §3.8.
  > **Chưa làm:** CAN-LAM **19** (`AUTH_PROFILE_COUNTDOWN.md`, nội dung ở §6 spec) viết khi bắt đầu G33 (✅ viết cùng ngày); kế hoạch thực thi đặt ở `docs/superpowers/plans/` (gitignore).

- **Nhãn loại ví ở bảng chọn ví màn Thêm giao dịch** (2026-09-11, **schema không đổi**). Lỗi hiển thị tìm ra ở lượt kiểm đầu-cuối cùng ngày: dòng dưới tên ví trong bảng "Chọn ví thanh toán" / "Chọn ví đích" in thẳng `wallet.type`, nên hiện khoá lưu `saving`/`cash`. Nay đi qua `WalletType.tuKhoa(wallet.type).nhan` (`add_transaction_page.dart`) — nhãn loại ví có một nguồn duy nhất ở `wallet/domain/wallet_type.dart`. Quét `presentation/` của `lib/`: không còn chỗ nào khác in `wallet.type` ra màn hình.
  > **TDD:** ca mới ở `test/features/transaction/presentation/add_transaction_page_test.dart` mở bảng chọn với ba ví `cash`/`bank`/`saving` — đỏ đúng lý do (tìm thấy chữ "cash"); chữ cần so lấy từ `WalletType.nhan` chứ không gõ tay, và neo bằng biểu tượng của hàng ví chứ không bằng chữ tiếng Việt. `flutter test` **2029/2029** (5 phút 24 giây, chạy song song với build APK), `flutter analyze` **25 issue** = 20 info + 5 warning + 0 error — khớp mức nền, không issue nào ở hai tệp vừa sửa. Test: 192 tệp `_test.dart` (193 tệp `.dart` kể cả `category_test_fakes.dart`) / 44.041 dòng.
  > **Kiểm trên `emulator-5554`:** bảng "Chọn ví thanh toán" hiện "Tiết kiệm" và "Tiền mặt" dưới tên ví, không sọc tràn; đóng bảng và rời màn không lưu. ⚠️ Máy ảo nay ở phiên **tài khoản 11** (log `[SyncEngine] Starting full sync (Push & Pull) for account 11`; Claude không đăng nhập), không còn tài khoản 10 như các khối trước ghi. Hai ví của tài khoản ấy đặt tên trùng nhãn loại, nên mỗi hàng hiện hai dòng giống nhau ("Tiết kiệm" / "Tiết kiệm") — bảng chọn ví chưa có thiết kế Stitch, **không sửa**.

- **Ba cột hoá đơn đi qua đồng bộ** (2026-09-12, **schema không đổi**). Ba cột client đã có cục bộ từ v16/v18 nhưng chưa gửi/đọc nay đi được cả hai chiều: `transactions.billId` → `transaction.Idbill` (khoá payload **`idbill`**), `bills.generatedFromBillId` → `bill.Previous_bill_id` (**`previous_bill_id`**), `bills.anchorDay` → `bill.Anchor_day` (**`anchor_day`**). Ba commit: `4d47ad0` (thứ tự đẩy), `906363d` (hoá đơn), `285b009` (giao dịch). Nhờ vậy chuỗi kỳ của hoá đơn lặp và đường lần từ hoá đơn về khoản chi không còn chết ở ranh giới một máy — tức **hoàn tác thanh toán** chạy được liên máy.
  > **Cái bẫy lớn nhất, phải làm TRƯỚC:** `transaction.Idbill` có khoá ngoại `fk_transaction_bill`, mà hoá đơn đang được đẩy **sau** giao dịch. Gửi khoá nối mà không đổi thứ tự thì khoản trả hoá đơn vỡ khoá ngoại rồi **kẹt hàng đợi đẩy, thử lại mãi** — im lặng, không log. Thứ tự nay là categories → wallets → goals → **bills** → transactions → budgets, cùng lý do đã khiến mục tiêu dời lên trước giao dịch hồi 2026-09-07. Có ca test canh, chép đúng khuôn ca canh thứ tự của mục tiêu.
  > **Nhánh kéo về dùng `Value.absent()` khi server im lặng** — cùng luật `idgoal`: hàng đã nằm sẵn trên server mang `NULL` cho tới khi client đẩy lại từng hàng, nên gán thẳng `Value(null)` là cắt đứt chuỗi kỳ và **xoá ngày gốc** ngay chu kỳ pull đầu tiên; mất ngày gốc thì ngày đến hạn quay về bị **đoán**, tái sinh quy tắc "đoán cuối tháng" đã bỏ ngày 2026-09-08.
  > **Tên khoá `idbill` đã đọc mã backend để chắc, không đoán:** nhánh giao dịch của `sync.repository.js` đổi tên `billId`/`bill_id` → `idbill` (dòng 39-40), rồi `create`/`update` **chọn trường tường minh** bằng `mapped.idbill` (dòng 304, 326) — nên gửi thẳng `idbill` cũng tới nơi vì nó đã đúng tên đích, và khớp khuôn `idgoal`.
  > **Đánh đổi nói thành lời:** hàng hoá đơn và giao dịch **đã có sẵn** trên server vẫn mang `NULL` ở ba cột này cho tới khi được sửa lại (client chỉ đẩy hàng `pending`), nên chuỗi kỳ cũ và khoản trả cũ **vẫn** không hoàn tác liên máy được. Cùng hình dạng với `idgoal` hồi 2026-09-07; cố ý **không** dựng đường "đẩy lại toàn bộ".
  > ✅ **Kiểm chứng đầu-cuối trên backend thật, 2026-09-12** (máy ảo `emulator-5554`, tài khoản 11): tạo hoá đơn lặp hàng tháng → **Thanh toán** → đo thẳng PostgreSQL. Kỳ 1 mang `Anchor_day = 12`; kỳ 2 vừa sinh mang `Previous_bill_id` = id kỳ 1 **và** `Anchor_day = 12`, hạn đúng 12/11; khoản chi mang `Idbill` = id kỳ 1. **Cả ba cột tới server đúng giá trị.**
  > ⚠️ **Lượt ấy còn tái hiện được CAN-LAM 17 B trên backend thật** — không phải lỗi của hạng mục này. Bấm **Hoàn tác**: kỳ kế tiếp bị gỡ và khoản chi bị xoá mềm ở **cả hai** nơi, nhưng hoá đơn gốc kẹt `Payed` trên server (`Push failed [permanent]: … Hóa đơn đã được thanh toán, không thể thay đổi trạng thái`) trong khi máy đã về `Pending` — **lệch vĩnh viễn**, vì client xếp đúng `BILL_ALREADY_PAID` là lỗi vĩnh viễn nên không thử lại. Bằng chứng đầy đủ đã ghi vào đầu mục 3 `CAN-LAM/FIX_BACKEND_3_REGRESSIONS.md` (nay `DA-XONG/`). ✅ **2026-09-12 chiều:** sau gộp `cbbeeb4`, đúng hàng ấy lên server `Pending` ở chu kỳ đẩy kế tiếp (15:10:21) — nửa đầu của hồi quy B đã đóng; chốt đúng chỗ thì chưa có.
  > **Hai thứ cố ý ĐỂ NGOÀI:** `bill.Auto_pay` chờ backend sửa CAN-LAM 17 B (chốt chống trả hai lần đặt nhầm ở `upsertBill` — ✅ chốt đúng chỗ có từ `7779999` tối muộn cùng ngày, hết chờ), và `bill.Period_end` **không phải trường đồng bộ mà là một tính năng** — client chưa có cột lẫn khái niệm, và dùng nó đòi cột cục bộ mới (v21), ô nhập trên một màn Stitch mới, ràng buộc `Start_date < Period_end ≤ Due_date`, cộng **đổi phép tính kỳ kế tiếp** sang neo vào `Period_end`. Làm nửa vời thì hoá đơn "kỳ 01–30/09, hạn 15/10" sinh kỳ sau bắt đầu 15/10 — hở nửa tháng, mỗi kỳ trôi thêm (`DA-XONG/2026-09-06-bill-chuoi-ky-va-an-han.md` mục 4.4). Người dùng chốt tách ra ngày 2026-09-12. ✅ **`Period_end` xong tối cùng ngày** — bước 14, khối "Ân hạn hoá đơn" ở trên, đúng cả hai việc đi cùng nhau.

- **Bỏ qua kỳ hoá đơn (`Pay_status = 'Skipped'`)** (2026-09-12, **schema không đổi, không thêm trường đồng bộ**). Bước **9** trong thứ tự đã duyệt. Sáu commit `be21525` → `e2d7fd0`, một hạng mục một commit, mỗi hạng mục viết test đỏ trước. Hoá đơn lặp có kỳ **không phải trả** (đi vắng cả tháng, chủ nhà miễn một tháng, gói dịch vụ tặng kỳ); trước đó người dùng chỉ có hai lối đều sai — *trả giả* (sổ có khoản chi không có thật, mà `payBill` từ chối số ≤ 0 nên cũng không làm được) hoặc *xoá kỳ* (đứt mắt xích `generatedFromBillId`, và vì chỉ `payBill` mới sinh kỳ sau nên chuỗi dừng hẳn). Spec: `docs/superpowers/specs/2026-09-12-bo-qua-ky-hoa-don-design.md`; chi tiết: mục **6.7** `docs/bill/BILL_DOCUMENTATION.md`.
  > **Điều đáng nhớ nhất: câu "đã trả chưa" TÁCH LÀM HAI.** *Còn phải trả?* (nhắc, tự trả, tổng nợ, `markOverdue`, `getUpcoming`) và *đã có khoản chi?* (hoàn tác, dòng "Trả dd/MM", tra `transactions.billId`) trùng nhau với ba giá trị cũ nhưng **khác nhau** với `Skipped`. Trước đợt này biểu thức ấy bị **chép tay ở 10 chỗ thuộc 7 tệp** (đếm bằng script) — và **ba** trong số đó tình cờ đúng với giá trị mới **do may, không do thiết kế**. Nay tất cả đi qua `lib/features/bill/domain/bill_pay_status.dart`: bốn hằng chuỗi (**bắt buộc**, vì `getUpcoming` và `markOverdue` là truy vấn SQL không gọi được vị từ Dart) cộng ba vị từ `daCoKhoanChi`/`daBoQua`/`conPhaiTra`; giá trị lạ đọc là *còn phải trả*. Đếm lại cùng ngày: **0** bản chép tay còn sót.
  > **Bốn chỗ thật sự vỡ nếu không sửa**, mỗi chỗ một kiểu hỏng im lặng: `getUpcoming` lôi kỳ bỏ qua ra cho bộ quét thông báo; `notification_rules` sinh nhắc; `reminder_scheduler` đặt lịch **AlarmManager** (nổ trên màn hình khoá, và lịch ấy không nằm trong SQLite nên dọn dữ liệu không cứu được); và `denLuotTuTra` **tự trừ tiền ví** — chỗ mất tiền thật.
  > **Ba chốt chặn, phá là hỏng im lặng:** (1) `payBill` **từ chối** kỳ `Skipped` — kỳ ấy đã sinh kỳ kế tiếp rồi, trả tiếp là sinh kỳ thứ hai trùng hạn; (2) `undoSkip` **từ chối** kỳ đã trả — hoàn tác lần trả phải đi qua `undoPayment`, thứ có bước hoàn tiền, đi nhầm đường là hoá đơn về `Pending` mà tiền vẫn ngoài ví; (3) nhánh `skipped` của `billDisplayStatusOf` phải đứng **TRƯỚC** mọi phép so ngày, nếu không kỳ bỏ qua đã trễ lại đeo nhãn đỏ "QUÁ HẠN". `undoSkip` **không** có bước hoàn tiền — chép nguyên `undoPayment` sang là **tặng tiền cho ví**, có test canh.
  > **Giao diện:** nút chỉ ở trang chi tiết (người dùng chốt); `_nutThaoTac` từ hai nhánh thành ba; hai nút **xếp dọc trong `Column`**, không đặt trong `Row` (bẫy 4.11 — theme ép mọi `ElevatedButton` rộng vô hạn). Tab thứ hai đổi tên **"Đã thanh toán" → "Lịch sử"** vì nó nay chứa cả kỳ chưa hề được trả đồng nào, và `BillSections` đổi `unpaid`/`paid` → `chuaDong`/`daDong` cùng lý do.
  > **Ba màn Stitch** dựng cùng ngày (design system "Kinetic Finance", `assets/e8b7d56e…` — ⚠️ dự án có **hai** design system trùng tên "Kinetic Finance", bản kia lệch màu (`overridePrimaryColor #2d3436` thay vì `#1a1a19`), đừng dùng nhầm): *Chi tiết hóa đơn - Mobile*, *Chi tiết hóa đơn* (trạng thái bỏ qua), *Chi tiết hóa đơn - Modal Bỏ qua kỳ này*. Trang chi tiết trước đó **chưa bao giờ có màn Stitch** — đợt này vá luôn lỗ hổng có từ 2026-09-06. Nhãn `BỎ QUA`: nền `#E8E8E4`, chữ `#5A5C56`.
  > ✅ **Kiểm đầu-cuối trên máy ảo `emulator-5554` + PostgreSQL (chỉ đọc), 2026-09-12.** Bỏ qua một hàng **sạch**: server nhận đúng `Pay_status = 'Skipped'`, kỳ kế tiếp mang `Previous_bill_id` trỏ về nó. Hoàn tác: server về `Pending`, kỳ kế tiếp được đặt `Delete_at`. **Không giao dịch nào** được sinh ở bất kỳ bước nào (`COUNT(*) = 0` cho tài khoản 11).
  > ⚠️ **Lượt kiểm ấy tìm ra một lỗi mà 2210 ca test đều bỏ sót** — đúng loại bàn giao phiên trước đã cảnh báo: trang chi tiết đã đúng từ đầu, nhưng **dòng trên tab Lịch sử** vẫn suy *hai* trạng thái (`isPaid` hay không) nên kỳ `Skipped` rơi vào nhánh "chưa trả" và **được bày nút Thanh toán** — bấm vào là mở bảng trả rồi bị repository từ chối. Vá ở `e2d7fd0` bằng nhánh thứ ba `daBoQua`, kèm ca test tái hiện.
  > ⚠️ **Hàng `3c90acfa…` của hoá đơn `Kiem` KHÔNG dùng để kiểm được**: nó đã lệch sẵn (server `Payed`, máy `Pending`) và mọi lần đẩy đều nhận *"Hóa đơn đã được thanh toán, không thể thay đổi trạng thái"* — bằng chứng **CAN-LAM 17 B**, không phải lỗi của hạng mục này. Sau lượt kiểm, hàng ấy đã được trả về đúng trạng thái bằng chứng cũ. ✅ Từ 15:10 ngày 2026-09-12 (sau gộp `cbbeeb4`) hàng ấy đã `synced`, server `Pending` — bằng chứng không còn, và hàng dùng lại để kiểm được.
  > **Mức nền sau hạng mục:** `flutter test` **2211/2211** (2 phút 39 giây; 37 ca mới so với mốc 2174), `flutter analyze` **25 issue = 0 error** — khớp mức nền. Cụm `test/features/bill/` có **219** ca (đếm bằng máy 2026-09-12).

- **Xem giao dịch của một ví — đường tắt từ màn Quản lý ví** (2026-09-14, **schema không đổi**, không đụng đồng bộ).
  > ⚠️ **Khảo sát đổi hai lần trước khi chốt, và cả hai lần vì tôi đọc sai mã.** (a) Kế hoạch buổi sau mô tả đây là tính năng còn thiếu; thật ra **bộ lọc theo ví vốn đã có** trên trang Sổ giao dịch (chíp "Ví" của `TransactionFilterBar`, kèm cả ca test canh nhãn chíp) — thứ thiếu chỉ là đường tắt. (b) Tôi báo "tap vào thẻ ví không mở gì cả"; thật ra nó **đã** mở màn Sửa ví — lượt `grep 'onTap'` chỉ thấy nút "Thêm ví mới" nên tôi kết luận nhầm.
  > **Vì thế đường vào là MỤC MENU, không phải cú tap.** "Xem giao dịch" đứng **đầu** menu ba chấm, trước "Chỉnh sửa"; xem là việc thường xuyên hơn sửa, và hành động không hoàn tác được ("Xóa ví") vẫn ở cuối. Đổi ý nghĩa của cú tap là lấy mất một thao tác người dùng đã quen.
  > **Mục này có ở CẢ ví lưu trữ** — đóng băng nói về việc ghi chép **mới**, không phải về quyền đọc lịch sử cũ. Giấu nó ở ví lưu trữ là khoá người dùng khỏi chính dữ liệu của họ.
  > **Ba mảnh nhỏ:** `_WalletItem` nhận `onXemGiaoDich`; route `/transactions` đọc `?wallet=<id>`; `TransactionPage` nhận `initialWalletId` và khởi tạo `_filter` từ nó. **Query param chứ không `extra`** vì `extra` mất khi GoRouter dựng lại route. Và `_filter` khởi tạo ở khai báo `late` chứ không gán trong `build`: gán trong `build` là mỗi lần dựng lại giật bộ lọc về ví ban đầu, nên người dùng **không bỏ lọc ra được**.
  > ⚠️ **Một widget test TREO 10 phút chứ không đỏ**, và nguyên nhân đáng nhớ: repo giả chỉ hiện thực `getAll`, trong khi `WalletCubit.loadWallets` gọi **cả** `getTotalBalance`. Thiếu hàm thứ hai thì cubit kẹt ở `WalletLoading`, trang hiện `CircularProgressIndicator` — animation **vô hạn** — và `pumpAndSettle` không bao giờ settle. Đây đúng loại treo mà `CLAUDE.md` cảnh báo; cách chữa là chạy kèm `--timeout 60s` để nó đỏ thay vì treo.
  > **Không cần Stitch:** mục menu là phần tử cùng kiểu với ba mục đã có, không phải khối giao diện mới.
  > ✅ **Nghiệm thu máy ảo** (tài khoản thử 25): menu ba chấm hiện đúng thứ tự **Xem giao dịch → Chỉnh sửa → Lưu trữ → Xóa ví**; bấm nó mở Sổ giao dịch với chíp ví **bật sẵn mang tên ví** ("Tiết kiệm") chứ không phải chữ "Ví" chung chung, danh sách lọc đúng. Ví **lưu trữ** cho ca đẹp nhất: menu của nó cũng có mục ấy (và vẫn không có "Xóa ví"), và vì ví ấy chưa có giao dịch nào nên màn hình nói thẳng *"Không có giao dịch nào khớp bộ lọc — Đổi điều kiện hoặc bấm 'Xoá lọc'"*. Đó đúng là chốt chặn đáng lo nhất của thiết kế: bộ lọc đặt sẵn **không âm thầm**, và người dùng biết ngay cách bỏ nó.
  > **Mức nền sau hạng mục:** `flutter test` **2359/2359** (3 ca mới), `flutter analyze` **25 issue / 0 error**.

- **Ba trang giao dịch thôi rơi về tài khoản admin — G38** (2026-09-14, **schema không đổi**). Tìm ra khi khảo sát cho một tính năng khác, và sửa trước theo nếp *sửa lỗi trước, tính năng sau*. Commit `054075b`.
  > **Cách nó sống sót đáng nhớ hơn bản thân lỗi.** Nó đi qua cả hai lượt đóng cùng chủ đề — **G4** (bốn trang bill/goal) và **G35** (ba màn quản lý danh mục) — vì viết khác: `const TransactionPage({super.key, this.idaccount = 1})` rồi `?? widget.idaccount`. Vế `??` trỏ tới một **biến**, không tới hằng `1`, nên mọi lượt `grep '?? 1'` đều sạch — kể cả lưới quét `khong_du_phong_admin_test.dart` dựng ra sau G35. Nhưng route dựng `const TransactionPage()` nên giá trị thật sự dùng vẫn là **1**.
  > **Ba chỗ, chỗ nặng nhất là đường GHI:** `transaction_page` mở stream ví + danh mục của admin; `choose_category_page` đọc danh mục của admin; `add_transaction_page` ghi **giao dịch** dưới danh nghĩa admin rồi đẩy lên và vỡ "Ownership mismatch" — đúng kịch bản docstring `current_account.dart` mô tả khi G4 được đóng, chỉ khác là nó nằm trên đường đi nhiều nhất của app.
  > ⚠️ **Lượt khảo sát tự nó suýt kết luận sai:** phép `grep -E` đầu tiên dùng `\s`, mà **POSIX ERE không có `\s`** — nó trả rỗng và suýt chốt "chỉ một chỗ", thật ra có **ba**. Đây là lần thứ tư trong dự án một phép `grep` làm sai kết luận. Dart `RegExp` thì **có** `\s`, nên lưới quét viết bằng Dart không dính lỗi này — nhưng nó dùng `[ 	]` chứ không `\s`, vì `\s` khớp cả xuống dòng và sẽ dính một tham số ở dòng này với một hằng `= 1` ở dòng sau.
  > **Bản sửa:** ba trang để tham số `int?` **không mặc định** (widget test vẫn tiêm được), suy tài khoản trả `null`, và tự xử lý `null` — đường đọc không mở stream, đường ghi chặn lưu kèm thông báo, cùng khuôn G35. Lưới quét thêm **ca thứ hai** bắt đúng hình dạng vừa lọt.
  > **Hai ca hành vi mới** ghi thẳng một điều bản đầu của chính chúng làm sai: trong luồng thường, thiếu phiên thì màn chọn danh mục **cũng rỗng** nên chốt "Vui lòng chọn danh mục" chặn trước — chốt tài khoản là **lớp phòng thủ thứ hai**, phải tiêm lệch mới dựng lại được trạng thái ấy. Bản đầu bỏ bước chọn danh mục nên **xanh vì lý do sai**. Đã kiểm bằng bản sai có chủ ý.
  > ✅ **Nghiệm thu máy ảo** (tài khoản thử 25, PostgreSQL chỉ đọc): mốc nền cả tài khoản 1 lẫn 25 đều **0 giao dịch**; thêm một khoản chi 55đ qua giao diện → `Idaccount = 25`, `Amount = -55`; tài khoản 1 vẫn **0 hàng**. Màn chọn danh mục và trang Sổ giao dịch vẫn mở đầy đủ.
  > **Mức nền sau hạng mục:** `flutter test` **2356/2356** (3 ca mới: 1 lưới quét, 2 hành vi), `flutter analyze` **25 issue / 0 error**.

- **Lưu trữ ví qua đồng bộ — đóng G28** (2026-09-14, **schema v21 → v22**, payload ví **12 → 13 trường**). Khoảng trống cuối cùng mà client tự đóng được: trước bản này, lưu trữ một ví chỉ có hiệu lực **trên chính máy đã bấm** — máy thứ hai của cùng tài khoản vẫn thấy ví ấy trong mọi bộ chọn, vẫn cộng vào tổng tài sản, và hai bộ chạy tự động vẫn dùng nó. Spec: `docs/superpowers/specs/2026-09-14-g28-luu-tru-vi-qua-dong-bo-design.md`; commit `268eb50`.
  > **Đo lại phía server trước khi làm, không chép tài liệu cũ.** `wallet."Status"` nay `varchar(20)`, `NOT NULL`, `DEFAULT 'Active'`, `chk_wallet_status` nhận `Active|Inactive` — chỗ chặn cũ (`varchar(7)` trong khi `'Inactive'` dài 8 ký tự) đã hết từ `database/7`. Và **đường đi vốn đã sẵn ở cả hai chiều**: `upsertWallet` ghi `status: mapped.status ?? existing.status`, còn `getWalletsByAccount` là `findMany` **không có `select`** nên payload pull **vốn đã mang `status`** — client chủ động bỏ qua nó. Không tầng validation nào chạm cột này (phép kiểm `status` ở `sync.validation.js` nằm gọn trong nhánh `entity === 'transaction'`).
  > **Ba mảnh mã, thiếu mảnh nào cũng vô hiệu cả ba:** payload mang `'status': w.status` (chuỗi thô của SQLite); `walletForPush` dịch sang từ vựng server qua `WalletStatus.tuKhoa(...).khoaGuiLen`; nhánh kéo về đọc ngược lại về **chữ thường**. Mở **một** chiều thôi là hỏng im lặng — chỉ đẩy thì server giữ `'Active'` rồi ví tự bỏ lưu trữ sau một chu kỳ pull; chỉ kéo về thì thao tác lưu trữ không bao giờ rời máy.
  > ⚠️ **Mảnh thứ tư — migration v22 — và vì sao KHÔNG tách commit được.** Ví đã lưu trữ *trước* bản này đang ở `synced` nên nhánh đẩy không gửi lại chúng, trong khi cột của server là `NOT NULL DEFAULT 'Active'`: lượt pull **đầu tiên** sau khi cập nhật app sẽ lặng lẽ bỏ lưu trữ chúng. v22 đánh `sync_status = 'pending'` cho ví `inactive` chưa xoá, và nó đủ vì **Push chạy trước Pull trong cùng chu kỳ**. Nhưng bước cứu ấy chỉ chạy **một lần trong đời** mỗi máy — nên phát hành migration trước nhánh đẩy là đánh dấu ví, đẩy lên **không kèm `status`**, rồi `synced` lại, và lượt mở đồng bộ sau không còn gì để đánh dấu. Bốn mảnh vào **một commit**.
  > **Một rủi ro đã loại trừ bằng phép đo:** server dùng chính cột ấy cho nghĩa thứ hai — *"ví thuộc tài khoản đã bị xoá"* (2 hàng thật trên CSDL dev, đều của tài khoản 12 đã `Deleted`). Chỉ hai chỗ ghi `Inactive` (`scheduler.service.js:76`, `admin.repository.js:163`), cả hai trên đường **xoá**; admin **khoá** tài khoản không đụng ví, đường người dùng tự yêu cầu xoá (còn dùng app 30 ngày — G33) cũng không, và **không có đường khôi phục tài khoản**. Tài khoản nào còn đăng nhập được thì ví của nó không bị server đặt `Inactive`. ⚠️ Giả định này phải kiểm lại nếu backend thêm chức năng khôi phục tài khoản.
  > **Hai thứ lượt thi công tìm ra mà kế hoạch không biết.** (a) Có một ca **thứ ba** canh chiều cũ, ở nhóm PULL của tệp hợp đồng (*"server KHÔNG bỏ được lưu trữ của ví"*) — đảo chiều, giữ lại vì nó canh **tên khoá**, đúng vai trò tệp hợp đồng. (b) **Ba tệp test dựng lược đồ tay** thiếu thứ v22 cần, mỗi tệp một nguyên nhân: `bill_schema_v21` không dựng `wallets` chút nào; `category_dao` và `notification_schema_v13` dựng `wallets` thiếu cột `status`. Ngoài đời cột ấy do migration `from < 6` thêm nên CSDL thật ở mọi phiên bản ≥ 6 đều có — thiếu ở phía **bản dựng thử**. `category_dao` nay khai nó theo `atVersion >= 6`, đúng khuôn có sẵn của chính tệp ấy.
  > ⚠️ **Thứ duy nhất còn có thể làm G28 hỏng, và client không chặn trước được:** máy chủ nào **chưa áp `database/7`** vẫn `varchar(7)` và sẽ từ chối `'Inactive'` — ví lưu trữ **kẹt hàng đợi đẩy vĩnh viễn, im lặng**. Đã đo CSDL dev; **chưa đo môi trường nào khác**.
  > **Hai ca phòng thủ xanh ngay từ đầu** (server im lặng / `null` tường minh) vì nhánh pull cũ không đọc gì, nên kiểm bằng **bản sai có chủ ý**: bỏ `Value.absent()` → đúng hai ca ấy đỏ, rồi khôi phục. Nếp này dự án đã dùng nhiều lần.
  > ⚠️ **Lượt NGHIỆM THU MÁY THẬT bắt được một lỗi mà spec, kế hoạch, 12 ca test và cả lượt tự soát spec đều bỏ sót** — và nó hỏng **im lặng**, ở đúng cơ chế sinh ra để chống hỏng im lặng. Bản migration đầu tiên chỉ đổi `sync_status`; đo trên máy ảo: `Sending batch 1 operations` → **`Push conflict (bản server mới hơn, lấy theo server)`** → `0/1 synced`. Migration chạy đúng và ví **được** đẩy đi, nhưng `upsertWallet` chỉ ghi khi `new Date(mapped.update_at) > new Date(existing.update_at)` — mà ví lưu trữ cũ **đã từng được đẩy lên** (chỉ thiếu cột `status`), nên mốc của nó **bằng đúng** mốc trên server. Không lớn hơn → server giữ bản của nó → client `markSynced` để thoát vòng lặp (luật G9) → **trạng thái lưu trữ không bao giờ rời khỏi máy**. Vì sao 12 ca test không thấy: ca hợp đồng dựng hàng với `DateTime.now()` nên luôn mới hơn, còn ca migration chỉ đọc cột `sync_status` chứ không đi qua `/sync/push` thật. Sửa ở `d3c5415`: migration đẩy cả `updated_at = CAST(strftime('%s','now') AS INTEGER)` — **giây** Unix, vì Drift lưu `DateTime` theo giây. Ca test thứ hai đi kèm quan trọng không kém: ví **không** được đánh dấu thì phải **giữ nguyên** mốc, vì đổi mốc của hàng không cần đẩy là tự tạo một cuộc đua LWW đè lên bản mới hơn của máy khác.
  > ✅ **Nghiệm thu hai máy ảo, đủ bốn ca, tài khoản thử 25** (`emulator-5554` + `emulator-5556`, PostgreSQL chỉ đọc sau mỗi bước): **(1) di trú** — lưu trữ ví "Tiền mặt" bằng APK **trước G28** (`Update_at` đổi 09:26:05 nhưng `Status` vẫn `Active`, đúng trạng thái G28 sinh ra để sửa) → cài đè APK mới **không gỡ app** → ví **vẫn** lưu trữ trên máy và server thành **`Inactive`** (09:27:01), trong khi ví "Tiết kiệm" **không bị đụng** (mốc vẫn 09:03:54); **(2) lưu trữ lan A → B** — máy B chưa từng thấy thao tác ấy vẫn hiện "ĐÃ LƯU TRỮ (1)" và "Không gồm 1 ví đã lưu trữ"; **(3) bỏ lưu trữ lan B → A** — server về `Active` (09:35:07), ví quay lại danh sách trên máy A; **(4) lưu trữ thường A → B** (không qua migration) — server `Inactive` (09:37:01), máy B nhận.
  > ⚠️ **Hai bẫy hạ tầng của lượt nghiệm thu, không phải lỗi mã:** hai emulator chạy song song với một lượt `flutter build apk` làm **SystemUI ANR rồi đóng băng cả pipeline đồ hoạ** — `screencap` trả mãi một frame cũ (đồng hồ đứng ở 4:11) trong khi `adb shell date` vẫn chạy và app vẫn nhận input. Dấu hiệu phân biệt: so `adb shell date` với giờ trên status bar của ảnh chụp. Chữa bằng khởi động lại emulator — nhưng dùng **`-gpu swangle`** chứ không `swiftshader_indirect` như dòng này từng ghi: đo ngày 2026-09-14, `swiftshader_indirect` để máy ảo chết ba lần với exit 139 khi người dùng thao tác trực tiếp trên cửa sổ, còn `swangle` thì hết hẳn (người dùng xác nhận). Chi tiết ở mục "Chạy máy ảo" `CLAUDE.md`. Và backend chạy nền qua công cụ Bash **không ghi log console ra tệp** (đo: 0 byte) nên không đọc được OTP; OTP lưu ở bảng `otp_code` dạng **`code_hash`** (băm, không đảo được) — cách chạy được là `node index.js > log 2>&1` thẳng, bỏ `npm → cmd → nodemon`.
  > **Mức nền sau hạng mục:** `flutter test` **2353/2353** (14 ca mới ở 4 tệp: 5 pull, 6 migration, 3 normalizer), `flutter analyze` **25 issue / 0 error**.

- **Dòng "Kỳ" cho bốn màn Stitch *Chi tiết hóa đơn*** (2026-09-13). Việc nhỏ thứ ba trong danh sách. **Đo trước khi sửa cho thấy bàn giao đếm thiếu: BỐN màn thiếu, không phải hai** — `0eecd62f…` và `e7f48af7…` (Desktop), `b4aaff9b…` (*Mobile*), `fe9ae28a…` (*Modal Bỏ qua kỳ này*); cả bốn mở khối `THÔNG TIN` thẳng bằng "Đến hạn". Giá trị đặt là `21/08/2026 → 20/09/2026` — **cố ý cho kỳ kết thúc TRÙNG hạn trả (ân hạn 0)**, vì lịch sử kỳ trên chính màn ấy cách đều một tháng (20/07, 20/08, 20/09); đặt ân hạn khác 0 là làm màn tự mâu thuẫn.
  > ⚠️ **Bẫy khi đọc màn Stitch:** chữ "Kỳ" **có** trong cả bốn màn — nhưng ở phần `LỊCH SỬ CÁC KỲ` ("Kỳ 20/09/2026 (đang xem)"), không phải dòng đang thiếu ở khối `THÔNG TIN`. `grep` một chữ rồi kết luận "đã có" là sai. Cách rẻ mà đúng: tải `htmlCode.downloadUrl` về, thay thẻ bằng `|`, rồi in đoạn ngay sau tên khối.
  > ⚠️ **`edit_screens` có ĐỘ TRỄ DÀI — và tôi đã kết luận sai vì nó.** Gọi xong, đo ngay thì mọi dấu hiệu đều nói "không ghi được": HTML giống bản gốc **từng byte**, `htmlCode.name` và `screenshot.name` đều y nguyên. Tôi kết luận công cụ hỏng, viết vào `CLAUDE.md`, mục này và tài liệu hoá đơn, rồi **commit** (`a090d3c`). Người dùng kiểm lại ít phút sau: màn **đã** sửa xong. Phải gỡ lại toàn bộ phần tài liệu ấy. Bài học: sau khi gọi thì **chờ, làm việc khác, kiểm lại sau**; "chưa đổi" nghĩa là **chưa biết**, không phải **thất bại**; và chỉ ghi kết luận vào tài liệu khi nó đã ổn định qua nhiều lượt đo cách nhau.
  > **Trạng thái đo được lúc 08:0x, sau ~25 phút và nhiều lượt gọi:** **Desktop 1 ✅** (7613 bytes, +198) và **Mobile ✅** (8837 bytes, +202) đã có dòng "Kỳ" đúng vị trí. **Desktop 2 và Modal thì KHÔNG** — `htmlCode.name` của hai màn ấy vẫn y nguyên ID gốc dạng hex (`3233e9a2…`, `98908c9a…`), trong khi hai màn nhận được thay đổi đều chuyển sang ID dạng số. Desktop 2 đã gọi **bốn** lượt, Modal **ba** lượt.
  > **Sửa thêm một chỗ lệch trạng thái, cùng đợt** (người dùng chốt "theo đề xuất của bạn"): ba màn Mobile/Desktop 2/Modal cùng lúc gắn nhãn **"ĐÃ THANH TOÁN"** ở đầu, kỳ đang xem ghi **"Bỏ qua"**, và bày nút **"Thanh toán"** — ba thứ không cùng tồn tại được: mã app cho kỳ `skipped` hiện nhãn **"BỎ QUA"** (`bill_status_visuals.dart:13`, chữ `#5A5C56` nền `#E8E8E4`) và **chỉ một** nút viền **"Hoàn tác bỏ qua"** (`bill_detail_page.dart:447-455` — *"Mời người dùng bấm vào chỗ chắc chắn báo lỗi là một giao diện nói dối"*). Desktop 1 vốn đã đúng, dùng làm chuẩn. ⚠️ Riêng **Modal thì sửa NGƯỢC chiều**: lớp modal đang *hỏi* "Bỏ qua kỳ này?" nên kỳ **chưa** bị bỏ qua — giữ hai nút, đổi nhãn đầu thành **"SẮP ĐẾN HẠN"** (`#FFE0B2` / `#8A5000`) và dòng phụ kỳ đang xem thành "Chưa trả". Áp nhãn "BỎ QUA" vào đó là làm chính câu hỏi của modal thành vô nghĩa.
  > **Người dùng chốt: coi như xong, chuyển việc khác** — không tốn thêm lượt đo. Nên **trạng thái hai màn Desktop 2 và Modal chưa được xác nhận bằng đo**; phiên sau đụng vào chúng thì kiểm lại trước, đừng tin dòng này là "đã xong". HTML chuẩn để dán tay lấy từ chính Desktop 1, ghi ở tài liệu hoá đơn.

- **Sửa lỗi: yêu cầu đồng bộ đến giữa chu kỳ đang chạy bị NUỐT** (2026-09-13, **schema không đổi**; 2 ca test mới). Việc nhỏ thứ ba trong danh sách. `_runSync` từ chối chạy chồng bằng `if (_status == SyncStatus.syncing) return;` — không chạy chồng là **đúng**, nhưng chỉ `return` thì yêu cầu ấy **mất hẳn**: thay đổi vừa ghi phải chờ một nguồn kích hoạt khác (timer 15 phút, đổi mạng, hoặc lần mở app sau). Hỏng **im lặng** — không lỗi, không log, không test đỏ.
  > **Vì sao đáng sửa chứ không phải "thiết kế có chủ ý":** nhánh **giãn cách** ngay bên dưới trong **cùng hàm** xử lý đúng tình huống song sinh và ghi rõ lý lẽ — *"Từ chối một yêu cầu đồng bộ nghĩa là NỢ người gọi một lần chạy. Chỉ `return` ở đây thì thay đổi vừa ghi nằm chờ một nguồn kích hoạt khác"* — rồi gọi `_scheduleBackoffRetry`. Hai chốt cùng nghĩa, hai cách xử lý khác nhau; nhánh `syncing` là nhánh bị bỏ quên.
  > **Cửa sổ này không hiếm:** hai nguồn kích hoạt **dày nhất** lại là hai nguồn hay rơi đúng lúc đang chạy — `scheduleSync()` sau mỗi lần ghi (debounce 2 giây, gọi từ 19 vị trí) và sự kiện `sync.completed` của socket (G34) đánh thức `syncNow()` khi **máy khác vừa đẩy xong**. Mất một lượt ở đây là hai máy lệch nhau tới tận chu kỳ sau.
  > **Sửa:** cờ `_noMotLanChay` đặt ở chốt, trả nợ trong `finally` của `_runSync`. Đặt trong `finally` để chu kỳ bù vẫn chạy khi chu kỳ hiện tại **kết thúc bằng lỗi** — yêu cầu bị từ chối không liên quan gì tới việc chu kỳ đang chạy thành hay bại. Là `bool` chứ không phải bộ đếm: `_collectPendingOps` gom **toàn bộ** bản ghi còn `pending` chứ không xử theo từng yêu cầu, nên nhiều yêu cầu dồn vào một cửa sổ vẫn chỉ đáng **một** lần chạy bù.
  > **TDD:** hai ca ở `test/core/sync/sync_yeu_cau_giua_chu_ky_test.dart` (adapter giữ lượt `/sync/pull` đầu treo bằng `Completer` để đứng hẳn bên trong cửa sổ). Đỏ trước với đúng câu *"Hết 5 giây chờ: chu kỳ thứ hai chạy bù"*. ⚠️ Lượt viết test đầu đỏ **sai lý do** — `await engine.start(...)` treo tới timeout 90 giây, vì `start()` kết thúc bằng `await syncNow()`; phải `unawaited` nó thì mới đứng được trong cửa sổ cần đo. Ca thứ hai canh vế ngược lại: ba `syncNow()` dồn vào một cửa sổ vẫn chỉ đẻ **một** chu kỳ bù.
  > **Mức nền sau hạng mục:** `flutter test` **2266/2266**, `flutter analyze` **25 issue = 0 error**.

- **Đóng G36 — đo đầu-cuối ba ca `/auth/refresh` qua API admin** (2026-09-13, **không đổi mã chạy**; schema không đổi; chỉ một chú thích sửa). Việc đầu tiên trong danh sách năm bước còn tồn. Backend dev chạy mã `7779999`, tài khoản thử **tự đăng ký** qua `/auth/register` (`kiemthu_g36_…`, idaccount 16 — nên không cần mật khẩu tài khoản thử cũ), PostgreSQL **chỉ đọc**, mọi thay đổi trạng thái đi qua API admin đúng đường người dùng thật. Mật khẩu admin do người dùng đưa lại trong phiên — **không ghi vào tài liệu hay commit**.
  > **Ba ca, cả ba đúng:** **A** `Active` → **200** *"Token đã được làm mới"*, không mã (đối chứng). **B** `Inactive` (`PATCH /admin/updatestatus/16`) → **401 + `code: ACCOUNT_INACTIVE`**, kèm `idaccount: 16` và `reason_inactive` ở **cấp gốc**, `message` mang nguyên câu lý do admin nhập. **C** `Deleted` (`DELETE /admin/deleteuser/16`, xoá **mềm**) → **401 + `code: ACCOUNT_DELETED`** kèm `idaccount: 16`, **dù cả 4/4 refresh token đã bị thu hồi** — đây chính là ca gốc của G36 và là thứ CAN-LAM 20 §2.7 sửa (nhánh token thu hồi gọi `getAccountValidity` trước khi ném).
  > **Một bẫy khi đo:** `PATCH /admin/updatestatus/:id` nhận **`iduser`**, không phải `idaccount`, và body **bắt buộc** có `reason_inactive` (hoặc `reason`) khi đặt `Inactive` — thiếu là 400 *"Vui lòng cung cấp lý do vô hiệu hóa tài khoản!"*, mà lỗi ấy **im lặng làm hỏng phép đo**: trạng thái vẫn `Active` nên `/auth/refresh` trả 200 và trông như backend sai. Lượt đo đầu tiên đã vấp đúng chỗ này.
  > **Client không đổi mã:** `tuBody401` đọc `code` ở cấp gốc, `message`, `idaccount` — đúng ba trường backend trả — và ca `lamMoi` + `ACCOUNT_DELETED` đã có test từ trước (`test/core/api/auth_interceptor_buoc_dang_xuat_test.dart:267-289`).
  > ⚠️ **Phép đo lật một kết luận cũ.** Chú thích ở `lib/core/auth/buoc_dang_xuat.dart` và ba chỗ trong spec khẳng định *"xoá qua admin thu hồi refresh token nên `/auth/refresh` trả 401 không mã — đường `lamMoi` không bao giờ mang `daXoa`"*. Câu ấy đúng tới `cbbeeb4` và **sai từ `7779999`**. Hệ quả: **ngoại lệ §3.6b không còn vô nghĩa** — nó nay chặn một ca thật (tài khoản bị xoá, máy biết tin qua nhánh làm mới) chứ không chỉ che ca lỗi lược đồ giả định; đồng thời điều kiện "bỏ ngoại lệ khi đo được nhánh làm mới chạy đúng" mà spec đặt ra **nay đã thoả**. ✅ **Người dùng chốt cùng ngày: GIỮ ngoại lệ** (bước 2 xong) — SQLite là bản duy nhất trên máy nên dọn nhầm là mất thật; nếu xoá là đúng thì `purgeDataForOtherAccounts` vẫn dọn khi tài khoản khác đăng nhập, tức chỉ **hoãn** chứ không bỏ. Không đổi mã — hành vi hiện tại đã đúng; chỉ hai chú thích Dart ghi lại quyết định.
  > **Chưa đo trên máy ảo, có lý do:** `JWT_USER_ACCESS_EXPIRES=7d` nên không ép được access token hết hạn mà không sửa `.env` của `src/Backend` — việc cần cho phép đích danh. Tiêu chí đóng G36 mà chính tài liệu đặt ra là *"đo ca ấy; client không đổi mã"*, và ca ấy đã đo ở mức API.
  > **Mức nền sau hạng mục:** `flutter test` **2264/2264**, `flutter analyze` **25 issue = 0 error**.

- **Gộp `main` @ `eb071bb` — tài liệu Edge SLM của backend viết về Client-app; client soát bằng mã, tìm ra 6 chỗ lệch + 4 chỗ tự mâu thuẫn → CAN-LAM 21** (2026-09-13, **schema Drift không đổi, không migration, không `build_runner`**; mã client chỉ đổi **hai chú thích**). Merge `04d1352` theo yêu cầu người dùng *"hãy pull từ mới nhất về và kiểm tra"*, không xung đột, **không đụng `src/` nào**: ba commit tài liệu của NPBao — `0e9389d` (`docs/Deploy/CloudDeploy.md`, CI/CD đa nền tảng) và `261be41` + `73e571f` (tệp **mới** `docs/AI/AI_Edge-SLM.md/Client-app.md`, 436 dòng, cộng mục 11.39 `Project.md`). Tệp mới đặc tả **AI điều phối ngân sách on-device** cho Client-app — 3 tầng (thống kê → rule-engine → SLM), **39** luật A–H, 3 bảng SQLite cục bộ — và tự xưng *"Nguồn sự thật"*, nên client soát nó bằng mã thay vì tin tài liệu (nếp từ phiên 5, 6).
  > **Sáu chỗ lệch mã client** (chi tiết + câu thay ở [`CAN-LAM/AI_EDGE_SLM_CLIENT_MISMATCH.md`](superpowers/backend/CAN-LAM/AI_EDGE_SLM_CLIENT_MISMATCH.md)): 🔴 **A3 dùng sai quy ước dấu tiền** — luật định nghĩa hoàn tiền là `amount < 0`, nhưng **SQLite của client lưu `amount` luôn dương**, chiều tiền nằm ở `type`; cả hai đường ghi giữ bất biến ấy (`transaction_repository.dart:106-116` trừ ví bằng `-amount`; `sync_engine.dart:555-561` ghi `.abs()` rồi suy `type`), dấu chỉ áp ở bước đẩy (`sync_payload_normalizer.dart:66-72`). Áp nguyên văn thì luật **không khớp hàng nào — im lặng, không lỗi**. Năm chỗ còn lại: ba cột `is_outlier`/`is_one_time`/`is_recurring_hint` (`grep` **0** chỗ); `saving_goal_ratio` (**0** chỗ — mục tiêu client là **số tiền đích**, nhiều mục tiêu song song); `income` không lưu ở đâu (chỉ cộng tại chỗ ở `home_page.dart:151-156`); mô hình ngân sách rộng hơn giả định (`budgets.categoryId` **nullable** → có ngân sách tổng; kỳ theo `startDate`/`endDate`, không bắt buộc theo tháng; có `isExpired`); và **F2** hứa client "giải mã cục bộ" ghi chú đã mã hoá AES-256 — client gửi/nhận `note` **thô** (`sync_engine.dart:1222`, `:562`), thứ nó thật sự làm là mã hoá **ý nghĩa** (`TRANSACTION_NOTE_ENCODING.md`).
  > **Bốn chỗ tài liệu tự mâu thuẫn** (đếm bằng script): dòng 285 nói *"7 nhóm (A-G)"* nhưng có **8** nhóm A–H (và nhóm H nằm giữa E và F); H4 nói *"2 bảng SQLite"* nhưng Phần IV khai **3** (`local_ai_alert_history` phục vụ B3/B6); `Project.md:2710-2711` thiếu **C7** và **D5**; và `Project.md:2710` **gán nhầm nhãn** — C5/C6 ở đó thực ra là C6/C7 của tài liệu gốc.
  > **Mã client đổi gì:** chỉ **hai chú thích** ở `lib/core/database/tables/transactions_table.dart` — docstring bảng và chú thích cột `amount` vẫn ghi *"Amount giữ dấu ±: dương = tiền vào, âm = tiền ra"*, tức mô tả cột **PostgreSQL** chứ không phải cột Drift. Đây nhiều khả năng chính là **nguồn gốc** của A3: ai đọc bảng Drift để viết luật sẽ viết đúng như tài liệu đang viết. Bằng chứng dấu: **204** ca test dựng giao dịch `amount` dương, **1** ca dùng số âm và ca đó là `budget_repository_test.dart:342` — test *từ chối* hạn mức ngân sách âm, không phải giao dịch.
  > **Không việc nào của 21 chặn client**, và 21 **không xin backend đổi mã** — chỉ sửa chữ. Tính năng Edge SLM chưa được lên lịch làm; nếu làm thì §6.2 của tài liệu 21 là ba câu hỏi phải chốt trước (ngân sách tổng, kỳ không phải tháng, ngân sách hết hạn).
  > **Mức nền sau hạng mục:** `flutter analyze` **25 issue = 0 error** (209 giây) — đúng mức nền.

- **Gộp `main` @ `fcc20b5`** (2026-09-13, **không đổi mã client**). Backend báo **21/21 hoàn tất 100%** và chuyển nốt mục 21 `AI_EDGE_SLM_CLIENT_MISMATCH.md` sang `DA-XONG/` — `CAN-LAM/` nay **chỉ còn `README.md`**, không còn việc nào xin backend. Gộp sạch, không xung đột.
  > ⚠️ Backend **viết lại toàn bộ** `CAN-LAM/README.md` (giảm 134 dòng), nên dòng client chèn vào đó sáng cùng ngày đã mất. Không khôi phục: tệp ấy do backend quản (quy tắc tài liệu chỉ đọc).
  > **Một thay đổi có chạm tới client — đã soát, KHÔNG phải sửa gì:** `admin.service.js` nay cho admin **xoá mềm danh mục hệ thống** (bỏ chốt "không được phép xoá danh mục mặc định"), và tạo lại cùng tên thì **khôi phục** hàng đã xoá thay vì tạo hàng mới. Phía client: `CategoryDao.getBackendDefaults` vốn lọc `isDeleted`/`deletedAt`, nên khuôn bị xoá mềm biến mất khỏi danh sách khuôn — tài khoản **mới** thôi nhận bản sao ấy, tài khoản **đã seed** giữ bản riêng của mình. Và vì luật `DefaultCategorySeeder` đếm **cả hàng đã xoá mềm** của tài khoản, một khuôn sống lại cũng không làm mọc lại bản sao mà người dùng đã xoá — tức **không tái hiện G16**.
  > **Mức nền sau gộp:** `flutter test` **2339/2339**, `flutter analyze` **25 issue / 0 error**.

- **Số dư ví suy từ sổ giao dịch — đóng G37** (2026-09-13, **schema không đổi**, không thêm trường đồng bộ, **không xin backend gì**). Spec: `docs/superpowers/specs/2026-09-13-so-du-vi-suy-tu-so-giao-dich-design.md`. Mười task, mỗi task một commit, test đỏ trước.
  > **Vì sao:** `wallets.balance` là một **giá trị tuyệt đối đồng bộ theo LWW**, và đó là đường **duy nhất** để máy B biết máy A vừa tiêu tiền — nhánh pull giao dịch không hề đụng số dư (đo: 0 dòng). Mất update là **tất yếu** với LWW trên giá trị tích luỹ. Nay nó là **cache của tổng sổ**; vì sổ đã đồng bộ đúng, hai máy cùng tập giao dịch ra cùng một số.
  > **Điểm neo là một GIAO DỊCH** ("Số dư ban đầu"), không phải một cột — vì giao dịch đã đồng bộ sẵn: ví kéo về từ máy khác nhận luôn cả neo, không cần thêm trường nào vào hợp đồng, không cần xin backend. `id` suy **tất định** từ `walletId` (UUID v5) nên hai máy cùng vá thì ra **một** hàng. Nó mang **cặp** dấu hiệu (không danh mục + tiền tố ghi chú) đúng khuôn `laKhoanDieuChinh`, và bị `khoanVaoThongKe()` loại — nó là phép *mở sổ*, không phải thu nhập.
  > **`SoDuViService` là nơi DUY NHẤT ghi `balance`**, thay cả 7 lời gọi `updateBalance` rải rác (bill 2, goal 4, transaction 1); test quét `lib/` thứ **sáu** canh điều đó. **50 chỗ đọc `.balance` không sửa dòng nào** — đó là lý do chọn "cache của một công thức" thay vì "cột tính động".
  > **Nhánh kéo về thôi đọc `balance`** (`Value.absent()`) và **tính lại sau mỗi lần pull**. Hai nửa phải đi cùng: thiếu nửa sau thì nửa đầu làm hỏng đúng thứ nó định sửa. Nhánh **đẩy giữ nguyên**, payload ví vẫn **12 trường** — hợp đồng một chiều, cố ý, để truy vấn PostgreSQL còn đo được.
  > ⚠️ **BA cái bẫy của cùng một sai lầm, cả ba chỉ lộ ra khi chạy thật** — neo tính bằng `balance − Σ sổ` nên **thời điểm** đặt nó quyết định đúng sai: (1) đặt SAU khi ghi sổ thì neo hấp thụ luôn giao dịch vừa ghi — **53 ca test đỏ**; (2) "lưới đỡ" tự đặt neo trong `tinhLaiSoDu` khiến ví số dư 0 nhận 1.000.000 sinh ra một khoản **chi** triệt tiêu đúng khoản ấy; (3) đặt neo cho ví **vừa kéo về** — nó mang `balance = 0` trong khi sổ đã đầy đủ, neo âm bằng cả tổng sổ, ví 2.000.000 hiện `0đ`. Chốt rút ra: **số dư 0 nghĩa là "chưa biết", không phải "ví rỗng"**.
  > **Hai phát hiện khác khi thi công:** ví đích của khoản chuyển phải được **ghi vào hàng** chứ không chỉ truyền qua `destinationWalletId` (bản cũ cộng dồn nên che được; nay thứ gì không nằm trong hàng thì không tồn tại); và `updateTransaction` phải **ghi sổ trước** rồi mới tính lại.
  > **Nghiệm thu hai máy ảo** (tài khoản thử sạch 24, cài mới hoàn toàn): máy A tự trả hoá đơn 2.000.000 → **1.650.000**; máy B nhận `BILL_ALREADY_PAID`, resolver gỡ → **1.650.000**. **Hai máy bằng nhau và bằng tổng sổ** — phép đếm quyết định của G37; trước đó máy thắng giữ 2.000.000 trong khi sổ nó có khoản chi 350.000. Server: hoá đơn `Payed`, đúng **một** khoản chi sống, **một** kỳ kế tiếp.
  > ⚠️ Ví loại **`banking` bị loại khỏi mọi phép tính lại**: server tự ghi số dư ví ngân hàng từ SePay (`workers/bank.worker.js:213`), và số dư ngân hàng thật có thể khác tổng sổ. Hiện 0 ví loại ấy, nhưng không chặn là để sẵn một hồi quy im lặng. *(Cập nhật 2026-09-18: nhóm đã bỏ liên kết ngân hàng, nên client không tạo được ví loại ấy nữa. Phép loại trừ **giữ nguyên** — nó bảo vệ hàng cũ kéo về từ một tài khoản từng liên kết.)*
  > **Mức nền:** `flutter test` **2339/2339**, `flutter analyze` **25 issue / 0 error**.

- **Bước 12 — `Auto_pay` qua đồng bộ, và bốn lỗi im lặng mà nghiệm thu hai máy ảo bắt được** (2026-09-13, **schema không đổi**). Bước cuối của chuỗi hoá đơn. Spec: `docs/superpowers/specs/2026-09-13-auto-pay-dong-bo-design.md`; chi tiết: mục **6.5** và **6.8** `docs/bill/BILL_DOCUMENTATION.md`. Payload hoá đơn **20 → 21 trường**; công tắc tự trả nay là thuộc tính của *hoá đơn* chứ không của *máy*, nên dòng phụ "chỉ nên bật trên một thiết bị" đã bỏ.
  > **Rủi ro đóng bằng BA mảnh khớp nhau, thiếu mảnh nào cũng vô hiệu cả ba:** `auto_pay` đi qua đồng bộ (client) + `chanTraHaiLan` ở `upsertTransaction` (backend, `7779999`) + `BillPaymentConflictResolver` (client) — máy thua một cuộc đua nhận `BILL_ALREADY_PAID` thì tự gỡ khoản trả của chính nó và hoàn tiền. ⚠️ *(2026-10-09, G87: ba mảnh ấy chỉ chặn cùng `Idbill` — hai máy cùng trả một kỳ vẫn đẻ hai **kỳ con trùng** và bộ tự trả trừ tiền cho từng kỳ; client gộp kỳ trùng sau mỗi lần kéo về, khe còn lại xin server ở **đơn 41** `DA-XONG/CHAN_TRA_HAI_LAN_THEO_KY.md` — ✅ backend làm ở `3a5d320c`, client soát đạt 2026-10-18.)*
  > ⚠️ **Task 9 (nghiệm thu hai máy ảo) bắt được BỐN lỗi im lặng mà 2296 ca test đều không thấy** — đây là toàn bộ lý do task ấy tồn tại, và cả bốn đều thuộc loại "không lỗi, không log, chỉ dữ liệu sai":
  > 1. **Vòng lặp tự trả.** `undoPayment` kéo hoá đơn về `Pending` — đúng cho người dùng bấm tay, **sai ở đây**: `BILL_ALREADY_PAID` nghĩa là server ĐÃ có khoản chi. Bộ tự trả tin theo và trả lại ở chu kỳ sau → tạo → bị từ chối → gỡ → hoàn tiền → lặp. Đo **5 vòng trong 3 phút**, ví phình 350.000 mỗi vòng. Sửa: `BillDao.danhDauDaTra` (ghi **cả hai** cột `payStatus` + `isPaid`), gọi **trước** `markSynced`.
  > 2. **Gỡ nhầm khoản chi của máy thắng.** `undoPayment` tự tìm khoản chi bằng `getByBill`, một `LIMIT 1` **không `ORDER BY`** — mà trên máy thua thì *chắc chắn* có hai khoản chi sống cùng `billId` (của nó và của máy thắng, đã pull về từ 2026-09-12). Đo trên PostgreSQL: hoá đơn `d2332790` còn `Payed` nhưng khoản chi **duy nhất** của nó mang `Deleted_at`, và một kỳ kế tiếp bị xoá **17 ms** sau — dấu vân tay của một `db.transaction`. Sửa: `undoPayment` nhận thêm `transactionId`, resolver truyền `localId` server vừa từ chối.
  > 3. **Trạng thái "đã trả" không bao giờ tới server.** Spec §4.3b cho hoá đơn `markSynced` vì sợ máy thua giẫm lên trạng thái đúng, tin rằng "trạng thái thật sẽ đến từ nhánh kéo về". **Đo thật bác bỏ cả hai vế:** server không hề có trạng thái đúng để mà giẫm — bản `Payed` của *máy thắng* cũng bị LWW đánh bại, vì mỗi máy bị pull ghi đè về `Pending` rồi đẩy chính bản cũ hơn ấy lên. Hoá đơn ở lại `Pending` vĩnh viễn và server kết thúc với **ba** kỳ kế tiếp. Sửa: bỏ `markSynced` cho hoá đơn, và `undoPayment` chỉ đòi "đang đã trả" khi nơi gọi **không** truyền `transactionId`.
  > 4. **`SyncEngine` phát kết quả đẩy SAU bước Pull** — đúng **loại lỗi thứ ba** ở mục "Ba loại lỗi `flutter test` KHÔNG bắt được": thứ tự giữa hai luồng bất đồng bộ. Resolver bù lại một thay đổi cục bộ (hoàn tiền), mà Pull ở giữa đã thay số dư ví bằng bản của server → phép bù cộng vào con số **không chứa** lần trừ → ví **2.350.000** thay vì 2.000.000. Sửa: phát `pushResult` ngay sau khi đẩy, trước `_pullFromBackend`; kết quả lần **thử lại** vẫn ở cuối vì chính Pull làm nó đáng thử lại. Ca test quét thứ tự: `test/core/sync/sync_push_result_truoc_pull_test.dart`.
  > **Đo cuối cùng** (hai máy ảo `emulator-5554`/`5556`, tài khoản thử **sạch** mỗi lượt — 19, 20, rồi 21; không xoá cứng gì trên PostgreSQL): hoá đơn trên server **`Payed`**, khoản chi sống mang cùng `Idbill` **đúng một**, kỳ kế tiếp sống **một**, ví cả hai máy **1.650.000 → gỡ → 2.000.000**. Ba lượt đo đi kèm ba lượt sửa — lượt đầu cho `TỔNG 1 | CÒN SỐNG 0`, lượt hai cho hai kỳ trùng và ví 2.350.000.
  > ⚠️ **Còn G37**, không thuộc tầng hoá đơn: máy **thắng** giữ khoản chi hợp lệ mà ví lại là con số của server, vốn **không** trừ khoản chi ấy — `wallets.balance` là cột LWW thuần và server không tính lại từ giao dịch. Mọi thay đổi số dư cục bộ thua một lần xung đột đều biến mất như vậy. Người dùng chốt **ghi tài liệu, không sửa trong phiên này**; đối soát tạm bằng ô số dư ở màn Sửa ví.
  > **Mức nền:** `flutter test` **2305/2305**, `flutter analyze` **25 issue / 0 error**.

- **Gộp `main` @ `7779999` — backend đóng CAN-LAM 20; client soát bằng mã, log, CSDL và `/sync/push` thật** (2026-09-12 tối muộn, **schema Drift không đổi; `schema.prisma` không đổi; không tệp `database/` mới** → không `build_runner`, không `prisma generate`, không áp migration). Merge `e9b5aef` theo yêu cầu người dùng *"hãy lấy code mới nhất về"*, không xung đột; `main` đã gộp nhánh này tới `7af978f` nên chỉ **ba** commit mới, đều của NPBao: `e885b90` (mã backend + tài liệu backend), `bc31717` và `7779999` (`docs/Deploy/CloudDeploy.md`, `Project.md` — chỉ thị giữ development mode ở mọi môi trường). Backend dev trên máy chạy nodemon, nạp lại lúc 22:07:05.
  > **Kết luận soát mục 20** (bảng ở banner ✅ `CAN-LAM/README.md`): **2.1 ✅ đo thật** — `chanTraHaiLan` ở `sync.repository.js:296-312`, `dangXoaTrongLo` ở `sync.service.js:75-81`; script `scratchpad/do_canlam20.js` chạy từ `src/Backend`, tài khoản thử **14** `kiemthu_cl20_mtyj1fqh` (tạo qua `/auth/register` — route này **không cần OTP**), ví thử `75074718…`, hoá đơn `0f3cabeb…`: **C1** `Payed` rồi `Pending` cả hai `synced`, CSDL `Pending`; **C2** khoản chi `2aabe7c8…` `synced`, lô sau `f5f184a6…` → `error` `BILL_ALREADY_PAID` *"Hóa đơn đã được thanh toán bằng một giao dịch khác"*, đếm hàng sống = 1; **C3** xoá `2aabe7c8…` + tạo `1fe29699…` **cùng lô** → cả hai `synced`, đếm = 1; **C4** sửa `1fe29699…` → `synced`, đếm = 1. Dọn bằng thao tác `delete` qua `/sync/push` — xoá **mềm** (đếm = 0, `bill.Delete_at` có giá trị). **2.2 ✅ chạy thật ở dev**: log in `[SECURITY] BLIND_INDEX_SECRET chưa đặt — dùng secret mặc định CHỈ cho môi trường dev/test` (`.env` dev không có biến ấy, `NODE_ENV=development`). **2.3 ✅ mã**: `ocr.controller.js:22` và `classify.controller.js` đòi `ALLOW_MOCK_INPUT === 'true'`. **2.4 ✅**: `grep 'ORC'` trên `src/Backend` (trừ `node_modules`) = **0**. **2.5 ⚪ không kiểm được**: `Test/test_con_lai_fixes.js` bị `.gitignore:77` chặn, thư mục không có trên máy — chỉ có lời báo PASS 5/5. **2.6 ⚪** ngoài phạm vi. **2.7 ✅ mã · ⚠️ nửa đo**: `auth.service.js:383-395` gọi `getAccountValidity(storedToken.idaccount)` ở nhánh token thu hồi, bỏ qua `SCHEMA_ERROR`, ném 401 kèm `rejection.data`; đo với tài khoản 14 còn `Active`: `/auth/logout` rồi `/auth/refresh` bằng token cũ → 401 *"Refresh token khong hop le"* không mã — đúng; **ca `Inactive`/`Deleted` chưa đo** (cần API admin, mật khẩu admin không ghi ở đâu). **3 ✅**: sổ ghi migration 5–13 ở `Rule_project.md` §3.2 kèm cảnh báo partial index; kiểm 5 (không còn trigger trên `category`), 6 (`category_group_membership` 0 hàng), 13 (`budget.Threshold_Warning_Percent` default `NULL`) bằng chính câu kiểm của sổ. **4 ✅ 8/8**: `New_Database.md:172` nay ghi `chk_wallet_status`, `:258`/`:397` "không có FK"; `Rule_project.md` "đến migration **13**"; `Backend.md` hết `ORC`, `sync.completed` "sau mỗi `/sync/push`", "19 tài liệu", mục 10 nói rõ `Test/` không nằm trong repo.
  > **Hệ quả cho client:** **bước 12 (`Auto_pay` qua đồng bộ) không còn bị chặn** — việc phía client, gồm gửi/đọc `auto_pay` **và** hoàn tác khoản trả cục bộ khi nhận `BILL_ALREADY_PAID` (§5 tài liệu 20). ✅ **Làm xong 2026-09-13** — xem khối "Bước 12" ở trên. **G36** chuyển từ ⏸️ chờ backend sang ⚠️ chờ đo đầu-cuối ca khoá/xoá; client không đổi mã. Tài liệu khớp theo cùng lượt: CLAUDE.md (bốn hàng), `CLIENT_APP_KNOWN_GAPS.md`, `BILL_DOCUMENTATION.md`, `SYNC_DOCUMENTATION.md`, hai README backend, bốn spec, chú thích `sync_payload_contract_test.dart`.
  > **Ba bẫy khi đo bằng HTTP thẳng** (không phải lỗi, nhưng đo lại sẽ vấp): body `/sync/push` **bắt buộc** `clientId` và `pushedAt` (thiếu là 400 `Validation failed` — client thật gửi kèm); `/sync/pull` trả dữ liệu ở `data.data.{wallets,…}` chứ không `data.wallets`; và **server không seed ví** cho tài khoản mới — hai ví khởi tạo là của client, nên tài khoản thử tạo qua API phải đẩy ví trước hoá đơn. Một bẫy môi trường: `.env.example` nay `NODE_ENV=production`, mà production thiếu `BLIND_INDEX_SECRET` là **từ chối khởi động** — máy mới dựng từ tệp mẫu sẽ crash.
  > **Dữ liệu thử để lại trên server** (không xoá cứng — quy tắc 5): tài khoản 14 `Active`, một ví `Vi kiem thu CL20`, hoá đơn và khoản chi đã xoá mềm. Tài khoản 12 (`Deleted`) và 13 (`Active`, đang đăng nhập trên máy ảo) giữ nguyên.
  > **Mức nền:** chỉ sửa chú thích test và tài liệu — `flutter test` và `flutter analyze` chạy lại sau lượt sửa, ghi ở dòng lệnh CLAUDE.md nếu con số đổi.

- **Ân hạn hoá đơn — kỳ tính tiền tách khỏi hạn trả (`Period_end`)** (2026-09-12 tối, **schema v20 → v21**, lối 4 — bước cuối trong bốn lối người dùng duyệt chiều cùng ngày). Đi đủ đường brainstorming → spec (`docs/superpowers/specs/2026-09-12-bill-an-han-period-end-design.md`, duyệt "ok duyệt" hai lần) → kế hoạch 13 task (`plans/`, gitignore) → thực thi **inline** (người dùng chọn vì agent con quá lâu), mỗi task test đỏ trước, một commit: `18db941` schema v21, `592366b` `bill_an_han.dart`, `ce5032a` `BillSchedule`, `6aba90f` `BillDraft`, `72551da` `_nextPeriodOf`, `d9402b0` đồng bộ, `75cfdab` `BoChonAnHan`, `d878932` form Thêm, `3ee94c3` form Sửa, `aa2a6fc` chi tiết + sheet.
  > **Cách nhập người dùng chốt:** số ngày sau khi kết thúc kỳ (`0 · 7 · 15 · 30 · Khác`), mặc định 0; ngày kết thúc kỳ và hạn thanh toán đều tự tính, chỉ đọc. Đối chiếu thị trường: Money Lover/TimelyBills/Copilot chỉ có một mốc "đến hạn", PocketSmith có *grace period* theo nghĩa khác — FlowMoney đi trước ở chỗ này nên mặc định phải là "như cũ".
  > **Mô hình:** cột `Bills.periodEnd` nullable, đồng bộ khoá `period_end` (payload hoá đơn **20** trường lúc ấy — **21** từ 2026-09-13 sau `auto_pay`, đếm bằng script); ân hạn **không lưu**, suy `dueDate − periodEnd` theo ngày lịch ở đúng một chỗ `domain/bill_an_han.dart` (`anHanCua`, `hanTraTu`, `loiAnHan` — không âm, ≤ 365, hạn trả phải **trước** kết thúc kỳ kế tiếp để không có hai kỳ cùng mở; tuần vì thế tối đa 6). `BillSchedule.ketThucKy` là `dueDate` cũ; `dueDate = hanTraTu(ketThucKy, anHanNgay)`; ân hạn 0 **y hệt** trước v21 — có test canh riêng. `_nextPeriodOf` (chung cho trả và bỏ qua kỳ) nối kỳ sau từ `periodEnd ?? dueDate` và giữ nguyên ân hạn — chính là chỗ bẫy §4.4 tài liệu xin backend cảnh báo. **`NULL` chỉ một nghĩa** (hàng cũ, ân hạn 0): mọi đường ghi mới luôn ghi `periodEnd` kể cả khi bằng `dueDate`, nên nhánh kéo về dùng `Value.absent()` an toàn như `anchor_day`. Quá hạn, nhắc trước hạn, tự động thanh toán, khoá chống trả hai lần **vẫn neo `dueDate`** — không đổi.
  > **Giao diện:** Stitch sửa trước, cả ba màn đã áp (mỗi lượt `edit_screens` **một** màn — hai lượt gộp hai màn đều timeout và không áp): "Thêm Hóa Đơn Định Kỳ" `9d1e6a25…` đổi khối ngày thành bốn phần (bắt đầu → kết thúc kỳ 🔒 → thanh ân hạn 5 ô → hạn thanh toán 🔒 + chú thích; ⚠️ màn này trước đó **thiếu** ô ngày bắt đầu dù app có từ 06/09 — nay khớp); "Chỉnh sửa Hóa đơn" `3157fd8b…` cùng khối với ô "Khác" đang chọn và ô số "20"; "Chi tiết hóa đơn - Mobile" `b4aaff9b…` thêm dòng "Kỳ" trên "Đến hạn". Flutter: `BoChonAnHan` (`presentation/widgets/bill_grace_selector.dart`) dùng chung hai form, key `bill-grace-<n>`/`bill-grace-null`/`bill-grace-custom`/`bill-grace-error`; form Thêm đổi nhãn ô khoá cũ thành "NGÀY KẾT THÚC KỲ", thêm thanh và ô "HẠN THANH TOÁN" khoá (key `bill-period-end-text`, `bill-due-date-text`); form Sửa cùng khối; trang chi tiết thêm dòng "Kỳ dd/MM/yyyy → dd/MM/yyyy" trên "Đến hạn"; sheet thanh toán dòng "Kỳ" đổi mốc phải sang `periodEnd ?? dueDate`. Một ca cũ đổi: "đổi chu kỳ thì hạn tính lại" nay đếm **hai** ô ngày (trùng nhau khi ân hạn 0 — cố ý hiện đủ hai ô để bố cục không nhảy).
  > **Hai điều phát hiện khi làm:** (a) Drift ghi `DateTime` theo **giây** Unix — fixture migration chèn mili-giây đọc ra năm 58687; (b) fixture `wallet_schema_v20_test` chỉ có bảng `wallets` nên migration v21 `ALTER TABLE bills` làm nó vỡ — thêm bảng `bills` v19 vào fixture, cùng lý do các fixture cũ dựng `wallets`/`goals`. Một điểm khác spec: `BillDraft.periodEnd` là tham số **tuỳ chọn** với `periodEndHieuLuc` (test cũ khỏi đổi) nhưng giá trị ghi xuống **không bao giờ vắng** — spec §4.3 đã sửa theo.
  > **Kiểm đầu-cuối trên máy ảo + PostgreSQL (chỉ đọc), 21:38–21:48, tài khoản thử 13:** tạo `Anhan15` 5.000đ, chu kỳ tháng, chạm ô **15** → form ở 411dp hiện ba ô đúng, không sọc tràn, hạn tự tính 12/10 + 15 = **27/10**; đẩy 1/1; hàng server `Period_end = 2026-10-12`, `Due_date = 2026-10-27T14:38:52Z`, `Anchor_day = 12`. Sheet thanh toán "Kỳ 12/09 → 12/10, Đến hạn 27/10". **Trả** → kỳ sau trên server `Start_date 12/10`, `Period_end 12/11`, `Due_date 27/11` (giữ đúng 15 ngày), kỳ cũ `Payed`; trang chi tiết kỳ mới "Kỳ 12/10 → 12/11 · Đến hạn 27/11", lịch sử hai kỳ. **Kéo về máy khác** (xoá ba tệp `app_flutter/flowmoney.db*` — ⚠️ không phải `databases/`, rồi mở lại): full pull 2 hoá đơn; SQLite kéo về máy chủ và đọc bằng Python: cả hai hàng có `period_end` (12/10, 12/11) và hàng sau có `generated_from_bill_id`; form Sửa mở ra ô **15** đang chọn, không cảnh báo. **Một lỗi bắt được nhờ đo:** client gửi `period_end` là `toUtc()` thô của giờ tạo (`…T14:38:52Z`) trong khi cột là `@db.Date` — tạo trước **07:00** giờ +07 thì UTC là hôm trước và server lưu **lùi một ngày**, im lặng (spec §5 đã cảnh báo). Sửa `e4b168a`: gửi nửa đêm UTC của **ngày cục bộ** (`_ngayCucBoUtcIso`), test hợp đồng gieo 03:00 giờ máy; `Start_date`/`Due_date` là `@db.Timestamp` nên không bị. APK trên máy ảo đã cài bản có sửa. Ba ví thử và hai hoá đơn thử của tài khoản 13 để nguyên (quy tắc 5).

- **Nghe `sync.completed` — đóng G34** (2026-09-12 tối, **schema không đổi**, lối 3 trong bốn lối người dùng duyệt chiều cùng ngày). Backend phát sự kiện này tới phòng `account_<id>` sau mỗi `/sync/push` từ 2026-09-11, kênh nối được từ sáng 2026-09-12, nhưng `realtime_event.dart` chỉ dịch ba tên nên `RealtimeChannel._khiCoSuKien` bỏ qua — thay đổi từ máy khác chờ chu kỳ 15 phút. Nay `RealtimeEvent.dongBoXong` ↔ `sync.completed`, `canDongBoLai = true`, đi đúng đường cũ `noiRealtimeVaoDongBo` → `SyncEngine.syncNow()` (không đổi hai lớp ấy).
  > **Im lặng, không toast — và vì sao đó không phải chuyện thẩm mỹ:** máy vừa đẩy cũng nằm trong phòng ấy nên nhận lại chính sự kiện của mình, mà payload là hộp đen (spec socket §4) nên không phân biệt được máy gửi; toast "máy khác vừa đổi dữ liệu" sẽ hiện **sai** trên đúng máy vừa ghi, sau mỗi lần ghi. Kết quả đồng bộ đã có dải riêng ở bậc cao nhất (§6.3). Cơ chế: `loiNhan` đổi kiểu `String?`, **`null` là định nghĩa duy nhất của "sự kiện im lặng"**; `AppToast._khiCoRealtime` chỉ đọc getter ấy. Test canh cả hai chiều: `realtime_event_test` (bốn tên, `dongBoXong.loiNhan` là `null`, sự kiện có toast thì chữ không rỗng và không số), `realtime_channel_test` (payload thật `{summary, timestamp}` vẫn không được đọc), `realtime_wakeup_test` (đánh thức), `app_toast_test` (không icon = không toast). **2 ca mới**, toàn bộ **2218/2218**.
  > **Kiểm máy ảo hai máy cùng tài khoản** — tài khoản thử **13** `kiemthu_g34` (đăng ký qua OTP mock đọc từ log backend; mật khẩu không ghi vào tài liệu), máy A là máy ảo, máy B là `POST /api/sync/push` bằng token thật (script Python, payload ví 12 trường đúng hợp đồng). Ba lần đẩy một ví 12.345đ: cả ba lần log backend ghi `[Socket] Emitted sync.completed to room account_13` và audit `Tải dữ liệu đồng bộ (Pull)` của máy A **trong cùng giây** (20:20:03, 20:25:16, 20:25:50); logcat máy A `Starting full sync … Pulled & Saved 1 wallets`; Trang chủ đổi 24.690đ → 37.035đ mà không chạm màn hình; ảnh chụp 2 giây sau lần đẩy thứ ba **không có toast**. Máy ảo tự tắt một lần giữa chừng (sau lần đẩy đầu, không rõ vì sao) — khởi động lại, phiên tài khoản 13 còn nguyên, đo lại hai lần.
  > **Biết mà chưa xử lý** (có sẵn từ trước cho mọi sự kiện realtime, không mở G): sự kiện tới đúng lúc `_runSync` của máy nhận đang chạy dở thì `syncNow()` bị bỏ qua không log (`_status == syncing`); nếu lượt pull ấy đã đi qua trước khi máy kia ghi xong thì thay đổi chờ kích hoạt kế tiếp — cửa sổ vài trăm mili-giây. Máy vừa đẩy nhận lại sự kiện của mình thường rơi đúng cửa sổ đó nên bị bỏ qua miễn phí; không thì thêm một chu kỳ chỉ kéo về, không đẩy lại.

- **Kiểm hai nhánh còn nợ của cưỡng chế đăng xuất — socket và làm mới** (2026-09-12 chiều, **không đổi mã**, chỉ hai chú thích; lối 2 trong bốn lối người dùng duyệt). Điều kiện đã có từ trưa: 17 A đóng, kênh nối. Người dùng cho phép đích danh và đưa mật khẩu `quangdat` + `admin` trong chat (không ghi vào tệp nào; diff đã quét trước khi push). ⚠️ **Phát hiện khi chuẩn bị:** cách tôi đề xuất lúc đầu — `UPDATE account SET "Status"='Inactive'` thẳng vào CSDL như đã làm cho nhánh HTTP buổi sáng — **không kiểm được nhánh socket**, vì `account.force_logout` chỉ phát từ mã backend (`admin.service.js:139-140` khi khoá, `:198-199` khi xoá, `scheduler.service.js:115` khi hết hạn chờ xoá); phải đi qua `PATCH /api/admin/updatestatus/:iduser` (`Iduser` 11 = tài khoản 11) với token admin. **Kết quả** (chi tiết ở khối ✅ đầu §7.3 spec): socket — sự kiện tới máy ảo lúc 16:30:40.687, **trước** khi API khoá trả lời, hộp thoại đúng câu server, SQLite giữ nguyên, lần "nối lại sau 2s" không bao giờ chạy vì `stop()` huỷ hẹn trước; làm mới — `/auth/refresh` **200** kèm token mới khi hợp lệ, **401 + `code: ACCOUNT_INACTIVE` + `reason_inactive` ở cấp gốc** khi bị khoá (`/auth/profile` cùng hình dạng); CAN-LAM 19 — đăng nhập không còn `pendingDeleteCancelled`, `/auth/profile` có `countdown`. Tài khoản trả về `Active`, lý do `NULL`; máy ảo đăng nhập lại `quangdat` (đường đăng nhập cũng đúng một `Starting full sync`).
  > ✅ **Đo nốt chiều muộn** (người dùng cho phép đích danh hạ `JWT_USER_ACCESS_EXPIRES=1m` — trả lại `7d` ngay sau — và tạo tài khoản thử `kiemthu_xoa` = 12 qua OTP mock đọc từ log backend): **interceptor tự làm mới** chạy thật — token 1 phút hết hạn, kéo → `/auth/refresh` → server xoay token (bảng `refreshtoken`), app vẫn ở Trang chủ. **Ca đã xoá** cho kết quả bất ngờ: xoá qua admin **thu hồi cả 5 refresh token**, nên `/auth/refresh` trả 401 **không mã** (kiểm token trước tài khoản, `auth.service.js:375-387`) — đường `lamMoi` + `daXoa` **không xảy ra được**; app giữ token hết hạn mà không có socket sẽ đăng xuất trơn không hộp thoại → **G36**, xin backend CAN-LAM 20 §2.7. Trên máy ảo, đường **socket** `daXoa` chạy đúng: hộp thoại "Tài khoản đã bị xoá", SQLite dọn (`Wallets count: 0`). ⚠️ Bẫy môi trường: máy ảo có dữ liệu di động, `svc wifi disable` **không cắt mạng** — cần `svc data disable` cùng lúc. **Vẫn giữ ngoại lệ `lamMoi`** (vô hại; chỉ còn che ca lỗi lược đồ và xoá theo lịch, đều chưa đo); nửa sau §3.8 (*mất mạng giữa 401 và làm mới*) không dựng được trên máy ảo. Chi tiết: khối ✅ thứ hai đầu §7.3 spec.

- **Gỡ `SyncEngine.start()` khỏi `HomePage.build()`** (2026-09-12, **schema không đổi**, lối 1 trong bốn lối người dùng duyệt sau lượt gộp `main`). Lỗi có sẵn, ghi trong bàn giao từ phiên trước: `home_page.dart:36` gọi `start()` ngay trong `build()`, mà `start()` không luỹ đẳng — nó `_resetBackoff()`, huỷ rồi dựng lại bộ nghe kết nối và timer 15 phút, và chạy `syncNow()`. Mỗi lần Trang chủ dựng lại (mỗi `AuthSuccess` re-emit — ví dụ sau `/auth/profile` đổi trạng thái — và mỗi lần quay về tab) là một chu kỳ đồng bộ thừa và bản ghi kẹt lỗi vĩnh viễn được gửi lại ngay thay vì chờ hết giãn cách. **Nguyên nhân gốc:** bản trùng — `AuthBloc` đã `start()` đúng một lần ở cả hai đường vào phiên (`_onAuthCheckRequested`, đăng nhập), đối xứng với `stop()` ở `_dungMoiThuCuaPhien`; chú thích ở `auth_bloc.dart` còn cảnh báo đúng chỗ ấy từ trước, nhưng không có gì đỏ khi gọi thừa. **Sửa:** bỏ bốn dòng, giữ phép đọc `currentUserId`. **Test đỏ trước:** `test/core/sync/sync_engine_start_owner_test.dart` — test quét `lib/` thứ **tư** — chỉ `auth_bloc.dart` được gọi `.start(idaccount:)` (bắt theo tham số đặt tên, nên gom cả `RealtimeChannel`; bỏ qua dòng chú thích). Bẫy 7.6 `NOTIFICATION_FEATURE.md` đóng; câu cũ "SyncEngine chịu được vì start() gần như luỹ đẳng" ở đó là **sai** và đã sửa. **Kiểm trên máy ảo `emulator-5554`** (APK bản này, mở lạnh): đúng **một** dòng `[SyncEngine] Starting full sync` lúc 16:11:35, phát từ `AuthBloc` (sau `NotificationScanner`, trước `RealtimeChannel` — đúng thứ tự `_onAuthCheckRequested`); xoay màn hình hai chiều để ép Trang chủ dựng lại → **0** dòng mới, không màn đỏ. **Mức nền:** `flutter test` **2216/2216** (3 phút 36 giây song song build APK), `flutter analyze` **25 issue / 0 error**.

- **Gộp `main` @ `cbbeeb4`, soát lời báo 19/19 của backend, áp `database/13`, và client đọc `countdown` từ `/auth/profile`** (2026-09-12, **schema Drift không đổi**). Bốn commit: `3bdac75` (gộp — người dùng yêu cầu đích danh *"hãy pull từ nhánh main về"*; một xung đột ở `CAN-LAM/README.md`, giữ nguyên văn khối 🎉 của backend như lần `de91bde`), `defdec7` (soát), `ab3a750` (80 dòng spec dở từ phiên trước), và commit của hạng mục này. **Kết luận soát** (bảng đầy đủ ở banner `CAN-LAM/README.md`): **17 A ✅ đã chạy thật** — máy ảo `emulator-5554` sau **51** lần bị từ chối liên tiếp thì `[RealtimeChannel] Đã nối (idaccount=11)` lúc 15:01:46, đúng lúc nodemon nạp mã gộp; **17 B một nửa** — chốt nhầm ở `upsertBill` đã bỏ (hoá đơn `3c90acfa…` kẹt 7 lần đẩy lên server `Payed → Pending` lúc 15:10:21), nhưng chốt xin đặt ở `upsertTransaction` **chưa có** nên server nay **không chặn khoản chi thứ hai cùng `Idbill` ở đâu cả**; **19 ✅**; mục 18 còn năm việc mã và tám chỗ tài liệu (hai lỗi mới: `New_Database.md` nói ví không có CHECK `Status`, và `goal` có FK `auto_deposit_wallet_id`). Ngoài phạm vi: `admin.service.js` `deleteCategory` ném lỗi ở mọi nhánh.
  > **Áp `database/13`** theo yêu cầu đích danh *"hãy cập nhật csdl lên bảng mới nhất"*: một `ALTER … DROP DEFAULT` và hai `CREATE UNIQUE INDEX IF NOT EXISTS` (đã có sẵn từ 2026-09-01). Chạy bằng `pg` từ `src/Backend`, một giao tác: `budget."Threshold_Warning_Percent"` `column_default` `0 → null`, ba index ví nguyên, 6 hàng ngân sách không đổi. `schema.prisma` không đổi trong lần gộp nên **không** cần `prisma generate`.
  > **Mã client — một việc thật:** `AuthRepositoryImpl._dongBoTrangThai` nay nhận cả `profile` và, khi server báo `PendingDelete` kèm `countdown` là số, ghi lại **số và mốc nhận kể cả khi trạng thái khớp** — đúng việc client hứa ở CAN-LAM 19 §2.4 (máy giữ phiên từ trước khi máy khác gửi yêu cầu xoá; bộ nhớ đệm bản client cũ thiếu mốc; số cũ của một lần chờ xoá trước). Server không trả hoặc trả rác → hành vi cũ. **4** ca test mới (một ca cũ đổi tên) ở `auth_repository_cho_xoa_test.dart` — đỏ trước, 15/15 xanh sau. **Mức nền sau hạng mục:** `flutter test` **2215/2215** (4 phút 16 giây, chạy song song `analyze`), `flutter analyze` **25 issue / 0 error**. Sáu chú thích trong `lib/` nói 17 A/B chưa xong đã sửa; `build_runner` sinh lại `.g.dart` chỉ đổi chú thích.
  > **Cố ý giữ** ngoại lệ `lamMoi` ở §3.6b (không dọn SQLite khi `daXoa` đến từ nhánh làm mới): backend đã tách 503 ở `/auth/refresh` **trong mã**, và chiều cùng ngày nhánh ấy **đã đo** (200 hợp lệ; 401 + `ACCOUNT_INACTIVE` khi khoá); còn ca `daXoa` qua nhánh này và ca `SCHEMA_ERROR` chưa đo — gỡ ngoại lệ là quyết định của người dùng. `/auth/refresh` và `/auth/profile` với token thật cũng đã đo chiều cùng ngày — khối "Kiểm hai nhánh còn nợ của cưỡng chế đăng xuất" ở trên.
  > **Mở khoá:** bước 10 (gộp) xong; bước 11 (G34, nghe `sync.completed`) **làm được ngay** vì kênh đã nối (✅ xong tối cùng ngày — khối "Nghe `sync.completed`" dưới); hai nhánh còn nợ kiểm máy ảo của cưỡng chế đăng xuất (socket, làm mới) nay dựng được. **Vẫn chờ:** bước 12 `Auto_pay` — chốt chống trả hai lần chưa có ở đâu (17 B bước 2; ✅ có từ `7779999` tối muộn cùng ngày). Phần backend còn lại viết thành **CAN-LAM 20** `CON_LAI_SAU_CBBEEB4.md` cùng ngày (theo yêu cầu người dùng): một chốt, bốn việc mã nhỏ, sổ ghi migration 5–13, tám câu tài liệu kèm câu thay.

- **Phần 1 cưỡng chế đăng xuất — §3.1–§3.7 và §5.1** (2026-09-12, **schema không đổi**). Bảy commit `693de3b` → `fc82a94` trên `TranQuangDat`, một task một commit, mỗi task viết test đỏ trước. Khi server nói "tài khoản này không dùng được nữa", app nay đăng xuất **có lý do** thay vì im lặng. Kiểu chung `ThongBaoBuocDangXuat` ở **`lib/core/auth/buoc_dang_xuat.dart`** (Dart thuần) gom **ba** nguồn — sự kiện socket `account.force_logout`, body 401 của một request thường, body 401 của `/auth/refresh` — về **một** event `TaiKhoanBiBuocDangXuat` của `AuthBloc` (Hướng A, spec mục 2 Q5). Bloc dừng ba thành phần của phiên qua `_dungMoiThuCuaPhien()` (chuỗi này đang được **chép ở hai handler**, đây là lần thứ ba nên gom về một chỗ), dọn SQLite **có điều kiện**, gọi `AuthRepository.xoaPhienTrenMay()` — đường mới, **không** gọi `/auth/logout` vì route ấy đi qua `authenticate` và sẽ 401 quay vòng — rồi phát `AuthUnauthenticated(thongBao: …)`. Màn Đăng nhập dựng hộp thoại theo màn Stitch `97dd48e7…`: vòng tròn 56px nền `#FFDAD6`, `block` / `delete_forever`, tiêu đề theo lý do, một nút **Đã hiểu**, bấm ra ngoài không đóng được.
  > **Sáu chốt, tất cả đều hỏng IM LẶNG nếu phá.** (1) **Mọi giá trị lạ, thiếu, sai kiểu đều đọc thành `biKhoa`** — đọc nhầm "đã xoá" thành "bị khoá" chỉ giữ lại dữ liệu, đọc nhầm chiều ngược lại là **xoá mất** dữ liệu người dùng. (2) **Chỉ đọc `code` khi `statusCode == 401`** — `/auth/refresh` còn trả **400**, và body 400 của repo cũng mang `code` ở cấp gốc (`VALIDATION_ERROR`), nên đọc nó là hiện hộp thoại "Tài khoản đã bị vô hiệu hoá" cho một lỗi nhập liệu; 401 "Token expired" thật thì **không** có `code` (đo lại `middleware/auth.js:60-111` ngày 2026-09-12) nên vẫn đi đường làm mới token như cũ. (3) **Dọn SQLite chỉ khi `daXoa` VÀ nguồn khác `lamMoi`** (§3.6b): ở nhánh làm mới, lỗi lược đồ phía server còn đội lốt được `ACCOUNT_DELETED` (CAN-LAM 17 §2.5) — bỏ ngoại lệ khi backend sửa xong. (4) **Chặn thông báo thứ hai bằng CỜ chứ không bằng `state`** — state chỉ đổi ở bước cuối mà handler của Bloc chạy đồng thời, nên lần nhận thứ hai vẫn thấy `AuthSuccess`; cờ được **thả** ở `_onLoginSubmitted`, thiếu chỗ ấy thì lần bị đẩy ra thứ hai trong cùng một lần chạy app im lặng. (5) **Xoá token KHÔNG phát `sessionExpiredStream`** khi 401 mang mã — server thu hồi refresh token trước khi trả mã, và một lượt đăng xuất trơn chạy đua với hộp thoại thì người dùng chỉ thấy màn Đăng nhập trống. (6) ⚠️ **Hai chốt quanh cuộc đua với `_onAuthCheckRequested`** — chốt state ở đầu handler phải nhận cả `AuthUnauthenticated`, **và** mọi lượt phát `AuthUnauthenticated` của các đường *phiên chết* phải mang theo lý do đã nhớ. Thiếu một trong hai là mất hộp thoại; thêm 2026-09-12 sau khi kiểm máy ảo, xem gạch dưới.
  > **Ba thứ tìm ra khi làm, không có trong spec — cái thứ ba chỉ lộ ra trên máy thật.** (a) **`BlocListener` ở màn Đăng nhập là không đủ**: `AppRouter` refresh theo `authBloc.stream` (`app_router.dart:89`), nên thứ tự thật là *emit → router chuyển về `/login` → trang mới được dựng* — lần đổi state mang `thongBao` đã trôi qua trước khi listener kịp đăng ký. Trang phải đọc **thêm** state sẵn có ở `initState` (sau khung hình đầu tiên), cộng một cờ chặn hiện hai lần. (b) **Hộp thoại tràn 158px ở 411dp** khi `loiNhan` dài — câu ấy do admin gõ (`admin.service.js:140` nối thẳng `reason_inactive` vào), client không kiểm được độ dài; tràn thì nút "Đã hiểu" ra ngoài màn hình mà `barrierDismissible` lại `false`, tức **không đóng nổi**. Phần thân nay cuộn được, nút nằm ngoài vùng cuộn. Bắt được nhờ ca test dựng trong `SizedBox(width: 411)` + `tester.takeException()`. (c) ⚠️ **Lời từ chối tới SAU khi phiên đã chết thì bị nuốt mất** — đo trên `emulator-5554` ngày 2026-09-12 với tài khoản 11 bị khoá thật: app đăng xuất đúng nhưng **không có hộp thoại nào**, tức người dùng bị đá ra mà không biết vì sao, trong khi **cả 63 ca test đều xanh**. `verifySession()` xếp chính cái 401 mang mã ấy là phiên chết, nên `_onAuthCheckRequested` phát `AuthUnauthenticated()` **trơn** trước; lời từ chối của interceptor tới sau một nhịp và bị chốt `state is! AuthSuccess && state is! AuthChecking` chặn từ đầu. Hai handler chạy đồng thời nên thứ tự **không đoán được** — spec §3.5 đoán một chiều, máy thật rơi vào chiều kia. Chốt nay nhận cả `AuthUnauthenticated`, chỉ bỏ qua `AuthInitial`, `AuthLoading` (một lượt đăng nhập **mới** đang chạy), `AuthError` và luồng đăng ký; có test cho **cả hai** chiều (`ac08ed6`). ⚠️ **Bản sửa ấy một mình KHÔNG đủ** — kiểm lại trên máy vẫn không có hộp thoại. Nguyên nhân thứ hai nằm ở **đường ra**: `verifySession()` xếp chính cái 401 ấy là phiên chết nên `_onAuthCheckRequested` **cũng** đăng xuất, và vì nó gọi `logout()` qua **mạng** nên về **sau** handler (chỉ đụng bộ nhớ và kho token) — lượt phát trơn về sau đè mất lý do, mà màn Đăng nhập đọc state ở `initState`. Lý do nay nhớ ở `_thongBaoBuocDangXuat` (đặt trước mọi `await` của handler) và **năm** chỗ phát `AuthUnauthenticated` của các đường phiên chết đi qua `_phatChuaDangNhap(emit)`; chỗ thứ sáu — `_onLogoutRequested`, người dùng tự bấm Đăng xuất — giữ bản trơn vì ở đó không có gì để giải thích. Cờ và lý do cùng thả ở `_onLoginSubmitted` (`40a553d`). Đây đúng là **loại lỗi thứ ba** mà `flutter test` không bắt được, và nó **hai lần** đội lốt cùng một triệu chứng.
  > **Lệch spec một chỗ, người dùng duyệt trước khi làm:** `tuSuKienSocket` trả kiểu **không** nullable (§3.1 ghi nullable). Sự kiện ấy tự nó đã là lời đẩy người dùng ra; trả `null` cho payload dị dạng là bỏ qua nó và để người dùng ngồi lại trong app. `tuBody401` **giữ** nullable — ở đó `null` có nghĩa thật.
  > **Test:** **66** ca mới (đếm bằng máy 2026-09-12, sau **hai** lượt sửa ở gạch (c)) — `buoc_dang_xuat_test` 19, `realtime_buoc_dang_xuat_test` 7, `auth_interceptor_buoc_dang_xuat_test` 9, `purge_data_for_account_test` 4, `xoa_phien_tren_may_test` 3, `auth_bloc_buoc_dang_xuat_test` **13**, `hop_thoai_bi_day_ra_test` 11. `flutter test` **2171/2171**, `flutter analyze` **25** issue — mức nền, 0 error. Mốc 63 ca / 2168 là trước hai lượt sửa ấy.
  > ✅ **Kiểm trên máy ảo — xong 2026-09-12.** Nhánh **HTTP 401 chạy đầu-cuối** (khoá tài khoản 11 trên CSDL dev rồi trả lại `Active` ngay sau đó; người dùng yêu cầu đích danh việc khoá): hộp thoại hiện đúng tiêu đề, thân là **câu server gửi kèm lý do admin gõ**, nút "Đã hiểu", **không sọc tràn** ở 411dp; kéo `flowmoney.db` ra đếm thì SQLite **giữ nguyên 2 ví và 18 danh mục** của tài khoản 11 — đúng luật "bị khoá thì giữ". Chính lượt kiểm ấy tìm ra **hai** lỗi ở gạch (c). Đo thêm: body 401 của HTTP **đúng chuẩn** (`code: "ACCOUNT_INACTIVE"` ở cấp gốc), khác hẳn bắt tay socket. Nhánh **socket** và nhánh **làm mới** vẫn không dựng được đầu-cuối trên backend đã gộp — bắt tay và `/auth/refresh` từ chối **mọi** tài khoản (CAN-LAM 17 A). Ca *đã xoá* thì admin xoá mềm không hoàn tác được bằng giao diện. Chỉ **nhánh HTTP 401** (khoá tài khoản qua Admin-web) là kiểm được ngay. Chi tiết ở §7.3 của spec.

- **Sửa G33 — tài khoản chờ xoá dùng tiếp 30 ngày** (2026-09-11, **schema không đổi**). Theo mục 4–5 (Phần 2–3, trừ §5.1) của `docs/superpowers/specs/2026-09-10-cuong-che-dang-xuat-va-cho-xoa-design.md`: `UserModel` mang `status`/`countdown`/`countdownNhanLuc`/`dangChoXoa`, gỡ `pendingDeleteCancelled` (`48b01c5`); repository ghi `PendingDelete` mà **không** xoá token (`d1791dd`); `AuthBloc` đọc lại thông tin tài khoản qua sự kiện mới `ThongTinTaiKhoanThayDoi` (`361f898` + `eee607e`); thẻ nhắc ở Trang chủ — nút "Để sau"/"Huỷ xoá" (`292af8d`); thẻ "Vùng nguy hiểm" ở Cài đặt — hộp đếm N ngày, nút "Huỷ yêu cầu xoá" (`f7a02aa` + `ff54c6b`); trang Xoá tài khoản thôi đăng xuất, thôi hứa "đăng nhập lại là tự khôi phục" (`866b870`); hàm đếm ngày thuần ở `ca44dd8`. Việc cho backend — `GET /auth/profile` trả thêm `countdown`, gỡ `pendingDeleteCancelled` khỏi response đăng nhập — đã viết thành CAN-LAM **19** (khối "Duyệt spec cưỡng chế đăng xuất..." trên). **§3.8** ✅ sửa cùng ngày (khối "Sửa hai lỗi làm mới token — spec §3.8" dưới); **Phần 1** (§3.1–§3.7) và **§5.1** ✅ làm 2026-09-12 (khối "Phần 1 cưỡng chế đăng xuất" dưới).
  > **TDD:** cả bảy việc viết test trước; phần lớn đỏ đúng lý do ngay (thiếu tệp, hàm hay tham số — như `now` của `AuthRepositoryImpl` — hoặc câu chữ cũ "đăng nhập lại là khôi phục" / nút huỷ cũ còn hiện trên màn). Một việc gặp một lượt đỏ **sai** lý do trước khi tới lượt đỏ đúng: trang Xoá tài khoản (`GetIt` chưa nối `authRepository` truyền từ test) — lỗi hạ tầng test, phải nối xong rồi mới đỏ đúng vì thiếu hành vi.
  > **Test và `analyze`:** `flutter test` toàn bộ **2078/2078 pass** (3 phút 23 giây, đo ở `0591887` sau lượt sửa sau soát cuối cả nhánh; mức nền trước G33: 2029/2029) — 49 test mới ở 7 tệp, đếm bằng máy (`dem_nguoc_xoa_test` 13, `user_model_cho_xoa_test` 5, `auth_repository_cho_xoa_test` 11, `auth_bloc_cho_xoa_test` 5, `the_cho_xoa_trang_chu_test` 6, `vung_nguy_hiem_card_test` 5, `delete_account_page_test` 4). `flutter analyze` **25 issue = 20 info + 5 warning + 0 error** — khớp mức nền, cùng năm tệp như trước, không issue nào ở tệp G33. Tệp test nay **199** `_test.dart` (**200** `.dart` kể cả `category_test_fakes.dart`) / **45.147** dòng (đếm bằng máy 2026-09-11) — trước G33: 192 / 193 / 44.041; trước lượt sửa sau soát cuối: 2073/2073 · 44.905 dòng.
  > **Kiểm trên `emulator-5554` (tài khoản 11, APK từ `866b870`):** CSDL trước `Status = Active`, `Countdown = null`, `Delete_at = null`. Trang Xoá tài khoản hiện banner và dòng thời gian mới (biểu tượng đồng hồ cát), không còn nút huỷ cuối trang, hộp thoại xác nhận không còn câu "đăng nhập lại". Gửi yêu cầu → hộp thoại "Yêu cầu đã được ghi nhận / Bạn vẫn dùng app bình thường trong 30 ngày…" → **Đã hiểu** → về Trang chủ, **không** bị đăng xuất; thẻ "Tài khoản đang chờ xoá — Còn 30 ngày…" hiện ra. CSDL sau: `PendingDelete`, `Countdown = 30`, `Delete_at = 2026-10-11T11:05:01Z`. "Để sau" ẩn thẻ; force-stop rồi mở lại app thì thẻ hiện lại (cờ chỉ ở bộ nhớ, đúng thiết kế). Cài đặt khi chờ xoá: hộp đếm "30 ngày còn lại", dòng "…xoá vĩnh viễn vào 11/10/2026." khớp `Delete_at`, nút "Huỷ yêu cầu xoá". Huỷ → Cài đặt về `Active`, không SnackBar; CSDL sau huỷ: `Active`, `Countdown = null`, `Delete_at = null` — tài khoản thử về nguyên trạng. Trang chủ sau huỷ: không thẻ, không khoảng trống. Pixel vàng (sọc tràn bố cục): **0** trên **15** ảnh chụp.
  > **Hai lỗi bắt được ở lượt soát, không phải ở bộ test ban đầu.** (1) `flutter_bloc` 8 xử lý sự kiện song song: handler `ThongTinTaiKhoanThayDoi` chờ `getCurrentUser()` xong mới phát, nên nếu `LogoutRequested` chạy xen giữa thì nó phát lại `AuthSuccess` cũ **sau khi đã đăng xuất** — sửa bằng kiểm lại `state is! AuthSuccess` **sau** `await` (`eee607e`, test hồi quy dùng `Completer` + `LogoutRequested`). (2) Trang Xoá tài khoản không đặt lại `_isLoading = false` khi `deleteAccount` thành công — trước G33 không lộ vì trang đăng xuất ngay, nay trang ở lại và mở hộp thoại modal nên `pumpAndSettle` treo ở test; sửa trong `866b870`. Thêm: 2/4 widget test thẻ Vùng nguy hiểm thiếu `tester.takeException()`, bắt được ở lượt soát, sửa ở `ff54c6b`.
  > **Lượt sửa sau soát cuối cả nhánh** (2026-09-11; người soát cuối xếp *With fixes* — 0 Critical, 3 Important — cộng ba Minor controller chọn sửa). (1) Trang Xoá tài khoản và `huyYeuCauXoa` lấy `AuthBloc` trước `await` và phát `ThongTinTaiKhoanThayDoi` ngay khi repository trả về, kể cả khi trang/thẻ đã rời cây giữa lúc gửi/huỷ — trước đó bấm quay lại lúc đang gửi là server và bộ nhớ đệm đã `PendingDelete` mà `AuthSuccess` vẫn `Active` (`5436544`). (2) Khoảng 24dp phía trên thẻ Trang chủ chuyển vào trong `TheChoXoaTrangChu`: bấm "Để sau" không còn để lại khoảng trống (`bf34de2`). (3) Test trang Xoá tài khoản dựng bằng `AppTheme.lightTheme` ở 411dp, cuộn tới nút trước khi bấm, `takeException()` ở mọi ca; kiểm đột biến (tạm bọc nút hộp thoại trong `Row`) đỏ với "BoxConstraints forces an infinite width", trang không phải sửa (`2df748c`). (4) `deleteAccount`/`cancelDelete` giữ người dùng trước request và chỉ ghi bộ nhớ đệm khi vẫn là đúng tài khoản ấy; huỷ hỏng mà phiên đã đổi thì ném lỗi, không hỏi lại server cho phiên mới (`46ad023`). (5) Thẻ Trang chủ khớp HTML màn Stitch `657d29a8` — viền `error` 20%, bóng nhẹ, đồng hồ màu `error` trong vòng tròn trắng mờ, chữ 13/14px (`0591887`); chữ "Để sau" dùng token Stitch `#454743` (tương phản 7,27:1 trên `#FFDAD6`) thay bí danh `AppColors.onSurfaceVariant` `#767872` (3,46:1, dưới ngưỡng WCAG AA 4,5:1) (`260abc6`). (6) Tài liệu: ca thẻ không có số ngày mô tả đúng — đăng nhập máy khác hay cài lại app thì **có** số; mục 6 phía backend mới viết tài liệu xin, backend chưa làm (`8a1af21`).
  > **Kiểm trên `emulator-5554` sau lượt sửa (tài khoản 11, APK từ `0591887`):** Trang chủ lúc `Active` không có thẻ, tiêu đề hero ở y=315 px. Gửi yêu cầu → hộp thoại "Yêu cầu đã được ghi nhận" **vẫn mở** thêm 3 giây dù `AuthSuccess` đã phát lại → "Đã hiểu" → Trang chủ; CSDL `PendingDelete`, `Countdown = 30`, `Delete_at = 2026-10-11T13:50:18Z`. Thẻ khớp Stitch bằng mắt (viền đỏ nhạt, bóng, đồng hồ trong vòng tròn trắng, "30 ngày" đậm, "Huỷ xoá" nền đen canh phải); bấm "Để sau" → hero về đúng y=315, không còn khoảng trống. Hai nút hộp thoại xác nhận xếp dọc rộng hết hộp, không tràn. Cài đặt khi chờ xoá: "30 ngày còn lại", "…xoá vĩnh viễn vào 11/10/2026." khớp `Delete_at`. Huỷ → Cài đặt về `Active`, không SnackBar lỗi; CSDL `Active`, `Countdown = null`, `Delete_at = null` — tài khoản thử về nguyên trạng; Trang chủ không thẻ, hero y=315. Pixel vàng: **0** trên **13** ảnh chụp. Không dựng được trên máy: rời trang giữa lúc yêu cầu còn treo, và đổi tài khoản giữa lúc treo — request xong quá nhanh; hai đường ấy chỉ có test canh. Màu "Để sau" `#454743` (`260abc6`) đổi sau lượt máy ảo này, chưa nhìn lại trên máy.

- **Sửa hai lỗi làm mới token — spec §3.8** (2026-09-11, **schema không đổi**). Ba việc trên `AuthInterceptor`, năm commit: (1) kiểu `KetQuaLamMoi` phân loại kết quả `/auth/refresh` thành `LamMoiThanhCong`/`LamMoiPhienChet`/`LamMoiTamThoi` — chỉ 400/401 do server **trả lời** mới là phiên chết (`952058c`); (2) §3.8 điểm 1 — làm mới hỏng tạm thời (mất mạng, hết giờ, 5xx) giữ hai token và trả lỗi của chính lượt làm mới cho nơi gọi thay vì 401 gốc, sửa kèm **lỗi thứ ba** tìm được khi đọc mã: thử lại request gốc hỏng sau khi làm mới **đã thành công** trước đây vẫn xoá cả hai token, nay giữ (`4903c97`); (3) §3.8 điểm 2 — nhiều 401 cùng lúc chờ chung một future (`_lamMoiChung`/`_lamMoiDangChay`) nên `/auth/refresh` chỉ gọi đúng một lần, cộng chốt "token cũ" (401 mang `Authorization` khác token đang có trong kho thì chỉ thử lại, không làm mới lần nữa) (`1edeb49`). Hai vòng sửa sau soát: `3e84d49` thêm ca test còn thiếu cho nhánh `/auth/refresh` trả 200 nhưng không có `accessToken` (một trong bảy nhánh Global Constraints nêu tên, lọt qua ở bản đầu); `7cbd849` bọc toàn thân `_lamMoi()` và lượt đọc kho của chốt "token cũ" bằng `try/catch` thay vì để lỗi thoát ra ngoài — **chốt phòng thủ, không phải một lỗi đã có** (xem quyết định cuối dưới). ⚠️ Hai khối `catch` ấy **không** làm cùng một việc: chỉ `_lamMoi()` trả `LamMoiTamThoi` (giữ token, không tín hiệu); khối của chốt "token cũ" chỉ gán `tokenHienCo = null` — coi như *không có token cũ để so* — rồi **đi tiếp** `_lamMoiChung()`, nên kết quả cuối tuỳ lượt làm mới và hoàn toàn có thể là `LamMoiThanhCong` (câu ở đây trước 2026-09-12 gộp hai khối làm một, sai).
  > **TDD:** Task 1 đỏ vì thiếu file `ket_qua_lam_moi.dart` (lỗi biên dịch). Task 2 đỏ hai vòng — trước hết biên dịch (thiếu tham số `dioLamMoi` để tiêm Dio giả), rồi hành vi: 5/8 ca mới đỏ đúng lý do (lỗi kết nối/hết giờ/503/thử lại hỏng nhận 401 thay vì lỗi thật, vì `onError` cũ chưa phân biệt) sau khi mới thêm tham số mà chưa sửa `onError`. Task 3 đỏ đúng ba ca mới ("hai request cùng nhận 401", "lượt chung trả 401", "401 tới sau khi lượt đã xong") vì `refreshCalls` đo được **2** thay vì **1** — hai `onError` song song mỗi cái tự gọi `/auth/refresh`. Vòng sửa sau soát Task 2 (ca "200 không có `accessToken`") pass **ngay** với mã cũ — chốt canh, không phải TDD-đỏ — nên còn chứng minh bắt được hồi quy bằng cách tạm sửa `_lamMoi()` về hành vi cũ rồi xem ca đỏ đúng lý do. Vòng sửa sau soát Task 3 (ca "kho token ném lỗi") cũng pass **ngay cả khi chưa sửa** — phát hiện quan trọng: `dio 5.11.0` tự bắt lỗi thoát khỏi `onError` async và trả `DioException(type: unknown)` riêng cho từng request (`assureDioException`, `dio_mixin.dart`), nên "treo N request" không tái hiện được trên phiên bản này; vẫn triển khai đúng phán quyết vì mã sau khi sửa không còn phụ thuộc chi tiết cài đặt nội bộ ấy.
  > **Test và `analyze`:** `flutter test` toàn bộ **2105/2105 pass** (1 phút 7 giây, đo 2026-09-12 sau lượt sửa sau soát cuối cả nhánh — mức nền trước kế hoạch **2078** → **+27**). `flutter analyze` **25 issue = 20 info + 5 warning + 0 error** — khớp mức nền, cùng năm tệp như trước (`sync_engine.dart` 5, `connection/web.dart` 1, `category_tree.dart` 1, `change_password_page.dart` 2, `test/e2e_sqlite_to_backend_sync_test.dart` 16); không issue nào ở `core/api/`. Test mới: **27** = `ket_qua_lam_moi_test.dart` **13** + `auth_interceptor_test.dart` **+14** (3 cũ → **17**: 8 ca §3.8 điểm 1, 1 ca "200 không có `accessToken`", 1 ca "kho token hỏng lúc xoá", 3 ca §3.8 điểm 2, 1 ca "kho token ném lỗi"). `core/api/`: **2** tệp / **30** test. Tệp test nay **200** `_test.dart` (**201** `.dart` kể cả `category_test_fakes.dart`) / **45.599** dòng — trước kế hoạch: 199 / 200 / 45.147 (đếm bằng máy 2026-09-12). Mốc **2104/2104** · 2 phút 1 giây · 45.557 dòng · 26 test mới là của `7cbd849` (2026-09-11), **trước** lượt sửa sau soát cuối.
  > **Quyết định:** lỗi trả ra khi làm mới hỏng tạm thời là lỗi của chính lượt làm mới (dựng lại trên `RequestOptions` gốc), không phải 401 gốc — vì `verifySession` coi 401 là phiên chết; lỗi thứ ba — thử lại hỏng sau khi làm mới **đã thành công** — nay giữ token thay vì xoá cả hai; xoá token + phát `sessionExpiredStream` chỉ nằm trong `_lamMoi()`, một lần cho một lượt (không để N request chờ tự xoá và dội tín hiệu N lần); chốt "token cũ" đứng trước lượt gọi chung; `LamMoiPhienChet.loi` giữ nguyên `DioException` để §3.3 (Phần 1) đọc body 401; giữ `extends Interceptor` — không đổi sang `QueuedInterceptor` — vì lớp con trong `session_validation_test.dart` kế thừa `AuthInterceptor`, và `QueuedInterceptor` xếp hàng cả `onRequest`; bẫy mới ghi vào spec §9 (`_clearTokens` phải chạy trong lượt chung, không thì N request đan xen đọc/xoá phát tín hiệu N lần); và **`7cbd849` là chốt phòng thủ, không phải một lỗi đã có** — lo ngại lỗi thoát khỏi future dùng chung sẽ treo mọi request chờ không tái hiện được trên `dio 5.11.0` (xem TDD trên), nhưng vẫn giữ chỗ sửa để không phụ thuộc hành vi bọc ngầm ấy ở phiên bản Dio sau, và để lỗi mang thông điệp rõ. Chi tiết đầy đủ ở spec §3.8.
  > **Không kiểm trên máy ảo:** không đổi giao diện; không ép được token truy cập hết hạn; và CAN-LAM 17 mục A làm `/auth/refresh` trả 401 cho mọi tài khoản, nên nhánh làm mới không dựng được đầu-cuối trên backend đã gộp (✅ hết từ 2026-09-12 — gộp `cbbeeb4`; chiều cùng ngày đo bằng `curl`: 200 hợp lệ, 401 + `code` khi khoá — khối "Kiểm hai nhánh còn nợ của cưỡng chế đăng xuất" ở trên; **interceptor của app** ép 401 rồi tự làm mới cũng đã chạy thật chiều muộn với token 1 phút — khối "Kiểm hai nhánh còn nợ"; chỉ còn ca *mất mạng giữa 401 và làm mới* không dựng được). ⚠️ **Rủi ro còn lại, nói thành lời:** toàn bộ lời hứa §3.8 hiện **chỉ được canh bằng máy chủ giả** — chính hành vi "mất mạng thì giữ token" chưa một lần nào chạy trên máy thật. **Việc còn nợ:** khi backend đóng CAN-LAM 17 mục A thì kiểm một lượt trên máy ảo — đăng nhập, bật chế độ máy bay (hoặc hạ `JWT_USER_ACCESS_EXPIRES` trên backend dev để ép 401), xác nhận **không** bị đăng xuất và hai token còn nguyên trong kho.
  > **Lượt sửa sau soát cuối cả nhánh** (2026-09-12; người soát xếp *With fixes* — 0 Critical, 0 Important, 8 Minor; controller chọn làm **cả tám** trong một lượt, hai commit). Mã và test (`fe5a9fc`): (1) `catch (Object)` của `_lamMoi()` không còn hạ cấp một phiên **đã xác định** là chết — `_clearTokens()` phát tín hiệu trong `finally`, và `_lamMoi()` giữ phán quyết ở biến `phanQuyet` đặt trước lời gọi ấy; trước đó kho token hỏng đúng lúc xoá làm nơi gọi nhận `LamMoiTamThoi` và **không** có tín hiệu nào — đúng hình dạng G12 (ca mới đỏ trước, xanh sau). (2) Nhánh "200 không có `accessToken`" thôi gắn `response` của `/auth/refresh` vào lỗi trả cho request gốc: `SyncEngine` in `e.response?.data` bằng `debugPrint`, thứ **không** bị lược ở bản release, nên backend đổi tên khoá là body còn refreshToken ra thẳng logcat qua lỗi của một request khác. (3) Ba ca đồng thời thêm chốt canh (`bearerDaThay`) để không xanh vì lý do khác. (4) Chú thích giới hạn của `_retryRequest`. (5) `_loiTamThoiChoRequest` chép `stackTrace`. Tài liệu (commit ngay sau `fe5a9fc`): hai câu tả sai khối `catch` của chốt "token cũ" (spec + dòng trên), phạm vi gạch `LamMoiPhienChet.loi` và điểm vướng cho Phần 1, `FIX_BACKEND_3_REGRESSIONS.md` (`onError` gọi `_lamMoiChung()` → `_lamMoi()`), việc kiểm máy ảo còn nợ, và số đo mới.

### 🔄 Việc còn dang dở

Xem đầy đủ tại **`docs/CLIENT_APP_KNOWN_GAPS.md`**. Phiên 2026-09-03 đã đóng 9/10 mục còn mở; **G10 đóng ngày 2026-09-07**, và cùng ngày mở thêm **G23** (bản sao danh mục chỉ đầy đủ khi bộ mặc định *cục bộ* đầy đủ — tự khỏi ở lượt pull sau) và **G24** (màu danh mục không có cột trên server, chặn ở backend — ⚠️ 2026-09-11: thành lỗi phía client rồi đóng cùng ngày, xem dưới). **G15 đóng 2026-09-07** (dòng này từng còn liệt kê nó — soát lại 2026-09-09 từ chính `CLIENT_APP_KNOWN_GAPS.md`). Đếm lại từ chính `CLIENT_APP_KNOWN_GAPS.md` ngày 2026-09-10, cập nhật 2026-09-11 sau khi gộp `main` @ `cc65f4f` và áp `database/12` — dòng cũ ở đây chỉ liệt kê ba mục và đã bỏ sót bốn: mục **chưa đóng** nay là **G18** (⏸️ thu hẹp dần), **G23** (⏸️ chấp nhận được), **G26** (✅ cố ý — chờ màn duyệt giao dịch ngân hàng), **G27** (⏸️ hoãn có chủ ý — "ví được phép âm"), **G28** (⏸️ hết chặn phía server, chờ client mở lại — lưu trữ ví chỉ sống trên máy đã bấm, mở 2026-09-10; tệp `database/7` đã áp lên CSDL dev tối cùng ngày, cột nay `varchar(20)`; người dùng chốt mở lại **để sau**) và **G34** (⏸️ chưa làm, việc client — backend đã phát `sync.completed` ra socket sau mỗi `/sync/push`, nhưng client chưa nghe sự kiện ấy (`realtime_event.dart` chỉ khai ba sự kiện), và hôm nay nó cũng chưa tới được client vì bắt tay socket từ chối mọi tài khoản — CAN-LAM 17 A; mở 2026-09-11) — đếm lại bằng script 2026-09-11 sau khi đóng G33: **6** mục (loại ba mục *không phải lỗi*). **Đóng 2026-09-11**: **G24** (client đổi khoá màu danh mục sang `color`; kiểm trên máy ảo), **G35** (ba màn quản lý danh mục lấy tài khoản với dự phòng `?? 1` — mở và gỡ cùng ngày theo khuôn G4, kèm test quét `lib/`), **G30** (client gỡ chốt một ví Tiết kiệm sau khi `database/12` bỏ index; kiểm trên máy ảo), **G33** (trang Xoá tài khoản thôi hứa "đăng nhập lại là tự khôi phục", tài khoản chờ xoá dùng tiếp 30 ngày với thẻ nhắc đóng được ở Trang chủ và nút huỷ ở Cài đặt — chín commit `ca44dd8` → `866b870` (đếm bằng máy 2026-09-11), kiểm trên máy ảo với tài khoản 11 — khối "Sửa G33 — tài khoản chờ xoá dùng tiếp 30 ngày" trên), và theo mã backend sau gộp (chưa chạy đầu-cuối): **G29** (bộ lọc ghi chú mới chạy đúng 15/15 ca), **G31** (`22001`/`23502` thành `CONSTRAINT_VIOLATION`; bộ lọc bảy ô tên phía client vẫn giữ để bản ghi không kẹt vĩnh viễn) và **G32** (backend giữ `null`, tệp 12 dọn `<= 0` trên CSDL dev; client vẫn đọc `<= 0` là chưa sắp làm lớp phòng thủ). **G19**, **G22** và **G25** ghi *không phải lỗi*, giữ lại để người sau không "sửa" nhầm:

> ⚠️ **Đính chính 2026-09-17 — đoạn trên là ảnh chụp ngày 2026-09-11 và nay
> sai ở BA chỗ.** `G28` đóng 2026-09-14 (`wallet.status` đi qua đồng bộ hai
> chiều), `G34` đóng tối 2026-09-12 (client nghe `sync.completed`), và `G27`
> đóng 2026-09-17 (cờ `wallets.allow_negative`, schema v23 — khối "Ví được
> phép âm" đầu mục này).
>
> **Đếm lại bằng máy 2026-09-17 từ chính `CLIENT_APP_KNOWN_GAPS.md`: 44 mục
> G, 41 đã đóng, còn BA** — `G18` (⏸️ thu hẹp dần), `G23` (⏸️ chấp nhận được)
> và `G44` (⏸️ kỳ rỗng: màn Xem trước giấu mọi khối còn tệp vẫn in khối Ngân
> sách — mở cuối ngày, khi nghiệm thu mục 3.31). Cả ba đều là hoãn có chủ ý,
> không phải lỗi đang chờ sửa. ⚠️ Hai ảnh chụp cũ **cùng ngày** đừng dùng:
> **43 mục / còn HAI** là trước khi G44 mở, và **còn ba (G18, G23, G27)** là
> buổi sáng, trước khi G27 đóng — trùng con số "ba" nhưng **khác danh sách**.
>
> ⚠️ **Đoạn ngay trên là ảnh chụp ngày 2026-09-17.** Đếm lại bằng máy
> **2026-09-18**, sau khi G44, G45 **và** G46 đóng: **46 mục G, 44 đã đóng, còn
> HAI** — `G18` và `G23`, cả hai hoãn có chủ ý. Con số "còn HAI" nay **trùng**
> với ảnh chụp "43 mục / còn HAI" của hôm trước nhưng **tổng thì khác**, và
> trong cùng ngày 2026-09-18 nó đã qua **ba** mốc (44 sau G44, 45 sau G45, 46
> sau G46) — đúng cái bẫy mà chính đoạn này cảnh báo, nên đếm lại thay vì so
> con số lẻ.
>
> Giữ nguyên đoạn cũ thay vì viết lại: nó ghi lại *đường đã đi*, và mỗi lần
> sửa tại chỗ là mất dấu vết vì sao danh sách từng có hình dạng ấy.

- **G15 — Bản ghi vừa hết hạn vừa hỏng đồng bộ thì không sửa được.** ⏸️ **Hoãn có chủ ý** (2026-09-04): tab "Đã hết hạn" khoá sửa/xoá, nên một ngân sách vừa quá hạn vừa bị backend từ chối vĩnh viễn sẽ nằm lại mãi — hàng đợi đồng bộ vẫn thông vì `SyncEngine` chặn nó theo thời gian, nhưng người dùng không chữa được. Giữ nguyên vì tab đó là nền cho phần thống kê/báo cáo sẽ làm sau. Bán kính rủi ro hẹp: nguồn gây lỗi chính (form tạo ra `end ≤ start`) đã bịt cùng ngày.
- ~~**G10 — `CategoryGroupMemberships` không bao giờ được đồng bộ.**~~ ✅ **Đóng 2026-09-07, và không phải bằng cách xin backend thêm entity.** Bảng phụ ấy tồn tại chỉ vì danh mục mặc định là hàng toàn cục nên không ghi `Idgroup` riêng cho từng tài khoản được. Nay mỗi tài khoản có **bản sao riêng** của bộ mặc định, nên việc gán nhóm nằm gọn trong `Idgroup` của chính hàng họ sở hữu — cột đã có sẵn và đã đồng bộ.

> ⚠️ **`.gitignore` vẫn có `test/`** (dòng 78, đo 2026-09-10 — từng ghi 77)**.** Luật này đã cắn **lần thứ ba** (phiên 2026-09-04). Mọi file test tạo **mới** vẫn sẽ bị bỏ qua trong im lặng — nhớ `git add -f`. ✅ **HẾT HIỆU LỰC 2026-09-21** — luật `test/` đã bỏ khỏi `.gitignore` (quy tắc 6 `CLAUDE.md`); tệp test mới nay hiện bình thường, không cần `-f`.
>
> Hệ quả ít ai biết: **công cụ Grep tôn trọng `.gitignore` nên không nhìn thấy thư mục `test/`**. Muốn dò xem còn ai gọi một hàm sắp xoá thì phải dùng `grep` qua shell, nếu không sẽ thấy thiếu file và xoá nhầm. ✅ **HẾT HIỆU LỰC 2026-09-21** — luật `test/` đã bỏ, Grep nay nhìn thấy bộ test.

Vấn đề thuộc backend. Thư mục `docs/superpowers/backend/` được **chia ba** ngày
2026-09-07: **`CAN-LAM/`** giữ đúng phần **còn việc** — nay **3** tài liệu (đếm bằng máy 2026-09-11, sau khi gộp `main` @ `cc65f4f`, áp `database/12` và viết mục 19): mục **17** `FIX_BACKEND_3_REGRESSIONS.md` (ba hồi quy của `7675b35` — bắt tay socket và `/auth/refresh` từ chối mọi tài khoản, chốt trả hai lần chặn hoàn tác hoá đơn, tài liệu backend ghi sai ba mã lỗi), mục **18** `VERIFY_7675B35_REMAINING.md` (chín việc mã/CSDL còn dang dở của mười lăm tài liệu backend báo xong, cộng 45 chỗ sửa tài liệu backend) và mục **19** `AUTH_PROFILE_COUNTDOWN.md` (`GET /auth/profile` trả thêm `countdown`, gỡ `pendingDeleteCancelled` luôn `false` khỏi response đăng nhập). Trước khi gộp, thư mục có **mười sáu** mục — dòng này từng ghi "bốn", "sáu", "tám", "mười", "mười một", "mười lăm" rồi "mười sáu". README
trong đó là **cửa vào duy nhất** (mục 1: việc còn lại; mục 2: trạng thái mười lăm tài liệu vừa chuyển đi); **`DA-XONG/`** giữ 31 tài liệu **đã đóng** (đếm bằng máy 2026-09-11 sau khi gộp; trước đó 16 — chín trong mười lăm tài liệu mới chuyển còn phần dang dở, gom vào mục 18 chứ không chuyển ngược lại), mở khi
cần biết *vì sao* lược đồ có hình dạng hôm nay chứ không phải khi tìm việc; thư mục
cha chỉ còn mục lục và **ba** tệp bối cảnh (`2026-08-10-backend-sync-spec.md`,
`PROGRESS-BACKEND.md`, `TRANSACTION_NOTE_ENCODING.md`) — đếm lại bằng máy
2026-09-10. ⚠️ **`New_Database.md` đã rời thư mục ấy**: nhánh `main` chuyển nó
sang `docs/Rule_Project/` cùng ngày, nên mọi liên kết tương đối cũ đều hỏng.
Dòng này từng ghi "ba" rồi "bốn" rồi lại "ba" — đếm bằng máy mỗi lần chạm vào.

Bảng dưới giữ **cả** mục đã đóng lẫn mục còn việc, vì nó là nơi duy nhất đọc được
toàn cảnh một lượt. Muốn biết *phải làm gì tiếp* thì đọc `docs/superpowers/backend/CAN-LAM/README.md` —
mục 1 của nó là việc còn lại, mục 2 là trạng thái đo 2026-09-11 của từng tài liệu (bản
chia việc theo *client đã có tính năng này chưa* nay chỉ còn trong lịch sử git).

Bảng dưới **kiểm lại ngày 2026-09-07** sau khi gộp `origin/main` `193b6d5`
(đợt backend lớn: Socket.io, `/sync/push`, danh mục Template & Cloned, và một
đợt migration) và sau khi **áp dụng migration ấy vào PostgreSQL**. Mỗi ô ✅ ở
đây đều được đối chiếu bằng **mã nguồn hoặc truy vấn đọc trên CSDL thật**, không
phải chép từ bảng trạng thái của backend. **Thứ tự là thứ tự thi công đề nghị**,
không phải thứ tự chữ cái.

> ⚠️ **Migration của đợt ấy không chạy được ở bản gốc.**
> `)2_can_lam_all_migrations.sql` xoá **cứng** 5 danh mục mặc định ngoài bộ 13
> stable UUID; `fk_bill_category` là RESTRICT và có 6 hoá đơn trỏ tới, nên câu
> ấy ném 23503 và **cả tệp roll back**. Client đã đổi thành xoá mềm trên nhánh
> **`patch2`** (commit `ea3611a`), chạy thử trong giao dịch rồi `ROLLBACK` để
> kiểm, sau đó áp dụng thật. Bộ mặc định trên server nay còn **13 hàng sống +
> 5 hàng xoá mềm**; 7 giao dịch và 6 hoá đơn giữ nguyên danh mục.

| # | Tài liệu | Trạng thái |
|---|---|---|
| 1 | `CATEGORY_KEYWORD_SYNC.md` | ✅ **Xong 2026-09-07** — `appendCategoryKeyword()` nhận `idaccount`, ném 403 khi danh mục là `is_default` hoặc khác `create_by`; `classify.service.js:196` có truyền xuống. Chiều **lên** hoá ra không cần backend: `/sync/push` vốn đã nhận `keyword`, client nối xong cùng ngày và có test hợp đồng |
| 2 | `2026-09-04-backend-idempotent-delete.md` | ⚠️ **Ba trong bốn.** **(A)** ✅ xoá luỹ đẳng — trả `synced` + `'Already absent'`. **(B)** ✅ mã lỗi có cấu trúc (`code` + `constraint` + thông báo tiếng Việt). **(C)** ✅ `time_recurrence` giữ được `null` → ngân sách "Ngày cụ thể" thông. **(D)** ⛔ **CÒN** — `sync.repository.js:327` vẫn `?? 0` và schema vẫn `@default(0)`. ⚠️ Bản vá (B) làm hỏng phép phân loại lỗi phía client (regex `23505`/`23514` hết khớp vì `message` đổi) — client đã tự vá bằng `_permanentCodes`, backend không phải làm gì. ⚠️ 2026-09-11: (D) mã đã xong (nhánh tạo giữ `null`, `schema.prisma` bỏ `@default(0)`), CSDL dev vẫn `DEFAULT 0` — CAN-LAM 18 §2.2 |
| 3 | `2026-09-04-ocr-classify-review.md` | ⚠️ **Phần nguy hiểm đã xong.** **(1)** ✅ Socket.io: JWT ở handshake, `join_account` gỡ hẳn, `grep 'io.emit('` toàn backend → **0 kết quả**, cả bốn sự kiện vào room; `Admin-web/useSocket.js` gửi `auth: { token }`. **(6)** ✅ `uq_transaction_external` nay `UNIQUE ("Idaccount", "Provider", "Bank_tran_id")` — **điều kiện chặn client gửi `provider`/`bank_tran_id` đã gỡ**. Còn **(2)–(5)**: `classifyBatch` sai kiểu tham số, `.env` không có `GEMINI_API_KEY`, dedup Quy tắc 3, cửa hậu `_mock*` — không gấp, client chưa có màn quét hoá đơn nào. ⚠️ Backend đổi **Casso → SePay** trong cùng đợt. ⚠️ 2026-09-11: `classifyBatch` và dedup Quy tắc 3 đã xong; cửa hậu `_mock*` chỉ đóng ở `production`, `.env` dev vẫn thiếu `GEMINI_API_KEY` — CAN-LAM 18 §2.8 |
| 4 | `CATEGORY_NAME_UNIQUENESS.md` | ✅ **Xong 2026-09-07** — hai partial unique index `uq_category_owner_name` `(Create_by, tên chuẩn hoá NFC)` và `uq_category_default_name`, **cả hai có `WHERE "Delete_at" IS NULL`** và **không** có `Classify`. Trigger chéo đã DROP nên bản sao được trùng tên với khuôn. Đây là lần đầu client và PostgreSQL thi hành **cùng một** quy tắc trùng tên |
| 5 | `CATEGORY_STABLE_IDS.md` | ✅ **Xong 2026-09-07** — `seed.js` đóng băng 13 UUID cố định, hết `crypto.randomUUID()` cho danh mục. Kèm API mới `GET /api/sync/default-categories`. ⚠️ Bộ mặc định thu từ 18 về 13: `Chi khác`, `Thu khác`, `Làm thêm`, `Trả nợ`, `Thu nợ` đã bị **xoá mềm** — tài khoản mới không còn được nhân bản chúng |
| ~~6~~ | `CATEGORY_GROUP_MEMBERSHIP_SYNC.md` | ✅ **Đóng 2026-09-07** — không cần backend làm gì |
| 7 | `CATEGORY_CLASSIFY_ALIGNMENT.md` | ✅ **Xong 2026-09-07** — `validClassify` (`sync.validation.js:110`) nay đúng `['Thu', 'Chi', 'Vay/no']` |
| 8 | `2026-09-05-backend-transaction-goal-id.md` | ✅ **Xong 2026-09-07** — cột `transaction.Idgoal` đã có trong CSDL, kèm `fk_transaction_goal` (ON DELETE SET NULL) và `idx_transaction_goal`; `mapEntityFields` nhận cả `goalId` lẫn `goal_id`. Client có thể bỏ nhánh so **tên** khi tới lượt |
| 10 | `2026-09-05-backend-goal-priority.md` | ✅ **Cột đã có 2026-09-07** — `goal.Priority` (`Int?`) trong CSDL và trong `mapEntityFields`. Client **chưa làm** ưu tiên mục tiêu; nay không còn gì chặn, chỉ là chưa tới lượt. Lối "xin cột trước khi viết mã" đã chứng minh rẻ hơn hai lần "làm trước xin sau". ✅ Client làm xong ưu tiên mục tiêu 2026-09-08 (schema v19); backend giữ `null` từ 2026-09-11 (G32 đóng) |
| 9 | `2026-09-05-backend-goal-auto-deposit.md` | ✅ **Xong 2026-09-07** — cả **ba** cột `auto_deposit_amount` / `auto_deposit_wallet_id` / `auto_deposit_last_run` lên **cùng một lúc** đúng như cảnh báo, và `mapEntityFields` đã ánh xạ |
| 11 | `2026-09-06-bill-chuoi-ky-va-an-han.md` | ⛔ **Chưa có cột nào.** Đo 2026-09-07: bảng `bill` có 18 cột, **không** có `Previous_bill_id` lẫn `Auto_pay`; `transaction` **không** có `Idbill`. **(A+B) Mở khoá:** hai cột nullable — hoàn tác thanh toán hiện chỉ chạy trên đúng máy đã trả; cột B còn mở **lịch sử theo hoá đơn**. **(C) Mở đường:** `bill.Period_end` để tách kỳ tính tiền khỏi hạn trả. **(D) Mở khoá:** `bill.Auto_pay` + **chốt chặn trả hai lần** ở `/sync/push` — hai máy cùng bật, cùng offline là hai khoản chi. **(E) Mở đường:** nhận `Pay_status = 'Skipped'` (VarChar(7) vừa khít, không cần migration). ⚠️ Bảng `bill` **đã có** cột `Color` trong khi `category` thì không — lý lẽ sẵn cho mục màu danh mục. ⚠️ 2026-09-11: server nay đủ cột (cả `Period_end`, `Anchor_day`) và nhận `'Skipped'`, `category.Color` cũng đã có; nhưng chốt trả hai lần đặt sai chỗ (CAN-LAM 17 B), và phía client các cột hoá đơn vẫn cục bộ ✅ **C (ân hạn) client làm 2026-09-12 tối** — schema v21, đồng bộ `period_end`; khối "Ân hạn hoá đơn" mục 14 |
| — | `SESSION_VALIDITY_FINDINGS.md` | ✅ Xong |

### 💰 Ngân sách (2026-09-03)

Trước phiên này, `budget` là feature **duy nhất bị đứt đoạn ở giữa**: bảng Drift, DAO và cả hai chiều đồng bộ đã hoàn chỉnh, nhưng UI là dữ liệu giả cứng — `budgetDao` không có một lời gọi nào từ mã sản xuất ngoài `SyncEngine`, và nút "Lưu" ở trang cấu hình là `onPressed: () {}`.

Nay đã có đủ tầng như `goal`/`bill`: `data/models` → `datasources` → `repositories` → `presentation/bloc` → hai trang.

Ba điểm cần biết khi đụng vào vùng này:

- **Số "đã chi" được tính lại ở client từ bảng `transactions`, không đọc cột `Spent`.** Cột đó tồn tại ở cả hai phía nhưng **không bên nào cập nhật**: backend không có tác vụ nền, còn giao dịch thì người dùng ghi được khi offline. `BudgetRepositoryImpl` ghi kết quả xuống cột bằng `cacheSpent()` để lần đẩy sau gửi đúng số — hàm đó cố ý **không** đụng `syncStatus` lẫn `updatedAt`, nếu không mỗi lần mở trang lại sinh một thao tác đẩy và LWW cho client thắng oan.
- **Ba phần trong bản dựng hình bị bỏ vì không có chỗ lưu:** "Tên ngân sách" (backend không có cột tên), "Danh mục áp dụng" nhiều danh mục (`Idcategory` chỉ giữ được một), và "Quy tắc phân bổ 50/30/20" (không có bảng nào lưu, và nó nói về chia *thu nhập* chứ không phải hạn mức). Giữ lại chúng dưới dạng giao diện không lưu được gì sẽ tái lập đúng vấn đề cũ: người dùng bấm Lưu và tưởng đã lưu.
- **Lược đồ `budgets` đã khớp backend (v11, 2026-09-03).** Thêm `threshold_warning_percent` (backend có từ DB v2, client thì chưa — ngưỡng cảnh báo theo phần trăm vì thế không bao giờ sang được máy khác) và bỏ ba cột backend không có: `remaining`, `percent_spent` (chỉ là `amount - spent` và `spent / amount`, nay tính ở `BudgetEntity`) và `period` (đã bị `time_recurrence` thay thế từ DB v2).
  - Migration dùng `TableMigration` chứ không phải `ALTER TABLE ... DROP COLUMN`: cú pháp đó chỉ có từ SQLite 3.35, mà phiên bản đi kèm khác nhau giữa Android, iOS và web.
  - Ngưỡng phần trăm lưu **0–100** để khớp `Decimal(15,2)` của backend; quy về tỉ lệ đúng một chỗ ở `BudgetEntity.warningRatio`. Thứ tự ưu tiên khi cảnh báo: ngưỡng theo số tiền → ngưỡng theo phần trăm → mốc mặc định 90%.
  - Việc này làm lộ một lỗi **fixture** trong `category_dao_test.dart`: bảng `budgets` giả luôn ở hình dạng trước v5 kể cả khi test khai `user_version = 7`/`9` — một trạng thái không tồn tại trên máy thật, vì migration là cộng dồn. Nay `_createLegacyNonCategoryTables` nhận tham số `atVersion`.

### 🔴 Đồng bộ đang bị kéo chậm bởi 5 danh mục hỏng (đo trên app thật 2026-09-03)

Chạy app thật với một tài khoản đã có dữ liệu, trên một máy **chưa từng chạy
app**, cho thấy một hậu quả mà không tài liệu nào ghi trước đó:

1. Backend đã có 5 danh mục cá nhân của tài khoản; máy mới sinh lại đúng 5 danh
   mục đó với **UUID khác**.
2. Đẩy lên vi phạm quy tắc trùng tên → `/sync/push` trả `failed` **kèm message
   rỗng**.
3. `reason` rỗng nên `_classifyFailure` xếp vào `transient` → thử lại vĩnh viễn.
4. Mọi chu kỳ đồng bộ kết thúc ở trạng thái hỏng → giãn cách luỹ tiến
   30s → 1p → 5p → 15p → 60p.
5. **Mọi thay đổi khác** (ví, giao dịch, ngân sách) bị đẩy chậm theo. Đã đo: một
   thao tác xoá ngân sách hợp lệ không lên tới backend cho tới lần mở app sau.

**Nguyên nhân bước 1 nằm ở client — ✅ đã sửa 2026-09-03.**
`PersonalDefaultCategories` **có** kiểm trùng theo tên chuẩn hoá, nhưng chạy
**trước** `SyncEngine.start()`, nên trên máy mới thì CSDL cục bộ còn rỗng và
phép kiểm không thấy gì. Đây **không** phải hệ quả của `CATEGORY_STABLE_IDS.md`
như bản ghi đầu tiên (`25915ec`) quy nhầm.

Nay tách làm hai giai đoạn: `convertLegacyRows()` chạy trước đồng bộ và chỉ đụng
máy còn hàng seed `cat_*`; `ensureMissing()` chạy **sau** khi pull xong, và chỉ
khi `SyncEngine.hasCompletedPull` — pull hỏng thì hoãn tới lần mở app sau chứ
không tạo mù. Chi tiết ở **G14** trong `docs/CLIENT_APP_KNOWN_GAPS.md`.

Máy đã lỡ tạo bản trùng thì `CategoryDao.mergeDuplicatePersonalCategories()`
dọn nốt sau mỗi lần pull: gom theo tên chuẩn hoá, giữ bản `synced`, repoint mọi
tham chiếu rồi **xoá vật lý** bản `pending` — ngoại lệ có chủ ý của quy tắc 5, vì
hàng đó chưa từng tồn tại trên server. Chi tiết ở cuối G14.

Phần backend (mã lỗi ổn định, vai trò lớp phòng thủ thứ hai) ở khung đỏ đầu
`CATEGORY_NAME_UNIQUENESS.md`. Phần độ trễ giảm bớt ở **G13**.

### 🚀 Bắt đầu từ đâu ở phiên sau

Viết lại ngày **2026-09-07 (cuối phiên)**, sau khi gộp đợt backend lớn và đóng
G15, G17, G21. Bản trước của mục này ghi ngày 04/09 và **sai bốn trong sáu
điểm** — giữ nguyên là chỉ đường cho người sau đi vào việc đã xong.

> ⚠️ **2026-09-11 — câu in đậm ngay dưới không còn đúng.** Lượt rà soát CSDL mới
> (2026-09-10) tìm ra **G33** (✅ đóng 2026-09-11 — khối "Sửa G33 — tài khoản chờ
> xoá dùng tiếp 30 ngày" ở trên) và **hai lỗi làm mới token có sẵn** (spec cưỡng chế
> đăng xuất §3.8 — ✅ **đã sửa 2026-09-11**, khối "Sửa hai lỗi làm mới token — spec
> §3.8" ở trên). Thứ tự người dùng duyệt 2026-09-11, đã qua **sáu** bước đầu (gửi
> CAN-LAM 17/18, duyệt spec, push, nhãn loại ví ở bảng chọn ví, G33, **6** §3.8 hai
> lỗi làm mới token); và **7** Phần 1 cưỡng chế đăng xuất
> (spec mục 3 và §5.1, ✅ **xong 2026-09-12**); và **8** client gửi/đọc các cột hoá
> đơn server đã có (✅ **xong 2026-09-12** — khối "Ba cột hoá đơn đi qua đồng bộ" ở
> trên). ⚠️ Bước 8 vốn ghi **bốn** cột; người dùng chốt cùng ngày rằng
> `Period_end` **không phải trường đồng bộ mà là một tính năng** và tách nó ra —
> nó cần cột cục bộ mới (v21), ô nhập trên màn Stitch mới, và đổi phép tính kỳ kế
> tiếp (✅ bước **14**, xong tối cùng ngày). Vậy bước 8 làm **ba** cột: `Idbill`, `Previous_bill_id`, `Anchor_day`.
> và **9** "Bỏ qua kỳ" (`Pay_status = 'Skipped'`; ✅ **xong 2026-09-12** — khối
> "Bỏ qua kỳ hoá đơn" ở trên; màn Stitch đã dựng, app thị trường đã đối chiếu và
> ghi vào mục 2 của spec).
> **10** gộp `main` ✅ **xong 2026-09-12** (`cbbeeb4` — khối "Gộp `main` @ `cbbeeb4`…" ở trên;
> 17 A đã chạy thật, kênh thời gian thực nối được; CSDL dev áp `database/13` cùng lượt).
> **11** nghe `sync.completed` ✅ **xong 2026-09-12 tối** (G34 đóng — **im lặng**, không toast, vì máy
> vừa đẩy cũng nhận lại sự kiện của mình; kiểm máy ảo hai máy, máy kia kéo về cùng giây — khối "Nghe
> `sync.completed`" ở trên). Còn lại: **12** đồng bộ `Auto_pay` — ✅ **hết bị chặn từ tối muộn 2026-09-12** (gộp `main` @
> `7779999`: backend đặt chốt ở `upsertTransaction`, client đo thật 4 ca — khối "Gộp `main` @
> `7779999`…" ở trên); nay là việc **phía client**, chưa làm → **13** G28 ✅ **xong 2026-09-14**
> (khối "Lưu trữ ví qua đồng bộ" ở trên) → *(mới, tách khỏi bước 8)* **14** `Period_end` — ân hạn ✅ **xong 2026-09-12 tối**
> (schema v21; khối "Ân hạn hoá đơn" ở trên).
>
> **2026-09-13:** **15** gộp `main` @ `eb071bb` + soát tài liệu Edge SLM ✅ (CAN-LAM 21 — khối
> "Gộp `main` @ `eb071bb`…" ở trên) → **16** đóng **G36** ✅ (đo đầu-cuối ba ca `/auth/refresh`
> qua API admin — khối "Đóng G36…" đầu mục này). Danh sách còn tồn nay **bốn** việc, không phải
> năm: **bước 2** — chốt ngoại lệ `lamMoi` §3.6b (⚠️ lý lẽ cũ đã bị phép đo G36 lật, xem khối
> "Đóng G36…"); **bước 12** — đồng bộ `Auto_pay` (lớn nhất, hết bị chặn); ~~**bước 13** — G28
> `wallet.status`~~ ✅ **xong 2026-09-14**; và ba việc nhỏ — ✅ **hai trong ba xong 2026-09-13**: `git add -f` spec socket
> (9 chỗ dẫn chiếu mà chưa có trong repo) và cửa sổ `syncNow()` bị nuốt khi `_runSync` đang
> chạy (khối "Sửa lỗi: yêu cầu đồng bộ…" đầu mục này). Việc thứ ba — dòng "Kỳ" trên màn Stitch
> *Chi tiết hóa đơn* — làm ở **bốn** màn chứ không phải hai (đếm lại bằng cách đọc khối
> `THÔNG TIN` của từng màn); `edit_screens` ghi được nhưng **trễ hàng chục phút**, nên trạng
> thái từng màn xem ở khối 'Dòng "Kỳ" cho bốn màn Stitch…' đầu mục này.

**Không còn lỗi client nào sửa được mà không phải chờ ai** (đúng tới 2026-09-10,
xem ghi chú trên)**.** Việc tiếp theo là
một lựa chọn, không phải một hàng đợi.

**Thứ tự đã duyệt tối 2026-09-08 — NAY ĐÃ XONG HẾT** (mục cuối, Socket.io,
đóng ngày 2026-09-09). Danh sách giữ lại để người sau thấy đường đã đi, đừng
bàn lại từ đầu:
✅ bộ lọc tay/tự động của lịch sử mục tiêu →
✅ **2a** Phân tích số thật → ✅ **2b** biểu đồ theo thời gian (**thư viện đã
chọn: `fl_chart`, ghim `1.2.0`** — mục 3.11 `ANALYTICS_FEATURE.md`) →
✅ **2c** trang Xuất báo cáo → ✅ biểu đồ tiến độ mục tiêu theo thời gian (mục
**3.26** `GOAL_FEATURE.md`) → ✅ Tổng kết tuần (2026-09-09; bốn câu hỏi mở của
spec đã chốt với người dùng, bàn giao ở mục **5d** `NOTIFICATION_FEATURE.md`)
→ ✅ số liệu tổng hợp mục tiêu (mục **3.27** `GOAL_FEATURE.md`) →
✅ **nối Socket.io phía client** (2026-09-09; xem khối ngay dưới).

> ### ✅ Socket.io phía client — xong 2026-09-09
>
> `lib/core/realtime/` giữ **một** kết nối tới backend, xác thực JWT ngay ở bắt
> tay, tự nối lại theo giãn cách **2 → 5 → 15 → 30 → 60 giây**, và **nối lại
> ngay** khi có mạng trở lại. Vòng đời bám đúng `NotificationScanner`: bốn chỗ
> trong `AuthBloc`, hai vào hai ra.
>
> **Ba điều dễ vấp nhất**, đọc trước khi đụng vào:
>
> 1. **Payload là hộp đen — client không đọc trường nào.** Chỉ dùng *tên sự
>    kiện*: một tên đi qua EventBus của backend không bảo đảm một hình dạng
>    payload, và client không biết bản backend đang chạy dựng nó bằng khoá gì.
>    Có test cấm chữ số xuất hiện trong lời nhắn để canh chừng ai đó bắt đầu
>    đọc payload. ⚠️ Lý lẽ **ban đầu** của cam kết này là
>    `bank_transaction.incoming` được phát từ hai chỗ với hai hình dạng và
>    trường `type` mang hai nghĩa. Sự kiện ấy **không còn được client dịch** từ
>    2026-09-18 (nhóm bỏ liên kết ngân hàng), nhưng cam kết **giữ nguyên** — ví
>    dụ mất đi không làm lý lẽ mất đi.
>    ⚠️ **Một ngoại lệ, từ 2026-09-12:** `account.force_logout` **có** đọc
>    payload (`idaccount`, `reason`, `message`) — nó chỉ được phát từ **một**
>    hàm, `core/socket.js:175-191`, nên hình dạng là duy nhất. Chính vì thế nó
>    đi **luồng riêng** `RealtimeChannel.buocDangXuat`, tách hẳn `events`: cam
>    kết trên còn nguyên cho ba sự kiện kia. Xem khối "Phần 1 cưỡng chế đăng
>    xuất" ở trên.
> 2. **`io.io()` cache `Manager` theo `scheme://host:port` và dùng lại options
>    của lần dựng đầu** — nên phải `enableForceNew()`, nếu không token mới bị bỏ
>    qua **im lặng**. Cùng lý do ấy, cơ chế nối lại của thư viện bị **tắt**:
>    mỗi lần thử phải đọc lại token từ kho.
> 3. **`AppConstants.baseUrl` có hậu tố `/api`, socket thì không** — dùng
>    `socketBaseUrlFrom()`, đừng cắt chuỗi tại chỗ.
>
> **Phạm vi thật hẹp hơn tài liệu kế hoạch mô tả:** chỉ có kênh + đánh thức
> đồng bộ + toast. Không có màn "Giao dịch chờ duyệt" (G26
> `CLIENT_APP_KNOWN_GAPS.md` — ⚠️ mục ấy **đóng 2026-09-18** bằng quyết định bỏ
> hẳn liên kết ngân hàng, nên màn ấy không thiếu mà không còn trong sản phẩm),
> không badge đếm. Ba sự kiện backend đang phát
> đều thuộc tính năng client chưa có, nên **giá trị thật của kênh nằm ở việc
> backend bắc `sync.completed` ra socket** — mục 7 cũ của
> `docs/superpowers/backend/CAN-LAM/README.md`, nay `DA-XONG/SOCKET_SYNC_COMPLETED.md`.
> ⚠️ **2026-09-11:** backend **đã bắc** — `sync.service.js:223` phát sau mỗi
> `/sync/push` tới phòng `account_<id>` — nhưng giá trị ấy vẫn chưa tới: bắt tay
> socket từ chối mọi tài khoản (CAN-LAM 17 A — ✅ hết 2026-09-12 sau gộp `cbbeeb4`, kênh nối được), và client **chưa nghe** sự kiện
> này — `realtime_event.dart` chỉ khai ba sự kiện (**G34** — ✅ client nghe từ tối 2026-09-12, im lặng, kiểm máy ảo).
>
> Cùng đợt, dải báo kín ngang đổi thành **toast nổi ở đáy**
> (`shared/widgets/app_toast.dart`, thay `connection_banner.dart`), theo màn
> Stitch *"Thông báo nổi (toast) - FlowMoney"*. Thứ tự ưu tiên nay là **đồng bộ
> > realtime > kết nối**, và **một nguồn luôn được cập nhật chính nó** — vế
> cuối là thứ giữ cho "Đã kết nối lại" thay thế được "Không có kết nối".
>
> Thiết kế đầy đủ:
> `docs/superpowers/specs/2026-09-09-socket-io-realtime-channel-design.md`.

> ⚠️ Mục 5 của spec Tổng kết tuần có **ba** câu hỏi, không phải năm — đếm bằng
> máy 2026-09-09. Con số "5" từng đi qua ba tài liệu tóm tắt vì đếm theo trí
> nhớ. Câu thứ tư (chỗ đến của deeplink) là câu **mới**, phát hiện khi rà mã. **Round-up cố ý để ngoài** — chỗ
thứ ba app tự chuyển tiền trong khi chỗ thứ hai (tự động thanh toán hoá đơn) còn
thiếu chốt chống trả hai lần đúng chỗ — server đã có cột `bill.Auto_pay` nhưng cột
phía client vẫn cục bộ, và chốt ở `upsertBill` đặt sai chỗ (CAN-LAM 17 B; đo
2026-09-11; ✅ 2026-09-12 backend bỏ chốt ấy nhưng chưa đặt chốt ở `upsertTransaction` — server không chặn trả hai lần ở đâu cả; ✅ tối muộn cùng ngày `7779999` đặt chốt đúng chỗ, rào cản này hết, còn lại là client mở `Auto_pay`). Lý do từng bước: mục 10.5 `docs/GOAL_FEATURE.md` và mục 7
`docs/ANALYTICS_FEATURE.md`.

1. **Người dùng đã chọn mảng thông báo** (2026-09-07 tối), hoãn mảng Phân tích
   *"vì còn nhiều cái liên quan chưa triển khai"*. Thứ tự đã duyệt:
   **#7 lọc/phân trang ✅ → #2 nhắc ghi chép ✅ → #5 nút hành động ✅ →
   #6 badge ✅** (2026-09-08). Thứ tự #5 và #6 được **đảo** giữa chừng theo đề
   nghị của tôi và người dùng đồng ý.

   **Mảng thông báo nay chỉ còn hai mục, cả hai đều bị chặn bởi việc khác:**
   - **#1 Tổng kết tuần** — chờ một **màn dữ liệu thật phạm vi đúng một
     tuần** để thông báo trỏ tới. Từ 2026-09-08 tầng tổng hợp **đã có**
     (`thong_ke_thang.dart` nhận biên `[from, to)` bất kỳ, tuần hay tháng đều
     là một lời gọi), nên chỗ chặn thu hẹp còn *màn hình tuần* — trang Phân
     tích hiện theo **tháng**. Spec đã viết xong:
     `docs/superpowers/specs/2026-09-07-weekly-summary-notification-design.md`.
   - **#8 Thông báo trên web** — ưu tiên thấp có chủ ý; cần Service Worker và
     luồng xin quyền riêng của trình duyệt, mà web chỉ dùng để trình bày.

   Ngoài ra hai việc **chờ backend**: cảnh báo giao dịch ngân hàng/OCR và
   thông báo bảo mật. ⚠️ **Lý do đã đổi, đừng chép câu cũ:** kênh Socket.io
   nay **đã xác thực** (backend sửa 2026-09-07) và client **đã nối**
   (2026-09-09) — ba sự kiện ấy tới nơi và hiện thành toast (⚠️ 2026-09-11: theo mã
   backend sau gộp `main`, bắt tay socket từ chối mọi tài khoản nên hôm nay không
   sự kiện nào tới — CAN-LAM 17 A; ✅ hết 2026-09-12 sau gộp `cbbeeb4`, kênh nối lại được). Chỗ còn thiếu là
   tính năng phía client để *làm gì đó* với chúng (G26), chứ không phải kênh
   truyền. ⚠️ **Cập nhật 2026-09-18:** vế "cảnh báo giao dịch ngân hàng" **bỏ
   hẳn** cùng tính năng liên kết ngân hàng — client thôi dịch
   `bank_transaction.incoming`, và G26 đóng bằng quyết định sản phẩm. Chỉ còn
   vế OCR.

   ⚠️ Danh sách đầy đủ kèm ghi chú kỹ thuật nằm ở
   `docs/superpowers/plans/2026-09-06-thong-bao-viec-con-lai.md` — thư mục ấy
   **bị `.gitignore` chặn**, nên file chỉ có trên máy đã dựng nó, và công cụ
   Grep lẫn `git status` đều không thấy: mở bằng `cat` hoặc Read. (Bản trước
   của mục này trỏ tới "mục 9b `docs/NOTIFICATION_FEATURE.md`" — **mục ấy
   không tồn tại**; con trỏ chết đã hai phiên.)

   Mảng **Phân tích** — **lát 2a và 2b xong 2026-09-08**: `AnalyticsPage` nay
   đọc số thật qua `AnalyticsCubit` → `AnalyticsRepository` (Drift + mượn
   `BudgetRepository` cho "% ngân sách"), và mang khối **"Xu hướng 6 tháng"**
   vẽ bằng `fl_chart`. Trước đó nó là giao diện tĩnh, **0** tham chiếu
   Bloc/Repository/Dao, và hiện *"T6 2026"* cứng khi đang là tháng 9.
   **Lát 2c‑1 xong 2026-09-09**: `ExportReportPage` không còn tĩnh — ví, danh
   mục và phạm vi thời gian lấy từ CSDL, và nút mở màn **Xem trước báo cáo**
   (`ReportPreviewPage`, dựng theo màn Stitch sinh cùng ngày). Ba khối bịa của
   bản Stitch cũ đã bỏ (lịch sử xuất, mật khẩu PDF, "Đích đến"). **Lát 2c‑1b**
   cùng ngày mở tờ báo cáo từ bốn khối lên **mười**, lấy chuẩn từ Money Lover /
   MISA / Copilot / PocketSmith: dòng tiền (số dư đầu và cuối kỳ), so với kỳ
   trước, biểu đồ thu chi, số liệu nhanh, thu theo danh mục, ngân sách kỳ này,
   phân bổ theo ví, top 5 khoản chi. **Lát 2c‑2 xong cùng ngày**: nút "Tải xuống"
   sinh tệp **PDF hoặc CSV** thật và **lưu thẳng vào thư mục Tải về** của máy
   qua `MediaStore` — **mảng Phân tích đến đây là xong**. Tầng tổng hợp mà
   "Tổng kết tuần" chờ nay đã có. Lý do và bẫy: `docs/ANALYTICS_FEATURE.md`.

   ⚠️ **`fl_chart` là thư viện vẽ duy nhất cho biểu đồ TRÊN MÀN HÌNH**, ghim
   cứng `1.2.0`. Trước 2026-09-08 `lib/` không có một `CustomPainter` nào;
   donut là `SweepGradient` và **vẫn giữ nguyên như thế**. Mọi biểu đồ trên
   màn hình về sau dùng chung `fl_chart` — đừng chọn lại lần thứ hai.
   Từ 2026-09-09 có **một chỗ vẽ thứ hai**: biểu đồ trong tệp PDF dùng
   `pw.Chart` của chính gói `pdf`, vì `fl_chart` vẽ ra widget chứ không ra
   trang giấy. Hai chỗ ấy **cố ý tách**, không phải quên gộp.
2. **Việc còn lại của backend: ba tài liệu** ở `docs/superpowers/backend/CAN-LAM/`
   (đếm bằng máy 2026-09-11, sau khi viết mục 19 — dòng này từng ghi "năm",
   "sáu" rồi "hai"). Mục **17** — ba hồi quy của `7675b35`:
   **A** bắt tay socket và `/auth/refresh` từ chối mọi tài khoản (kênh thời gian
   thực không nối được, người dùng bị đăng xuất khi token hết hạn), **B** chốt trả
   hai lần ở `upsertBill` chặn hoàn tác thanh toán hoá đơn đã đồng bộ, **C** tài
   liệu backend ghi sai ba mã lỗi. Mục **18** — chín việc mã/CSDL nhỏ còn lại của
   mười lăm tài liệu backend báo xong (giao dịch SePay vỡ `chk_transaction_type`
   theo mã, `bank_transaction.incoming` phát hai lần, khoá mã hoá viết cứng,
   `DEFAULT 0` của ngân sách trên CSDL, …) cộng 45 chỗ sửa tài liệu backend. Mục
   **19** — `GET /auth/profile` trả thêm `countdown` (máy đã giữ phiên từ trước khi máy khác gửi yêu cầu xoá, bộ nhớ đệm do bản client cũ ghi, và máy còn giữ số ngày của một lần chờ xoá trước
   mới biết đúng số ngày còn lại — đăng nhập máy khác hay cài lại app thì đã có số, vì response đăng nhập mang `countdown`) và gỡ `pendingDeleteCancelled` luôn `false` khỏi
   response đăng nhập.
   Việc **phía client** phát sinh từ lượt đối chiếu, chờ người dùng quyết:
   mở đồng bộ các cột hoá
   đơn đang cục bộ, nghe `sync.completed` (G34 — ✅ 2026-09-12 tối), và tính năng "bỏ qua kỳ này" (✅ 2026-09-12).
   ⚠️ Con số đúng lấy theo **mục 1 của README trong thư mục ấy** — đó là cửa vào
   duy nhất, và nó luôn là bản đếm có thẩm quyền. Thư mục `DA-XONG/` bên cạnh giữ
   **31** tài liệu đã đóng (đếm bằng máy 2026-09-11).
3. **Bản vá migration ở nhánh `patch2` — đã bàn giao cho backend (2026-09-08).**
   `)2_can_lam_all_migrations.sql` trên `main` có một câu `DELETE FROM "category"`
   xoá cứng 5 danh mục mặc định; `fk_bill_category` là RESTRICT nên nó ném 23503
   và **cả tệp roll back**. Nhánh `patch2` (commit `ea3611a`) đổi thành xoá mềm.
   CSDL trên máy này đã ở trạng thái đúng — đo 2026-09-08: **13 hàng mặc định
   sống, 5 hàng đã xoá mềm** — nhưng **tệp trong repo vẫn là bản xoá cứng**, nên
   môi trường khác chạy nó vẫn hỏng y như vậy. Đo lại 2026-09-11 sau gộp `main`: vẫn vậy — CAN-LAM 18 §2.4.
   ✅ **Người dùng đã thông báo cho người phụ trách backend ngày 2026-09-08.**
   Việc sửa tệp thuộc về họ; nhánh `patch2` giữ nguyên tại chỗ làm bản tham
   chiếu. **Đừng nêu lại đây như việc treo của phía client** — nó đã lặp qua ba
   phiên bàn giao trước khi được chuyển đi đúng người.
4. **Kịch bản nâng cấp CSDL v7 → v17 chưa từng chạy thật** (chỉ có test). Người
   dùng đã quyết định không chạy. Ghi lại vì: nếu sau này có báo cáo **mất danh
   mục** hoặc **giao dịch không đồng bộ sau khi cập nhật app**, đây là chỗ nghi
   đầu tiên. Cách kiểm: dựng worktree ở `ea0941b`, chạy bản cũ để sinh CSDL v7,
   rồi mở bản mới **cùng origin**. Số bước migration nay nhiều hơn hẳn phiên
   trước nên rủi ro cũng nhỉnh hơn.

> ⚠️ **Ba điều bản cũ của mục này nói sai — đừng chép lại từ đâu đó:**
> - *"`_classifyFailure` không có nhánh nào cho vi phạm UNIQUE (23505)"* — sai từ
>   2026-09-04 (`_uniqueConstraintPattern`), và từ 2026-09-07 phép phân loại đi
>   theo **`code`** của backend (`_permanentCodes`) chứ không dò chuỗi nữa.
> - *"Tính năng 'Ngày cụ thể' chưa đồng bộ được"* — việc (C) đã xong, backend giữ
>   được `time_recurrence = null`.
> - *"G15 là hoãn có chủ ý, đừng tự ý sửa"* — G15 **đã đóng** 2026-09-07 sau khi
>   người dùng đổi quyết định.

Muốn xác minh thay đổi ngoài bộ test thì dùng skill **`chay-app`** (Chrome
headless + truy vấn PostgreSQL). ⚠️ Skill đó nằm trong `.claude/` nên **không
được push** — chỉ có trên máy đã dựng nó. Với thay đổi **giao diện** thì Chrome
1280px không đủ: phải chạy máy ảo Android ở 411dp, xem mục ⚠️ trong `CLAUDE.md`.

### 🎯 Mục tiêu tiết kiệm (2026-09-05) — **hoạt động đầy đủ trên client**

**Đọc `docs/GOAL_FEATURE.md` trước khi làm tiếp** — nhất là mục 4 (bảy cái bẫy,
4.6 đã đóng) và mục **10**, đối chiếu với app thị trường.
Tóm tắt:

- **Ví nhận bắt buộc lúc tạo, và KHOÁ sau khoản nạp đầu tiên.** Tiền đã tích
  nằm thật trong ví ấy; đổi ví mà không chuyển tiền theo là phân mảnh không lần
  lại được. Hệ quả chấp nhận được: ví đang giữ tiền mục tiêu thì không xoá được.
- **Một lần nạp = MỘT giao dịch `type='transfer'`** mang cả `walletId` (nguồn)
  lẫn `walletTransfer` (đích), thay cho cặp `chi`/`thu` rời trước đây vốn làm
  thống kê đếm khoản chuyển ví thành chi tiêu thật.
- **Có luồng rút tiền**, kiểm **hai trần**: không quá tiến độ, và không quá số
  dư THẬT của ví. Rút xuống dưới mục tiêu thì **gỡ** `is_completed`.
- **Tiến độ KHÔNG tự hoà giải với số dư ví.** Tiêu tiền từ ví tích luỹ bằng giao
  dịch thường không hạ tiến độ — app chỉ **cảnh báo** lệch, vì một ví có thể
  phục vụ nhiều mục tiêu và cũng chứa tiền không thuộc mục tiêu nào.
- **Chiều nạp/rút đọc từ tiền tố ghi chú**, không từ vị trí ví. So ví là diễn
  giải hàng cũ bằng cấu hình hiện tại — đổi ví một lần là lịch sử đọc sai hết.
- **Dự báo hoàn thành tính từ nhịp thật**, không từ chu kỳ đã cài lúc tạo.
  `cycleTakeMoney` nay được lưu, nhưng **không có bộ lập lịch nào** đọc nó.
- Cột **cục bộ** `transactions.goalId` (schema **v14**) nối giao dịch với mục
  tiêu bằng ID thay vì bằng tên. Không đi qua đồng bộ — xem mục 8 bảng trên.
- Tỉ lệ tiến độ có **đúng một** định nghĩa (`GoalEntity.progress`); widget nhận
  thẳng `GoalEntity` nên nơi gọi không tính lại được.
- **Trang sửa mục tiêu** (`/goals/:id/edit`) dùng CHUNG biểu mẫu với trang tạo —
  `GoalAddPage` nhận thêm `goalId` tuỳ chọn. Nó **không** đụng ví tích luỹ (ô
  chỉ đọc, trỏ về nút đổi ví ở trang chi tiết) lẫn tiến độ, và **tính lại** cờ
  hoàn thành. `null` mang hai nghĩa khác nhau ở `updateGoal`: `cycleTakeMoney`
  là **xoá**, còn `icon`/`colour` là **giữ nguyên** — mục 3.9 `GOAL_FEATURE.md`.
- **Lời nhắc kỳ trích nổ cả khi app đóng.** `BillReminderScheduler` đổi tên
  thành **`ReminderScheduler`** và nay đặt lịch cho cả hoá đơn lẫn kỳ trích.
  Gộp chung là **bắt buộc**: `resync()` huỷ mọi lịch chờ không nằm trong tập nó
  muốn, nên hai bộ đặt lịch riêng sẽ xoá sạch lịch của nhau ở mỗi lượt — im
  lặng. Lời nhắc chỉ báo tin; tiền vẫn chỉ chuyển khi mở app.
- **Biểu tượng và màu riêng từng mục tiêu** đã nối dữ liệu. Bảng tra cố ý không
  chứa `'flag'` (giá trị dự phòng), nên mục tiêu cũ mang `'flag'` được **chèn
  vào đầu** bảng chọn thay vì bị bỏ qua — mục 3.10.
- **Trích tiền tự động ĐÃ CHẠY THẬT** (schema **v15**, ba cột `auto_deposit_*`
  — ⚠️ dòng cũ ở đây ghi chúng là **cục bộ**, sai từ 2026-09-07: backend đã
  thêm cả ba và client đẩy/kéo đủ, **G21 đóng**). Trước đây khối "Tự động trích tiền định kỳ" thu ba thông
  tin và lưu đúng một, còn nút bấm thì hứa "Bật Lập Lịch Tự Động" — một lời hứa
  về chức năng không tồn tại. Bộ chạy nằm trong `NotificationScanner.scan()`,
  **không phải WorkManager**: kỳ bỏ lỡ được trích bù khi app mở lại, đổi lại
  việc chuyển tiền luôn ở tiến trình chính. Hai loại thông báo mới
  (`goalAutoDeposited`, `goalAutoDepositFailed`). Sáu quyết định về việc *dừng
  đúng lúc* ở mục 3.12 `GOAL_FEATURE.md` — đọc trước khi đụng vào.
- **Nội dung giả trên trang danh sách đã dọn**: huy hiệu PREMIUM, câu "tăng
  12%", nút "Xem báo cáo", "Xem tất cả", dấu ba chấm trên thẻ — mục 3.11.
- **Khoản trích BÙ mang mốc của kỳ** (G20 đã đóng). `depositToGoal` nhận
  `occurredAt`, chặn **hai đầu** — không ở tương lai, không trước `startDate`.
  Nơi gọi duy nhất là `GoalAutoDepositRunner`; `GoalCubit` cố ý không phơi tham
  số ra. Chỉ cột `date` lùi lại, `updatedAt` vẫn là "bây giờ" vì nó là sổ sách
  đồng bộ — mục 3.14 `GOAL_FEATURE.md`.
- **Tên mục tiêu là DUY NHẤT trong phạm vi một tài khoản**, cùng ba lựa chọn với
  danh mục: so bằng `normalizeCategoryName()`, hàng xoá mềm **không** giữ chỗ,
  và chỉ kiểm khi tên thật sự đổi. Lý do không phải thẩm mỹ: `watchByGoal` còn
  nhánh dự phòng tra lịch sử bằng `LIKE` trên tên, nên hai mục tiêu trùng tên
  cùng nhận vơ những hàng cũ không mang `goalId`. Thi hành ở **client**;
  `/sync/push` và PostgreSQL chưa kiểm gì — mục 3.15.
- **`depositToGoal` kiểm số tiền ở tầng repository**: `> 0` và `≤ số dư ví
  nguồn`, đối xứng với `withdrawFromGoal`. Trước đó cả hai chỉ có ở ô nhập, tức
  nằm NGOÀI khối nguyên tử. Kèm theo `GoalCubit.addGoal` nay trả `String?` —
  trang tạo trước đây nuốt lỗi rồi vẫn báo "thành công" và đóng trang — mục 3.16.
- **Lặp lại mục tiêu sau khi hoàn thành**: app **chỉ nhắc**
  (`NotificationKind.goalCycleReady`), người dùng bấm "Bắt đầu vòng mới".
  `batDauVongMoi` đặt tiến độ về 0, gỡ cờ, dời hạn bằng `hanVongMoi` và đặt lại
  `startDate` — **không đụng một đồng nào**. Lời nhắc là loại thông báo RIÊNG vì
  khoá `goalDone:<id>` cố ý không có mốc thời gian; gộp chung thì từ vòng thứ
  hai trở đi không bao giờ hiện. Hai cột `recurrence`/`time_recurrence` vốn đã
  đồng bộ hai chiều, chết chỉ vì `GoalEntity` không mang chúng — mục 3.17.
- **Hai tab "Đang theo đuổi" / "Đã hoàn thành"** ở danh sách, cùng lối với Ngân
  sách. Thêm `GoalEntity.daHoanThanh` làm **định nghĩa duy nhất** của "đã xong",
  luật thông báo đổi sang gọi nó. `chiaMucTieu` cũng vá luôn chỗ
  `goalDao.watchAll` **không có `orderBy` nào** — mục 3.18.
- **Cột mốc tiến độ 25/50/75%** (2026-09-08). `NotificationKind` thứ **mười
  lăm**. Trước nó app chỉ lên tiếng ở 100% và khi chậm tiến độ. Báo **mốc cao
  nhất** đã vượt, một tin; khoá chống trùng theo khuôn `goalCycle:` chứ không
  `goalDone:` vì mục tiêu **lặp lại** phải được báo lại mỗi vòng; và luật phải
  đứng **TRƯỚC** phép kiểm `isBehindSchedule` — mục 3.21.
- **Thứ tự ưu tiên kéo thả** (2026-09-08, schema **v19**, cột `priority`). Số
  cách nhau **100**, `NULL` xếp **cuối**, trùng số rơi về `targetDate`. Chỉ tab
  "Đang theo đuổi" dùng nó. Payload mục tiêu nay **22 trường** (đếm lại 2026-09-08). Lần kéo đầu
  đánh số lại cả danh sách (mọi hàng đang `null`), từ lần sau chỉ ghi **một**
  hàng. ⚠️ `ReorderableListView` trả `newIndex` **lệch một ô** khi kéo xuống —
  `viTriThaThucTe` là chỗ duy nhất sửa. Khoảng trống chấp nhận được: **G25** —
  mục 3.22.
- **Ô ghi chú** cho mục tiêu. `null` là giữ nguyên, **chuỗi rỗng mới là xoá** —
  khác `cycleTakeMoney` (null = xoá) và giống `icon`/`colour` ở nửa đầu. Cột
  `note` đã đồng bộ sẵn, chỉ thiếu chỗ nhập — mục 3.19.
- **`doiSangBool()` ở nhánh kéo về** — dùng ở **cả bảy** chỗ đọc cờ đúng/sai:
  `goals.status_complete` (chuỗi `"True"`), `goals.recurrence`,
  `wallets.is_default`, `categories.is_default`, `categories.is_group`,
  `budgets.recurrence`, `bills.recurrence`.

  Backend không nhất quán ngay trong CÙNG một bảng: `Status_complete` là
  `VarChar(20)` còn `Recurrence` là `Boolean` thật. So khớp cứng từng kiểu thì
  chỉ cần một bên đổi cách tuần tự hoá là cờ lặng lẽ về `false` — không
  exception, không log. Hoá đơn nặng nhất: cột chuỗi cũ `recurrence` được **suy
  ra** từ cờ ấy, nên đọc sai một chỗ hỏng luôn cột thứ hai.

  ⚠️ Chỉ nới ở chỗ **ĐỌC**. Payload đẩy vẫn gửi đúng một dạng — nới cả hai đầu
  là mất luôn khả năng phát hiện khi hai phía lệch nhau.

- **Nhãn "(tự động)" trên dòng lịch sử tích luỹ** (2026-09-08, **schema không
  đổi, backend không phải làm gì**). Khoản do bộ chạy nền trích và khoản người
  dùng tự bấm vốn **giống hệt nhau trên mọi cột** — sự giống nhau ấy có chủ ý,
  vì nhờ nó mà phép đọc chiều tiền dùng chung được một tiền tố. Cách phân biệt
  là một **hậu tố** ghi chú `' (tự động)'`, đọc lại bằng `laKhoanTuDong` đòi đủ
  **cặp** tiền tố + hậu tố. Khoản cũ không có hậu tố nên đọc là "tay" và
  **không đoán ngược** — nhãn tự lành từ kỳ trích kế tiếp. Lý lẽ và ba phương
  án đã loại ở mục **3.25 `docs/GOAL_FEATURE.md`**; 16 test mới. Cuối ngày
  thêm **bộ lọc nguồn "Tay / Tự động"** cho bảng lịch sử (`LocNguon`, dải chip
  thứ ba, chỉ hiện khi có khoản tự động; khoản rút thuộc "Tay") — mục 3.24,
  9 test mới.
  > Kết luận trước đó — *"muốn phân biệt thì phải thêm cột mới"* — đã được ghi
  > vào tài liệu mà **chưa mở mã đọc**, và nó sai: có tới hai đường không cần
  > cột nào. Chỉ lộ ra khi người dùng hỏi lại.

⚠️ Ba lỗi ở vùng này **chỉ máy ảo Android mới lộ ra**: `ProviderNotFoundError`
trên route không có `WalletCubit`, màn đỏ do `DropdownButton` có `value` ngoài
`items`, và dấu hiển thị sai của khoản rút. Bộ test xanh cả ba lần.

### 📊 Trang Phân tích (2026-09-08) — **lát 2a và 2b xong**

**Đọc `docs/ANALYTICS_FEATURE.md` trước khi làm tiếp.** Tóm tắt:

- Trước 2026-09-08 trang này hiện **số giả** ở một tab điều hướng chính, kể cả
  tháng ("T6 2026" khi đang là tháng 9). Nay bố cục giữ nguyên theo Stitch, mọi
  con số đi qua `domain/thong_ke_thang.dart` (thuần, test bằng danh sách) →
  `AnalyticsRepositoryImpl` (gộp ba stream theo khuôn `watchBudgets`) →
  `AnalyticsCubit` (tháng lấy từ `clock`, `idaccount` từ phiên, không đoán).
- **`'transfer'` không phải thu, không phải chi**; biên tháng `[from, to)` mượn
  ngân sách; "% ngân sách" mượn `watchBudgets(now: mốc)` và **phải lọc**
  `isExpired`; danh mục không có ngân sách thì nhãn đổi thành "% tổng chi".
- "Số dư còn lại" = thu − chi của tháng, âm hiện âm; tháng trước bằng 0 → "Không
  có dữ liệu", không "tăng ∞%"; donut top‑4 + "Khác"; tháng rỗng nói rỗng.
- **Lát 2b (2026-09-08):** khối **"Xu hướng 6 tháng"** — hai đường thu/chi vẽ
  bằng **`fl_chart` ghim `1.2.0`**, đặt giữa khối tổng và donut. Chuỗi do
  `chuoiTheoKy()` — tên cũ `chuoiTheoThang` tới 2026-09-15 — dựng ở tầng thuần, **cũ nhất trước**, kỳ rỗng giữ chỗ
  với số 0. Donut **vẫn** là `SweepGradient`, không viết lại. Khối này **lệch
  bản Stitch có chủ ý** — không màn nào trong 35 màn có biểu đồ đường/cột.
- 4 tệp test, **61 test**; **sáu** bản sai có chủ ý (biên đóng, bỏ lọc hết hạn,
  bỏ huỷ đăng ký, `watchAll` thay truy vấn kể cả xoá mềm, đảo thứ tự chuỗi,
  nhãn trục không lấy từ dữ liệu) mỗi cái làm đúng một test đỏ. Test 411dp bắt
  được tên danh mục tràn **521px** ở bản Stitch chép sang.
- ⚠️ Tầng vẽ của biểu đồ **không test được** — tooltip từng tràn khỏi màn hình
  và chỉ ảnh chụp máy ảo mới thấy (bẫy 4.9 `ANALYTICS_FEATURE.md`).

### 🔔 Hệ thống thông báo (2026-09-04) — **cả bảy lát xong**

**Đọc `docs/NOTIFICATION_FEATURE.md` trước khi làm tiếp.** Tóm tắt:

- Bảng `AppNotifications` (schema **v13**) — **CỤC BỘ, không đồng bộ**: không
  có trong `SyncEntityType`, không chạm `sync_payload_contract_test.dart`.
  Tên có tiền tố `App` vì `Notification` đụng lớp trong `flutter/widgets` —
  cùng loại va chạm với `Category`.
- Chống trùng nằm ở **tầng SQLite**: `UNIQUE(idaccount, dedupeKey)` +
  `insertOrIgnore`. Vuốt xoá là **xoá mềm** (`dismissedAt`) vì hàng chính là
  bản ghi khoá trùng.
- Bộ luật là hàm thuần, **GỌI** `BudgetEntity.isNearLimit` và
  `budgetHealthOf()` chứ không cài lại mốc 70/90.
- `NotificationScanner` nghe `SyncEngine.statusStream` (người tiêu thụ đầu
  tiên của stream này), **không** dùng `Timer.periodic`, và **không** được gắn
  ở `home_page.dart` vì chỗ đó (tới 2026-09-12) gọi `start()` trong `build()`.
- **Đủ tám loại thông báo**: ngân sách (chạm ngưỡng / vượt hạn mức), hoá đơn
  (sắp đến hạn / quá hạn), mục tiêu (hoàn thành / trễ tiến độ), hệ thống
  (đồng bộ hỏng / ví âm).
- **Thông báo cấp hệ điều hành** chạy thật trên Android: kênh `flowmoney_alerts`,
  quyền xin **có ngữ cảnh** ở `/settings/notifications`, lịch nhắc hoá đơn đặt
  trước bằng `zonedSchedule`.
- **Trang cài đặt** `/settings/notifications`: công tắc tổng + bốn công tắc
  nhóm + giờ nhắc + số ngày nhắc, lưu trong `FlutterSecureStorage` theo từng
  `idaccount`.
- **Toast nổi ở đáy** (`AppToast`, trước là `ConnectionBanner`) bọc ngoài
  router qua `MaterialApp.builder`: mất mạng, có mạng lại, kết quả đồng bộ, và
  **sự kiện thời gian thực** (thêm 2026-09-09). Thứ tự ưu tiên: **đồng bộ >
  realtime > kết nối**, và **một nguồn luôn được cập nhật chính nó**.

⚠️ `NotificationScanner.stop()` gọi `cancelAll()`. Lịch nằm trong
AlarmManager/UNUserNotificationCenter chứ không trong SQLite, nên
`purgeDataForOtherAccounts` không cứu được — nhắc hoá đơn của người đăng nhập
trước sẽ nổ trên màn hình khoá của người sau.

⚠️ **`flutter test` xanh KHÔNG đủ cho vùng này.** Bốn lỗi dưới đây chỉ lộ ra
khi chạy trên máy ảo Android, và cả bốn đều để bộ test xanh:

| Lỗi | Vì sao test không thấy |
|---|---|
| Bấm thông báo ngân sách → **app chết màn đỏ** | `/budget` nằm trong `StatefulShellRoute` còn `/notifications` ở ngoài; `push` dựng shell thứ hai → trùng page key. Cần cây route thật mới nổ |
| Ba chỗ **tràn bố cục** (21px, 3,9px, 0,315px) | Bộ test chạy Chrome ở 1280px, rộng gấp ba lần chỗ bắt đầu tràn |
| Dải báo kết nối **đè lên tiêu đề và chuông** | Chỉ thấy khi có `Scaffold` thật bên dưới |
| Dải "đã đồng bộ" **bị ghi đè** | Cả hai stream đều đúng; chỉ **thứ tự thực tế** mới lộ (đồng bộ xong sau 0,4 giây, dải kết nối báo ở giây thứ 3) |

Chạy máy ảo: `flutter build apk --debug` → `adb install -r` →
`adb shell am start -n com.flowmoney.flowmoney/.MainActivity`. `adb` không nằm
trong PATH, đường dẫn đầy đủ ở
`%LOCALAPPDATA%/Android/Sdk/platform-tools/adb.exe`.

### 🧾 Hoá đơn (2026-09-04) — đã vá bảy lỗi chặn

Hoá đơn tạo từ app trước đây **không bao giờ lên tới backend** (`Idwallet` và
`Idcategory` NOT NULL nhưng form không ghi). Xem `docs/bill/BILL_DOCUMENTATION.md`
(thư mục bị `.gitignore` chặn, chỉ có trên máy). Điểm cần nhớ:

- Đường **sửa** hoá đơn dùng `BillDao.updateFields`, **không** đi qua `insert`
  (`insertOrReplace` thay cả hàng — từng biến hoá đơn đã trả thành chưa trả).
- Nguồn sự thật của chu kỳ là `isRecurrence` + `timeRecurrence`; cột chuỗi cũ
  `recurrence` chỉ được suy ra từ chúng.
- `nextBillDueDate` neo vào **ngày gốc** (`Bills.anchorDay`, v18) và kẹp khi
  tháng đích ngắn hơn. Quy tắc "đoán cuối tháng" đã BỎ ngày 2026-09-08 — xem
  mục "Ngày gốc" tài liệu bill.
- `BillDao.markOverdue` ghi có điều kiện `payStatus = 'Pending'`; bỏ điều kiện
  đó là tạo vòng lặp đẩy vô tận.

### ❌ Chưa làm / Tiếp theo
- Analytics: lát **2a và 2b xong 2026-09-08** (số thật, rồi biểu đồ xu hướng 6 tháng bằng `fl_chart`), **2c‑1, 2c‑1b và 2c‑2 xong 2026-09-09** (trang Xuất báo cáo đọc số thật; màn Xem trước mười khối theo chuẩn app thị trường; nút Tải xuống sinh tệp PDF/CSV thật và lưu vào thư mục Tải về; 10 tệp test, **170** test) — mảng Phân tích **đã xong**, `docs/ANALYTICS_FEATURE.md` mục 7
- AI chat integration hoàn chỉnh
- ~~Tích hợp ngân hàng phía client~~ — **BỎ ngày 2026-09-18** theo quyết định của nhóm. Phần client đã gỡ (G26 chuyển từ "hoãn" sang "bỏ"); backend vẫn giữ module `bank/` của mình
- Build production / deploy

---

## 15. Cách chạy dự án (Local Development)

```bash
# Terminal 1 — Backend
cd d:\test_kltn\ManagementFinance\src\Backend
npm run dev
# → http://localhost:3000

# Terminal 2 — Prisma Studio (optional, xem DB)
cd d:\test_kltn\ManagementFinance\src\Backend
npx prisma studio
# → http://localhost:5555

# Terminal 3 — Flutter Web
cd d:\test_kltn\ManagementFinance\src\Client-app
flutter run -d chrome --web-port 9090
# → http://localhost:9090
```

**Environment**: `.env` file tại `src/Backend/.env` chứa `DATABASE_URL` và `DIRECT_URL` trỏ tới PostgreSQL local (`PersonFinance` database, port 5432).
