/// A5 — `boQuaAiNhinAnh`: số tổng luật tự đứng được (phép chốt không có số mô hình điền đúng nó) thì màn Quét BỎ lượt
/// Gemma nhìn ảnh (18–38 s CPU) — người dùng chọn 2026-12-11 vì quét mất 25–30 s trên OnePlus. Sai ở đây là điền sẵn số
/// luật mà không lượt AI nào nhìn lại — nên bất biến chính: trên mọi tờ thật, hàm trả `true` thì số luật ĐÚNG đáp án.
library;

import 'package:flowmoney/features/transaction/domain/chot_tong_quet.dart';
import 'package:flowmoney/features/transaction/domain/doc_anh_quet.dart';
import 'package:flutter_test/flutter_test.dart';

import 'hoa_don_quet_that_du_lieu.dart';
import 'hoa_don_quet_that_test.dart' show kDapAnQuet;
import 'hoa_don_so_cach_ngan_test.dart' show kLotteriaMayAo, kLotteriaMoiSoCach;
import 'hoa_don_that_du_lieu.dart';

/// Đáp án 15 tờ buổi 08/10 (`hoa_don_that_test.dart`, nhóm "tổng — luật"). R15 lấy *Tổng tiền* như quy ước 08/10.
const Map<String, int> kDapAnThat = {
  'R01': 262000, 'R02': 158000, 'R03': 217500, 'R04': 55500, 'R05': 57000, 'R06': 76872, 'R07': 44700, 'R08': 75700,
  'R10': 45000, 'R11': 79243, 'R12': 300240, 'R13': 72127, 'R14': 44745, 'R15': 32160, 'R16': 36000,
};

void main() {
  final luc = DateTime(2026, 10, 21, 14);

  test('33 lượt chữ OCR thật: hàm nói "bỏ AI" thì số luật đúng đáp án — 0 tờ bỏ AI mà sai', () {
    final bo = <String>[];
    for (final (ten, chu, dapAn) in [
      ('quet', kHoaDonQuetRealme, kDapAnQuet),
      ('08/10', kHoaDonThat, kDapAnThat),
    ]) {
      for (final e in dapAn.entries) {
        final van = chu[e.key]!;
        final luat = docAnhQuet(vanBan: van, luc: luc).soTien;
        if (!boQuaAiNhinAnh(luat: luat, vanBan: van)) continue;
        bo.add('$ten:${e.key}');
        expect(luat, e.value.toDouble(), reason: '$ten ${e.key}: bỏ AI mà điền sẵn số luật sai');
      }
    }
    // Đo 2026-12-11: 30 / 33. Tụt nhiều là luật / lưới đã đổi — xem lại trước khi nới hay siết.
    expect(bo.length, greaterThanOrEqualTo(28), reason: 'bỏ AI $bo');
  });

  test('R13 (OCR mất chữ số 7, luật 2.127) và R08 (75.706 vs 75.700) của /quet vẫn chạy AI', () {
    for (final ma in ['R13', 'R08']) {
      final van = kHoaDonQuetRealme[ma]!;
      expect(boQuaAiNhinAnh(luat: docAnhQuet(vanBan: van, luc: luc).soTien, vanBan: van), isFalse, reason: ma);
    }
  });

  test('Lotteria: dòng tổng đọc hỏng 9.000 / 30.000 (nhỏ hơn món) → vẫn chạy AI', () {
    expect(boQuaAiNhinAnh(luat: 9000, vanBan: kLotteriaMoiSoCach), isFalse);
    expect(boQuaAiNhinAnh(luat: 30000, vanBan: kLotteriaMayAo), isFalse);
  });

  test('luật không ra số → vẫn chạy AI', () {
    expect(boQuaAiNhinAnh(luat: null, vanBan: kLotteriaMayAo), isFalse);
  });
}
