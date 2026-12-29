# Tiến Độ Backend — Các Nội Dung Đã Triển Khai & Kế Hoạch Đồng Bộ Với Client-App

Tài liệu này tổng hợp toàn bộ các tính năng, API, mô hình dữ liệu và cơ chế xử lý Backend đã hoàn thiện từ lúc đổi mới CSDL cho tới hiện tại, đồng thời định rõ các nội dung Backend cần làm để khớp hoàn toàn với **Client-app (Mobile App)**.

---

## 1. Cơ Sở Dữ Liệu & Mô Hình Dữ Liệu Mới (Supabase PostgreSQL)

> **2026-11-23 — Gộp lược đồ:** `src/Backend/database/` chỉ còn `FlowMoney_Schema.sql` (lược đồ cài mới, 37 bảng, dựng từ lược đồ public thật của Supabase bằng `pg_dump --schema-only` chỉ đọc, kèm dữ liệu cấu hình `role`, `feature`, `account_type_permission`, `aiops_setting`) và `seed_permissions.sql` (dùng cho "Đặt lại mặc định" phân quyền). Lý do: chuỗi `New_Database.sql` + `5..56_*.sql` không dựng lại được CSDL thật (vỡ ở tệp 12 vì `bill."Pay_status"` là BOOLEAN trong tệp gốc nhưng VARCHAR(7) trên Supabase). Kiểm: CSDL trống chạy tệp bằng psql và bằng một lần gửi đều cho lược đồ trùng Supabase (0 dòng khác sau chuẩn hoá cách in PG17/18), dữ liệu cấu hình trùng; `db:verify-indexes` đạt. Đã xoá 53 tệp SQL cũ, 24 `scripts/apply_migration_N.js` theo số, `scripts/apply_pending_migrations.js`, `sync_to_supabase.js`; giữ `scripts/apply_migration_file.js` (áp một tệp migration bất kỳ có kiểm soát). Thay đổi sau: `N_*.sql` từ 57, áp xong thì `node scripts/gop-migration.js`. Các mô tả bên dưới là lịch sử.

Backend đã hoàn thành đồng bộ **13 bảng CSDL** theo đặc tả chuẩn [New_Database.md](../Rule_Project/New_Database.md):

* **`Transaction`**:
  * `Status` (`Varchar(10)`): Ràng buộc Check `Status IN ('Pending', 'Confirmed', 'Rejected', 'Fail') - Default 'Confirmed'`.
  * `Provider` (`Varchar(40)`): `Manual` (tạo thủ công), `BankSync` (từ ngân hàng Casso), `SMS`, `OCR` (hoá đơn/biên lai quét ảnh), `Bill`.
  * `DateTransaction` (`Timestamp`): Thời điểm giao dịch thực tế.
  * `Amount`: Số tiền giữ nguyên dấu $\pm$ (dương = tiền vào, âm = tiền ra).
  * `Deleted_at`: Xóa mềm riêng biệt của bảng giao dịch.
* **`Wallet`**:
  * `Name` (`nvarchar(100)`): Hỗ trợ độ dài tên ví lên đến 100 ký tự (phù hợp ví ngân hàng dài).
  * `Type` (`varchar(7)`): `Cash`, `Bank`, `Saving`, `Banking`.
  * `Id_bank_casso`: Khóa ngoại liên kết với bảng `Bank_account`.
* **`Category`**:
  * `Classify` (`nvarchar(7)`): `Thu`, `Chi`, `Vay/nợ` (hoặc `Vay/no`).
  * `Keyword` (`Text`): Chuỗi từ khóa phân tách bằng dấu `;` phục vụ AI và Keyword Matcher offline.
* **`Budget`**:
  * Bổ sung `Threshold_Warning_Amount`, `Threshold_Warning_Percent`, `Nexttime_recurrence`. Loại bỏ các cột tính toán tĩnh cũ.
* **`Bill`**:
  * Bổ sung `Start_date`, `Due_date`, `Pay_status` (`Pending`, `Payed`, `Overdue`), `Time_notification`.
* **`Goal`**:
  * Bổ sung `Start_date`, `Cycle_take_money`, `Time_cycle_take_money`, `Status_complete` (`'True'/'False'`), `Recurrence`, `Time_recurrence`.

---

## 2. Module Sync (Đồng Bộ Dữ Liệu 2 Chiều Offline-First)

* **`POST /api/sync/push` (Push Operations):**
  * Nhận mảng các thao tác đồng bộ từ Client-app (`create`, `update`, `delete`) cho 6 thực thể (`category`, `wallet`, `transaction`, `budget`, `bill`, `goal`).
  * Áp dụng thuật toán **Last-Write-Wins (LWW)** dựa trên `Update_at` / `update_at`.
  * Tự động nhận diện Soft Delete (`Deleted_at` cho `transaction`, `Delete_at` cho các bảng còn lại).
* **`GET /api/sync/pull?since=YYYY-MM-DDTHH:mm:ss.sssZ` (Pull Changes):**
  * Trả về toàn bộ bản ghi được tạo mới/cập nhật/xóa mềm kể từ mốc thời gian `since`.
* **`GET /api/sync/status`:**
  * Trả về tổng số lượng bản ghi của người dùng trên Cloud để Client kiểm tra tính toàn vẹn.

---

## 3. Module Bank & Casso/SePay Webhook ⏸️ [TẠM DỪNG HOÀN TOÀN — NGOÀI PHẠM VI SẮP TỚI DO CHÍNH SÁCH]

> ⚠️ **Thông báo (2026-09-21):** Vì lý do chính sách, **Module Bank được tạm dừng hoàn toàn**. Toàn bộ mã nguồn và chức năng đã phát triển bên dưới được lưu giữ nguyên trạng để tham chiếu, nhưng trong phạm vi xây dựng và hoàn thiện dự án sắp tới sẽ không còn triển khai hay kiểm thử Module Bank. Luồng tự động hóa chuyển trọng tâm sang OCR và SMS/Nhập tay.

* **`GET /api/bank/accounts`:**
  * Gọi Casso Open Banking API, tự động upsert vào bảng `bank_account` (`Connect_status = 'Active'`) và trả về danh sách tài khoản ngân hàng liên kết.
* **`POST /api/bank/webhook` (Tiếp nhận biến động số dư Realtime):**
  * Tiếp nhận webhook Non-blocking < 50ms, xác thực chữ ký HMAC `secure-token`.
  * Đẩy vào hàng đợi BullMQ `bank-webhook` xử lý ngầm:
    * Khử trùng lặp (Idempotency) dựa trên `Bank_tran_id` và `Provider = 'BankSync'`.
    * Tự động liên kết hoặc tạo Ví ảo ngân hàng (`Wallet` Type `'Banking'`, Name $\le 100$ ký tự).
    * **Tự động gọi AI Phân loại giao dịch** để dự đoán `idcategory`.
    * Ghi nhận `Transaction` với `Status = 'Pending'`, `Idcategory = predicted_category_id` (hoặc NULL nếu chưa xác định).
    * Đồng bộ cập nhật số dư cho cả `bank_account` và `wallet`.
    * Phát sự kiện nội bộ `bank_transaction.pending` lên EventBus.
* **`GET /api/bank/pending-transactions`:**
  * API dành riêng cho Client-app lấy danh sách toàn bộ giao dịch ngân hàng đang `Pending` (chờ người dùng duyệt).
* **`POST /api/bank/confirm-transaction`:**
  * Payload: `{ idtran, idcategory, note }`.
  * Duyệt giao dịch, gán danh mục `idcategory`, đổi `Status = 'Confirmed'`.
* **`POST /api/bank/reject-transaction`:**
  * Payload: `{ idtran }`.
  * Từ chối giao dịch ngân hàng, đổi `Status = 'Rejected'`.

---

## 4. Module Notification (Thông Báo Realtime Độc Lập)

* Tách biệt hoàn toàn khỏi Module Bank, lắng nghe sự kiện qua EventBus *(Lưu ý: Module Bank tạm dừng do chính sách, kênh sự kiện bank_transaction.pending hiện không phát sinh trong luồng hoạt động thông thường)*.
* Tích hợp **Socket.io Engine**:
  * Client kết nối socket và emit `join_account` kèm `idaccount` để gia nhập phòng riêng `account_${idaccount}`.
  * Backend tự động bắn sự kiện realtime **`bank_transaction.incoming`** và **`notification.new`** trực tiếp xuống điện thoại ngay khi Webhook ngân hàng về.

---

## 5. Module Auth (Xác Thực & Quản Lý Phiên)

* **`POST /api/auth/register/send-otp` & `verify-otp`:**
  * Gửi OTP 6 số qua email (purpose: `'Register'`), xác thực và tạo `Account` (`Type = 'Basic'`, `Status = 'Active'`) kèm `User` (`Country_code`).
* **`POST /api/auth/login`:**
  * Đăng nhập sinh cặp Token (Access Token JWT 15 phút, Refresh Token lưu DB có thời hạn `Expired` và `Status: false`).
* **`POST /api/auth/refresh`:**
  * Làm mới token an toàn, tích hợp **Token Reuse Detection** (thu hồi toàn bộ token nếu phát hiện dùng lại token cũ `Status = true`).
* **`POST /api/auth/logout`:**
  * Thu hồi toàn bộ Refresh Token của tài khoản (`Status = true`).
* **`GET /api/auth/me` & `GET /api/auth/profile`:**
  * Trả về thông tin chi tiết: `idaccount`, `username`, `fullname`, `email`, `phone`, `country_code`, `type`, `status`.

---

## 6. Module Admin (Quản Trị Hệ Thống & Thống Kê)

* **Thống Kê & Dashboard:**
  * `GET /api/admin/totaluser`, `GET /api/admin/totalcategories`, `GET /api/admin/getusertotime`: Thống kê tổng số và tỷ lệ tăng trưởng.
  * `GET /api/admin/login-stats` & `GET /api/admin/request-stats`: Thống kê tần suất đăng nhập và lưu lượng request dựa trên bảng `audit_log`.
* **Quản Lý Người Dùng:**
  * `GET /api/admin/getuser` & `GET /api/admin/getuser/:id`: Lấy danh sách & chi tiết người dùng kèm `type` (`Basic`/`Premium`), `status`, `country_code`.
  * `PATCH /api/admin/updatestatus/:id`: Khóa / mở khóa tài khoản người dùng.
* **Quản Lý Danh Mục Hệ Thống & Ràng Buộc Unique 2 Nhóm:**
  * `GET /api/admin/getcategory`, `POST /api/admin/addcategory`, `PUT /api/admin/updatecategory/:id`, `DELETE /api/admin/deletecategory/:id`: Quản lý danh mục mặc định (`is_default = true`), hỗ trợ `keyword`, `classify` (`Thu`, `Chi`, `Vay/no`) và xóa mềm an toàn.
  * **Ràng buộc Unique Nhóm 1 (`Idaccount & namecategory`)**: 1 tài khoản không được có $> 1$ danh mục trùng tên (áp dụng cho cả Thêm và Sửa).
  * **Ràng buộc Unique Nhóm 2 (`Is_default & namecategory`)**: Không được phép có 2 danh mục hệ thống trùng tên (áp dụng cho cả Thêm và Sửa).
  * **Chuẩn so khớp Case-Insensitive**: Tên danh mục được ép về chữ thường (`.trim().toLowerCase()`) để so khớp với dữ liệu CSDL.
  * **Bảo toàn dữ liệu gốc**: Khi lưu vào CSDL vẫn giữ trọn vẹn đúng định dạng chữ hoa/thường ban đầu người dùng nhập vào (ví dụ: "Ăn Uống").
  * **Cơ chế Sửa thông minh**: Tự động loại trừ chính danh mục đang sửa (`idcategory !== current_id`), cho phép giữ nguyên tên để đổi icon/keyword/classify.
  * **Chuẩn hóa phản hồi lỗi**: Trả về đúng mã **HTTP 400** kèm thông báo lỗi cụ thể khi vi phạm ràng buộc Unique.
* **PIN quản trị do máy chủ kiểm (2026-11-16):** `requirePin` trong `admin.controller.js` bắt buộc `pin` trong body của: `POST /system/maintenance` (lên lịch / bật khẩn cấp / tắt), `DELETE /system/maintenance/schedule[/:id]`, `PATCH /updatestatus/:id`, `DELETE /deleteuser/:id` và `/users/:id`, thêm / sửa / xóa / khôi phục danh mục, `PUT /permissions`, `POST /permissions/reset`. Thiếu / sai PIN → 400, sai 5 lần → 429; PIN không chuyển xuống service. Chỉ API `/admin/*`, Client-app không bị ảnh hưởng. Test: `tests/unit/admin.pin.guard.test.js` (39 ca). Bảng đầy đủ: `docs/Admin-web/01-authentication-and-authorization.md` mục 7. Thứ tự triển khai: Admin-web (Vercel) trước, Backend (Render) sau; Backend cũ bỏ qua trường `pin` thừa.
* **Giới hạn thời gian bảo trì (2026-11-16, `maintenance.manager.js`):** lịch chỉ đặt trong 14 ngày tới; một phiên kéo dài tối đa 7 ngày (lịch có giờ kết thúc quá 7 ngày bị chặn; phiên không có giờ kết thúc, kể cả khẩn cấp, tự kết thúc sau 7 ngày, kể cả sau khi khởi động lại). Nguyên nhân gốc: `setTimeout` của Node tràn ở ~24,8 ngày nên lịch 30 ngày từng bật bảo trì ngay. Test: `maintenance.schedule.rules.test.js`, `maintenance.max.duration.test.js`. Chi tiết: `docs/Admin-web/07-maintenance-and-resilience.md` mục quy tắc lập lịch.
* **Cài đặt riêng từng tài khoản quản trị (2026-11-16, migration 55):** bảng `admin_preference`, `GET`/`PUT /api/admin/me/settings` (idaccount từ token, 7 khoá có kiểm giá trị). Test: `admin.preference.test.js`, integration `admin.preference.db.integration.test.js`. Đã áp CSDL thử và Supabase (2026-11-16, `db:verify-indexes` đạt).
* **Ma trận phân quyền theo đúng app (2026-11-16):** Backend bỏ qua `downgrade_policy` và `limit_value` của `household_members` / `household_wallets` khi lưu (app và Backend viết cứng); giới hạn chatbot theo gói ghi đè bằng `AI_DAILY_PROMPTS_BASIC/PREMIUM`, `AI_CONTEXT_WINDOW_DAYS_BASIC/PREMIUM`. Bảng hiện trạng: `docs/Permissions/SERVICE_PERMISSIONS_REFINEMENT_PLAN.md` mục 0.
* **Khẩn cấp và phiên theo lịch (2026-11-16):** bật khẩn cấp khi đang chạy phiên theo lịch thì phiên đó chuyển `CANCELLED` và tạo bản ghi `EMERGENCY` riêng; lịch còn chờ chỉ bị hủy khi tới giờ bắt đầu mà khẩn cấp còn chạy (bỏ `_cancelConflictingSchedules` hủy trước theo khung 2 giờ và `updateOngoingToEmergency`). Test: `maintenance.emergency.overlap.test.js`.

---

## 7. Module AI — Chức Năng Phân Loại Giao Dịch (F012 — Hoàn Thành & Tối Ưu Hóa)

* **Chuẩn RAG 4 Giai Đoạn ([docs/AI/Standard_RAG.md](../AI/Standard_RAG.md)):**
  * Áp dụng Tiền xử lý Unicode NFC (`cleanVietnameseText`), loại bỏ mã hex/FT ngân hàng, hỗ trợ không dấu (`removeVietnameseTones`).
* **Kiến Trúc Mô Hình Lai 3 Tầng (3-Tier Hybrid):**
  * **Tầng 1 (Keyword Matcher):** So khớp trực tiếp `Category.Keyword` của user ($0 - 5ms$, $\text{Confidence} \ge 0.95$). Chạy đồng bộ cả trên Client SQLite.
    * Tích hợp `counterpart_name` (đối tác chuyển khoản từ Casso như Shopee, Grab, Highlands...) vào chuỗi tìm kiếm chữ thường.
    * Tách từ khóa chuẩn hóa theo dấu phẩy `,` (`rawKw.split(',')`).
  * **Tầng 2 (Local NLP / Similarity):** So khớp độ tương đồng từ vựng N-gram / Jaccard Similarity ($5 - 15ms$, $0$đ) và sinh Top-3 `suggested_categories`. Phân tách từ khóa dấu phẩy thành khoảng trắng để tokenizer chính xác.
  * **Tầng 3 (LLM Gemini Flash):** Kích hoạt khi $\text{Confidence} < 0.60$ với Strict Grounding và xếp hạng danh mục U-Shaped Context Ordering.
* **Chuẩn Hóa Chữ Thường Tại Nguồn Repository ([classify.repository.js](../../src/Backend/modules/ai/features/classify/classify.repository.js)):**
  * Tự động sinh `namecategory_lower` và `keyword_lower` ngay khi truy vấn CSDL lên.
  * Cơ chế tự học `appendCategoryKeyword` chuẩn hóa phân tách và nối lại bằng dấu phẩy `,` không có khoảng trắng (`existingKeywords.join(',')`).
* **Cơ Chế Tự Học Cá Nhân Hóa (Self-Learning Feedback Loop):**
  * Khi người dùng đổi danh mục $\rightarrow$ API `POST /api/ai/classify/feedback` tự động lưu từ khóa mới vào `Category.Keyword` trong DB.
* **Kiến Trúc Phân Loại 2 Cấp Độ (Type & Category):**
  * **Cấp 1 (Loại giao dịch):** Module `typeDetector` phân biệt chính xác giữa `Transaction` (Thu/Chi) và `Transfer` (Chuyển dời tiền nội bộ) dựa trên **3 cơ sở đối soát CSDL** (danh sách món `items`, đối soát tên/STK với profile & ví user, từ khóa nội dung chuyển khoản).
  * **Cấp 2 (Danh mục):** Khi là `Transfer` $\rightarrow$ **HOÀN TOÀN BỎ QUA PHÂN LOẠI DANH MỤC**, trả về `category_id: null` (`Idcategory = NULL` trong CSDL), bảo vệ toàn vẹn dòng tiền không bị trừ ảo vào chi phí và tiết kiệm 100% tài nguyên RAG/LLM. Khi là `Transaction` $\rightarrow$ phân loại danh mục qua bộ 3 Tầng.
* **Các API Endpoints Cung Cấp:**
  * `POST /api/ai/classify/transaction`: Phân loại giao dịch 2 cấp độ (Type & Category).
  * `POST /api/ai/classify/single`: Phân loại danh mục giao dịch đơn lẻ (SMS, Casso, Nhập tay).
  * `POST /api/ai/classify/batch`: Phân loại danh sách mặt hàng (Receipt OCR).
  * `POST /api/ai/classify/feedback`: Ghi nhận phản hồi tự học.

---

## 8. Module AI — Chức Năng Receipt & Bank Transfer OCR (F013 — Hoàn Thành)

* **Tầng Thị Giác Máy Tính (Vision & Extraction Layer):**
  * Sử dụng Google Gemini 2.0 Flash Multimodal REST API (`inlineData` Base64) với Structured JSON Output (tốc độ $1 - 2s$, không phụ thuộc C++ binary nặng nề).
  * Hỗ trợ 3 loại chứng từ: Hóa đơn mua sắm (`RECEIPT`), Biên lai ngân hàng (`BANK_TRANSFER`), Tin nhắn SMS Banking (`SMS_BANKING`).
* **Thuật Toán Tự Phục Hồi Dữ Liệu (Self-Healing Logic):**
  * Tự cộng dồn tổng tiền $\text{total\_amount} = \sum(\text{items.total\_price})$ khi ảnh bị thiếu/khuyết dòng tổng tiền.
  * Tự động fallback ngày giao dịch `new Date()` nếu thiếu.
  * Bắt lỗi HTTP **`422 Unprocessable Entity`** (`OCR_PARSE_FAILED`) khi ảnh mờ, lóa hoặc không chứa thông tin tài chính hợp lệ.
* **Bộ Khử Trùng Lặp Dữ Liệu CSDL (AI Deduplication Engine):**
  * Kiểm tra và đối soát trực tiếp trên bảng CSDL `transaction` của người dùng qua **3 cấp độ quy tắc nghiêm ngặt**:
    * **Quy tắc 1 (Strict Code Match - 100%):** So khớp chính xác `bank_tran_id` hoặc tiền tố `${code}_grp_` (nhận diện các giao dịch con được chia nhóm từ cùng một hóa đơn).
    * **Quy tắc 2 (Fuzzy Invoice Match):** Đối soát hóa đơn mua sắm theo bộ 3: Tên đơn vị bán (`merchant_name`), Tổng tiền (`amount`), và Khoảng thời gian trong ngày ($\pm 24h$).
    * **Quy tắc 3 (Transfer / SMS Matching):** Đối soát giao dịch chuyển tiền/SMS theo số tiền và tài khoản/tên người nhận (`counterpart_name` / `counterpart_account`).
  * **Cơ Chế Chặn Đứng Tức Thì (Early-Exit Interception):** Khi phát hiện trùng lặp, hệ thống lập tức ném lỗi HTTP **`409 Conflict`** (`TRANSACTION_ALREADY_EXISTS`), phát sự kiện realtime `ocr.duplicate` về Client-app và **tuyệt đối không gọi Classify AI**, giúp tiết kiệm 100% chi phí token và thời gian xử lý LLM.
* **Giải Pháp Chống Xung Đột Ràng Buộc Unique CSDL (`_grp_${idx+1}`):**
  * Bảng `transaction` trên Supabase PostgreSQL có ràng buộc `@@unique([provider, bank_tran_id])` để ngăn chặn trùng lặp giao dịch bên thứ ba.
  * Khi người dùng chọn lưu theo nhóm danh mục (`option_grouped`), nếu nhiều giao dịch con cùng mang một mã `bank_tran_id = invoice_no` sẽ gây lỗi vi phạm ràng buộc Unique.
  * **Giải pháp đã triển khai:** Module Classify tự động sinh mã phân nhóm riêng biệt cho từng giao dịch con: `bank_tran_id = ${baseBankTranId}_grp_${idx + 1}` kèm `provider = 'OCR'`, bảo đảm an toàn dữ liệu 100% khi ghi nhận vào CSDL.
* **Tích Hợp Module AI Classify 2 Cấp Độ:**
  * OCR đẩy dữ liệu sang `classifyService.classifyExtractedReceipt`.
  * Khi là `Transfer`: bỏ qua hoàn toàn danh mục (`category_id = null`, `Idcategory = NULL`).
  * Khi là `Transaction`: phân loại danh mục qua bộ 3 Tầng, sinh `option_single` và `option_grouped` gom nhóm theo danh mục nhưng bảo tồn trọn vẹn chi tiết từng món hàng.
* **Phân Định Trách Nhiệm Kiến Trúc (Separation of Concerns & Offline-First):**
  * Backend OCR giữ vai trò Stateless AI Service: Nhận ảnh $\rightarrow$ Self-healing $\rightarrow$ Khử trùng lặp $\rightarrow$ Phân loại 2 cấp $\rightarrow$ Đóng gói DTO $\rightarrow$ Bắn Realtime Notification và trả DTO về Client.
  * Backend OCR **không ghi CSDL giao dịch**, **không can thiệp số dư ví** hay quản lý trạng thái giao dịch tại bước này.
  * Việc xác nhận giao dịch, chọn phương thức lưu (đơn lẻ hay chia nhóm), sinh UUID v4, ghi nhận CSDL SQLite cục bộ (với `status = 'Confirmed'`), cập nhật biến động số dư ví là do **Client-app đảm nhiệm**. Sau đó dữ liệu được đồng bộ an toàn lên Backend qua Sync Engine (`POST /api/sync/push`).
* **Tích Hợp Hệ Thống Thông Báo Realtime (Notification Module):**
  * EventBus publish sự kiện `ocr.completed` và `ocr.duplicate`.
  * Notification Service nhận sự kiện và gọi Socket.io (`emitOcrCompleted`, `emitOcrDuplicate`) gửi thông báo tới phòng riêng `account_<idaccount>` của user trên Client-app.
* **API Endpoints:**
  * `POST /api/ai/ocr/parse`: Tiếp nhận ảnh Base64 và trả về DTO chuẩn hóa (hoặc HTTP 409 khi trùng, 422 khi ảnh mờ).

---

## 9. Các Hạng Mục Backend Cần Làm Tiếp Theo Để Khớp Client-App

Để hỗ trợ đầy đủ Client-app, danh mục tài liệu công việc được theo dõi tập trung tại [`docs/superpowers/backend/CAN-LAM/`](../superpowers/backend/CAN-LAM/) và [`docs/superpowers/backend/DA-XONG/`](../superpowers/backend/DA-XONG/). Ngoài ra là các tính năng AI bổ trợ theo lộ trình:

| STT | Tính Năng Backend Cần Làm | Mô Tả Kỹ Thuật & Mục Đích Phục Vụ Client | Trạng Thái |
|:---:|---|---|:---:|
| 1 | **AI Financial Advice & Insights (F014)** | Phân tích dòng tiền chi tiêu theo tuần/tháng $\rightarrow$ Đưa ra lời khuyên tài chính cá nhân hóa và cảnh báo lạm chi bằng LLM. | `Kế hoạch tiếp theo` |
| 2 | **AI Budget Forecasting (F015)** | Dự báo chi tiêu cho các danh mục trong chu kỳ tới dựa trên dữ liệu lịch sử và thói quen người dùng. | `Chờ triển khai` |
| 3 | **AI Chatbot Assistant (F016)** | Trợ lý tài chính tương tác hỏi đáp về số dư, báo cáo thu chi, tư vấn tiết kiệm thông qua Text & Voice. | `Chờ triển khai` |

---

## 10. Trạng Thái Kiểm Thử Backend (Local Test Suites Trên Máy Dev)

* Các bài kiểm thử tích hợp và nghiệm thu tính năng được chạy trực tiếp trên máy dev của backend thông qua thư mục nội bộ `Test/` (được `.gitignore`, không nằm trong git repo dự án):
  * `Test/test_ai_dedup_flow.js`: **PASS 10/10 (100%)** - Kiểm thử toàn diện Bộ Khử Trùng Lặp Dữ Liệu 3 cấp độ, kiểm tra tiền tố `_grp_` và Chặn đứng HTTP 409
  * `Test/test_ai_ocr_full_flow.js`: **PASS 18/18 (100%)** - Kiểm thử toàn diện OCR 3 loại chứng từ, Self-Healing, HTTP 422, và Realtime Notification
  * `Test/test_ai_classify_2level.js`: **PASS 23/23 (100%)** - Kiểm thử toàn diện kiến trúc 2 cấp độ và 3 cơ sở đối soát CSDL
  * `Test/test_category_template_rules.js`: **PASS 8/8 (100%)** - Kiểm thử toàn diện Mô hình Template & Cloned, gỡ bỏ trigger chéo, bảo vệ danh mục hệ thống
  * `Test/test_can_lam_fixes.js`: **PASS 10/10 (100%)** - Toàn bộ các bản vá theo 19 tài liệu CAN-LAM đợt 1 & 2
  * `Test/test_admin_category_privacy.js`: **PASS 5/5 (100%)** - Kiểm thử bảo vệ dữ liệu nhạy cảm danh mục người dùng và cách ly Admin-web
  * `Test/test_con_lai_fixes.js`: **PASS 5/5 (100%)** - Kiểm thử đợt hoàn thiện CAN-LAM 20 (chặn trả hai lần `BILL_ALREADY_PAID`, thứ tự dangXoaTrongLo, refresh token G36, `WALLET_NAME_DUPLICATE`)

---

## 11. Hoàn Thiện Nghiệp Vụ Danh Mục Mẫu & Admin-web (2026-09-07)

* **Chuyển đổi Mô hình Template & Cloned cho Danh mục:**
  * Toàn bộ danh mục mặc định hệ thống (`is_default = true`) đóng vai trò là bộ khung mẫu (Template) do Admin quản lý.
  * Khi người dùng đăng ký mới: Client-app gọi API `GET /api/sync/default-categories` để lấy template, tự sinh danh mục cá nhân (`is_default = false`, `create_by = idaccount`) lưu vào SQLite và đồng bộ lên Backend qua `POST /api/sync/push`.
  * Gỡ bỏ Trigger kiểm tra chéo `trg_category_name_cross_default`: Cho phép người dùng sở hữu danh mục trùng tên với danh mục mẫu hệ thống.
  * Tái xác nhận 2 Partial Unique Indexes chuẩn hóa NFC & case-insensitive:
    * `uq_category_owner_name`: `(Create_by, lower(...))` khi `Is_default = FALSE AND Delete_at IS NULL`.
    * `uq_category_default_name`: `(lower(...))` khi `Is_default = TRUE AND Delete_at IS NULL`.
* **Bảo vệ Danh mục Hệ thống:**
  * Cấm xóa: `admin.service.deleteCategory` trả về HTTP 400 Bad Request nếu `category.is_default === true`.
  * Cấm chuyển đổi: Không cho phép chuyển đổi danh mục người dùng thành danh mục hệ thống kể cả với quyền Admin (`admin.service.updateCategory` trả về HTTP 400).
* **Chuẩn Hóa Admin-web & FinanceAdmin:**
  * Đồng bộ nhận diện thương hiệu `FinanceAdmin`.
  * Bổ sung tiện ích `normalizeCategoryName` và `normalizeVietnameseUnaccent`.
  * Vô hiệu hóa nút xóa danh mục hệ thống trên giao diện Admin-web.
  * Quản lý kết nối Socket.io tập trung qua `useSocket.js`.

---

## 12. Cập Nhật Ngày 2026-09-07 — Nghiệp Vụ Quản Lý Người Dùng, Xóa Mềm & Ràng Buộc Đăng Ký

### 12.1. Chức năng Xóa Mềm Người Dùng (Soft Delete User)
* **API Endpoints:**
  * `DELETE /api/admin/deleteuser/:id`
  * `DELETE /api/admin/users/:id` (RESTful alias)
  * Yêu cầu xác thực Admin: `authenticate` + `authorize('admin')`.
  * Kiểm tra an toàn: Chặn không cho xóa tài khoản Quản trị viên (`idrole === 1`).
* **Quy trình Transaction 5 bước (`adminRepository.softDeleteUser`):**
  1. `account`: `status = 'Deleted'`, `delete_at = now()`, `update_at = now()`.
  2. `user`: `delete_at = now()`, `update_at = now()`.
  3. `wallet`: Toàn bộ ví của tài khoản chuyển sang `status = 'Inactive'`, `update_at = now()`.
  4. `bank_account`: Dữ liệu ngân hàng không bị xóa; ngắt kết nối `connect_status = 'Disconnected'`, `update_at = now()`.
  5. `refreshtoken`: Thu hồi toàn bộ refresh token (`status = true`), `update_at = now()`.
* **Cơ chế Cưỡng chế Đăng xuất (Force Logout 24/24):**
  * Xóa cache xác thực bộ nhớ: `invalidateAccountCache(idaccount)`.
  * Kênh Socket.io: Phát sự kiện `account.force_logout` tới phòng cá nhân `account_${idaccount}` và ngắt kết nối socket của client ngay lập tức.
  * Kênh HTTP Fallback (khi offline có internet lại):
    * `isAccountValid` kiểm tra trạng thái tài khoản và `delete_at`.
    * Middleware `authenticate` trả về HTTP 401 với mã lỗi `{ code: 'ACCOUNT_DELETED' }` để Client-app nhận diện và xử lý đăng xuất.
    * Socket handshake từ chối kèm mã `ACCOUNT_DELETED`.

### 12.2. Điều Chỉnh Ràng Buộc CSDL & Quy Tắc Đăng Ký Mới
* **Migration 7 (`database/7_Update_Account_User_Delete_Rules.sql`):**
  * `account_Email_key` & `user_Email_key`: Chuyển sang Partial Unique Index `WHERE ("Delete_at" IS NULL)` $\rightarrow$ Cho phép người dùng đăng ký tài khoản mới bằng email và số điện thoại trùng với tài khoản cũ đã bị xóa mềm.
  * `account_Username_key`: Chuyển từ UNIQUE đơn lẻ sang regular index `idx_account_username` $\rightarrow$ Cho phép nhiều tài khoản cùng Username nếu khác Password.
  * `wallet.Status`: Mở rộng từ `VARCHAR(7)` lên `VARCHAR(20)` để lưu trữ chuẩn xác giá trị `'Inactive'` (8 ký tự).
* **Kiểm Soát Cặp `(Username + Password)` tại Service:**
  * Thêm `authService.validateUsernamePasswordPair(username, password)` sử dụng `bcrypt.compare` đối chiếu với tất cả tài khoản có cùng username trong hệ thống.
  * Cấm trùng đồng thời cả `Username + Password`. Cho phép nếu trùng Username nhưng khác Password, hoặc trùng Password nhưng khác Username.
  * `authService.login`: Duyệt danh sách các tài khoản có cùng username, so khớp mật khẩu bằng `bcrypt.compare` để tìm đúng tài khoản người dùng, sau đó kiểm tra trạng thái xóa mềm / vô hiệu hóa.

### 12.3. Kiểm Thử Tự Động (TDD)
* Bộ test `Test/test_user_soft_delete_and_auth_rules.js`:
  * `TEST 1`: Xóa mềm account, user, ví inactive, bank disconnected, tokens revoked, cache invalid $\rightarrow$ **PASS**.
  * `TEST 2`: Tạo lại tài khoản mới với email & sđt trùng của tài khoản đã xóa mềm $\rightarrow$ **PASS**.
  * `TEST 3`: Ràng buộc cặp (Username + Password) cả 3 case: trùng cả 2 (chặn), trùng username khác pass (cho phép), khác username trùng pass (cho phép) $\rightarrow$ **PASS**.
  * `TEST 4`: Đăng nhập vào tài khoản đã xóa mềm bị từ chối với mã 403 $\rightarrow$ **PASS**.

### 12.4. Cơ Chế Vô Hiệu Hóa Tài Khoản (Reason_Inactive) & Quản Lý 4 Trạng Thái Người Dùng
* **Migration 8 (`database/8_Add_Reason_Inactive_To_Account.sql`):**
  * Thêm cột `Reason_Inactive TEXT DEFAULT NULL` vào bảng `account`.
  * Cập nhật `schema.prisma` và generate Prisma client.
* **Backend API & Auth/Sync:**
  * `PATCH /api/admin/updatestatus/:id`: Nhận `reason_inactive` bắt buộc khi vô hiệu hóa (HTTP 400 nếu rỗng). Lưu DB `status = 'Inactive'`, `reason_inactive = reason`. Khi mở khóa (`Active`), xóa lý do về `null`.
  * Phát socket `account.force_logout` với mã sự kiện `ACCOUNT_INACTIVE` kèm lý do cụ thể.
  * `adminRepository.getAllUsers()`: Bỏ điều kiện `delete_at: null`, trả về toàn bộ người dùng ở cả 4 trạng thái (`Active`, `Inactive`, `PendingDelete`, `Deleted`), kèm `reason_inactive` và `delete_at`.
  * `middleware/auth.js`: Phản hồi HTTP 401 với `{ code: 'ACCOUNT_INACTIVE', reason_inactive: '...' }` khi tài khoản bị vô hiệu hóa gửi request (áp dụng cho toàn bộ API và module Sync).
  * `authService.login`: Phản hồi HTTP 403 kèm nội dung lý do khi tài khoản bị vô hiệu hóa cố gắng đăng nhập.
* **Admin-web:**
  * Bỏ hoàn toàn banner thông báo xác nhận inline ở đầu trang.
  * Thêm Modal popup nổi yêu cầu nhập lý do vô hiệu hóa bắt buộc (disabled nút Vô hiệu hóa nếu chưa nhập).
  * Chuẩn hóa 4 trạng thái người dùng với màu sắc:
    * `Active` (Hoạt động): Xanh lá (`bg-[#dcfce7] text-[#166534]`).
    * `Inactive` (Vô hiệu hóa): Xám xanh (`bg-[#f1f5f9] text-[#475569] border-[#cbd5e1]`).
    * `PendingDelete` (Chờ xóa): Vàng (`bg-[#fef3c7] text-[#92400e] border-[#fde68a]`).
    * `Deleted` (Đã xóa): Đỏ (`bg-[#fee2e2] text-[#991b1b] border-[#fecaca]`).
  * Bộ lọc người dùng: Bổ sung đủ 5 tùy chọn (Tất cả, Hoạt động, Vô hiệu hóa, Chờ xóa, Đã xóa).
  * Nút hành động tương ứng: `active` (Vô hiệu hóa), `inactive` (Kích hoạt & Xóa), `pendingdelete` (Chỉ xem, không được thao tác), `deleted` (Chỉ xem chi tiết).

### 12.5. Cơ Chế Chờ Xóa Tài Khoản (PendingDelete), Countdown 30 Ngày & Scheduler 0h00 UTC+7
* **Migration 9 (`database/9_Add_Countdown_To_Account.sql`):**
  * Thêm cột `Countdown INT DEFAULT NULL` vào bảng `account`.
  * Cập nhật `schema.prisma` (`countdown Int? @map("Countdown")`) và generate Prisma client.
  * Cập nhật `New_Database.sql`.
* **Bộ Lập Lịch Tự Động (`core/scheduler.service.js`):**
  * Khởi động độc lập trong `index.js` khi server bootstrap.
  * Tính toán thời gian tới 00:00:00 múi giờ Việt Nam (UTC+7 / Asia/Ho_Chi_Minh) và tự động lên lịch chạy mỗi ngày.
  * Quét danh sách tài khoản `PendingDelete` có `countdown > 0`:
    * Giảm `countdown = countdown - 1`.
    * Khi `countdown` chạm `0`: Tự động thực thi quy trình Soft-Delete 5 bước (status = 'Deleted', ví Inactive, ngân hàng Disconnected, revoke tokens, emit force logout).
* **Nghiệp vụ Auth Service & Middleware:**
  * `authRepository.scheduleDeletion(idaccount)`: Thiết lập `status = 'PendingDelete'`, `countdown = 30`, `delete_at = now() + 30 days`.
  * `authRepository.cancelDeletion(idaccount)`: Phục hồi `status = 'Active'`, xóa `countdown = null`, xóa `delete_at = null`.
  * `middleware/auth.js`: Cho phép tài khoản `PendingDelete` còn hạn (`countdown > 0`) vượt qua xác thực (`valid = true`) để người dùng có thể tiếp tục sử dụng app và hủy yêu cầu xóa.
  * `authService.login`: Cho phép đăng nhập khi `PendingDelete` còn hạn, trả về `countdown` để Client-app hiển thị cảnh báo. Từ chối 403 khi hết hạn.
* **Bảo vệ trên Admin:**
  * `adminService.updateStatus` & `deleteUser`: Chặn và trả về lỗi HTTP 400 nếu quản trị viên cố ý can thiệp vào tài khoản `PendingDelete`.
  * `adminRepository.getAllUsers` & `getUserById`: Select và map trường `countdown` về cho Admin-web.
* **Admin-web:**
  * `UserListPage.jsx`: Hiển thị nhãn màu vàng `Chờ xóa (${countdown} ngày)`.
  * Cột Hành động: Ẩn toàn bộ nút thao tác đối với `pendingdelete`, hiển thị nhãn "Chỉ xem" tương tự trạng thái `deleted`.
  * `UserDetailModal.jsx`: Hiển thị rõ số ngày đếm ngược còn lại khi xem chi tiết.
* **Kiểm thử tự động (`scratch/test_pending_delete_and_countdown.js`):**
  * Đạt kết quả **100% PASS (6/6 test cases)**: User yêu cầu xóa set 30 ngày, auth middleware valid, admin bị chặn 400, scheduler giảm countdown, kích hoạt lại xóa countdown, countdown về 0 tự động soft-delete.

---

## 13. Bảo Mật CSDL, Quản Trị Thời Hạn Lưu Trữ (Data Retention) & Chốt Chặn Pháp Lý (2026-09-10)

Tuân thủ toàn diện **Nghị định 13/2023/NĐ-CP** (Bảo vệ dữ liệu cá nhân), **Nghị định 53/2022/NĐ-CP** (Luật An ninh mạng), **Luật Kế toán 2015** (Luật số 88/2015/QH13) và chuẩn **PCI-DSS v4.0**, Backend đã triển khai mô hình lai (Hybrid Architecture) kết hợp chốt chặn an ninh bất biến ở tầng CSDL và chu trình tự động ở tầng Backend:

### 13.1. Tầng CSDL (PostgreSQL Engine Security Triggers)
* **Migration SQL:** [`src/Backend/database/10_Data_Security_And_Retention_Triggers.sql`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/src/Backend/database/10_Data_Security_And_Retention_Triggers.sql)
* **Trigger 1: `trg_protect_auditlog` (Bảng `audit_log`)**:
  - Chặn tuyệt đối mọi thao tác `UPDATE` (Bảo đảm nguyên tắc bất biến **Append-only** cho nhật ký kiểm toán).
  - Chặn thao tác `DELETE` nếu bản ghi log chưa đủ 12 tháng (365 ngày) theo đúng Điều 26 Nghị định 53/2022/NĐ-CP.
* **Trigger 2: `trg_protect_transaction` (Bảng `transaction`)**:
  - Chặn thao tác `DELETE` vật lý đối với các giao dịch tài chính phát sinh trong vòng 5 năm theo Điều 41 Luật Kế toán 2015. Bắt buộc áp dụng cơ chế xóa mềm qua trường `Deleted_at`.

### 13.2. Tầng Backend (Scheduler & Retention Service)
* **File cập nhật:** [`src/Backend/core/scheduler.service.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/src/Backend/core/scheduler.service.js)
* **`runDailyOtpPurgeTask()`**: Tự động thanh lọc các mã `otp_code` cũ quá 24 giờ kể từ thời điểm tạo (`created_at < now - 24h`).
* **`runDailyRefreshTokenPurgeTask()`**: Tự động thanh lọc các `refreshtoken` đã hết hạn hoặc bị thu hồi quá 30 ngày (`update_at < now - 30d`).
* **Nâng cấp `processFullSoftDelete(idaccount)`**:
  - Khi tài khoản countdown về `0` (hết thời hạn ân hạn 30 ngày `PendingDelete`), hệ thống tự động:
    1. **Ẩn danh hóa thông tin cá nhân (PII Anonymization):** Họ tên $\rightarrow$ `"Người dùng đã xóa"`, SĐT $\rightarrow$ `null`, Địa chỉ $\rightarrow$ `null`.
    2. **Cắt đứt hoàn toàn danh tính Email:** Chuyển thành email ẩn danh không thể tái nhận dạng dạng `deleted_<idaccount>_<random_hex>@anonymized.local`.
    3. **Vô hiệu hóa mật khẩu:** Gán chuỗi hash vô hiệu hóa không thể đảo ngược (`$2a$10$DELETEDACCOUNTPROTECTIONHASHVOID...`).
    4. **Xóa ảnh chứng từ và ghi chú riêng tư:** `transaction.images = null`, `transaction.note = null` đối với các giao dịch của tài khoản bị xóa.
    5. **Bảo toàn số tiền, danh mục, ví và ngày giao dịch:** Giữ nguyên vẹn toàn bộ dữ liệu dòng tiền để duy trì tính toàn vẹn sổ cái kế toán 5 năm của hệ thống.
* **`runDailyMaintenanceRoutine()`**: Điều phối chạy tự động toàn bộ chu trình bảo trì và thanh lọc vào lúc **00:00:00 UTC+7** mỗi đêm.

### 13.3. Kiểm Thử Tự Động (TDD & Hồi Quy)
* [`Test/test_data_retention_and_security_rules.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/Test/test_data_retention_and_security_rules.js): **PASS 100% (6/6 tests)** (kiểm tra Trigger UPDATE audit_log, Trigger DELETE audit_log < 12 tháng, Trigger DELETE transaction < 5 năm, Purge OTP > 24h, Purge Token > 30 ngày, Ẩn danh hóa PII).
* [`Test/test_user_soft_delete_and_auth_rules.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/Test/test_user_soft_delete_and_auth_rules.js): **PASS 100% (4/4 tests)** (kiểm thử hồi quy xóa mềm tài khoản, đăng ký lại email/sđt trùng, cặp username-password, chặn login tài khoản xóa).
* [`Test/test_admin_new_schema.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/Test/test_admin_new_schema.js): **PASS 100%** toàn bộ suite module Admin-web.

### 13.4. Nguồn Sự Thật CSDL & Tài Liệu Bảo Mật
* Đã thiết lập tài liệu Nguồn sự thật CSDL tại [`docs/Rule_Project/New_Database.md`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/docs/Rule_Project/New_Database.md) (tích hợp chuẩn mã hóa, băm và thời hạn lưu trữ theo luật cho từng cột của 13 bảng).
* Đã bổ sung Khung pháp lý & Ma trận thời hạn lưu trữ vào [`docs/Rule_Project/Data_Security.md`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/docs/Rule_Project/Data_Security.md).

---

## 14. Chuẩn Yêu Cầu Lưu Trữ Dữ Liệu CSDL, Mã Hóa 2 Đầu & Che Mờ Dữ Liệu (2026-09-10)

Tuân thủ nghiêm ngặt **Nghị định 13/2023/NĐ-CP**, **PCI-DSS v4.0**, **Nghị định 53/2022/NĐ-CP** và **Luật Kế toán 2015**, Backend đã hoàn thành toàn bộ các hạng mục kỹ thuật nhằm bảo vệ dữ liệu người dùng và loại bỏ hoàn toàn nguy cơ vi phạm pháp luật:

### 14.1. Tầng CSDL & Triggers (Database Security Layer)
* **Migration SQL:** [`src/Backend/database/11_Data_Security_Encryption_And_Masking.sql`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/src/Backend/database/11_Data_Security_Encryption_And_Masking.sql)
  * Nâng cấp `User.Phone` lên `VARCHAR(256)` phục vụ lưu trữ chuỗi mã hóa ciphertext (kèm IV và Auth Tag).
  * Nâng cấp `bank_account.Account_number` lên `VARCHAR(256)` phục vụ lưu trữ chuỗi mã hóa ciphertext.
  * Thêm cột `bank_account.Account_number_hash` (`VARCHAR(64)` có Index B-Tree) lưu chuỗi Blind Index HMAC-SHA256 phục vụ tra soát nhanh $O(1)$ cho Webhook SePay/Casso mà không cần giải mã toàn bảng.
* **Trigger 1: `trg_check_phone_encrypted` (Bảng `User`)**:
  * Kiểm tra dữ liệu đầu vào; nếu phát hiện số điện thoại dạng chuỗi số rõ (plaintext 8-15 chữ số), trigger lập tức ném ngoại lệ SQL chặn đứng lệnh lưu.
* **Trigger 2: `trg_check_bank_account_encrypted` (Bảng `bank_account`)**:
  * Kiểm tra dữ liệu đầu vào; nếu phát hiện số tài khoản dạng chuỗi số rõ (plaintext 6-25 chữ số), trigger lập tức ném ngoại lệ SQL chặn đứng lệnh lưu.
* **Đồng bộ Prisma Schema:** Cập nhật [`src/Backend/prisma/schema.prisma`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/src/Backend/prisma/schema.prisma) và chạy `rtk npx prisma generate`.

### 14.2. Tầng Ứng Dụng (Application Encryption & Masking Utilities)
* **Crypto Utility ([`src/Backend/utils/crypto.util.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/src/Backend/utils/crypto.util.js)):**
  * Mã hóa chuẩn AES-256-GCM (Authenticated Encryption kèm IV ngẫu nhiên và Authentication Tag chống giả mạo).
  * `hashBlindIndex(accountNumber)`: Sinh HMAC-SHA256 một chiều với bí mật `BLIND_INDEX_SECRET`.
* **Masking Utility ([`src/Backend/utils/masking.util.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/src/Backend/utils/masking.util.js)):**
  * `maskEmail`: `ph***@gmail.com`
  * `maskPhone`: `098****321`
  * `maskAccountNumber`: `**** **** **** 1234`
  * `maskFullname`: `Nguyễn P. B.` (khi xuất báo cáo công cộng)
  * `maskAddress`: `*** Phường Bến Nghé, Quận 1, TP.HCM`
* **Content Filter Utility ([`src/Backend/utils/content-filter.util.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/src/Backend/utils/content-filter.util.js)):**
  * `validateReasonInactive`: Quét và chặn đứng lý do khóa tài khoản nếu chứa SĐT, Email, CCCD, Thẻ ngân hàng, hoặc từ ngữ thô tục/xúc phạm (ném lỗi `400 Bad Request`).
  * `filterSensitiveNote`: Tự động lược bỏ số thẻ tín dụng, mã CVV, mật khẩu trước khi mã hóa At-Rest cho trường `Note`.
* **Storage Utility ([`src/Backend/utils/storage.util.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/src/Backend/utils/storage.util.js)):**
  * `getPresignedReceiptUrl`: Tạo đường dẫn Pre-Signed URL có chữ ký HMAC kèm thời hạn ngắn (15 - 30 phút) cho ảnh chứng từ `transaction.images`.

### 14.3. Tích Hợp Vào Các Module Nghiệp Vụ
* **Module Admin ([`src/Backend/modules/admin/admin.service.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/src/Backend/modules/admin/admin.service.js)):**
  * Tích hợp `validateReasonInactive` khi Admin khóa tài khoản người dùng (`updateStatus`).
  * Masking Email, SĐT, Địa chỉ khi Admin lấy danh sách người dùng (`getUsers`) hoặc chi tiết (`getUserDetail`).
* **Module Auth ([`src/Backend/modules/auth/auth.service.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/src/Backend/modules/auth/auth.service.js) & [`auth.repository.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/src/Backend/modules/auth/auth.repository.js)):**
  * Tự động mã hóa `Phone` và `Address` khi đăng ký (`registerWithOtp`, `register`, `createAccountWithUser`) và cập nhật hồ sơ (`updateProfile`).
  * Tự động giải mã `Phone` và `Address` khi trả về profile người dùng.
  * Làm sạch `Reason` trong Audit Log, khử sạch PII, token, SĐT trước khi lưu.
* **Module Bank & Worker ([`src/Backend/modules/bank/bank.service.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/src/Backend/modules/bank/bank.service.js), [`bank.repository.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/src/Backend/modules/bank/bank.repository.js), [`bank.worker.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/src/Backend/workers/bank.worker.js)):**
  * Tự động mã hóa `Account_number` AES-256 + sinh `Account_number_hash` khi liên kết tài khoản ngân hàng.
  * Worker SePay/Casso tính `hashBlindIndex(account_number)` và truy vấn $O(1)$ qua cột `Account_number_hash`.
  * Masking số tài khoản khi trả về API và khi ghi log.
  * Lọc dữ liệu nhạy cảm và mã hóa At-Rest trường `Note`.
* **Module Sync ([`src/Backend/modules/sync/sync.repository.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/src/Backend/modules/sync/sync.repository.js)):**
  * Tự động lọc sạch thẻ/CVV/pwd và mã hóa At-Rest AES-256 cho `note` khi upsert `transaction`, `budget`, `bill`, `goal`.
  * Tự động giải mã `note` khi đọc dữ liệu đồng bộ về Client.
* **Core Logger ([`src/Backend/core/logger.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/src/Backend/core/logger.js)):**
  * Bổ sung Winston Custom Format tự động phát hiện và che giấu các trường nhạy cảm (`balance`, `password`, `token`, `otp`, `code_hash`, `cvv`, `refreshtoken`) trên mọi luồng console/file transport.

### 14.4. Kết Quả Kiểm Thử Toàn Diện (TDD Test Suites)
1. [`Test/test_data_security_encryption_and_masking.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/Test/test_data_security_encryption_and_masking.js): **PASS 100% (13/13 test cases)**
   - Mã hóa At-Rest và Masking Phone
   - Trigger CSDL chặn lưu SĐT dạng rõ
   - Mã hóa At-Rest và Masking Address
   - Masking Fullname khi xuất báo cáo công cộng
   - Mã hóa STK và sinh Blind Index
   - Trigger CSDL chặn lưu STK dạng rõ
   - Tìm kiếm $O(1)$ qua Blind Index
   - Chặn PII và từ ngữ xúc phạm trong lý do khóa tài khoản
   - Cập nhật thành công lý do hợp lệ và khôi phục Active an toàn
   - API Admin getUsers đã mask email và SĐT
   - Note được lọc sạch thẻ/CVV/pwd và mã hóa At-Rest AES-256 trong CSDL
   - Pre-signed URL thời hạn ngắn cho ảnh chứng từ giao dịch
   - Logger tự động che toàn bộ trường Balance, Password, Token nhạy cảm
2. [`Test/test_data_retention_and_security_rules.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/Test/test_data_retention_and_security_rules.js): **PASS 100% (6/6 tests)** (Bảo đảm không phát sinh lỗi hồi quy).
3. [`Test/test_user_soft_delete_and_auth_rules.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/Test/test_user_soft_delete_and_auth_rules.js): **PASS 100% (4/4 tests)** (Bảo đảm không phát sinh lỗi hồi quy).
4. [`Test/test_admin_new_schema.js`](file:///d:/Tai_Lieu_IUH/Tailieu_Nam5_HK1/DoAnTotNghiep/Personal_Finance_Management/Test/test_admin_new_schema.js): **PASS 100%**.

---

## 15. Rà Soát Toàn Bộ Source Code Backend: Bảng Ma Trận API Ghi Nhận + Lấy + Hiển Thị + Sửa Tuân Thủ Bảo Mật Dữ Liệu (2026-09-10)

Để trả lời và khẳng định rõ ràng: **Toàn bộ source code tại Backend (gồm tất cả các API Ghi nhận, Lấy, Hiển thị, Sửa dữ liệu CSDL) đã được sửa đổi và kiểm thử hoàn chỉnh**, tuân thủ 100% quy định bảo vệ dữ liệu cá nhân (Nghị định 13/2023/NĐ-CP), chuẩn bảo mật dữ liệu thẻ ngân hàng (PCI-DSS v4.0), Luật An ninh mạng (Nghị định 53/2022/NĐ-CP) và Luật Kế toán 2015.

Dưới đây là ma trận kiểm toán toàn bộ các API Backend theo 4 hành vi xử lý dữ liệu:

### 15.1. Ma Trận Chi Tiết Toàn Bộ API Backend Đã Tuân Thủ Bảo Mật

| Nhóm Nghiệp Vụ | Endpoint & HTTP Method | Loại Hành Vi Dữ Liệu | Cơ Chế Bảo Mật Đã Triển Khai Trong Source Code | Trạng Thái Tuân Thủ |
|---|---|---|---|:---:|
| **Auth** | `POST /api/auth/register/send-otp` | **Ghi nhận** | • Sinh OTP ngẫu nhiên 6 số, băm `SHA-256` lưu vào cột `otp_code.code_hash`.<br>• Không lưu OTP plaintext trong DB.<br>• TTL 5 phút, Scheduler tự purge sau 24h. | **ĐÃ TUÂN THỦ** |
| **Auth** | `POST /api/auth/register/verify-otp` | **Ghi nhận** | • So khớp mã hash OTP một chiều.<br>• Mật khẩu băm an toàn bằng `bcrypt` (10 rounds).<br>• `Phone` và `Address` tự động mã hóa At-Rest `AES-256-GCM` trước khi insert.<br>• Kích hoạt Trigger `trg_check_phone_encrypted` chặn SĐT plaintext. | **ĐÃ TUÂN THỦ** |
| **Auth** | `POST /api/auth/login` | **Lấy & Ghi nhận** | • Lấy danh sách account cùng username, so khớp `bcrypt.compare`.<br>• Sinh Refresh Token và băm `SHA-256` lưu `token_hash`.<br>• Ghi `audit_log` với `sanitizeAuditReason` loại bỏ PII/token/mật khẩu.<br>• Logger tự động che `password` và `token`. | **ĐÃ TUÂN THỦ** |
| **Auth** | `POST /api/auth/refresh` | **Sửa & Ghi nhận** | • Thu hồi token cũ (`Status = true`). Xoay vòng Refresh Token.<br>• Token Reuse Detection: Nếu phát hiện token đã thu hồi bị dùng lại $\rightarrow$ Thu hồi ngay lập tức toàn bộ token của tài khoản. | **ĐÃ TUÂN THỦ** |
| **Auth** | `POST /api/auth/logout` | **Sửa** | • Thu hồi toàn bộ Refresh Token của tài khoản (`Status = true`).<br>• Scheduler tự purge các token hết hạn quá 30 ngày. | **ĐÃ TUÂN THỦ** |
| **Auth** | `GET /api/auth/me` | **Lấy & Hiển thị** | • **User-scoped Isolation:** Chỉ lấy thông tin của chính tài khoản đăng nhập từ JWT `req.user.idaccount`.<br>• Trả về profile chính chủ đã giải mã Phone/Address.<br>• Email được che mờ (`maskEmail`) khi cần hiển thị giao diện công cộng. | **ĐÃ TUÂN THỦ** |
| **Auth** | `GET /api/auth/profile` | **Lấy & Hiển thị** | • Tự động giải mã At-Rest `AES-256-GCM` cho `Phone` và `Address` để trả về cho chính chủ sở hữu.<br>• Cách ly dữ liệu 100% theo `idaccount`. | **ĐÃ TUÂN THỦ** |
| **Auth** | `PATCH /api/auth/profile` | **Sửa** | • Cập nhật hồ sơ cá nhân: Tự động mã hóa `Phone` và `Address` bằng `cryptoUtil.encrypt` trước khi ghi DB.<br>• Trigger CSDL bảo vệ 2 đầu ném lỗi nếu có dữ liệu SĐT thô. | **ĐÃ TUÂN THỦ** |
| **Auth** | `DELETE /api/auth/account` | **Sửa** | • Chuyển trạng thái `PendingDelete`, khởi tạo `countdown = 30`.<br>• Ghi nhận thời gian `delete_at = now() + 30 days`. Không xóa vật lý dữ liệu. | **ĐÃ TUÂN THỦ** |
| **Auth** | `POST /api/auth/cancel-delete` | **Sửa** | • Khôi phục trạng thái `Active`, xóa `countdown = null`, khôi phục hoạt động bình thường. | **ĐÃ TUÂN THỦ** |
| **Admin-web** | `GET /api/admin/getuser` | **Lấy & Hiển thị** | • Xác thực quyền Admin (`authorize('admin')`).<br>• Tự động che mờ dữ liệu cá nhân (**Data Masking**):<br>&nbsp;&nbsp;+ Email: `ph***@gmail.com`<br>&nbsp;&nbsp;+ SĐT: `098****321`<br>&nbsp;&nbsp;+ Địa chỉ: `*** Phường Bến Nghé, Quận 1, TP.HCM`<br>• Trả về đủ 4 trạng thái (`Active`, `Inactive`, `PendingDelete`, `Deleted`) phục vụ quản trị. | **ĐÃ TUÂN THỦ** |
| **Admin-web** | `GET /api/admin/getuser/:id` | **Lấy & Hiển thị** | • Lấy chi tiết tài khoản: Dữ liệu PII Email, SĐT, Địa chỉ được Masking an toàn trước khi trả về trình duyệt Admin-web.<br>• Hiển thị lý do khóa hợp lệ. | **ĐÃ TUÂN THỦ** |
| **Admin-web** | `PATCH /api/admin/updatestatus/:id` | **Sửa** | • **Content Filter Chống Lộ PII & Xúc Phạm:** Gọi `validateReasonInactive(reason)` $\rightarrow$ Chặn đứng và trả về HTTP 400 nếu lý do chứa SĐT, Email, CCCD, Thẻ ngân hàng hoặc từ ngữ xúc phạm.<br>• Chặn can thiệp tài khoản `PendingDelete`.<br>• Khi mở khóa (`Active`): Xóa sạch lý do về `null`.<br>• Bắn socket `account.force_logout` cưỡng chế đăng xuất. | **ĐÃ TUÂN THỦ** |
| **Admin-web** | `DELETE /api/admin/deleteuser/:id` | **Sửa (Xóa mềm)** | • Chặn xóa Admin (`idrole === 1`).<br>• Soft-delete 5 bước: Account `Deleted`, User `delete_at`, Wallet `Inactive`, Bank `Disconnected`, Token thu hồi.<br>• Bắn socket `account.force_logout` và trả lỗi 401 `ACCOUNT_DELETED`. | **ĐÃ TUÂN THỦ** |
| **Admin-web** | `GET /api/admin/login-stats` & `request-stats` | **Lấy & Hiển thị** | • Thống kê dữ liệu tổng hợp dựa trên `audit_log`.<br>• Dữ liệu hoàn toàn ẩn danh, không chứa PII của bất kỳ người dùng nào. | **ĐÃ TUÂN THỦ** |
| **Admin-web** | `GET / POST / PUT / DELETE /api/admin/*category` | **Ghi nhận, Lấy, Sửa** | • Phân loại Template danh mục hệ thống (`is_default = true`).<br>• Ràng buộc Unique kép chống trùng lặp, bảo vệ danh mục mẫu không bị xóa. | **ĐÃ TUÂN THỦ** |
| **Bank** | `GET /api/bank/accounts` | **Lấy & Hiển thị** | • Lấy danh sách tài khoản ngân hàng liên kết từ Casso.<br>• Tự động che mờ số tài khoản (**Masking** `**** **** **** 1234`) khi trả về API.<br>• User-scoped isolation theo `idaccount`. | **ĐÃ TUÂN THỦ** |
| **Bank** | `POST /api/bank/webhook` | **Ghi nhận & Tra cứu** | • Xác thực chữ ký HMAC `secure-token`.<br>• **Blind Indexing Tra cứu $O(1)$:** Tính `hashBlindIndex(account_number)` để tìm ví/tài khoản ngân hàng mà không cần giải mã toàn bộ bảng.<br>• Tự động mã hóa `Account_number` bằng `AES-256-GCM` khi tạo mới. Trigger CSDL chặn STK dạng rõ.<br>• Ghi nhận giao dịch `Status = Pending`. Log hệ thống tự động redact STK và số dư. | **ĐÃ TUÂN THỦ** |
| **Bank** | `GET /api/bank/pending-transactions` | **Lấy & Hiển thị** | • Lấy danh sách giao dịch chờ duyệt của chính user.<br>• Masking số tài khoản ngân hàng. | **ĐÃ TUÂN THỦ** |
| **Bank** | `POST /api/bank/confirm-transaction` | **Sửa** | • Duyệt giao dịch, cập nhật `Status = Confirmed`, gán `idcategory`.<br>• Trường `note` được lọc sạch thẻ/CVV/pwd và mã hóa At-Rest `AES-256-GCM`. | **ĐÃ TUÂN THỦ** |
| **Bank** | `POST /api/bank/reject-transaction` | **Sửa** | • Từ chối giao dịch ngân hàng, cập nhật `Status = Rejected`. | **ĐÃ TUÂN THỦ** |
| **Sync** | `POST /api/sync/push` | **Ghi nhận & Sửa** | • Nhận batch thao tác offline (create, update, delete) cho 6 thực thể.<br>• **Lọc sạch & Mã hóa Ghi chú:** Trường `note` của `transaction`, `budget`, `bill`, `goal` tự động gọi `filterSensitiveNote` (khử sạch số thẻ tín dụng, CVV, mật khẩu) và mã hóa At-Rest `AES-256-GCM` trước khi lưu vào CSDL.<br>• **Làm sạch Storage Key:** Trường `images` tự động gọi `cleanStorageKey` bóc tách loại bỏ query HMAC tạm thời, chỉ lưu trữ key ảnh sạch (`receipts/...jpg`) vào CSDL.<br>• **User-scoped Isolation:** Kiểm soát nghiêm ngặt 100% bản ghi thuộc về `req.user.idaccount`. | **ĐÃ TUÂN THỦ** |
| **Sync** | `GET /api/sync/pull` | **Lấy & Hiển thị** | • Kéo dữ liệu thay đổi kể từ mốc `since`.<br>• **Giải mã At-Rest:** Tự động decrypt trường `note` của `transaction`, `budget`, `bill`, `goal` trước khi gửi về thiết bị của người dùng.<br>• **Pre-Signed URL Kèm TTL 30 Phút:** Trường `images` tự động được ký URL riêng tư có chữ ký số HMAC kèm thời hạn ngắn qua `getPresignedReceiptUrl`, bảo vệ tuyệt đối ảnh hóa đơn không bị lộ ra ngoài.<br>• Ràng buộc lọc cách ly tuyệt đối theo `idaccount`. | **ĐÃ TUÂN THỦ** |
| **Sync** | `GET /api/sync/status` | **Lấy** | • Trả về số lượng bản ghi phục vụ đối soát, lọc cách ly theo `idaccount`. | **ĐÃ TUÂN THỦ** |
| **Storage** | `GET /api/v1/storage/private/:key` | **Lấy (Download Ảnh)** | • Kiểm tra và xác thực chữ ký HMAC `sig` và thời hạn `expires` (TTL 30 phút).<br>• Trả về tệp ảnh chứng từ trực tiếp từ Private Bucket. Chặn đứng truy cập không có chữ ký hoặc chữ ký giả mạo/hết hạn. | **ĐÃ TUÂN THỦ** |
| **AI OCR** | `POST /api/ai/ocr/parse` | **Xử lý Stateless** | • Nhận Base64 qua HTTPS, xử lý trong RAM qua Gemini Flash Multimodal, không lưu tạm plaintext lên ổ cứng.<br>• Khử trùng lặp 3 cấp độ, phân loại 2 cấp độ.<br>• Trả DTO về client và giải phóng bộ nhớ. | **ĐÃ TUÂN THỦ** |
| **AI Classify** | `POST /api/ai/classify/*` | **Phân loại Stateless** | • Phân loại danh mục dựa trên từ khóa, RAG và LLM.<br>• Tự học từ khóa vào `Category.Keyword` của chính user. | **ĐÃ TUÂN THỦ** |

### 15.2. Các Cơ Chế Bảo Vệ Nền Tảng Chạy Ngầm (Platform Background & Core Security)

1. **Bộ Lọc Redaction Ghi Log Tập Trung (`core/logger.js`):**
   - Định dạng Winston Custom Format tự động quét mọi log message và metadata.
   - Tự động thay thế giá trị các trường nhạy cảm bằng `[REDACTED]`: `balance`, `password`, `token`, `otp`, `code_hash`, `cvv`, `refreshtoken`.
   - Ngăn chặn hoàn toàn rò rỉ dữ liệu nhạy cảm qua log file hoặc terminal console.
2. **Bộ Lập Lịch Thanh Lọc Dữ Liệu Tự Động (`core/scheduler.service.js`):**
   - Chạy định kỳ vào **00:00:00 UTC+7** mỗi đêm:
     - **Purge OTP:** Xóa sạch mã OTP cũ quá 24h (`created_at < now - 24h`).
     - **Purge Token:** Xóa sạch refresh token thu hồi/hết hạn quá 30 ngày (`update_at < now - 30d`).
     - **Countdown 30 ngày & Ẩn danh hóa triệt để (PII Anonymization):** Khi tài khoản hết hạn 30 ngày, tự động ẩn danh hóa Họ tên, SĐT, Địa chỉ, Email, vô hiệu hóa mật khẩu, xóa ảnh chứng từ và ghi chú, bảo toàn số tiền giao dịch 5 năm theo Luật Kế toán.
3. **Chốt Chặn Bất Biến Tại CSDL (Supabase PostgreSQL 17.6 Engine Triggers):**
  * `trg_protect_auditlog`: Cấm `UPDATE` (Append-only), cấm `DELETE` dưới 12 tháng (Nghị định 53/2022/NĐ-CP).
   - `trg_protect_transaction`: Cấm `DELETE` vật lý dưới 5 năm (Luật Kế toán 2015).
   - `trg_check_phone_encrypted`: Chặn đứng lưu số điện thoại dạng rõ (8-15 chữ số).
   - `trg_check_bank_account_encrypted`: Chặn đứng lưu số tài khoản dạng rõ (6-25 chữ số).
4. **Kết Luận Đánh Giá Tuân Thủ:**
    - **100% API Backend** xử lý dữ liệu (Ghi nhận, Lấy, Hiển thị, Sửa) đã được tái cấu trúc, tích hợp đầy đủ các chốt chặn mã hóa At-Rest, che mờ, lọc nội dung và cách ly người dùng.
    - Toàn bộ các bộ kiểm thử tự động (TDD) đã chạy trên CSDL thật Supabase và đạt kết quả **PASS 100%**.

---

## 16. Hoàn Tất 100% Bản Vá Kỹ Thuật Theo Thư Mục CAN-LAM & Migration 12 (2026-09-10)

Toàn bộ các yêu cầu kỹ thuật và sửa lỗi được chỉ rõ tại 19 tài liệu (15 đợt 2026-09-10, thêm 17–19 đợt 2026-09-12) trong `docs/superpowers/backend/CAN-LAM` đã được triển khai, kiểm thử và đồng bộ thành công:

1. **Chuẩn Hóa Lược Đồ CSDL & Migration 12 (`database/12_Can_Lam_Align_Schema_Fixes.sql`):**
   - **`category`**: Bổ sung cột `Color VARCHAR(9)` (mã màu hex đại diện cho danh mục).
   - **`transaction`**: Bổ sung cột `Idbill VARCHAR(36)` kèm khóa ngoại liên kết `bill(Idbill) ON DELETE SET NULL`.
   - **`bill`**: Bổ sung cột `Previous_bill_id VARCHAR(36)` (chuỗi hóa đơn định kỳ), `Period_end DATE`, `Auto_pay BOOLEAN DEFAULT FALSE`, `Anchor_day SMALLINT (1..31)`.
   - **`bill`**: Ràng buộc `Pay_status` mở rộng thêm giá trị `'Skipped'` bên cạnh `Pending`, `Payed`, `Overdue`.
   - **`wallet`**: Đã `DROP INDEX IF EXISTS "uq_wallet_saving_active"` (cho phép người dùng mở nhiều ví Tiết kiệm linh hoạt).
   - **`goal`**: Giá trị `Priority` được chuẩn hóa theo quy ước đánh số thưa, bảo toàn `NULL` hoặc số nguyên dương (CSDL không có ràng buộc CHECK).
   - **`budget`**: `Threshold_Warning_Percent` cho phép `NULL` (không ép default 0, đã áp Migration 13).
   - Đã cập nhật `schema.prisma` và sinh lại `PrismaClient`.

2. **Chuẩn Hóa Phản Hồi Xác Thực 401/403 (`AUTH_401_BODY_CODE.md`):**
   - Mở rộng `ResponseHandler.unauthorized` và `forbidden` hỗ trợ tham số `extra` trải phẳng ra cấp gốc JSON: `{ success: false, message, code: 'ACCOUNT_DELETED' | 'ACCOUNT_INACTIVE', idaccount, reason_inactive, errors: null, timestamp }`.
   - Cập nhật `middleware/auth.js`: Export `getAccountValidity` và `accountRejection` để tái sử dụng thống nhất giữa HTTP Middleware và Socket.IO Handshake. Trả mã 503 nếu gặp lỗi schema cấu hình.
   - Cập nhật `modules/auth/auth.service.js` và `auth.controller.js`: Kiểm tra trạng thái tài khoản khi Đăng nhập và Làm mới token (`/auth/refresh`), trả về mã `ACCOUNT_DELETED` hoặc `ACCOUNT_INACTIVE` kèm lý do.

3. **Bảo Vệ Socket.IO & Cách Ly Phòng Cá Nhân (`SOCKET_BANK_EVENT_PAYLOAD.md`, `SOCKET_SYNC_COMPLETED.md`):**
   - Bổ sung xác thực Handshake Socket.IO bằng JWT Token thông qua `getAccountValidity`, từ chối kết nối ngay nếu tài khoản bị khóa/xóa.
   - Cách ly sự kiện theo phòng riêng `account_${idaccount}`.
   - Thống nhất payload sự kiện ngân hàng: chỉ phát duy nhất qua EventBus (`bank_transaction.pending`) để `notification.service` gửi `emitBankTransaction`, loại bỏ phát lặp 2 lần.
   - Bổ sung phát sự kiện `sync.completed` qua EventBus $\rightarrow$ Socket.IO tới phòng `account_<id>` **sau mỗi `/sync/push`** (worker ngân hàng không phát sự kiện này) để kích hoạt Client tự động pull.

4. **Tái Cấu Trúc Bộ Lọc Ghi Chú Nhạy Cảm (`SYNC_NOTE_FILTER_REWRITE.md`):**
   - Thay thế biểu thức chính quy số thẻ cũ bằng **`CARD_SHAPE`** kết hợp **Thuật toán Luhn (`luhnOk`)** để chỉ lọc số thẻ tín dụng thực sự (13-19 số thỏa mãn Luhn), chấm dứt hiện tượng bắt nhầm số điện thoại, mã đơn hàng hay chuỗi sinh tự động.
   - Thay thế biểu thức mật khẩu: Bắt buộc có dấu phân cách tường minh `[:=]` (`mật khẩu:`, `password=`), không bắt nhầm cụm từ đời thường ("mật khẩu wifi").
   - Loại bỏ từ "pin" khỏi regex mật khẩu để bảo vệ ghi chú thường gặp ("Thay pin: 350000").
   - Khử CVV/CVC, bảo toàn các chuỗi đã lọc trước đó.

5. **Giải Mã Note Khi So Khớp Fuzzy Matching Trong AI Dedup:**
   - Cập nhật `dedup.repository.js`: Thực hiện giải mã `decrypt(note)` trước khi đưa vào thuật toán so khớp mờ hóa đơn (`findFuzzyInvoice`) và giao dịch chuyển khoản (`findFuzzyTransfer`).

6. **Tối Ưu Sync Engine & Xử Lý Lỗi Từng Thao Tác (`SYNC_PUSH_ERROR_MAPPING.md`, `2026-09-04-backend-idempotent-delete.md`):**
   - Triển khai **Idempotent Delete**: Thao tác xóa bản ghi không tồn tại trả về `synced: 1` thành công, không báo lỗi.
   - Tách biệt kiểm tra lỗi toàn lô (`validateBatch` trả HTTP 400) và kiểm tra từng thao tác (`validateOperation` trả mã `CONSTRAINT_VIOLATION` trong `results[i]`).
   - Hỗ trợ thao tác xóa (`operation: 'delete'`) chỉ cần `entity` và `id`.
   - Chuẩn hóa loại giao dịch (`Expense`, `Income`, `Debt`, `Loan` $\rightarrow$ `Transaction`) trước khi validate và ghi CSDL.
   - Bắt và ánh xạ mã lỗi PostgreSQL: `22001`/`P2000` và `23502`/`P2011`/`P2012` sang `CONSTRAINT_VIOLATION`; ba mã riêng `BILL_ALREADY_PAID` (giao dịch thứ hai cùng `Idbill`), `WALLET_NAME_DUPLICATE` (tên ví trùng), `WALLET_DEFAULT_DUPLICATE` (hai ví mặc định) trả đúng tên mã — không ánh xạ thành `CONSTRAINT_VIOLATION`.

7. **Chuẩn Hóa Provider Nhận Dạng OCR:**
   - Thống nhất giá trị `'OCR'` trên toàn bộ codebase (thay thế triệt để `'ORC'`).

8. **Kết Quả Kiểm Thử (Local Test Suites):**
   - `Test/test_can_lam_fixes.js`: **PASS 100% (9/9 tests tích hợp)**.
   - `Test/test_sensitive_note_filter.js`: **PASS 100% (15/15 unit test cases)**.
   - `Test/test_category_unique_rules.js`: **PASS 100%**.
   - `Test/test_data_security_encryption_and_masking.js`: **PASS 100% (13/13 tests bảo mật)**.
   - `Test/test_sync_new_schema.js`: **PASS 100%**.

---

## 17. Khắc Phục Vi Phạm Bảo Mật Dữ Liệu Cá Nhân Danh Mục Người Dùng (Admin API & Web) — Tuân Thủ Nghị Định 13/2023 & Luật PDP 2025 (2026-09-12)

Đã hoàn thành toàn bộ các yêu cầu bảo vệ dữ liệu nhạy cảm cá nhân và tuân thủ pháp luật (Nghị định 13/2023/NĐ-CP & Luật Bảo vệ dữ liệu cá nhân 2025 số 91/2025/QH15 - Điều 27) đối với quản lý danh mục trên cả **Backend API** và **Admin-web**:

### 17.1. Bối Cảnh & Nguyên Tắc Bảo Vệ Dữ Liệu
* **Vấn đề phát hiện:** Trước đây giao diện Quản lý danh mục trên Admin-web và API Backend vô tình hiển thị, cho phép tìm kiếm và lọc các danh mục tùy chỉnh của người dùng (như tài khoản "Dat").
* **Căn cứ pháp lý:** Danh mục chi tiêu cá nhân là dữ liệu tài chính nhạy cảm phản ánh thói quen sống, lối sinh hoạt và chi tiêu riêng tư của người dùng. Admin hệ thống tuyệt đối không có thẩm quyền truy cập hay can thiệp vào các danh mục này.
* **Nguyên tắc phân quyền cách ly (User-scoped Isolation):** Quản trị viên chỉ quản lý các **danh mục mẫu mặc định của hệ thống** (`is_default = true`). Toàn bộ danh mục người dùng (`is_default = false`) bị cách ly 100% khỏi giao diện và API của Admin.

### 17.2. Các Giải Pháp Kỹ Thuật Đã Triển Khai Tại Backend
1. **Cách ly truy vấn tại Repository (`src/Backend/modules/admin/admin.repository.js`):**
   - Hàm `getAllCategories`: Ép cứng bộ lọc CSDL `where = { is_default: true, delete_at: null }`.
   - Gỡ bỏ hoàn toàn logic query theo `create_by` (người dùng) khỏi repository của Admin.
2. **Cơ chế Phòng vệ Chiều sâu (Defense-in-Depth) tại Service (`src/Backend/modules/admin/admin.service.js`):**
   - `getCategories`: Duyệt qua kết quả trả về, nếu có bất kỳ danh mục người dùng nào (`is_default === false`), toàn bộ thông tin nhạy cảm (`name`, `keyword`, `created_by`, `created_by_name`) sẽ bị mặt nạ hóa 100% bằng `***` và cắm cờ `is_user_category: true`.
   - `addCategory`: Ép cứng `is_default: true` cho mọi danh mục do Admin tạo; cấm Admin tạo danh mục `is_default = false`.
   - `updateCategory`: Kiểm tra quyền sở hữu danh mục. Nếu `!currentCat.is_default` (danh mục của người dùng) $\rightarrow$ lập tức ném lỗi **HTTP 403 Forbidden** (*"Vi phạm quyền riêng tư: Tuyệt đối cấm chỉnh sửa danh mục của người dùng."*).
   - `deleteCategory`:
     - Nếu `!cat.is_default` (danh mục của người dùng) $\rightarrow$ lập tức ném lỗi **HTTP 403 Forbidden** (*"Vi phạm quyền riêng tư: Tuyệt đối cấm xóa danh mục của người dùng."*).
     - Nếu `cat.is_default === true` (danh mục mặc định hệ thống) $\rightarrow$ từ chối với **HTTP 400 Bad Request** bảo vệ danh mục mẫu hệ thống không thể xóa.

### 17.3. Đồng Bộ Trên Giao Diện Admin-Web (`src/Admin-web/src/pages/categories/CategoryPage.jsx`)
1. **Chuẩn hóa API request:** Ép cứng `params = { is_default: true }` khi gọi API backend.
2. **Tối giản bảng dữ liệu:** Gỡ bỏ cột "Phân loại" và "Người tạo" (vì 100% là danh mục mặc định hệ thống).
3. **Phòng vệ UI:** Nếu gặp bản ghi danh mục người dùng bị lọt qua, hiển thị `***` kèm nhãn cảnh báo `[Dữ liệu riêng tư - Đã ẩn danh]` và khóa hoàn toàn các nút Sửa / Xóa (`disabled`, `opacity-40 pointer-events-none`).
4. **Làm sạch Modal Lọc & Thêm/Sửa:**
   - Gỡ bỏ dropdown chọn "Mặc định (Yes/No)" và dropdown "Người tạo" khỏi Modal Lọc.
   - Gỡ bỏ dropdown chọn "Mặc định (Yes/No)" khỏi Modal Thêm/Sửa; tự động gán `is_default: true`.
5. **Biên dịch Frontend:** Đã sửa cấu trúc thẻ JSX, biên dịch Vite thành công 100% (`npm run build` hoàn tất không lỗi/cảnh báo).

### 17.4. Cập Nhật Nguồn Sự Thật & Quy Tắc Dự Án (Source of Truth)
* **`docs/Rule_Project/Data_Security.md`:** Bổ sung **Mục 10.7** đặc tả quy định bảo vệ quyền riêng tư danh mục người dùng và quy trình xử lý danh mục khi tài khoản bị xóa (30 ngày ân hạn $\rightarrow$ ẩn danh hóa / xóa mềm khi `Deleted`).
* **`docs/Rule_Project/Rule_project.md`:** Cập nhật **Mục 1.3** quy định phạm vi thẩm quyền của Admin và cơ chế chặn 403 Forbidden.
* **`Project.md`:** Cập nhật **Mục 11.8** ghi nhận đặc tả bảo vệ quyền riêng tư và cách ly danh mục người dùng.

### 17.5. Kết Quả Kiểm Thử (Verification)
* **`Test/test_admin_category_privacy.js`:** **PASS 100% (5/5 tests bảo mật)**:
  - Case 1: Repository & Service chỉ trả về danh mục hệ thống `is_default = true` $\rightarrow$ **PASS**.
  - Case 2: Danh mục người dùng lọt vào Admin API bị che `***` 100% $\rightarrow$ **PASS**.
  - Case 3: Chặn sửa danh mục user với HTTP 403 Forbidden $\rightarrow$ **PASS**.
  - Case 4: Chặn xóa danh mục user với HTTP 403 Forbidden $\rightarrow$ **PASS**.
  - Case 5: Bảo vệ danh mục hệ thống chống xóa với HTTP 400 Bad Request $\rightarrow$ **PASS**.
* **`Test/test_can_lam_fixes.js`:** **PASS 100% (9/9 tests tích hợp hồi quy)**.
* **CodeGraph:** Đã cập nhật lại toàn bộ (`rtk npx codegraph build`: 6625 nodes, 7141 edges, 404 files).
* **Git Commit:** `4796f94` trên nhánh `NguyenPhuBao`.

---

## 18. Hoàn Tất Đợt Yêu Cầu Kỹ Thuật Đa Tầng Theo CAN-LAM 20 (`CON_LAI_SAU_CBBEEB4.md`) (2026-09-12)

Toàn bộ 7 nội dung kỹ thuật (T1.1 $\rightarrow$ T1.7) cùng phân tích tác động đa tầng (T1 $\rightarrow$ T2 $\rightarrow$ T3) theo yêu cầu từ phía Client-app đã được triển khai, kiểm thử và nghiệm thu hoàn chỉnh:

### 18.1. Các Thay Đổi Kỹ Thuật Chi Tiết
1. **Chốt Chặn Thanh Toán Hai Lần Cho Hóa Đơn (`BILL_ALREADY_PAID`):**
   - Triển khai hàm `chanTraHaiLan({ idtran, idbill, deleted_at }, dangXoaTrongLo)` trong `sync.repository.js`.
   - Chặn đứng mọi thao tác tạo/sửa giao dịch liên kết với `idbill` nếu hóa đơn đó đã có một giao dịch chi tiêu còn hiệu lực (`Deleted_at IS NULL`).
   - Khử bẫy thứ tự trong cùng lô (`dangXoaTrongLo`): Người dùng hoàn tác (xóa giao dịch T1) rồi trả lại (tạo giao dịch T2) trong cùng 1 đợt push sẽ không bị chặn nhầm.
2. **Chốt Khởi Động An Toàn Cho `BLIND_INDEX_SECRET` (`crypto.util.js`):**
   - Đồng bộ cơ chế phòng thủ như `DATA_ENCRYPTION_KEY`: ném Exception và dừng server ngay lập tức trên môi trường Production nếu thiếu `BLIND_INDEX_SECRET`. Cảnh báo `[SECURITY]` trên môi trường dev.
3. **Chuẩn Hóa Mã Phản Hồi 401 Khi Refresh Token Bị Thu Hồi Cho Tài Khoản Bị Khóa/Xóa (`auth.service.js`):**
   - Khắc phục triệt để lỗ hổng trải nghiệm **G36**: Khi ứng dụng ngoại tuyến bị xóa/khóa tài khoản rồi kết nối lại sau khi access token hết hạn, gọi `/auth/refresh` với refresh token cũ sẽ được kiểm tra `getAccountValidity`.
   - Trả về mã HTTP 401 kèm `code: 'ACCOUNT_DELETED'` hoặc `'ACCOUNT_INACTIVE'`, `idaccount`, `reason_inactive`, giúp Client-app hiển thị đúng popup thông báo lý do đẩy ra thay vì đăng xuất âm thầm.
4. **Cờ Tường Minh Mock Input (`ALLOW_MOCK_INPUT=true`):**
   - Siết chặt các endpoint tiếp nhận mock (`ocr.controller.js` và `classify.controller.js`): Bắt buộc kiểm tra `ALLOW_MOCK_INPUT === 'true'` thay vì chỉ dựa vào `NODE_ENV !== 'production'`.
   - Cập nhật `.env` và `.env.example` với cờ cấu hình mới.
5. **Dọn Dẹp Triệt Để Ký Hiệu 'ORC':**
   - Loại bỏ provider `'ORC'` còn sót tại dòng 308 của `sync.repository.js`.
   - Sửa comment JSDoc tại `ocr.service.js` và `dedup.service.js` thành `'OCR'`.
6. **Bổ Sung Sổ Ghi Migration & Cảnh Báo Partial Index:**
   - Cập nhật Sổ ghi Migration 5–13 vào `Rule_project.md` §3.2.
   - Bổ sung cảnh báo nghiêm cấm chạy `prisma migrate dev` / `prisma db push` làm mất mệnh đề `WHERE` của 5 partial index.
   - Hiệu chỉnh 8 điểm lệch tài liệu trong `New_Database.md`, `Rule_project.md`, `Backend.md`, `Project.md`.
7. **Làm Rõ Lý Do Xử Lý Danh Mục Admin (`admin.service.js`):**
   - Giữ vững kiến trúc phòng thủ: `is_default === true` $\rightarrow$ ném 400 Bad Request (bảo vệ danh mục hệ thống không thể xóa); `is_default === false` $\rightarrow$ ném 403 Forbidden (bảo vệ danh mục người dùng khỏi sự can thiệp của Admin).

### 18.2. Kết Quả Kiểm Thử (Local Test Suites Trên Máy Dev)
* `Test/test_con_lai_fixes.js`: **PASS 5/5 (100%)**
  - Case 1: Chặn trả hai lần ném đúng `BILL_ALREADY_PAID` khi hóa đơn đã được thanh toán $\rightarrow$ **PASS**.
  - Case 2: Xử lý thứ tự `dangXoaTrongLo` (hoàn tác và trả lại trong cùng lô) $\rightarrow$ **PASS**.
  - Case 3: Cập nhật thông tin giao dịch hiện tại không bị chặn nhầm $\rightarrow$ **PASS**.
  - Case 4: Nhận diện lỗi trùng tên ví trả về đúng mã `WALLET_NAME_DUPLICATE` $\rightarrow$ **PASS**.
  - Case 5: Refresh token đã thu hồi của tài khoản đã xóa/khóa trả HTTP 401 kèm `ACCOUNT_DELETED` / `ACCOUNT_INACTIVE` $\rightarrow$ **PASS**.
* `Test/test_can_lam_fixes.js`: **PASS 9/9 (100%)** test suite hồi quy tổng hợp.
* `Test/test_admin_category_privacy.js`: **PASS 5/5 (100%)** test suite bảo mật dữ liệu nhạy cảm.

---

## 19. Module Quản Trị Hệ Thống Admin-Web & Vận Hành Khẩn Cấp (Admin Ops Center)

Đã hoàn thành xây dựng và tích hợp trục điều hành quản trị tập trung `src/Admin-web` với Backend:
1. **Làn Ưu Tiên Fast-Lane & Khóa Thoát Hiểm Khẩn Cấp:**
   - Middleware `admin.middleware.js` cấp quyền ưu tiên bỏ qua Rate Limiter thường và Load Shedding.
   - Hỗ trợ khóa khẩn cấp `X-Emergency-Admin-Key` cho quản trị viên cứu nạn khi hệ thống gặp bão tải.
2. **Quản Trị Chế Độ Bảo Trì & Cứu Hộ Khẩn Cấp (Mục 43):**
   - **Đặc quyền Emergency Override:** Cho phép bảo trì khẩn cấp kích hoạt đè khi đang bảo trì thường để ứng phó thảm họa máy chủ/an ninh mạng.
   - **Chặn lịch đè lịch:** Cấm tuyệt đối đặt 2 lịch bảo trì chồng chéo trong tương lai.
   - **Broadcast De-duplication:** Cơ chế lọc và gom thông báo thông minh, ngăn chặn triệt để hiện tượng bắn trùng lặp thông báo bảo trì gây phiền người dùng.
   - **Mã lỗi chuẩn hóa:** Trả về HTTP 503 `MAINTENANCE_MODE` kèm Header `Retry-After: 3600`.
3. **Giám Sát Sức Khỏe SLA 30 Ngày & AIOps Sentinel:**
   - Theo dõi Event Loop Lag, CPU, RAM (RSS), DB Pool Headroom (20% dành riêng cho Admin).
   - Tường lửa AIOps Sentinel tự động cách ly nguồn IP tấn công với HTTP 403 `AIOPS_QUARANTINED`.

---

## 20. Module Thanh Toán Tự Động PayOS & Vòng Đời Gói Cước Premium (Payment & Subscription)

Đã hoàn thiện toàn diện phân hệ thanh toán trực tuyến và đối soát sai lệch số tiền:
1. **Tích hợp Cổng PayOS & VietQR Động (MB Bank 2512070399999):**
   - Tự động sinh `order_code` duy nhất và mã nhận diện 6 ký tự `[A-Z0-9]{6}`.
   - Thời hạn thanh toán chuẩn PayOS: **10 phút** đếm ngược.
2. **Cơ Chế Đối Soát Tức Thời (Just-in-Time Sync - JIT Sync):**
   - Endpoint `GET /api/payment/order-status/:orderCode` cho phép Client-app hoặc Admin chủ động kích hoạt đồng bộ trực tiếp từ PayOS khi Webhook bị nghẽn/trễ. Tự động nâng cấp tài khoản ngay lập tức nếu tiền đã vào.
3. **Mở Rộng Vòng Đời Đơn Hàng & Idempotency Tuyệt Đối:**
   - Đầy đủ 7 trạng thái: `PENDING`, `PAID`, `CANCELLED`, `EXPIRED`, `WAITING_CONFIRMATION` (chuyển thừa), `REFUND_PENDING` (chuyển thiếu hoặc từ chối), `REFUNDED` (đã hoàn tiền kèm minh chứng).
   - Migration 28 mở rộng cột `status` lên `VARCHAR(25)`.
   - Webhook Idempotency dừng ngay lập tức khi đơn đã ở `['PAID', 'REFUNDED', 'CANCELLED']`.
   - Regex linh hoạt nhận diện mã chuyển khoản dù token PayOS nằm ở đầu hay cuối chuỗi.
4. **Admin Sandbox Mode & Xử Lý Hoàn Tiền (Refund):**
   - Chế độ Sandbox tạo đơn thật với cờ `is_template: true` để quét QR thật từ App ngân hàng.
   - Modal hoàn tiền hỗ trợ upload file ảnh ủy nhiệm chi/biên lai chuyển khoản lưu tại `src/Backend/Assets/Refunds/`.
   - 2026-11-12: `deleteSampleOrders` (`DELETE /admin/payments/sample`) đổi điều kiện từ tiền tố `payment_link_id = 'sample-link-…'` (quy ước cũ, không còn khớp đơn mẫu tạo qua PayOS thật) sang `is_template = true`; Admin-web có nút "Xóa đơn mẫu" gọi API này. Test `tests/unit/admin.payment.test.js` ca 22.
   - 2026-11-15: gỡ `DELETE /admin/payments/sample` (controller `deleteSampleOrders`, service / repository `hideSampleOrders`); Admin-web ẩn đơn mẫu bằng bộ lọc `excludeTemplate`. Cột `hidden_at` giữ nguyên, đơn đã ẩn trước đó vẫn không hiện ở danh sách mặc định. `GET /admin/payments/stats` thêm `refundPending` / `refunded` = `{ total, user, template }` (đơn `REFUND_PENDING` / `REFUNDED`) cho thẻ "Đơn chờ hoàn". Test: unit ca 19, 22; integration `payment.ledger.flow` P8, P19.

---

---

## 22. Module Quản Lý Gia Đình Nền Móng (Household Foundation & Multi-user Sync)

Hoàn thành xây dựng và tích hợp trọn vẹn module Quản lý Tài chính Gia đình theo phê duyệt của PO:
1. **Kiến Trúc Dữ Liệu & Migration 40 & 41:**
   - 3 bảng mới: `household`, `household_member`, `household_invite`.
   - Cột `Idhousehold` trên 5 bảng thực thể: `wallet`, `transaction`, `budget`, `goal`, `category`.
   - Partial Unique Indexes bảo vệ Soft-delete, tránh xung đột tên ví/danh mục cá nhân vs chung của nhà.
2. **16 REST APIs & An Ninh Phân Quyền Vai Trò:**
   - Endpoint: Tạo nhà, xem chi tiết, mời qua Email/Mã 8 ký tự, đổi vai trò (Owner/Member/Viewer), chuyển quyền Chủ hộ, rời nhà, kick thành viên, giải tán nhà bằng mã PIN quản trị.
   - Chặn tuyệt đối `NOT_OWNER` cho dữ liệu riêng tư trong `processPush`.
   - Trần ví chia sẻ gia đình (`HOUSEHOLD_WALLET_LIMIT`, mặc định tối đa 10 ví chung).
   - Tự động hạ cấp trạng thái nhà sang `ReadOnly` khi Chủ hộ hết hạn Premium; khôi phục `Active` khi gia hạn.
   - Socket.IO phát `household.changed` và `emitSyncCompleted` đến từng thành viên khi có dữ liệu đẩy.
   - Nhân bản 13 danh mục hệ thống bảo toàn cây phân cấp cha - con (`idgroup`) và bộ từ khóa AI (`keyword`).

---

## 23. Hoàn Tất Toàn Diện Các Yêu Cầu Tồn Đọng Từ Client-App (Tất Cả 4 Phase — 2026-10-28)

Đã hoàn thành 100% toàn bộ 8 đơn công việc tồn đọng (43, 44, 48, 49, 50, 52, 55, 56) theo đúng kế hoạch được PO phê duyệt:
1. **Phase 1 (Critical Blocking):** Vá an ninh mã mời/thành viên (56.1), gán quyền Owner tự động (56.2), phân quyền cấu hình nhà (56.3), rời/kick thành viên an toàn (56.4), giải tán nhà bằng mã PIN (56.5), đồng bộ 2 lối hủy đơn hết hạn JIT và worker (43.A3).
2. **Phase 2 (Household & Subscription Contract):** Trần ví chung `HOUSEHOLD_WALLET_LIMIT` (56.6), tự động chuyển đổi `Active`/`ReadOnly` theo hạn Premium chủ nhà (56.7), Socket real-time đồng bộ (56.8), clone 13 danh mục giữ `idgroup` và `keyword` (56.9), trả về `premiumFeatures` (31 keys) và `premiumLimits` (5 keys) cho tài khoản Basic (55.A1), Trụ 1 công tắc `is_enabled = false` hạ trần `limit = 0` (55.A2), thống nhất Premium không hạn chót rơi về Basic (55.A3).
3. **Phase 3 (DB Migrations & At-Rest Crypto):** Áp dụng an toàn migrations 38, 39, 41, 42, 43 lên Supabase Cloud; tự động logout và xóa cache khi AIOps phong tỏa (43.A6); `ACCOUNT_AUTH_SELECT` tường minh chống bẫy Prisma P2022 (49.D); dọn dẹp hàng mồ côi bằng soft-delete (49.F); giải mã có ngữ cảnh `{ table, recordId }`, loại bỏ nuốt lỗi (52.1 – 52.5).
4. **Phase 4 (Test Isolation & Docs Alignment):** Toàn bộ script test tự sinh tài khoản ngẫu nhiên cô lập, dọn dẹp bằng soft-delete trong `finally` (48.1 – 48.3); đồng bộ hoàn hảo 4 tài liệu nguồn sự thật (T1 – T5); điền đầy đủ ma trận phản hồi Mục 10 `VIEC_BACKEND_CON_LAI.md`.

---

## 24. Tổng Kết Kiểm Thử Toàn Diện & DB Guard Tuân Thủ Pháp Luật

* **Tổng số bài kiểm thử Backend:** **510 / 510 tests PASS 100%** (79 test suites, xanh tuyệt đối, Zero Regressions).
* **Tuân thủ Rule 10 (DB Guard):** Toàn bộ Prisma scripts được bảo vệ qua `db-guard.js`, chặn đứng việc chạy `migrate dev`/`db push` trên Cloud Supabase, bảo vệ 100% các Triggers và Partial Unique Indexes (`WHERE "Delete_at" IS NULL`).
* **Tuân thủ Rule 11 (2-Tier Testing Architecture):** 100% các tính năng mới đều có kiểm thử cả Tầng 1 (Giao diện & Payload Contract) và Tầng 2 (Tác động đo lường được đến CSDL / DOM / Event Bus / Side-effects).


---

## 25. Hoàn Tất Toàn Diện Nhóm 1, Nhóm 2, Nhóm 3, Nhóm 4 & Phân Quyền Family Admin-Web (2026-10-31)

Đã hoàn thành 100% các hạng mục công việc lớn theo đúng định hướng và phê duyệt của PO:
1. **Phân Quyền Family 4 Trụ Cột (Admin-Web & Backend):**
   - Áp dụng migration an toàn `44_expand_household_4_pillars_permissions.sql`, chuẩn hóa 4 quyền quản trị gia đình: `household`, `household_join`, `household_members`, `household_wallets`.
   - Cập nhật cấu hình phân quyền theo từng gói `Basic` và `Premium`.

> [!IMPORTANT]
> **Quy ước Khóa Mã hóa Dữ liệu (Task 52.3):** CSDL dev cục bộ `PersonFinance` chạy với `DATA_ENCRYPTION_KEY` = khoá dev mặc định của `utils/crypto.util.js` (đặt qua biến môi trường của tiến trình, không sửa `.env`). Khoá trong `.env` là của Supabase. Tuyệt đối không trộn hai khoá trên cùng một CSDL.
2. **Nhóm 1: Hoàn Tất Dứt Điểm Nghiệp Vụ Gia Đình (Tasks 57.6, 58.3, 57.7, 57.8):**
   - Giải tán nhà (`dissolveHousehold`): Xóa mềm đồng loạt 5 bảng dữ liệu chung (`wallet`, `transaction`, `budget`, `goal`, `category`), thu hồi mã mời pending, gán `left_at = now` trong single `prisma.$transaction`.
   - Realtime Socket: Trích xuất danh sách thành viên trước khi gắn `left_at` để phát socket `HOUSEHOLD_DISSOLVED` tới từng phòng tài khoản cá nhân `account_<id>`.
   - Chuẩn hóa mã lỗi RESTful: 410 `HOUSEHOLD_INVITE_EXPIRED`, 409 `HOUSEHOLD_INVITE_DECLINED`, 409 `HOUSEHOLD_INVITE_USED`, 404 `HOUSEHOLD_INVITE_INVALID`.
   - 4 ca biên an ninh: Thành viên mời lại trả 202 ngay không chiếm quota (#1); Atomic Update chống race-condition mã mời (#3); Rate-limiter 30 req/15p (#4); Chặn email > 100 ký tự trả 400 (#7).
3. **Nhóm 2: AIOps Sentinel & Bảo Vệ Trạng Thái Tài Khoản (Tasks 58.5, 58.6, Đơn 43):**
   - Phân biệt chính xác giữa username toàn chữ số và `idaccount`, chống khóa nhầm tài khoản người khác.
   - Bảo vệ toàn vẹn tài khoản `PendingDelete`, loại bỏ phát thừa `force_logout` khi `updateMany` khớp 0 hàng.
   - Duy trì tự động mở khóa 15 phút với tiền tố `[AIOPS_AUTO_QUARANTINE]`, bảo vệ tài khoản do Admin khóa thủ công.
   - Dọn sạch khối `updateMany` trùng lặp trong `unblockAccount` controller.
4. **Nhóm 3: Rà Soát & Kiểm Thử Chuyên Sâu PayOS & Idempotency (Đơn 44):**
   - Xử lý an toàn người dùng chuyển khoản lần 2 với cùng nội dung/QR: Ghi nhận giao dịch đối soát, không cộng đồn 2 lần Premium.
   - Bổ sung Partial Unique Index `uq_payment_transaction_payos_id` (WHERE `payos_transaction_id IS NOT NULL`), bắt lỗi P2002/23505 trả 200 an toàn khi webhook phát lặp.
   - Thẩm định toàn vẹn ma trận tài chính 2 tầng: Flow 6.1 (PAID + 30 ngày dồn tích + sockets), Flow 6.2a (WAITING_CONFIRMATION), Flow 6.2b (REFUND_PENDING + refundReason), `confirmUpgrade` (accept true/false).
   - Regex VietQR trích xuất token 6 ký tự bất chấp tiền tố ngân hàng. Đơn mẫu Admin không nâng cấp Premium. JIT Sync tức thì bù trừ khi webhook chậm + vá BigInt serialization cho logger.
5. **Nhóm 4: Mã Hoá Dữ Liệu & Giải Mã Hỏng (Đơn 52):**
   - Bổ sung `context: { table, id, field }` tại 100% vị trí gọi `decrypt` (`sync.repository`, `auth.repository`, `auth.service`, `bank.repository`, `masking.util`).
   - Phòng vệ Sync Pull: Soft-deleted tombstone trả chuỗi rỗng thay vì làm sập HTTP 500 cả lượt kéo; hàng active vẫn ném `DECRYPT_FAILED` chuẩn để bảo vệ dữ liệu.
   - Di trú thành công 100% dữ liệu cũ: 19 transaction notes và 3 user phones sang khóa `.env` chính thức qua script `migrate_reencrypt_legacy_dev_data.js`.
   - Loại bỏ đường đi vòng `isEncrypted ? x : encrypt(x)` chống bypass chuỗi giả mạo `enc:1:2:3`.
   - Tự nạp `.env` an toàn trong `crypto.util.js` chống race-condition khi chạy test suite.
   - Tạo công cụ thẩm tra `npm run db:verify-encryption` đạt 28/28 trường mã hóa an toàn 100% (0 lỗi).
6. **Tổng Kết Kiểm Thử & An Toàn CSDL:**
   - **548 / 548 tests PASS 100%** (79 test suites, Zero Regressions).
   - **13 Partial Indexes + 4 Security Triggers** an toàn tuyệt đối.
   - **Admin-web Build thành công** trong 3.50s với Vite v5.4.

## 26. Bảo Vệ Dữ Liệu Theo Luật 2025, Chính Sách Bảo Mật Theo Phiên Bản & AIOps (2026-11-13)

1. **Bảo vệ IP (phương án B, migration 48, đã áp Supabase):** IP lấy từ kết nối (`getClientIp(req)`, `trust proxy = 1`), lưu bản che + bản mã AES-256-GCM + chỉ mục mù HMAC; `IP_RETENTION_DAYS` mặc định 365, job hằng ngày xóa bản mã quá hạn; admin xem IP đầy đủ phải nhập PIN, mỗi lượt ghi nhật ký. Khóa PIN admin sau 5 lần sai / 15 phút.
2. **Chính sách bảo mật theo phiên bản (migration 49, đã áp Supabase):** bảng `privacy_policy`, `policy_acceptance` (trigger chặn sửa); `GET /api/policy/current`, `POST /api/policy/accept`; admin đăng phiên bản mới bằng PIN, phát `system.policy_updated`. Backend chưa chặn người dùng chưa đồng ý (Client-app chưa làm màn đồng ý).
   - 2026-11-15 (migration 54, **đã áp Supabase 2026-11-16**, db:verify-indexes đạt): nhiều chính sách song song (`policy_document`), phiên bản theo từng chính sách (`doc_version`), trạng thái `ACTIVE` / `INACTIVE`, tối đa một bản đang dùng mỗi chính sách. `POST /admin/policies` nhận `documentId` (phiên bản mới) hoặc `title` (chính sách mới), luôn tạo `INACTIVE`; thêm `PATCH /admin/policies/:version/status` (PIN, 409 `POLICY_ALREADY_ACTIVE`). `GET /policy/current` thêm `policies`; `mustAccept` tính trên mọi chính sách đang dùng. Test: unit `policy.acceptance.2tier`, `data.export.2tier`; integration `policy.documents.db`.
3. **Ẩn danh tài khoản sau 30 ngày** xóa thêm IP đầy đủ trong lịch sử thiết bị; `db:verify-indexes`, `db:verify-encryption` kiểm thêm migration 48/49.
4. **AIOps (G4.1a):** một hàm băm IP có khóa `ipLookupHash` cho bộ thu thập + lớp chặn (sửa lỗi chặn từ sự cố không có tác dụng); lượt chặn cũ tính lại băm khi nạp; phản hồi `/api/admin/aiops/*` và sự kiện `admin.*` không mang IP đầy đủ; `POST /api/admin/aiops/quarantine/:hash/reveal-ip` (PIN); nhật ký ghi mọi thao tác AIOps trừ `GET`. **Bỏ** `POST /api/admin/aiops/incidents/clear` và hàm xóa toàn bộ `aiops_incident` (Chủ dự án quyết: chức năng được thêm khi chưa có phép, nhật ký sự cố phải giữ).
5. **Tương thích Client-app:** 35 API app đang gọi đều còn; Sync không đổi hợp đồng; test Backend trên CSDL thật 942/942 đạt; kịch bản nghiệm thu `chay_kiem.js` 50, `chay_kiem_pr174.js` 24, `chay_kiem_gia_dinh_2.js` 36/36 đạt. `chay_kiem_61.js` viết lại theo DeepSeek (giả lập `fetch` ném `TimeoutError` / `AbortError`, khóa và địa chỉ giả, chặn mọi lượt gọi ra mạng): 6/6 đạt.
6. **Cloud:** Admin-web `vercel.json` chuyển tiếp thêm `/assets/Refunds/*` tới Render để ảnh minh chứng hoàn tiền hiện đúng khi Vercel không đặt `VITE_API_BASE_URL`. Ảnh minh chứng chuyển sang Supabase Storage (bucket riêng tư `refund-proofs`, `core/storage`, đường dẫn tạm 10 phút; dev / test lưu `Assets/Storage`); luật `/assets/Refunds` trong `vercel.json` đã gỡ.
7. **Kho lưu trữ (kế hoạch A, 2026-11-14):** `core/storage` (Supabase Storage qua REST, chế độ local cho dev / test), minh chứng hoàn tiền lưu bucket riêng tư `refund-proofs`, kiểm loại tệp theo nội dung, đường dẫn tạm 10 phút; `scripts/setup_storage_buckets.js`. Ngày 2026-11-14: đã tạo 2 bucket riêng tư trên Supabase; kiểm thật tải lên → đường dẫn tạm → tải xuống → chặn truy cập công khai → xóa đều đạt. Khóa dạng mới `sb_secret_...` chỉ gửi header `apikey` (khóa JWT cũ gửi thêm `Authorization`). Migration 50 đã áp Supabase.
8. **Bản sao dữ liệu cá nhân (kế hoạch B, migration 50):** `/api/account/data-export` (yêu cầu, trạng thái, tải JSON / CSV), tạo tệp nền, email không kèm đường dẫn, sự kiện `account.data_export_ready`, giới hạn 1 lần / 24 giờ, job dọn tệp hết hạn; Admin-web hiện trạng thái trong chi tiết người dùng. Việc Client-app: `client-app/CAN-LAM/BAN_SAO_DU_LIEU.md` (Mục 52).
9. **T4 sổ sự cố dữ liệu (migration 51):** `/api/admin/data-incidents` (danh sách, mở, sửa, các bước contain / report / notify-users / close; không có xóa), hạn 72 giờ tính ở Backend, báo muộn bắt buộc lý do, đóng bằng PIN, trigger chặn DELETE, sự kiện `admin.data_incident_changed`. Admin-web: tab "Sự cố dữ liệu" trong Nhật ký kiểm toán, đồng hồ đếm ngược. Client-app không có việc.
10. **Che IP trong `audit_activity` (2026-11-14):** sự kiện realtime nhật ký trước đây gửi IP đầy đủ lên Admin-web; nay che `a.b.xx.xx` ở `audit-log.middleware.js` và `auth.service.recordAuditLog` (test `audit.log.test.js` ca 7, 9).
11. **Soát tài liệu toàn diện (2026-11-14):** đối chiếu bằng script mọi đường dẫn `/api/...` và tên sự kiện trong `docs/`, `Project.md` với 147 route và các sự kiện phát thật. Đã sửa tài liệu Admin-web 01/03/06/08/09/10/11, `IP-Device-ClientApp.md`, `Event-Notification-to-ClientApp.md`, Notification, Payment, AI, `Functional-Mobile/01`, Rule_Project, `CloudDeploy.md` (thêm `IP_RETENTION_DAYS`, `DEEPSEEK_API_KEY`, Brevo / Resend), `Project.md` (3.2.4 bỏ hướng dẫn `prisma migrate dev`, 4.2 cây thư mục Admin-web, danh mục API). Kế hoạch / đặc tả cũ trong `docs/superpowers/plans|specs` giữ nguyên như ảnh chụp lúc lập.
12. **PIN dự phòng an toàn ở production (2026-11-14):** `systemPinMatches` thay 4 chỗ `ADMIN_SECURITY_PIN || '123456'` trong `admin.service.js` (xác thực thao tác nhạy cảm, đổi PIN, đổi mật khẩu, cấp quản trị viên). Production thiếu biến thì từ chối; dev vẫn dùng 123456. Test `admin.pin.fallback.test.js` (6 ca). Kiểm chỉ đọc trên Supabase: 2 quản trị viên đều có PIN riêng, không ai còn PIN 123456.
13. **Dọn mã thừa (2026-11-14):** bỏ route `DELETE /api/admin/aiops/quarantine/:hash` (gỡ chặn không qua xác nhận) và `GET /api/admin/payments/payos-qr` cùng hàm controller / service bọc (test `admin.routes.cleanup.test.js`); Admin-web bỏ 5 hàm API, `sync.api.js`, `usePagination`, 5 tệp tái xuất, hook / hằng số / hàm định dạng không dùng. `.env.example` bỏ khối `DATA_ENCRYPTION_KEY` trùng (bản rỗng phía sau từng đè bản đúng khi chép ra `.env`), thêm biến email, Redis, quản trị viên; `.gitignore` chặn `*.env` (bảo vệ `Cloud.env`).
14. **Tên miền Admin-web, mô hình Gemini, tệp mẫu env (2026-11-14):** Admin-web thật là `https://management-finance-gamma.vercel.app`; mặc định `PAYOS_RETURN_URL` / `PAYOS_CANCEL_URL` (trước là `management-finance.app`, không tồn tại) và `.env.example` đổi sang tên miền này. Mô hình Gemini mặc định `gemini-3.5-flash` khai báo một chỗ (`DEFAULT_GEMINI_MODEL`, `modules/ai/config.js`) cho OCR, phân loại, chatbot dự phòng. `.env.example` bỏ mọi giá trị ở biến bí mật (chỉ giữ cấu hình không bí mật). Test `deploy.defaults.test.js` (3 ca).
15. **Trang kết quả thanh toán công khai (2026-11-14):** Admin-web thêm `/payment/success`, `/payment/cancel` (`pages/payment/PaymentResultPage.jsx`, không cần đăng nhập, không gọi API, mã đơn chỉ nhận chữ số), đích `PAYOS_RETURN_URL` / `PAYOS_CANCEL_URL`. Test Admin-web `paymentResult.test.jsx` (6 ca), Backend `deploy.defaults.test.js` ca tầng 2 khẳng định link PayOS mang đúng hai địa chỉ khớp route công khai. Kiểm trình duyệt: `scratch/adminweb/chup_payment_result.py` (sáng, tối, 390px). Render cần đặt `PAYOS_RETURN_URL` / `PAYOS_CANCEL_URL` theo tên miền gamma.
16. **Bảo trì bền vững qua khởi động lại + độ khả dụng theo kỳ (2026-11-15, migration 52):** kế hoạch `docs/superpowers/plans/2026-11-15-bao-tri-ben-vung-va-do-kha-dung.md`. (a) CSDL là nguồn sự thật: khởi động khoá người dùng (503 `MAINTENANCE_MODE`) tới khi đọc được `maintenance_history`, khôi phục phiên `ONGOING` (giữ giờ bắt đầu gốc, không gửi thông báo trùng), nạp lại / kích hoạt / huỷ lịch `SCHEDULED`; bỏ bước đóng mọi phiên `ONGOING` lúc khởi động; sửa lỗi lịch hẹn mất sau khởi động lại. (b) Bảng `server_session` (phiên chạy, nhịp 60 giây, `GRACEFUL` khi SIGTERM/SIGINT, `UNKNOWN` khi sập). (c) `GET /api/admin/system/availability` (tháng / quý / năm): trừ bảo trì và gián đoạn ngoài dự kiến, tắt có chủ đích hiện riêng. (d) "Chạy liên tục" = `process.uptime()`, không trừ bảo trì; khoá `uptime*` cũ giữ tạm với nghĩa mới; luồng metrics 3 giây hết truy vấn CSDL mỗi lần. Test: `maintenance.restore.test.js` (13), `server.session.test.js` (6), `admin.availability.test.js` (13), `admin.uptime.running.test.js` (6), tích hợp `server.session.db.integration.test.js` (5, CSDL thử); Admin-web `dashboard.test.jsx` thêm A1–A4. Migration 52 đã áp CSDL thử `flowmoney_adminweb` và **Supabase (2026-11-15**, `scripts/apply_migration_file.js`, kiểm cột / chỉ mục / ràng buộc, `db:verify-indexes` đạt). Client-app không có việc (hợp đồng 503 và tên sự kiện giữ nguyên).
17. **Biểu đồ đăng nhập, xác nhận chỉ bằng PIN, đồng bộ danh mục (2026-11-15):** (a) biểu đồ "Đăng nhập" lọc sai cột (`Request` chứa "Đăng nhập" — không bao giờ khớp) ⇒ nay đếm mọi lượt `POST /api/auth/login` (test `admin.login.stats.test.js`). (b) `verifySecurityAction` chỉ nhận mã PIN, bỏ qua mật khẩu; `SecurityConfirmModal` bỏ lựa chọn "Dùng mật khẩu" (test `admin.security.pin-only.test.js`). (c) Thêm / sửa / xoá mềm / khôi phục danh mục hệ thống phát thêm `sync.completed` tới mọi socket để Client-app kéo ngay (test `category.realtime.client.test.js`).
18. **Đơn mẫu chống lạm dụng + sổ giao dịch thanh toán bất biến (2026-11-15, migration 53):** kế hoạch `docs/superpowers/plans/2026-11-15-don-mau-thanh-toan-chong-lam-dung.md`. Đơn mẫu: 2.000 đ cố định, 10 đơn / ngày toàn hệ thống (khoá tư vấn), PIN, gắn admin JWT, ẩn thay xoá. Gỡ `POST /api/admin/payments/simulate-webhook` (đánh dấu đơn thật đã trả + tạm thay hàm kiểm chữ ký). Sổ `payment_transaction`: mã giao dịch ngân hàng NOT NULL + duy nhất, không dùng mã đơn thay; lưu tài khoản nhận, người chuyển (mã hoá), payload gốc (mã hoá); chiều IN / OUT; `payment_webhook_log` append-only; trigger cấm sửa / xoá sổ và cấm xoá đơn. Hoàn tiền thủ công: PIN trong lời gọi, admin nhập mã GD + ngày hoàn + minh chứng, không hoàn lần hai, ghi dòng sổ OUT. Thống kê tách user / thử nghiệm. Test tầng 2 trên CSDL thử: `payment.ledger.db.integration.test.js` (7), `payment.ledger.flow.integration.test.js` (14); `payment.detail.ledger.test.js`; Admin-web `payments.test.jsx` A1–A6. Migration 53 đã áp CSDL thử và **Supabase (2026-11-15**, theo xác nhận đích danh; dữ liệu thật giữ nguyên, 3 trigger hoạt động, `db:verify-indexes` đạt).

## 27. Sửa trang AIOps: khoá có thời hạn, danh sách khoá, PIN, tài khoản quản trị gốc (2026-11-16)
Kế hoạch: `docs/superpowers/specs/2026-11-16-aiops-sua-loi-design.md`. Đặc tả: `docs/Admin-web/09-aiops-sentinel-and-quarantine.md` mục 4.3, 4.6–4.8.
- Admin tạm khoá tài khoản trên trang AIOps nay tự mở khi hết hạn (dấu `[AIOPS_ADMIN_TEMP]`); khoá vĩnh viễn dùng dấu `[AIOPS_ADMIN_BAN]`, chỉ mở thủ công. Lý do trả cho app bỏ mọi dấu nội bộ.
- Khoá tay tài khoản chưa dính sự cố nay có dòng theo dõi (`upsertAccountLock`); danh sách khoá đọc từ CSDL (`listQuarantines`), giữ cả dòng đã mở; mở ở trang Người dùng cũng cập nhật dòng AIOps.
- Sửa lỗi mã dòng `aiops_account_quarantine` gộp nhầm hai tên đăng nhập trùng 16 ký tự đầu.
- Mọi route ghi AIOps đòi PIN (máy chủ kiểm); route mới `extend-ip`; 403 `CANNOT_LOCK_SELF` khi tự khoá.
- Bỏ miễn khoá IP cho admin (cả `req.isAdmin` lẫn phiên admin 24 giờ); chỉ tài khoản quản trị gốc đi qua lớp chặn IP.
- Tài khoản quản trị gốc: `modules/auth/root-admin.js`, migration `56_root_admin_guard.sql` (trigger), `scripts/seed_root_admin.js`, đăng nhập hai bước, cắt phiên khi đổi `ROOT_ADMIN_SECOND_KEY`, email cảnh báo.
- `admin.service.js` thiếu import `logger` (lỗi tiềm ẩn ở nhánh `catch`), đã thêm.
- Migration 56 đã áp Supabase 2026-11-16 (Chủ dự án xác nhận; tài khoản `admin` Active, vai quản trị trước khi áp; `db:verify-indexes` đạt). Client-app không phải đổi gì.

## 28. AIOps: chuẩn hoá công thức và đo lường (2026-11-17)
Kế hoạch: `docs/superpowers/plans/2026-11-17-aiops-cong-thuc-va-do-luong.md`. Đặc tả: [AIOPS_CONG_THUC.md](../AIOps/AIOPS_CONG_THUC.md).
- Mọi ngưỡng / số dẫn xuất do Backend trả (`indicators` trong `/admin/aiops/status`, `admin.security_alert`, `scale`, `calibrate`); Admin-web bỏ công thức tự tính (N × 10, × 3, log10 N, ngưỡng gợi ý).
- Đường nền lưu lượng = trung vị snapshot sạch 7 ngày theo giờ (thiếu lịch sử: N × 2, ghi "ước tính"); ngưỡng = max(3 × nền, 1,5 × P95, 300); bỏ EWMA, bỏ hệ số đêm.
- Điểm rủi ro liên tục 0 → 70 → 100 theo mốc A / T / T_nặng (điểm ≥ 70 ⇔ vượt ngưỡng); dấu hiệu tấn công lưu lượng theo thị phần IP lớn nhất; ngưỡng 5xx 10%; ngưỡng chặn IP cố định 150 / 10 giây (`AIOPS_IP_BURST_PER_10S`).
- Đo: `peekSample()` (đọc trạng thái không xoá cửa sổ), RPM theo giây thực, độ trễ p99 / max bằng `monitorEventLoopDelay`, RAM = RSS / hạn mức (cả bảng điều khiển), cờ `cpuQuotaHard`.
- Hiệu chuẩn: báo cáo năng lực theo Luật sử dụng (C = C₀ + S × R) thay hằng số 1,8 ms / 0,5 MB; lưu `custom_vector_thresholds`, `target_concurrency`, `capacity_estimate` vào `aiops_setting` (không migration). Sửa lỗi Admin-web không hiện báo cáo hiệu chuẩn (đọc sai tầng `data`). Nút "Về mặc định" (`resetThresholds: true`, PIN) bỏ mọi ngưỡng tuỳ chỉnh và lưu lại.
- Test: `aiops.formulas.test.js`, `aiops.detector.formulas.test.js`, `aiops.measurement.test.js`, `aiops.service.formulas.test.js` (mới); Admin-web `aiops.test.jsx`, `aiops.trend.test.jsx`. Client-app không phải đổi gì.

## 29. AIOps tạm dừng bằng công tắc (2026-11-17)

- Tính năng AIOps tạm dừng, thuộc phạm vi nâng cấp sau. Bản công thức cuối giữ ở commit `a476d5ca`.
- Công tắc `AIOPS_ENABLED` (Backend) và `VITE_AIOPS_ENABLED` (Admin-web), mặc định tắt. Khi tắt: không đo, không tự khoá, không chặn IP cách ly, `/admin/aiops/*` trả 404 `AIOPS_DISABLED`, Admin-web ẩn menu, trang, banner và cảnh báo socket.
- Khi tắt vẫn nạp danh sách phong toả để bộ quét hết hạn mở các tài khoản đang bị khoá tạm.
- Mã: `modules/aiops/aiops.toggle.js`, `app.js`, `index.js`, `api/admin.routes.js`; Admin-web `config/features.js`, `Sidebar.jsx`, `AppLayout.jsx`, `Header.jsx`, `router/routes.jsx`.
- Test: `tests/unit/aiops.toggle.test.js` (7 ca); Admin-web `layout.test.jsx` (thêm 2 ca), `aiops.route.toggle.test.jsx` (2 ca). Unit Backend 1.154/1.175 (19 ca đỏ sẵn cần CSDL dùng chung), Admin-web 291/291, lint sạch, build đạt.

## 30. Danh mục mặc định chỉ áp cho tài khoản mới (2026-11-17)

- Chủ dự án chốt: danh mục mặc định là khuôn; mọi tài khoản (người dùng đăng ký, quản trị do Admin tạo) nhận bản danh mục riêng lúc tạo, trong cùng giao tác. Admin sửa khuôn chỉ áp cho tài khoản tạo sau thay đổi; danh mục của tài khoản đã có không bị tác động.
- `/sync/pull` không còn trả hàng `is_default = true` (`sync.repository.getCategoriesByAccount`, `countCategory`). `emitCategoryUpdated` chỉ phát `admin.category_updated` tới `admin_room`, bỏ `sync.completed` tới mọi socket.
- Mã: `modules/account/personal-categories.js` (mới), `auth.repository.createAccountWithUser`, `admin.repository.createAdminAccount`, `sync.repository.js`, `core/socket.js`; Admin-web `locales/vi.js`, `locales/en.js` (câu hộp xác nhận Lưu).
- Script bù `scripts/bu_danh_muc_ca_nhan.js`: tạo bản riêng cho tài khoản chưa từng có; dời `transaction` / `budget` / `bill` (không thuộc nhà) đang trỏ vào khuôn sang bản riêng cùng tên. Mặc định chạy thử; `--apply --xac-nhan=<tên CSDL>` mới ghi. **Đã chạy trên Supabase 2026-11-17** (Chủ dự án xác nhận): bù 3 tài khoản, tạo 48 bản riêng, 0 tham chiếu cần dời; chạy lại báo 0 (luỹ đẳng).
- Test: `tests/unit/personal-categories.test.js` (12 ca), `tests/unit/bu-danh-muc-ca-nhan.test.js` (4 ca), `tests/unit/category.realtime.client.test.js` (sửa theo nghiệp vụ mới, 3 ca); Admin-web `categories.test.jsx` (+1 ca). Backend 1.227/1.252 (23 ca đỏ sẵn cần CSDL thật, trùng danh sách với mã gốc), Admin-web 292/292, lint sạch.
- Việc Client-app: Mục 53 `docs/superpowers/client-app/CAN-LAM/DANH_MUC_MAC_DINH_CHI_CHO_TAI_KHOAN_MOI.md`; ghi ở *Trao đổi* của `SYNC_DOCUMENTATION.md`.

## 31. Gỡ mã AI không nơi nào gọi (2026-12-12)

- Gỡ tuyến `/api/ai/ocr`, `/api/ai/classify/*` và `POST /api/ai/classify` (ứng dụng đọc hoá đơn và gợi ý danh mục ngay trên máy; Admin-web không gọi AI). Gỡ `features/ocr`, `features/dedup`, controller / routes phân loại, `ai.controller` / `ai.jobs` / `ai.service` / `ai.validation`, khung huấn luyện chưa viết.
- Gỡ `workers/ai.worker.js` và hai hàng đợi `aiClassify`, `ocrProcess` (không ai đẩy việc; worker vẫn tốn lệnh Redis). Gỡ sự kiện `ocr.completed` / `ocr.duplicate`.
- Giữ lại: trợ lý AI `/api/ai/chatbot/*`.
- Test: `tests/unit/ai.removed_code.test.js` (24 ca). Unit 1.190/1.216, 24 ca đỏ sẵn từ trước khi gỡ (truy hồi kho tri thức v2 và ca cần CSDL dùng chung).
- Phát hiện khi gọi thử đường Gemini của trợ lý (chưa sửa): lượt có công cụ luôn lỗi 400 vì thư viện `@google/generative-ai` gửi vai `function` mà API không còn nhận; câu thường có lúc quá 60 giây. Đường DeepSeek không liên quan.
- Cùng ngày: gỡ đường Gemini của trợ lý (và thư viện `@google/generative-ai`) và quyền miễn hạn mức của tài khoản quản trị. Trợ lý chỉ dùng DeepSeek; lỗi thì ứng dụng trả lời bằng AI trên máy. Unit 1.188/1.214, 24 ca đỏ cũ. Thay đổi nằm trong phạm vi chatbot đã đóng băng cho NCKH: các tag `nckh-*` không đổi, muốn đo trên mã mới thì cần tag mới.
- Cùng ngày: máy chủ thôi phân loại giao dịch ngân hàng. Gỡ `features/classify` (cả hai tầng từ khoá, độ giống từ và tầng Gemini), `modules/ai/config.js`, khối `gemini` trong `config/index.js`, biến `GEMINI_*` trong `.env.example`, tên mô hình và chữ Gemini trong dữ liệu mẫu. `bank.worker` ghi giao dịch chờ duyệt với danh mục trống. `bank.worker` vốn không được `index.js` nạp từ commit `8f96df92` (2026-10-03), nên hành vi của máy chủ đang chạy không đổi. Unit 1.184/1.210, 24 ca đỏ cũ. CSDL Supabase chưa đổi.

## 32. Bộ che thông tin trước khi gửi LLM: che trọn số định danh, không che nhầm số tiền (2026-12-13)

- Lỗi: luật số điện thoại khớp được giữa một dãy số dài, nên số tài khoản / CCCD chỉ bị che phần đuôi, lộ vài chữ số đầu; số tiền viết liền từ 9 chữ số bị che thành `[STK]`.
- Sửa ở `utils/masking.util.js` (chỉ trợ lý AI dùng hàm này). Quy tắc và giới hạn: `docs/AI/ChatbotAI.md`.
- Test: `tests/unit/pii.masker.money.test.js` (22 ca, đỏ 12 trước khi sửa). Unit 1.206/1.232, 24 ca đỏ sẵn từ trước, không thêm ca đỏ nào; 2 bỏ qua.

## 33. Trợ lý AI trả lời đúng điều được hỏi, thôi viết "Bước 1, 2, 3" (2026-12-22)

- **Hiện tượng:** câu nào cũng trả lời theo khuôn "Bước 1 — Nhận định & đồng cảm…", kể cả câu hỏi số liệu. Hỏi thử 12 câu với prompt cũ: 9 câu dính khuôn.
- **Nguyên nhân:** prompt mô tả khung tư vấn 3 bước như bố cục của mọi câu trả lời, kèm lời dặn luôn cá nhân hoá theo bản chụp tài chính.
- **Sửa prompt:** giữ khung 3 bước làm định hướng nội dung; thêm "Luật trả lời" theo loại câu hỏi, được ưu tiên hơn khung.
- **Không trả lời dạng các bước, trừ khi hướng dẫn thao tác trong ứng dụng hoặc người dùng xin chỉ từng bước** (khi đó đánh số 1, 2, 3): prompt cấm nhãn "Bước N" và câu dẫn cố định kiểu "Vài việc làm được ngay:"; `limits/step-label.filter.js` đổi nhãn "Bước N" đầu dòng thành "N." (giữ nguyên nội dung, chỉ tên bước của khung tư vấn mới bỏ cả số) trước khi truyền dòng và trong câu trả lời cũ của lịch sử.
- **Chống viết lặp** (`chatbot.service.js`): mô hình đã viết câu trả lời dài rồi mới gọi công cụ thì vòng sau được dặn chỉ viết phần bổ sung.
- **Hỏi thao tác trong ứng dụng:** luôn tra cứu kho tri thức trước khi trả lời; câu nói kho chưa có hướng dẫn không bị gắn nguồn.
- **Ngăn hướng dẫn dùng ứng dụng** (`rag/huong-dan-app/`, 15 tài liệu, 60 đoạn): soạn từ màn hình thật của Client-app, có chỉ mục riêng nên truy hồi của 34 tài liệu tài chính không đổi. Công cụ `tra_cuu_kien_thuc` thêm tham số `loai` (`kien_thuc` mặc định, `huong_dan_app`). `chatbot.huong-dan-app.test.js` đối chiếu mọi tên nút trong ngoặc kép với mã Client-app, nên app đổi tên nút là test đỏ.
- **Câu phải tính:** câu mở đầu chỉ nêu giả định; trước đó mô hình hay đoán sẵn một con số sai ở dòng đầu dù phép tính bên dưới đúng.
- **Phân nhóm 50/30/20:** "Hoá đơn" và "Hóa đơn" được coi là một; khoản chi chưa có danh mục báo riêng ở `uncategorized`, không tính là chi mong muốn.
- **Kiểm chứng:** `chatbot.step.label.test.js`, `chatbot.prompt.format.test.js`, `chatbot.service.deepseek.test.js`, `financial.snapshot.test.js`; hỏi thử qua dịch vụ AI thật bằng dữ liệu giả lập, bản cuối 58 lượt không còn nhãn "Bước N" đầu dòng; với tài liệu hướng dẫn giả, 10/10 lượt trả đủ thao tác theo thứ tự.
- **Còn lại:** Client-app đổi màn hình thì phải sửa ngăn hướng dẫn theo. Câu xin lời khuyên dài khoảng 200–350 từ, vẫn vượt mốc 180 từ đặt trong prompt.
