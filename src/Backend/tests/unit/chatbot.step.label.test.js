/**
 * Unit Test — Đổi nhãn "Bước N" trong câu trả lời của trợ lý thành số thứ tự (yêu cầu 2026-12-22).
 * Hướng dẫn thao tác cần thứ tự nên không được mất số hay nội dung; tên các bước của khung tư vấn thì bỏ cả số.
 */
const { describe, it } = require('node:test');
const assert = require('node:assert');
const { createStepLabelFilter, normalizeStepLabels } = require('../../modules/ai/features/chatbot/limits/step-label.filter');

/** Đưa cả chuỗi qua bộ lọc theo từng mẩu `n` ký tự như lúc truyền dòng. */
function stream(text, n) {
  const f = createStepLabelFilter();
  let out = '';
  for (let i = 0; i < text.length; i += n) out += f.push(text.slice(i, i + n));
  return out + f.flush();
}

const CASES = [
  // Hướng dẫn, phép tính: giữ thứ tự bằng số, giữ đủ nội dung.
  ['Bước 1: Mở tab Ngân sách\nBước 2: Bấm nút thêm', '1. Mở tab Ngân sách\n2. Bấm nút thêm'],
  ['Bước 1 — Trừ bảo hiểm: 2.625.000', '1. Trừ bảo hiểm: 2.625.000'],
  ['**Bước 1:** Ghi thu nhập', '1. Ghi thu nhập'],
  ['**Bước 2 – Đặt hạn mức**\nChọn danh mục.', '2. **Đặt hạn mức**\nChọn danh mục.'],
  ['### Bước 3. Đặt hạn mức', '### 3. Đặt hạn mức'],
  ['- Bước 1: Ghi lại\n- bước 2: So sánh', '1. Ghi lại\n2. So sánh'],
  ['Bước 1\nTính lãi', '1. Tính lãi'],
  ['**Bước 1**\n\nMở ứng dụng', '1. Mở ứng dụng'],
  ['Bước 1: Mở', '1. Mở'],
  // Tên các bước của khung tư vấn: bỏ cả số, không để lộ khuôn.
  ['**Bước 1 — Nhận định & đồng cảm**\nMua sắm tăng.', '**Nhận định & đồng cảm**\nMua sắm tăng.'],
  ['Bước 2 - Phân tích & tác động\nX', 'Phân tích & tác động\nX'],
];

describe('Đổi nhãn "Bước N"', () => {
  it('1. Đổi đủ kiểu nhãn đầu dòng, kết quả như nhau dù mẩu chữ bị cắt ở đâu', () => {
    for (const [vao, ra] of CASES) {
      for (const n of [1, 2, 3, 5, 7, 1000]) assert.strictEqual(stream(vao, n), ra, `${JSON.stringify(vao)} mẩu ${n}`);
      assert.strictEqual(normalizeStepLabels(vao), ra);
    }
  });

  it('2. Không đụng chữ thường: "bước" giữa câu, "Bước đầu", danh sách số, dòng nguồn, số tiền', () => {
    const giu = 'Bước đầu tiên là ghi thu nhập.\n1. Ghi lại\n**Lãi:** 6.000.000 đồng\nxem bước 3: quy tắc\n- Ăn uống\n\n[Nguồn: CFPB]';
    for (const n of [1, 4, 1000]) assert.strictEqual(stream(giu, n), giu);
  });

  it('3. Không giữ chữ lại khi dòng chắc chắn không phải nhãn', () => {
    const f = createStepLabelFilter();
    assert.strictEqual(f.push('Xin '), 'Xin ');
    assert.strictEqual(f.push('chào'), 'chào');
  });
});
