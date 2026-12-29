/**
 * Unit Test — Ngăn "hướng dẫn dùng ứng dụng" của kho tri thức (rag/huong-dan-app, 2026-12-22).
 * Ngăn này có chỉ mục riêng để không làm lệch truy hồi của 34 tài liệu tài chính (rag/data). Chữ trong ngoặc kép ở nội
 * dung là tên nút, tên màn hình: phải có thật trong mã ứng dụng.
 */

const { describe, it } = require('node:test');
const assert = require('node:assert');
const fs = require('node:fs');
const path = require('node:path');
const LexicalKnowledgeSearch = require('../../modules/ai/features/chatbot/rag/lexical.search');
const ToolsExecutor = require('../../modules/ai/features/chatbot/tools/tools.executor');
const { financialToolsDeclarations, KNOWLEDGE_TOOL_NAME } = require('../../modules/ai/features/chatbot/tools/financial.tools');
const { buildSystemPrompt } = require('../../modules/ai/features/chatbot/prompts/advisor.system.prompt');

const DIR = LexicalKnowledgeSearch.APP_GUIDE_DIR;
const APP_LIB = path.join(__dirname, '../../../Client-app/lib');
const engine = new LexicalKnowledgeSearch({ dataDir: DIR });
const docs = engine.documents;

describe('Hướng dẫn dùng ứng dụng — nội dung', () => {
  it('1. Có tài liệu, đủ trường, cùng một nguồn trích dẫn', () => {
    assert.ok(docs.length >= 14, `chỉ có ${docs.length} tài liệu`);
    for (const d of docs) {
      assert.match(d.id, /^app_/, d.id);
      assert.strictEqual(d.source, 'Hướng dẫn sử dụng FlowMoney', d.id);
      assert.match(d.checkedAt, /^\d{4}-\d{2}-\d{2}$/, d.id);
      assert.ok(d.title && d.keywords.length >= 3, d.id);
    }
  });

  it('2. Mỗi đoạn tối đa 800 ký tự', () => {
    for (const c of engine.chunks) assert.ok(c.text.length <= 800, `${c.chunkId}: ${c.text.length}`);
  });

  it('3. Mọi tên nút, tên màn hình trong ngoặc kép đều có trong mã ứng dụng', { skip: !fs.existsSync(APP_LIB) }, () => {
    const files = fs.readdirSync(APP_LIB, { recursive: true }).filter((f) => f.endsWith('.dart') && !f.endsWith('.g.dart'));
    const app = files.map((f) => fs.readFileSync(path.join(APP_LIB, f), 'utf8')).join('\n').normalize('NFC').toLowerCase();
    const missing = [];
    for (const d of docs) for (const [, label] of d.content.matchAll(/"([^"]+)"/g)) if (!app.includes(label.normalize('NFC').toLowerCase())) missing.push(`${d.id}: ${label}`);
    assert.deepStrictEqual(missing, []);
  });

  it('4. Không nêu tên nhà cung cấp AI', () => {
    for (const d of docs) assert.doesNotMatch(d.content, /deepseek|gemini|openai|gemma/i, d.id);
  });
});

describe('Hướng dẫn dùng ứng dụng — truy hồi', () => {
  const CASES = [
    ['tạo ngân sách', 'app_ngan_sach', /Tạo ngân sách mới/],
    ['Trong app này bấm vào đâu để tạo ngân sách?', 'app_ngan_sach', /Tạo ngân sách mới/],
    ['xoá ngân sách', 'app_ngan_sach', /vuốt/i],
    ['thêm giao dịch chi tiêu', 'app_giao_dich', /Thêm giao dịch/],
    ['sửa giao dịch đã ghi', 'app_giao_dich', /Sửa giao dịch/],
    ['chuyển tiền giữa hai ví', 'app_giao_dich', /Chuyển khoản/],
    ['quét hoá đơn bằng camera', 'app_quet_va_noi', /Chụp ảnh/],
    ['nhập giao dịch bằng giọng nói', 'app_quet_va_noi', /Nói/],
    ['thêm ví mới', 'app_vi', /Thêm ví mới/],
    ['tạo mục tiêu tiết kiệm', 'app_muc_tieu', /Thêm mục tiêu mới/],
    ['rút tiền khỏi mục tiêu', 'app_muc_tieu', /Rút khỏi mục tiêu/],
    ['tạo hoá đơn định kỳ', 'app_hoa_don', /Thêm Hóa Đơn/],
    ['thanh toán hóa đơn', 'app_hoa_don', /Thanh toán/],
    ['ghi khoản cho vay', 'app_vay_no', /Chiều tiền/],
    ['tạo danh mục', 'app_danh_muc', /Tạo danh mục con/],
    ['xuất báo cáo PDF', 'app_phan_tich_bao_cao', /Xem trước báo cáo/],
    ['xuất ra excel', 'app_phan_tich_bao_cao', /Xem trước báo cáo/],
    ['mời thành viên vào nhà', 'app_nha_minh', /Mời thành viên/],
    ['tắt thông báo', 'app_thong_bao', /Cài đặt thông báo/],
    ['đổi mật khẩu', 'app_tai_khoan_bao_mat', /Đổi mật khẩu/],
    ['đặt mã PIN khoá ứng dụng', 'app_tai_khoan_bao_mat', /Khoá FlowMoney/],
    ['nâng cấp premium', 'app_premium', /Nâng cấp/],
    ['tắt trợ lý online', 'app_tro_ly_ai', /Trợ lý online/],
  ];
  for (const [q, id, text] of CASES) {
    it(`${q} -> ${id}`, () => {
      const hits = engine.search(q, 3); // công cụ gửi cả ba đoạn cho mô hình
      const ketQua = `kết quả: ${hits.map((r) => r.chunkId).join(', ') || '(rỗng)'}`;
      assert.strictEqual(hits[0]?.id, id, ketQua);
      assert.ok(hits.some((h) => h.id === id && text.test(h.content)), ketQua);
    });
  }
});

describe('Công cụ tra cứu chọn đúng ngăn', () => {
  const exec = new ToolsExecutor();

  it('1. loai = huong_dan_app: chỉ trả đoạn hướng dẫn ứng dụng', () => {
    const r = exec.searchKnowledge({ query: 'tạo ngân sách', loai: 'huong_dan_app' });
    assert.ok(r.results.length > 0 && r.results.every((x) => x.chunkId.startsWith('app_')));
    assert.strictEqual(r.results[0].citation, '[Nguồn: Hướng dẫn sử dụng FlowMoney]');
    assert.ok(exec.lastRetrieval.chunkIds[0].startsWith('app_'));
  });

  it('2. Không ghi loai hoặc loai lạ: tra kiến thức tài chính, không lẫn hướng dẫn ứng dụng', () => {
    for (const loai of [undefined, 'kien_thuc', 'gì đó']) {
      const r = exec.searchKnowledge({ query: 'cách lập ngân sách 50/30/20', loai });
      assert.ok(r.results.length > 0 && r.results.every((x) => !x.chunkId.startsWith('app_')), String(loai));
    }
  });

  it('3. Khai báo công cụ và prompt cùng nói về hai ngăn; hỏi cách dùng ứng dụng nằm trong phạm vi', () => {
    const tool = financialToolsDeclarations.find((t) => t.name === KNOWLEDGE_TOOL_NAME);
    assert.deepStrictEqual(tool.parameters.properties.loai.enum, ['kien_thuc', 'huong_dan_app']);
    const p = buildSystemPrompt(null);
    assert.match(p, /loai = "huong_dan_app"/);
    assert.match(p, /ứng dụng có làm được việc nào đó không/);
    assert.match(p.slice(p.indexOf('- Phạm vi:'), p.indexOf('- Chỉ từ chối')), /cách dùng ứng dụng FlowMoney/);
  });
});
