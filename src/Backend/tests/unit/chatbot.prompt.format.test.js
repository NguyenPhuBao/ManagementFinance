/**
 * Unit Test — Prompt của trợ lý: phạm vi câu hỏi và cách trình bày công thức (PO 2026-11-09).
 * Ứng dụng hiển thị chữ thuần nên LaTeX ($$\frac{..}{..}$$) hiện nguyên ký hiệu, người dùng không đọc được.
 */

const { describe, it } = require('node:test');
const assert = require('node:assert');
const { buildSystemPrompt } = require('../../modules/ai/features/chatbot/prompts/advisor.system.prompt');

const p = buildSystemPrompt(null);

describe('Prompt — phạm vi câu hỏi', () => {
  it('1. Câu liên quan gián tiếp tới tài chính (công thức, bài toán, công thức bảng tính) là hợp lệ', () => {
    assert.match(p, /gián tiếp/);
    assert.match(p, /công thức/i);
    assert.match(p, /Excel/);
  });

  it('2. Bài tập chỉ bị từ chối khi không liên quan tài chính; viết mã lập trình vẫn ngoài phạm vi', () => {
    assert.match(p, /bài tập không liên quan tài chính/);
    assert.match(p, /viết mã lập trình/);
  });

  it('3. Đầu tư và giá thị trường thuộc phạm vi: vẫn trả lời, không khuyên mua bán một mã cụ thể (PO duyệt câu chữ 2026-11-09)', () => {
    assert.match(p, /Phạm vi: mọi câu hỏi về tiền của người dùng \(.*đầu tư\)/);
    assert.match(p, /cổ phiếu, vàng, ngoại tệ, tiền số, phái sinh/);
    assert.match(p, /không có giá theo thời gian thực/);
    assert.match(p, /không khuyên mua bán một mã cụ thể/);
    assert.match(p, /Chỉ từ chối yêu cầu không liên quan tới tiền/);
    assert.ok(!p.includes('Chỉ hỗ trợ tài chính cá nhân của người dùng (thu chi, ngân sách, mục tiêu, hóa đơn, vay nợ, tiết kiệm)'), 'còn câu phạm vi cũ thiếu đầu tư');
  });

  it('4. Câu được AI xác nhận thuộc phạm vi thì bản dặn ghi kèm lý do và dặn không từ chối; câu thường thì không có dòng này', () => {
    const coXacNhan = buildSystemPrompt(null, { scopeNote: 'bài toán lãi suất là chuyện tiền' });
    assert.match(coXacNhan, /XÁC NHẬN PHẠM VI/);
    assert.match(coXacNhan, /bài toán lãi suất là chuyện tiền/);
    assert.match(coXacNhan, /không từ chối/i);
    assert.ok(!p.includes('XÁC NHẬN PHẠM VI'));
  });
});

describe('Prompt — cách trình bày công thức', () => {
  it('1. Cấm LaTeX và nêu đích danh các ký hiệu không hiển thị được', () => {
    assert.match(p, /LaTeX/);
    for (const k of ['$$', '\\frac', '\\text', '\\times']) assert.ok(p.includes(k), k);
  });

  it('2. Có ví dụ công thức viết bằng chữ trên một dòng, dùng ký hiệu thường', () => {
    assert.match(p, /Số tháng quỹ khẩn cấp = .+ ÷ .+/);
    assert.match(p, /mũ/);
  });
});

// Lỗi 2026-12-22: mô hình chép tên các bước của khung tư vấn ra màn hình ("Bước 1 — Nhận định & đồng cảm") ở mọi loại câu hỏi.
describe('Prompt — khung tư vấn là định hướng, câu trả lời bám câu hỏi', () => {
  const khung = p.slice(p.indexOf('KHUNG TƯ VẤN 3 BƯỚC'), p.indexOf('LUẬT TRẢ LỜI'));
  const luat = p.slice(p.indexOf('LUẬT TRẢ LỜI'), p.indexOf('PHẠM VI & ĐỘ DÀI'));

  it('1. Khung 3 bước vẫn còn đủ, ghi rõ là định hướng nội dung chứ không phải bố cục', () => {
    for (const b of ['Bước 1: Nhận định & Đồng cảm', 'Bước 2: Phân tích nguyên nhân & Tác động', 'Bước 3: 2-3 Hành động cụ thể']) {
      assert.ok(khung.includes(b), b);
    }
    assert.match(khung, /KHÔNG phải bố cục/);
    assert.match(khung, /xin lời khuyên/);
  });

  it('2. Luật trả lời được ưu tiên hơn khung, trả lời thẳng trước, cấm viết tên bước, kể cả khi lịch sử có', () => {
    assert.match(luat, /ưu tiên hơn khung/);
    assert.match(luat, /Câu đầu tiên trả lời thẳng/);
    assert.match(luat, /Không trả lời dạng các bước/);
    assert.match(luat, /Không dùng một khuôn cố định/);
    assert.match(luat, /lịch sử/);
  });

  it('3. Có luật riêng cho từng loại câu hỏi', () => {
    for (const loai of ['Hỏi số liệu', 'Hỏi kiến thức', 'Hỏi cách làm', 'Hỏi thao tác trong ứng dụng', 'Xin lời khuyên']) {
      assert.ok(luat.includes(loai), loai);
    }
  });

  it('3a. Hướng dẫn thao tác được đánh số theo thứ tự, giữ đủ thao tác; chưa có tài liệu thì không đoán', () => {
    const dong = luat.split('\n').find((d) => d.startsWith('- Hỏi thao tác trong ứng dụng'));
    assert.match(dong, /LUÔN gọi công cụ tra_cuu_kien_thuc trước/);
    assert.match(p.slice(p.indexOf('TRA CỨU KIẾN THỨC')), /cách thao tác trong ứng dụng/);
    assert.match(dong, /đánh số 1, 2, 3/);
    assert.match(dong, /đủ thao tác/);
    assert.match(dong, /không đoán tên nút/);
  });

  it('3b2. Câu phải tính mở đầu bằng giả định, không có con số kết quả ở câu đầu', () => {
    const dong = luat.split('\n').find((d) => d.startsWith('- Câu phải tính'));
    assert.match(dong, /Câu đầu tiên bắt đầu bằng "Giả định"/);
    assert.match(dong, /không viết "khoảng \.\.\. đồng"/);
  });

  it('3b. Câu phải tính thì tính trước, kết quả nêu sau; gọi công cụ xong mới viết', () => {
    assert.match(luat, /không nêu kết quả trước khi tính/);
    assert.match(luat, /gọi công cụ TRƯỚC khi viết/);
  });

  it('4. Bản chụp chỉ dùng khi câu hỏi cần, không ép cá nhân hoá mọi câu', () => {
    const coBanChup = buildSystemPrompt({ financialHealthScore: 54 });
    assert.match(coBanChup, /Chỉ dùng bản chụp này khi câu hỏi cần/);
    assert.ok(!coBanChup.includes('Hãy sử dụng bức tranh tài chính trên để cá nhân hóa lời khuyên'));
  });
});
