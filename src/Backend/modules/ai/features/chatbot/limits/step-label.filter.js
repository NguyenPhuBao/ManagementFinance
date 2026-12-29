/**
 * Đổi nhãn "Bước N" ở đầu dòng thành số thứ tự "N." trước khi gửi câu trả lời của trợ lý. Nội dung và thứ tự giữ nguyên,
 * nên hướng dẫn thao tác không mất gì. Riêng tên các bước của khung tư vấn (Nhận định, Phân tích…) bỏ cả số để không lộ khuôn.
 * Chỉ giữ chữ lại khi phần đầu dòng còn có thể là nhãn, các dòng khác đi thẳng.
 */

const MARKERS = '[ \\t]*(?:#{1,6}[ \\t]+|>[ \\t]*|[-*+][ \\t]+)*';
const SEP = '[—–:.)-]+';
// "**Bước 1:** …", "**Bước 1** — …", "**Bước 1**": phần in đậm đóng ngay trong nhãn.
const LABEL_BOLD_CLOSED = new RegExp(`^(${MARKERS})\\*\\*bước[ \\t]+(\\d+)[ \\t]*(?:${SEP}[ \\t]*)?\\*\\*[ \\t]*(?:${SEP}[ \\t]*)?`, 'i');
// "**Bước 1 — Tên**": phần in đậm còn mở, giữ lại dấu mở cho phần tên.
const LABEL_BOLD_OPEN = new RegExp(`^(${MARKERS})\\*\\*bước[ \\t]+(\\d+)[ \\t]*${SEP}[ \\t]*`, 'i');
// Không có dấu ngăn ("Bước 3 là…") thì là câu văn, trừ khi cả dòng chỉ có nhãn.
const LABEL_PLAIN = new RegExp(`^(${MARKERS})bước[ \\t]+(\\d+)[ \\t]*(?:${SEP}[ \\t]*|$)`, 'i');
const MAYBE_LABEL = new RegExp(`^${MARKERS}(?:#{0,6}|[-+]|\\*{0,2}(?:b|bư|bướ|bước(?:[ \\t]+(?:\\d+[ \\t]*[*—–:.) \\t-]*)?)?)?)$`, 'i');

// Khung tư vấn trong prompt; cần tối đa chừng này chữ sau nhãn để nhận ra.
const FRAME_NAME = /^(?:nhận định|đồng cảm|phân tích|nguyên nhân|hành động)/i;
const FRAME_NAME_CHARS = 11;

/** @returns {{ marker: string, number: string, bold: string, rest: string }|null} */
function parseLabel(line) {
  const open = LABEL_BOLD_CLOSED.test(line) ? null : LABEL_BOLD_OPEN.exec(line);
  const m = open || LABEL_BOLD_CLOSED.exec(line) || LABEL_PLAIN.exec(line);
  if (!m) return null;
  // Gạch đầu dòng nhường chỗ cho số; dấu tiêu đề và trích dẫn thì giữ.
  return { marker: m[1].replace(/[-*+][ \t]+/g, ''), number: m[2], bold: open ? '**' : '', rest: line.slice(m[0].length) };
}

/** Bộ lọc có trạng thái cho một lượt truyền dòng: `push(mẩu)` trả phần gửi được ngay, `flush()` trả phần còn giữ. */
function createStepLabelFilter() {
  let buffer = '';
  let atLineStart = true;
  let skipNewlines = false; // nhãn đứng một mình một dòng: nối số với dòng chữ kế tiếp

  const drain = (final) => {
    let out = '';
    while (buffer) {
      if (skipNewlines) {
        buffer = buffer.replace(/^\s+/, '');
        if (!buffer) break;
        skipNewlines = false;
      }
      const newline = buffer.indexOf('\n');
      const line = newline < 0 ? buffer : buffer.slice(0, newline);
      const complete = newline >= 0 || final;
      if (atLineStart) {
        if (!complete && MAYBE_LABEL.test(line)) break;
        const label = parseLabel(line);
        if (label) {
          if (!complete && label.rest.length < FRAME_NAME_CHARS) break;
          const number = FRAME_NAME.test(label.rest) ? '' : `${label.number}. `;
          out += label.marker + number + label.bold + label.rest;
          if (!label.rest.trim()) {
            buffer = newline < 0 ? '' : buffer.slice(newline + 1);
            skipNewlines = true;
            continue;
          }
        } else out += line;
      } else out += line;

      if (newline < 0) {
        buffer = '';
        atLineStart = false;
      } else {
        out += '\n';
        buffer = buffer.slice(newline + 1);
        atLineStart = true;
      }
    }
    return out;
  };

  return {
    push(text) { buffer += text; return drain(false); },
    flush() { return drain(true); },
  };
}

function normalizeStepLabels(text) {
  const filter = createStepLabelFilter();
  return filter.push(String(text || '')) + filter.flush();
}

module.exports = { createStepLabelFilter, normalizeStepLabels };
