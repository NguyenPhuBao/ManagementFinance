/// A5 mục 11.2b — đọc DANH SÁCH MÓN trên chữ OCR của một hoá đơn giấy (đã `ghepDongTheoHang`). Hàm thuần.
///
/// Người dùng tick món cho từng phần tách; app KHÔNG đoán danh mục món (việc của A5b, sau khi đo hoá đơn thật).
library;

import 'doc_hoa_don.dart';

/// Nhãn dừng đọc: nhãn tổng TRỪ ba nhãn hay là tiêu đề cột / nhãn từng món, CỘNG tạm tính.
///
/// ⚠️ So theo TỪ trọn (`\b…\b`), không chuỗi con như `docHoaDonTuChu`: ở đây khớp nhầm là DỪNG ĐỌC — tên món chứa
/// "tong" (vd "BANH TONGHOP") cắt cụt cả danh sách, im lặng. Ba nhãn bị trừ: dùng nguyên thì dòng tiêu đề cột
/// *"SL Đơn giá Thành tiền"* dừng đọc trước món đầu tiên.
final List<RegExp> kNhanDungMon = [
  for (final n in [
    for (final n in kNhanTongHoaDon)
      if (!const {'thanh tien', 'so tien', 'thanh toan'}.contains(n)) n,
    'tam tinh',
    'subtotal',
  ])
    RegExp('\\b$n\\b'),
  kNhanTongDocNham,
  kTongCongDocNham,
];

/// Dòng bỏ qua khi đọc món: tiền khách đưa / thối lại… Giảm giá và chiết khấu KHÔNG bỏ — trong vùng món chúng là món
/// mang số âm.
final List<String> _nhanBoMon = [
  for (final n in kNhanLoaiHoaDon)
    if (!const {'giam gia', 'chiet khau'}.contains(n)) n,
];

class MonHang {
  const MonHang({required this.id, required this.ten, required this.soTien});

  /// Chỉ số dòng (trong chữ OCR của một ảnh) — ổn định trong một ảnh.
  final int id;
  final String ten;

  /// Âm với dòng giảm giá / KM.
  final double soTien;

}

/// Số tiền có NGĂN NGHÌN — loại ngày, giờ, năm (`2026` ≥ 1.000 mà `tienTrenDong` vẫn nhận), số điện thoại.
final RegExp _tienNgan = RegExp(r'^-?\d{1,3}(?:[.,]\d{3})+$');
final RegExp _coChu = RegExp(r'\p{L}', unicode: true);
final RegExp _maDai = RegExp(r'\b\d{8,}\b');
/// Mã thuế in SAU số tiền (*V08*, *VO8*, *A*) — nghiệm thu 2026-10-08: mọi dòng món của hoá đơn MAXIDI kết thúc bằng
/// nó, nên luật "số cuối là tiền" loại hết. Chữ HOA đứng đầu, tối đa 3 ký tự.
final RegExp _maThue = RegExp(r'^[A-Z][A-Z0-9]{0,2}$');

/// Số lượng in ĐẦU dòng (*"1 Mì Siuka …"*).
final RegExp _soLuongDau = RegExp(r'^\d{1,3}$');

final RegExp _amTu = RegExp(r'\b(giam|km|khuyen mai|chiet khau)\b');

/// Token đuôi dòng thuộc phần số: số, `x`, `=`, `@`, `%`… (SL × đơn giá = thành tiền).
final RegExp _tokSo = RegExp(r'^[-xX=@*]?[\d.,]*[xX=@*%]?$');

List<String> _boMaThue(List<String> tok) {
  var t = tok;
  while (t.length > 1 && _maThue.hasMatch(t.last)) {
    t = t.sublist(0, t.length - 1);
  }
  return t;
}

/// Số THÀNH TIỀN của một dòng theo đúng luật đọc món: số có ngăn nghìn cuối dòng, sau khi bỏ mã thuế; âm khi in `-`.
/// `null` khi dòng không kết thúc bằng số tiền. `chotTongQuet` dùng để xét tổng có nhỏ hơn một dòng món không (G101).
double? tienCuoiDong(String dong) => _tienCuoi(_boMaThue(noiNganCach(dong.trim()).split(RegExp(r'\s+'))));

double? _tienCuoi(List<String> tok) {
  if (tok.isEmpty || !_tienNgan.hasMatch(tok.last)) return null;
  final v = double.tryParse(tok.last.replaceAll('-', '').replaceAll(RegExp(r'[.,]'), ''));
  if (v == null || v < 1000) return null;
  return tok.last.startsWith('-') ? -v : v;
}

String _tenTu(List<String> tok) {
  var n = tok.length;
  while (n > 0 && _tokSo.hasMatch(tok[n - 1])) {
    n--;
  }
  var dau = 0;
  while (dau < n - 1 && _soLuongDau.hasMatch(tok[dau])) {
    dau++;
  }
  return tok.sublist(dau, n).join(' ').replaceAll(_maDai, '').replaceAll(RegExp(r'\s+'), ' ').trim();
}

List<MonHang> docMonHang(String vanBan) {
  // *"30, 000"* (OCR chèn dấu cách sau dấu ngăn nghìn) phải là MỘT token số, không thì món không có thành tiền.
  final dong = [for (final d in vanBan.split('\n')) noiNganCach(d.trim())].where((d) => d.isNotEmpty).toList();
  final ds = <MonHang>[];
  for (var i = 0; i < dong.length; i++) {
    final bo = boDauHoaDon(dong[i]);
    if (kNhanDungMon.any((r) => r.hasMatch(bo))) break;
    if (_nhanBoMon.any(bo.contains)) continue;
    final tok = _boMaThue(dong[i].split(RegExp(r'\s+')));
    final tien = _tienCuoi(tok);
    if (tien == null) continue;
    var ten = _tenTu(tok);
    var id = i;
    // Món hai dòng: dòng này chỉ có số → tên ở dòng trên (dòng trên có chữ và không tự là một món).
    if (!_coChu.hasMatch(ten) && i > 0) {
      final tren = dong[i - 1].split(RegExp(r'\s+'));
      if (_coChu.hasMatch(dong[i - 1]) && _tienCuoi(tren) == null) {
        ten = _tenTu(tren);
        id = i - 1;
      }
    }
    if (!_coChu.hasMatch(ten)) continue;
    ds.add(MonHang(id: id, ten: ten, soTien: tien > 0 && _amTu.hasMatch(bo) ? -tien : tien));
  }
  return ds;
}
