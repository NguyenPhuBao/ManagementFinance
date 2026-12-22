# KIẾN TRÚC HỆ THỐNG AI — MANAGEMENTFINANCE (FLOWMONEY)

> **Phiên bản:** 3.0 (2026-12-12). Máy chủ chỉ còn trợ lý AI; đọc hoá đơn và gợi ý danh mục làm trên điện thoại.
> **Mô hình đám mây:** DeepSeek V4.1 Flash, mã gọi `deepseek-flash`.

---

## 1. Sơ đồ Mermaid (dán vào Mermaid trong draw.io)

```mermaid
flowchart TB
  classDef client fill:#EFF6FF,stroke:#3B82F6,stroke-width:2px,color:#1E3A8A;
  classDef edge fill:#EDE9FE,stroke:#8B5CF6,stroke-width:2px,color:#5B21B6;
  classDef gateway fill:#FEF3C7,stroke:#D97706,stroke-width:2px,color:#78350F;
  classDef service fill:#DCFCE7,stroke:#16A34A,stroke-width:2px,color:#064E3B;
  classDef cloud fill:#F1F5F9,stroke:#64748B,stroke-width:2px,color:#0F172A;

  subgraph CLIENT["📱 Ứng dụng di động (Flutter)"]
    direction LR
    LOCAL_DB[("Dữ liệu tài chính<br/>trên máy")]:::client
    EDGE_AI["<b>AI trên máy</b><br/>Trợ lý, đọc hoá đơn, gợi ý danh mục,<br/>dự báo và gợi ý ngân sách"]:::edge
    LOCAL_DB <--> EDGE_AI
  end

  subgraph BACKEND["☁️ Máy chủ (Node.js)"]
    direction TB
    GATEWAY["<b>Cổng trợ lý AI</b><br/>Xác thực · quyền gói · giới hạn lượt và chi phí · che dữ liệu nhạy cảm"]:::gateway
    ASSISTANT["<b>Trợ lý tài chính trực tuyến</b><br/>Ảnh chụp tài chính ẩn danh · công cụ tra cứu · kho kiến thức"]:::service
    GATEWAY --> ASSISTANT
  end

  LLM["<b>DeepSeek V4.1 Flash</b><br/>deepseek-flash"]:::cloud

  CLIENT -->|"Câu hỏi (HTTPS)"| GATEWAY
  ASSISTANT -->|"Khoá nằm ở máy chủ"| LLM
  ASSISTANT -.->|"Lỗi hoặc thiếu khoá: báo dự phòng"| EDGE_AI
```

---

## 2. Sơ đồ PlantUML (dán vào PlantUML trong draw.io)

```plantuml
@startuml
skinparam backgroundColor #FFFFFF
skinparam roundCorner 10
skinparam defaultFontName Arial
skinparam shadowing false

package "Ứng dụng di động (Flutter)" #EFF6FF {
  database "Dữ liệu tài chính\ntrên máy" as LocalDB #DBEAFE
  component "<b>AI trên máy</b>\nTrợ lý, đọc hoá đơn, gợi ý danh mục,\ndự báo và gợi ý ngân sách" as EdgeAI #EDE9FE
  LocalDB <--> EdgeAI
}

package "Máy chủ (Node.js)" #F8FAFC {
  component "<b>Cổng trợ lý AI</b>\nXác thực, quyền gói, giới hạn, che dữ liệu" as Gateway #FEF3C7
  component "<b>Trợ lý tài chính trực tuyến</b>\nẢnh chụp tài chính, công cụ, kho kiến thức" as Chat #DCFCE7
  Gateway --> Chat
}

cloud "<b>DeepSeek V4.1 Flash</b>\n(deepseek-flash)" as LLM #E2E8F0

EdgeAI --> Gateway : Câu hỏi (HTTPS)
Chat --> LLM : Phân tích và trả lời
Chat ..> EdgeAI : Lỗi: báo dự phòng

@enduml
```

---

## 3. Ý nghĩa

1. **Trên điện thoại:** AI chạy được khi mất mạng, gồm trợ lý (Gemma), đọc hoá đơn, gợi ý danh mục và các hệ luật dự báo, gợi ý, tái phân bổ ngân sách.
2. **Trên máy chủ:** chỉ có trợ lý trực tuyến. Máy chủ giữ khoá, kiểm quyền và giới hạn, che dữ liệu nhạy cảm trước khi gửi đi.
3. **Khi dịch vụ AI đám mây gặp sự cố:** máy chủ báo dự phòng và ứng dụng trả lời bằng AI trên máy. Không có nhà cung cấp đám mây thứ hai.
