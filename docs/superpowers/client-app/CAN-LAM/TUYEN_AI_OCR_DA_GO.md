# Máy chủ đã gỡ tuyến OCR và phân loại (2026-12-12)

Backend không còn `POST /api/ai/ocr`, `POST /api/ai/ocr/parse`, `/api/ai/classify/*` (gọi vào trả 404), và không còn phát hai sự kiện Socket.io `ocr.completed`, `ocr.duplicate`. Mã ứng dụng hiện tại không gọi các tuyến này nên không vỡ gì.

**Việc nên làm (không gấp):** bỏ hai nhánh `ocr.completed` / `ocr.duplicate` trong `lib/core/realtime/realtime_event.dart` và phần xử lý đi kèm, vì sẽ không bao giờ nhận được.

Máy chủ cũng không còn gợi ý danh mục cho giao dịch ngân hàng: giao dịch chờ duyệt có `idcategory` là `null`, người dùng tự chọn khi duyệt. Ứng dụng vốn phải xử lý được giá trị này, nên không cần sửa.

Trợ lý AI `/api/ai/chatbot/chat/stream` giữ nguyên.

## Máy chủ không còn Gemini (2026-12-12)

Trợ lý trực tuyến chỉ dùng DeepSeek V4.1 Flash; lỗi thì máy chủ trả `done{fallback}` như cũ, nên ứng dụng không phải đổi gì.

**Việc nên làm (không gấp):** sửa các chú thích còn ghi "Gemini" trong `lib/features/ai_chat/`, `lib/features/ai_edge/domain/`, tên ca trong test tương ứng, và mô tả chatbot trong `docs/AI_AGENT_ARCHITECTURE.md`. Đây chỉ là chữ, không đụng hành vi.
