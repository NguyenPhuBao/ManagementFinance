/// A5 — số trên dòng TỔNG đọc hỏng (nhỏ hơn một món phía trên): tìm số đúng quanh nhãn rồi KIỂM CHÉO trước khi điền
/// (người dùng duyệt 2026-12-11).
///
/// - Nhãn *"long cong"* (OCR đọc T thành l, tờ Lotteria máy ảo) là *"tong cong"*; *"long"* đứng một mình thì không.
/// - Ứng viên: dòng CHỈ có số sát nhãn, hoặc số khác số đọc hỏng đúng một chữ số — và không nhỏ hơn món lớn nhất.
/// - Điền sẵn khi ứng viên khớp TỔNG CÁC MÓN hoặc TẠM TÍNH — chỉ khi tờ KHÔNG có dấu hiệu giảm giá. Tờ có giảm giá: chỉ
///   khớp *tạm tính − giảm giá*. Không khớp gì: ô trống + chip.
library;

import 'package:flowmoney/features/transaction/domain/chot_tong_quet.dart';
import 'package:flowmoney/features/transaction/domain/doc_hoa_don.dart';
import 'package:flutter_test/flutter_test.dart';

import 'hoa_don_so_cach_ngan_test.dart' show kLotteriaMayAo, kLotteriaMoiSoCach;

ChotTong chot(String van) =>
    chotTongQuet(luat: docHoaDonTuChu(van).tong?.toDouble(), ai: null, vanBan: van);

/// Tờ giảm giá dựng tay: hai món 99.000, giảm 20.000, phải trả 79.000.
const String kGiamGiaDocDung = '''CUA HANG ABC
MON A 50,000
MON B 49,000
Tam tinh 99,000
Giam gia 20,000
Tong cong 79,000''';

/// Dòng tổng đọc hỏng ("9, 000"), số đúng nằm ở dòng chỉ-có-số ngay dưới.
const String kGiamGiaDocHong = '''CUA HANG ABC
MON A 50,000
MON B 49,000
Tam tinh 99,000
Giam gia 20,000
Tong cong 9, 000
79, 000''';

/// Dòng tổng đọc hỏng và số 79.000 không có trên tờ; số "gần" duy nhất là 99.000 của tạm tính — khớp tổng các món.
const String kGiamGiaBay = '''CUA HANG ABC
MON A 50,000
MON B 49,000
Tam tinh
99,000
Giam gia 20,000
Tong cong 9, 000''';

void main() {
  group('nhãn "long cong"', () {
    test('"long cong" là nhãn tổng, "Long An" thì không', () {
      expect(hangNhanTong(boDauHoaDon('long cong 9, 000')), greaterThanOrEqualTo(0));
      expect(hangNhanTong(boDauHoaDon('iong cong 99,000')), greaterThanOrEqualTo(0));
      expect(hangNhanTong(boDauHoaDon('12 Long An, Q.5')), -1, reason: '"long" còn là chữ thật trong địa chỉ');
      expect(hangNhanTong(boDauHoaDon('Banh long')), -1);
    });
  });

  group('Lotteria (không giảm giá)', () {
    test('máy ảo: nhãn bắt được số hỏng 9.000, phép chốt điền 99.000 = tổng các món', () {
      expect(docHoaDonTuChu(kLotteriaMayAo).tong, 9000, reason: 'dòng nhãn "long cong 9, 000" mang số cụt');
      final c = chot(kLotteriaMayAo);
      expect(c.soTien, 99000, reason: '99.000 sát nhãn, khác 9.000 một chữ số, khớp tổng 5 món = tạm tính');
    });

    test('mọi 99,000 dính dấu cách: vẫn điền 99.000', () {
      expect(chot(kLotteriaMoiSoCach).soTien, 99000);
    });
  });

  group('tờ có giảm giá', () {
    test('dòng tổng đọc đúng: điền 79.000 như cũ', () {
      expect(chot(kGiamGiaDocDung).soTien, 79000);
    });

    test('dòng tổng đọc hỏng: ứng viên 79.000 khớp tạm tính − giảm giá → điền', () {
      expect(chot(kGiamGiaDocHong).soTien, 79000);
    });

    test('dòng tổng đọc hỏng, ứng viên 99.000 khớp tổng các món: KHÔNG điền (giảm giá) — chip', () {
      final c = chot(kGiamGiaBay);
      expect(c.soTien, isNull,
          reason: 'tờ có giảm giá thì tổng các món là giá GỐC; điền 99.000 là sai 20.000 không hỏi (kiểu lỗi G101)');
      expect(c.luaChon, contains(99000.0));
    });

    test('dòng giảm giá không có số: không điền, chip', () {
      final van = kGiamGiaBay.replaceFirst('Giam gia 20,000', 'Giam gia');
      expect(chot(van).soTien, isNull);
    });
  });
}
