/**
 * Phần AI không nơi nào gọi đã được gỡ: OCR và phân loại qua HTTP (ứng dụng đọc hoá đơn và gợi ý danh mục
 * ngay trên máy), worker hàng đợi AI không ai đẩy việc. Máy chủ cũng không phân loại giao dịch ngân hàng nữa
 * và không còn Gemini (2026-12-12). Còn lại: trợ lý AI.
 */
const { describe, it, before, after } = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const path = require('path');
const express = require('express');

const root = path.join(__dirname, '../..');

describe('Tuyến /api/ai sau khi gỡ mã thừa', () => {
  let server;
  let base;
  const saved = new Map();

  function stub(modulePath, exports) {
    const resolved = require.resolve(modulePath);
    saved.set(resolved, require.cache[resolved]);
    require.cache[resolved] = { id: resolved, filename: resolved, loaded: true, exports };
  }

  before(async () => {
    const chatbot = express.Router();
    chatbot.post('/chat/stream', (req, res) => res.json({ ok: true }));
    stub('../../middleware/auth', { authenticate: (req, res, next) => next() });
    stub('../../modules/ai/features/chatbot/chatbot.routes', chatbot);
    const routerPath = require.resolve('../../api/ai.routes');
    delete require.cache[routerPath];
    const app = express();
    app.use(express.json());
    app.use('/ai', require(routerPath));
    server = app.listen(0);
    await new Promise((r) => server.once('listening', r));
    base = `http://127.0.0.1:${server.address().port}/ai`;
  });

  after(() => {
    server?.close();
    for (const [resolved, cached] of saved) {
      if (cached) require.cache[resolved] = cached;
      else delete require.cache[resolved];
    }
    delete require.cache[require.resolve('../../api/ai.routes')];
  });

  const post = (p) =>
    fetch(base + p, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{}' });

  it('tuyến trợ lý AI mà ứng dụng dùng vẫn còn', async () => {
    assert.strictEqual((await post('/chatbot/chat/stream')).status, 200);
  });

  for (const p of ['/ocr', '/ocr/parse', '/classify', '/classify/single', '/classify/batch', '/classify/feedback', '/classify/transaction']) {
    it(`POST ${p} trả 404`, async () => {
      assert.strictEqual((await post(p)).status, 404);
    });
  }
});

describe('Mã AI không nơi nào gọi không còn trong kho', () => {
  for (const f of [
    'modules/ai/ai.service.js',
    'modules/ai/ai.jobs.js',
    'modules/ai/ai.controller.js',
    'modules/ai/ai.validation.js',
    'modules/ai/features/ocr',
    'modules/ai/features/dedup',
    'modules/ai/features/classify',
    'modules/ai/config.js',
    'modules/ai/llm',
    'modules/ai/prompts',
    'workers/ai.worker.js',
  ]) {
    it(f, () => assert.strictEqual(fs.existsSync(path.join(root, f)), false));
  }

  it('không còn hàng đợi AI và sự kiện OCR', () => {
    const read = (f) => fs.readFileSync(path.join(root, f), 'utf8');
    assert.doesNotMatch(read('core/queue.js'), /aiClassify|ocrProcess/);
    assert.doesNotMatch(read('index.js'), /ai\.worker/);
    assert.doesNotMatch(read('core/socket.js'), /ocr\.(completed|duplicate)/);
    assert.doesNotMatch(read('modules/notification/notification.service.js'), /ocr\.(completed|duplicate)/);
  });
});

describe('Không còn Gemini ở máy chủ', () => {
  it('mã, cấu hình mẫu và dữ liệu mẫu không nhắc Gemini', () => {
    const skip = new Set(['node_modules', 'tests', 'generated', '.codegraph', 'coverage']);
    const found = [];
    (function walk(dir) {
      for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
        const full = path.join(dir, e.name);
        if (e.isDirectory()) {
          if (!skip.has(e.name)) walk(full);
        } else if (/\.(js|json|sql|prisma)$|^\.env\.example$/.test(e.name) && e.name !== 'package-lock.json') {
          if (/gemini/i.test(fs.readFileSync(full, 'utf8'))) found.push(path.relative(root, full));
        }
      }
    })(root);
    assert.deepStrictEqual(found, []);
  });
});

describe('Giao dịch ngân hàng không qua phân loại AI', () => {
  const saved = new Map();
  const published = [];
  let processSepayTransaction;

  function stub(modulePath, exports) {
    const resolved = require.resolve(modulePath);
    saved.set(resolved, require.cache[resolved]);
    require.cache[resolved] = { id: resolved, filename: resolved, loaded: true, exports };
  }

  before(() => {
    // Nạp bank.worker mà không mở kết nối Redis / CSDL.
    stub('ioredis', class {});
    stub('bullmq', { Worker: class { on() {} } });
    stub('../../config/db', { prisma: {} });
    stub('../../core/event-bus', { publish: async (name, data) => { published.push({ name, data }); } });
    stub('../../core/socket', {});
    delete require.cache[require.resolve('../../workers/bank.worker')];
    ({ processSepayTransaction } = require('../../workers/bank.worker'));
  });

  after(() => {
    for (const [resolved, cached] of saved) {
      if (cached) require.cache[resolved] = cached;
      else delete require.cache[resolved];
    }
    delete require.cache[require.resolve('../../workers/bank.worker')];
  });

  it('giao dịch vẫn được ghi chờ duyệt, chưa gán danh mục, và báo cho người dùng', async () => {
    let created = null;
    let classified = 0;
    const prismaClient = {
      bank_account: {
        findFirst: async () => ({ id_bank_account: 'b1', idaccount: 'u1', bank_name: 'MB', account_number: '0123456789', balance: 100000 }),
        update: async () => ({}),
      },
      transaction: {
        findFirst: async () => null,
        create: async ({ data }) => { created = data; return data; },
      },
      wallet: { findFirst: async () => ({ idwallet: 'w1' }), update: async () => ({}) },
    };

    const result = await processSepayTransaction({
      txData: { bank_tran_id: 't1', account_number: '0123456789', amount: 45000, transfer_type: 'debit', note: 'GRAB 45000' },
      prismaClient,
      classifyService: { classifySingle: async () => { classified += 1; return { category_id: 'c1', category_name: 'Di chuyển' }; } },
    });

    assert.strictEqual(result.status, 'created');
    assert.strictEqual(classified, 0);
    assert.strictEqual(created.idcategory, null);
    assert.strictEqual(created.status, 'Pending');
    assert.strictEqual(created.amount, -45000);
    assert.strictEqual(result.newBalance, 55000);
    assert.ok(published.some((e) => e.name === 'bank_transaction.pending'));
  });
});
