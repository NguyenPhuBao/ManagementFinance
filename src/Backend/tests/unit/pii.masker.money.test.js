/**
 * Bộ che thông tin cá nhân trước khi gửi LLM: che trọn số tài khoản / CCCD / số điện thoại,
 * và không che nhầm số tiền. Mọi số dưới đây là số giả.
 */

const { describe, it, beforeEach, afterEach } = require('node:test');
const assert = require('node:assert');

const { maskTransactionDescription: mask } = require('../../utils/masking.util');
const ChatbotService = require('../../modules/ai/features/chatbot/chatbot.service');
const ToolsExecutor = require('../../modules/ai/features/chatbot/tools/tools.executor');
const { CircuitBreaker } = require('../../modules/ai/features/chatbot/resilience/circuit-breaker');

describe('Che thông tin: số tiền được giữ nguyên', () => {
  const giuNguyen = [
    'Tôi muốn để dành 150000000 đồng',
    'Tôi muốn mua nhà 2000000000',
    'Lương của tôi là 123456789 vnd',
    'Trong tài khoản của tôi còn 150000000 đồng',
    'Nhận thưởng 1090000000đ',
  ];
  for (const cau of giuNguyen) {
    it(cau, () => assert.strictEqual(mask(cau), cau));
  }

  it('một câu có cả số tiền và số tài khoản thì chỉ che số tài khoản', () => {
    assert.strictEqual(
      mask('chuyển 150000000 vào stk 1903123456789'),
      'chuyển 150000000 vào stk [STK]',
    );
  });

  it('số tiền đứng sau một số điện thoại đã che vẫn được giữ', () => {
    assert.strictEqual(mask('sđt 0912345678 nhận 150000000'), 'sđt [SĐT] nhận 150000000');
  });
});

describe('Che thông tin: dãy số định danh được che trọn', () => {
  const caChe = [
    ['số tài khoản chứa chữ số 0 ở giữa', 'số 1903123456789', 'số [STK]'],
    ['CCCD bắt đầu bằng 00', 'số 001203012345', 'số [CCCD]'],
    ['tài khoản tận cùng 000 đứng sau STK', 'STK: 1234567000', 'STK: [STK]'],
    ['có tên ngân hàng chen giữa', 'stk vietcombank 1234567000', 'stk vietcombank [STK]'],
    ['số tài khoản rồi mới tới chữ đồng', 'số tài khoản là 1900000000 đồng', 'số tài khoản là [STK] đồng'],
    ['CMND tận cùng 000', 'cmnd 123456000', 'cmnd [STK]'],
    ['dãy không rõ là tiền', 'mã 1234567891', 'mã [STK]'],
    ['điện thoại viết 84 không có dấu cộng', 'gọi 84912345000', 'gọi [STK]'],
  ];
  for (const [ten, vao, ra] of caChe) {
    it(ten, () => assert.strictEqual(mask(vao), ra));
  }

  it('dãy rất dài không lộ chữ số nào', () => {
    assert.doesNotMatch(mask('12345670912345678'), /\d/);
  });

  for (const sdt of ['0912345678', '+84912345678', '0912 345 678', '0912.345.678']) {
    it(`số điện thoại ${sdt}`, () => assert.strictEqual(mask(`gọi ${sdt} nhé`), 'gọi [SĐT] nhé'));
  }
});

describe('Che thông tin: dữ liệu thực sự tới mô hình và từ công cụ', () => {
  let savedKey;
  beforeEach(() => {
    savedKey = process.env.DEEPSEEK_API_KEY;
    process.env.DEEPSEEK_API_KEY = 'k';
  });
  afterEach(() => {
    if (savedKey === undefined) delete process.env.DEEPSEEK_API_KEY;
    else process.env.DEEPSEEK_API_KEY = savedKey;
  });

  it('tin gửi mô hình còn số tiền, không còn số tài khoản và CCCD', async () => {
    const svc = new ChatbotService();
    svc.snapshotService = { generateSnapshot: async () => null };
    svc._getUserName = async () => '';
    svc.breaker = new CircuitBreaker({ failureThreshold: 2, cooldownPeriodMs: 60000, windowMs: 60000 });
    const requests = [];
    svc.deepseekStream = async function* (args) {
      requests.push(args);
      yield { type: 'text', text: 'ok' };
      yield { type: 'done', finishReason: 'stop', toolCalls: [], usage: { prompt_tokens: 1, completion_tokens: 1 } };
    };

    await svc.chatStream({
      message: 'Tôi muốn để dành 150000000 đồng, stk 1903123456789',
      history: [{ role: 'user', text: 'cccd 001203012345, lương 120000000' }, { role: 'model', text: 'vâng' }],
      idaccount: 5,
      onChunk: () => {},
      onDone: () => {},
    });

    const guiDi = requests[0].messages.map((m) => m.content).join('\n');
    assert.match(guiDi, /150000000 đồng/);
    assert.match(guiDi, /lương 120000000/);
    assert.match(guiDi, /stk \[STK\]/);
    assert.match(guiDi, /cccd \[CCCD\]/);
    assert.doesNotMatch(guiDi, /1903|001203/);
  });

  it('ghi chú giao dịch mà công cụ trả cho mô hình theo cùng luật', () => {
    const [row] = new ToolsExecutor().sanitizeTransactionList([
      { idtran: '1', amount: -150000000, type: 'Transaction', category: { name_category: 'Nhà', classify: 'Chi' }, note: 'Cọc 150000000 vào stk 1903123456789' },
    ]);
    assert.strictEqual(row.note, 'Cọc 150000000 vào stk [STK]');
  });
});
