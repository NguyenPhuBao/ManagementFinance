/// A5 — số tiền OCR in CÁCH sau dấu ngăn nghìn (*"30, 000"*, *"99, 000"*) trên hoá đơn nhiệt Lotteria (người dùng báo
/// 2026-12-11: quét ra 12.000 hoặc 30.000 thay vì 99.000).
///
/// [kLotteriaMayAo] là chữ `/quet` THẬT (máy ảo `FlowMoney_Thu`, ML Kit, logcat `[Quet][OCR]` 2026-12-11) của ảnh người
/// dùng gửi. Lượt ấy còn sót MỘT dòng *"99,000"* viết liền nên luật đọc đúng nhờ may; [kLotteriaMoiSoCach] là cùng chữ
/// mà mọi *99,000* đều dính dấu cách — dáng OCR trên điện thoại (ảnh chụp, mỗi lần một khác): luật không thấy số tổng
/// nào, lấy số lớn nhất còn đọc được (12.000 / 30.000 — đúng hai số người dùng thấy).
library;

import 'package:flowmoney/features/transaction/domain/chot_tong_quet.dart';
import 'package:flowmoney/features/transaction/domain/doc_hoa_don.dart';
import 'package:flowmoney/features/transaction/domain/doc_mon_hang.dart';
import 'package:flutter_test/flutter_test.dart';

const String kLotteriaMayAo = '''LOTTERIA O
3
EAT-IN
NGUYEN VAN NGHI
33 NGUYEN VAN NGHI, P. HANH THONGTP. HCM
POS #03 12:01 11/12/2026
WIFI PASSWORD: 19006778
G SL
SP
HS CK RICE LUNCH 42K 30, 000 1 30, 000
H&S CK RICE 1
PEPSI (S) 12, 000 1 12, 000
CHEESE CK RICE LUNCH 42 30, 000 1 30, 000
CHEESE CK RICE 1
PEPSI (S) 12, 000 12,000
SOUP CHICKEN 15, 000 1 15,000
99,000
Tam tinh
long cong 9, 000
99, 000
Vi MoMo
0
Tien thu
0
Tien thua
So bill: M1-26-300EB-11300119508
Hoa don da bao gom thue GTGT
GIAO HANG MIEN PHI: 19O0 6778
QUY KHACH QUET MA QR DE:
Tai App Lotter ia VN
Danh gia dich vu
- Xuat hoa don trong 3 gio''';

String get kLotteriaMoiSoCach => kLotteriaMayAo.replaceFirst('\n99,000\n', '\n99, 000\n');

void main() {
  group('số in cách sau dấu ngăn nghìn', () {
    test('"30, 000" đọc là 30.000 — cả số luật lẫn thành tiền món', () {
      expect(tienTrenDongHoaDon('HS CK RICE LUNCH 42K 30, 000 1 30, 000'), [30000, 30000],
          reason: 'OCR hay chèn dấu cách sau dấu phẩy ngăn nghìn của hoá đơn nhiệt; bỏ số ấy là mất cả dòng tiền');
      expect(tienCuoiDong('PEPSI (S) 12, 000 1 12, 000'), 12000);
    });

    test('chỉ nối khi sau dấu cách là ĐÚNG ba chữ số đứng riêng', () {
      expect(tienTrenDongHoaDon('SL 1, 1000'), [1000], reason: 'bốn chữ số sau dấu cách là một số khác, không phải nhóm nghìn');
      expect(tienTrenDongHoaDon('Ban 12, 000 khach'), [12000]);
      expect(tienTrenDongHoaDon('Ban 12 000'), isEmpty, reason: 'không có dấu ngăn nghìn thì không nối (giữ luật cũ)');
    });

    // Số luật thô là 9.000 (nhãn "long cong 9, 000", số cụt) — số trên form do `chotTongQuet` sửa (`hoa_don_sua_tong_test`).
    test('Lotteria máy ảo: form điền 99.000', () {
      final kq = docHoaDonTuChu(kLotteriaMayAo);
      expect(chotTongQuet(luat: kq.tong?.toDouble(), ai: null, vanBan: kLotteriaMayAo).soTien, 99000);
    });

    test('Lotteria mọi 99,000 dính dấu cách: form vẫn điền 99.000 (trước: 15.000 — số lớn nhất viết liền)', () {
      final kq = docHoaDonTuChu(kLotteriaMoiSoCach);
      final c = chotTongQuet(luat: kq.tong?.toDouble(), ai: null, vanBan: kLotteriaMoiSoCach);
      expect(c.soTien, 99000, reason: 'lỗi người dùng báo 2026-12-11: ra 12.000 / 30.000; Basic phải điền sẵn 99.000');
    });

    test('Premium: Gemma đọc 99.000 dính dấu cách vẫn là số có trên ảnh', () {
      final c = chotTongQuet(luat: 99000, ai: 99000, vanBan: kLotteriaMoiSoCach);
      expect(c.soTien, 99000);
      final c2 = chotTongQuet(luat: 30000, ai: 99000, vanBan: kLotteriaMoiSoCach);
      expect(c2.luaChon, [99000, 30000],
          reason: 'số mô hình chỉ được dùng khi nó IN trên ảnh — "99, 000" phải được nhận là có trên ảnh');
    });
  });
}
