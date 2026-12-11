/// A5 mục 13 — chốt SỐ TIỀN của một ảnh HOÁ ĐƠN quét: số luật (`docAnhQuet`), và số mô hình nhìn ảnh khi có (Premium).
/// Hàm thuần. Basic cũng đi qua đây (`ai: null`) — G101.
///
/// Đo Realme 2026-10-08 (15 hoá đơn thật, Gemma CPU): mô hình đúng tổng 10/15, luật 9/15 — nhưng 4/5 lần mô hình sai
/// là một số KHÔNG in trên hoá đơn (lấy giá gạch, cộng nhầm), còn chữ OCR có đúng số tổng ở cả 15/15 tờ. Nên số mô hình
/// chỉ được dùng khi nó là một số có trên ảnh; và chỉ ĐIỀN SẴN khi hai nguồn khớp nhau (người dùng chốt: lệch > 1% thì
/// ô trống + hai chip). Trên bộ đo: 12/15 điền sẵn, cả 12 đúng; 3 tờ hỏi bằng chip, số đúng luôn nằm trong chip.
///
/// G101 (Realme 2026-10-21, ảnh qua `image_picker` của `/quet`): OCR làm mất / đổi chữ số của chính dòng tổng (R13 đọc
/// *2,127* thay 72.127; R08 *75,706* thay 75.700), số mô hình bị bỏ, và số luật được ĐIỀN SẴN không phép kiểm nào — cả
/// Basic lẫn Premium. Ba lưới (người dùng chọn 2026-10-21; đo trên 34 tờ chữ: 0 tờ điền sẵn sai, 1 tờ đang điền đúng
/// chuyển sang hỏi):
/// - **C** — số mô hình không in trên ảnh vẫn là ứng viên khi khác số luật đúng MỘT chữ số, kể cả THÊM / BỚT một chữ số
///   (R13: Gemma 72.127, luật 2.127).
/// - **A** — số luật đứng một mình mà NHỎ HƠN một dòng món in phía trên dòng tổng thì không tin: ô trống (R13 Basic:
///   2.127 trong khi có món 19.800).
/// - **B** — số luật đứng một mình mà trên tờ có một số KHÁC lệch ≤ 1% (dòng VAT, dòng thanh toán) thì không biết số nào
///   bị đọc nhầm: hai chip (R08: *Tổng 75,706* · dòng VAT *75,700*).
library;

import 'doc_hoa_don.dart';
import 'doc_mon_hang.dart';

class ChotTong {
  const ChotTong({this.soTien, this.luaChon = const []});

  /// Số điền sẵn vào ô số tiền; `null` = để trống (có [luaChon] thì người dùng chạm chip).
  final double? soTien;

  /// Các số cho người dùng chọn khi [soTien] là `null` — số mô hình trước, số luật sau; hai số OCR thì số luật trước.
  final List<double> luaChon;
}

/// Lệch quá ngưỡng này (tỉ lệ trên số luật) thì hai nguồn được coi là KHÁC nhau.
const double kLechTongToiDa = 0.01;

ChotTong chotTongQuet({required double? luat, required int? ai, required String vanBan}) {
  // Đọc như bộ tìm tổng (`tienTrenDongHoaDon`): *"99, 000"* OCR chèn dấu cách vẫn là số 99.000 có trên ảnh.
  final aiCo = ai != null && vanBan.split('\n').expand(tienTrenDongHoaDon).contains(ai);
  // Khác đúng MỘT chữ số với số LUẬT đọc ra: OCR có thể đọc nhầm chính số tổng mà mô hình đọc đúng (OnePlus 2026-10-08:
  // MAXIDI in 75.700, OCR ra 75.706; Realme 2026-10-21: in 72.127, OCR mất chữ 7). So với số luật chứ không với mọi số
  // trên ảnh — Gemma CPU ra 17.800 cho tờ có món 19.800 (Realme), "gần" một dòng món không chứng minh gì.
  final aiGan = ai != null && luat != null && !aiCo && _lechMotChuSo(luat.round(), ai);

  if (ai != null && (aiCo || aiGan)) {
    final soAi = ai.toDouble();
    if (luat == null || (soAi - luat).abs() <= luat * kLechTongToiDa) return ChotTong(soTien: soAi);
    return ChotTong(luaChon: [soAi, luat]);
  }

  // Số luật đứng một mình: không có số mô hình (Basic, biên lai, Huỷ pha AI), hoặc số mô hình đã bị bỏ.
  if (luat == null) return const ChotTong();
  final mon = _monLonNhatTrenTong(vanBan);
  if (mon != null && luat < mon) return _suaTong(vanBan, luat.round(), mon);
  final gan = _soGanNhat(vanBan, luat);
  if (gan != null) return ChotTong(luaChon: [luat, gan.toDouble()]);
  return ChotTong(soTien: luat);
}

/// Màn Quét BỎ lượt Gemma nhìn ảnh khi số tổng của LUẬT tự đứng được: phép chốt không có số mô hình ([chotTongQuet] với
/// `ai: null`) điền đúng số ấy — không lưới A (nhỏ hơn một món), không lưới B (có số khác lệch ≤ 1%), không sửa tổng.
/// Còn lại (luật không ra số, hoặc phải hỏi chip / để trống) thì Gemma vẫn nhìn ảnh như cũ.
///
/// Người dùng chọn 2026-12-11 (quét mất 25–30 s trên OnePlus; Gemma nhìn ảnh 18–38 s CPU), bản "rộng" sau khi đo: trên 33
/// lượt chữ OCR thật (15 tờ 08/10 + 18 lượt `/quet` 21/10) hàm trả `true` 30 lần và cả 30 đều đúng đáp án; bản chỉ bỏ AI
/// khi tổng khớp tổng các món chỉ được 6/33 vì OCR đọc dòng món hay sai. Đã biết: R15 trừ điểm điền *Tổng tiền* 32.160
/// thay vì 30.000 thực trả — Gemma lượt 21/10 cũng không đọc ra 30.000 (`bo_qua_ai_nhin_anh_test`).
bool boQuaAiNhinAnh({required double? luat, required String vanBan}) =>
    luat != null && chotTongQuet(luat: luat, ai: null, vanBan: vanBan).soTien == luat;

/// Khác nhau đúng một chữ số: thay một chữ số (cùng độ dài), hoặc thêm / bớt một chữ số.
bool _lechMotChuSo(int a, int b) {
  final x = '$a', y = '$b';
  if (x.length == y.length) {
    var khac = 0;
    for (var i = 0; i < x.length; i++) {
      if (x[i] != y[i]) khac++;
    }
    return khac == 1;
  }
  final (ngan, dai) = x.length < y.length ? (x, y) : (y, x);
  if (dai.length - ngan.length != 1) return false;
  for (var i = 0; i < dai.length; i++) {
    if (dai.substring(0, i) + dai.substring(i + 1) == ngan) return true;
  }
  return false;
}

/// Thành tiền lớn nhất của các dòng TRÊN dòng tổng, đọc như luật đọc món (`tienCuoiDong`). Bỏ dòng mang nhãn tổng
/// (*"Thành tiền 246.000"* trước chiết khấu) và nhãn loại (tiền khách đưa…). `null` khi tờ không có nhãn tổng.
///
/// Không dùng `docMonHang`: nó dừng ở dòng đầu mang chữ *tổng* — MAXIDI in *"Tổng"* ở dòng tiêu đề cột, trên mọi món.
double? _monLonNhatTrenTong(String vanBan) {
  final dau = docHoaDonTuChu(vanBan).dongTong;
  if (dau == null) return null;
  final dong = [for (final d in vanBan.split('\n')) if (d.trim().isNotEmpty) d.trim()];
  double? m;
  for (var i = 0; i < dau; i++) {
    final bo = boDauHoaDon(dong[i]);
    if (hangNhanTong(bo) >= 0 || kNhanLoaiHoaDon.any(bo.contains)) continue;
    final v = tienCuoiDong(dong[i]);
    if (v != null && v > 0 && (m == null || v > m)) m = v;
  }
  return m;
}

/// Dòng CHỈ có số tiền (kèm đơn vị) — OCR hay tách số khỏi nhãn của nó sang dòng trên / dưới.
final RegExp _chiSo = RegExp(r'^[\d.,\s]+(đ|d|vnd|₫)?$', caseSensitive: false);

/// Dấu hiệu tờ có GIẢM GIÁ — khi ấy tổng các món / tạm tính là giá GỐC, không phải số phải trả.
final RegExp _giamGia = RegExp(r'\b(giam gia|chiet khau|km|khuyen mai|voucher|discount|uu dai)\b');

/// Số trên dòng [i] (đọc như bộ tìm tổng); dòng không có số thì lấy dòng CHỈ có số ngay trên, rồi ngay dưới.
int? _soCuaDong(List<String> dong, int i) {
  final ngay = tienTrenDongHoaDon(dong[i]);
  if (ngay.isNotEmpty) return ngay.reduce((a, b) => a > b ? a : b);
  for (final j in [i - 1, i + 1]) {
    if (j < 0 || j >= dong.length || !_chiSo.hasMatch(dong[j])) continue;
    final s = tienTrenDongHoaDon(dong[j]);
    if (s.isNotEmpty) return s.reduce((a, b) => a > b ? a : b);
  }
  return null;
}

/// Lưới A mở rộng (người dùng duyệt 2026-12-11): số trên dòng tổng NHỎ HƠN một món phía trên là đọc hỏng (Lotteria máy
/// ảo: *"long cong 9, 000"*, tổng thật 99.000). Thay vì để trống ngay, tìm ỨNG VIÊN không nhỏ hơn món lớn nhất — số trên
/// dòng CHỈ có số sát dòng tổng, hoặc số trên tờ khác số hỏng đúng MỘT chữ số (cùng phép với số mô hình, lưới C) — rồi
/// KIỂM CHÉO với một nguồn độc lập trên tờ:
/// - tờ KHÔNG có dấu hiệu giảm giá: khớp tổng các món ([docMonHang]) hoặc tạm tính → điền sẵn;
/// - tờ CÓ dấu hiệu giảm giá: tổng các món / tạm tính là giá GỐC, nên chỉ khớp *tạm tính − giảm giá* mới điền — điền
///   theo tổng các món ở đây là điền sai số tiền giảm mà không hỏi (kiểu lỗi G101);
/// - không khớp: ô trống, ứng viên thành chip. Không ứng viên: ô trống như lưới A cũ.
ChotTong _suaTong(String vanBan, int hong, double mon) {
  final dong = [for (final d in vanBan.split('\n')) if (d.trim().isNotEmpty) d.trim()];
  final bo = [for (final d in dong) boDauHoaDon(d)];
  final dau = docHoaDonTuChu(vanBan).dongTong;

  final ungVien = <int>{};
  if (dau != null) {
    for (var j = dau - 1; j <= dau + 2; j++) {
      if (j < 0 || j >= dong.length || !_chiSo.hasMatch(dong[j])) continue;
      ungVien.addAll(tienTrenDongHoaDon(dong[j]));
    }
  }
  for (var i = 0; i < dong.length; i++) {
    if (kNhanLoaiHoaDon.any(bo[i].contains) && !_giamGia.hasMatch(bo[i])) continue;
    for (final v in tienTrenDongHoaDon(dong[i])) {
      if (_lechMotChuSo(hong, v)) ungVien.add(v);
    }
  }
  ungVien.removeWhere((v) => v < mon);
  if (ungVien.isEmpty) return const ChotTong();

  final cacMon = docMonHang(vanBan);
  final coGiam = bo.any(_giamGia.hasMatch) || cacMon.any((m) => m.soTien < 0);
  int? tamTinh;
  int? giam;
  for (var i = 0; i < dong.length; i++) {
    if (tamTinh == null && RegExp(r'\b(tam tinh|subtotal|sub total)\b').hasMatch(bo[i])) tamTinh = _soCuaDong(dong, i);
    if (giam == null && _giamGia.hasMatch(bo[i])) giam = _soCuaDong(dong, i);
  }
  final dich = <int>{
    if (!coGiam) ...[
      if (cacMon.isNotEmpty) cacMon.fold<double>(0, (s, m) => s + m.soTien).round(),
      if (tamTinh != null) tamTinh,
    ],
    if (coGiam && tamTinh != null && giam != null) tamTinh - giam,
  };
  final khop = ungVien.where(dich.contains).toList();
  if (khop.length == 1) return ChotTong(soTien: khop.single.toDouble());
  return ChotTong(luaChon: [for (final v in ungVien.toList()..sort((a, b) => b.compareTo(a))) v.toDouble()]);
}

/// Số trên tờ KHÁC số luật mà lệch ≤ [kLechTongToiDa] — gần nhất (hoà thì số đứng trước). Bỏ dòng nhãn loại: tiền
/// khách đưa / tiền mặt làm tròn (*"Tiền mặt 45.000"* cho tổng 44.745) không phải một cách đọc khác của tổng.
int? _soGanNhat(String vanBan, double luat) {
  int? gan;
  for (final d in vanBan.split('\n')) {
    if (kNhanLoaiHoaDon.any(boDauHoaDon(d).contains)) continue;
    for (final v in tienTrenDongHoaDon(d)) {
      final lech = (v - luat).abs();
      if (lech == 0 || lech > luat * kLechTongToiDa) continue;
      if (gan == null || lech < (gan - luat).abs()) gan = v;
    }
  }
  return gan;
}
