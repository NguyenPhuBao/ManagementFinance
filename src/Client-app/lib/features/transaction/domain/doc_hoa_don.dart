/// A5 mục 5.1 — luật đọc HOÁ ĐƠN GIẤY từ chữ OCR (mỗi dòng một hàng, đã `ghepDongTheoHang`): tổng tiền, tên cửa hàng,
/// ngày, giờ. Hàm thuần.
///
/// Nâng từ spike C4 (lối A) ngày 2026-10-08 cho nút Quét (spike gỡ 2026-10-12).
library;

import '../../../core/category/category_name.dart';
import '../../../core/ocr/so_tien_tren_anh.dart';

class KetQuaHoaDon {
  final int? tong;
  final String? cuaHang;

  /// `dd/MM/yyyy`.
  final String? ngay;

  /// `HH:mm` in trên hoá đơn (A5 — giờ giao dịch đi cùng ngày).
  final String? gio;

  /// Ngày in đủ hai chữ số cả ngày lẫn tháng (*02/10/2026*) — chắc là ngày/tháng. `false` khi in thiếu số 0 (*9/2/2026*):
  /// máy POS MAXIDI in THÁNG/NGÀY kiểu ấy (nghiệm thu Realme 2026-10-08), nên thứ tự là chưa chắc.
  final bool ngayDuHaiSo;

  /// Dòng mà luật lấy tổng từ đó — để người chấm thấy vì sao.
  final String? canCu;

  /// Chỉ số (trong các dòng KHÔNG rỗng, đã `trim`) của dòng đầu khối tổng — dòng số khi số nằm ngay trên nhãn, không thì
  /// dòng nhãn. Vùng món nằm TRƯỚC nó. `null` khi không có nhãn tổng (tổng là số lớn nhất của cả tờ).
  final int? dongTong;
  const KetQuaHoaDon(
      {this.tong, this.cuaHang, this.ngay, this.gio, this.canCu, this.dongTong, this.ngayDuHaiSo = true});

  @override
  String toString() =>
      'tong=$tong | cua_hang=$cuaHang | ngay=$ngay | gio=$gio${canCu == null ? '' : ' | can_cu="$canCu"'}';
}

/// Chữ thường, bỏ dấu, gom khoảng trắng — phép so nhãn của mọi luật đọc ảnh hoá đơn.
///
/// Kèm chữ Latin có dấu mà OCR hay đọc nhầm từ chữ Việt (*"Töng"*, *"nåm"* — Realme 2026-10-08).
String boDauHoaDon(String s) =>
    removeVietnameseTones(normalizeCategoryName(s)).replaceAllMapped(RegExp('[äåöüëïÿ]'), (m) => _latin[m[0]!]!);

const Map<String, String> _latin = {'ä': 'a', 'å': 'a', 'ö': 'o', 'ü': 'u', 'ë': 'e', 'ï': 'i', 'ÿ': 'y'};

/// Nhãn của dòng tổng, theo thứ tự ƯU TIÊN (đứng trước thắng). So trên chữ bỏ dấu.
const List<String> kNhanTongHoaDon = [
  'tong thanh toan',
  'can thanh toan',
  'phai thanh toan',
  'khach phai tra',
  'phai tra',
  // Realme 2026-10-08 (Dookki): *"Payment Amount"* là số thực trả (đã VAT); *"Total"* là trước VAT.
  'payment',
  'tong cong',
  'tong tien',
  'thanh tien',
  'grand total',
  'total',
  'thanh toan',
  'so tien',
  'tong',
];

/// Dòng trông như tổng nhưng không phải số phải trả.
const List<String> kNhanLoaiHoaDon = [
  'khach dua',
  'tien khach',
  'tien thoi',
  'thoi lai',
  'tien thua',
  'tra lai',
  'giam gia',
  'chiet khau',
  'tong so luong',
  'tong sl',
  'subtotal',
  'tam tinh',
  // Nghiệm thu 2026-10-08 (hoá đơn MAXIDI): dòng THANH TOÁN — số tiền khách đưa, lớn hơn tổng.
  'tien mat',
  // Tiêu đề chứng từ mang chữ "thanh toán" — không phải nhãn tổng, kẻo lấy số ở dòng kế (BHX: *"Phiếu thanh toán"*).
  'phieu thanh toan',
  'hoa don thanh toan',
  // Có nhãn 'payment' trong [kNhanTongHoaDon] thì *"Payment Method: Cash"* rồi *"Cash 150,000"* thành tổng — dòng phương
  // thức trả, tiền khách đưa, tiền thối tiếng Anh đều loại.
  'method',
  'phuong thuc',
  'cash',
  'change',
];

/// *"Tổng"* bị OCR đọc nhầm một nguyên âm (*"Teng"*, *"Tung"*) — ảnh nhăn, nghiệm thu 2026-10-08. Một TỪ trọn 4 chữ;
/// cố ý không nhận *"tang"* (*tầng / tăng* hay có trong địa chỉ).
///
/// MẤT nguyên âm cũng nhận (*"Tng tien: 79.243"*, BHX nhoè trên OnePlus 2026-10-08), và nguyên âm đọc thành PHỤ ÂM
/// (*"Tbng tiễn:"*, BHX 55.500 trên OnePlus cùng ngày) — mọi chữ trừ *a*.
final RegExp kNhanTongDocNham = RegExp(r'\bt(?!a)[a-z]?ng\b');

/// Thứ hạng nhãn tổng của một dòng (bỏ dấu); `-1` = không phải dòng tổng. Nhãn đọc nhầm xếp cùng hạng *"tong"*.
///
/// Từ đọc nhầm được thay bằng *"tong"* TRƯỚC khi so, nên nó xếp đúng hạng ở mọi nhãn ghép (Realme 2026-10-08, ÙA TEA:
/// *"Téng tiên: 217.500"* là *"Tổng tiền"*, phải thắng *"Thành tiền: 246.000"* trước chiết khấu).
int hangNhanTong(String bo) => kNhanTongHoaDon
    .indexWhere(bo.replaceAll(kTongCongDocNham, 'tong cong').replaceAll(kNhanTongDocNham, 'tong').contains);

/// *"Tổng cộng"* mà OCR đọc chữ T thành *l* / *i* (*"long cong 9, 000"* — Lotteria, máy ảo 2026-12-11). Chỉ nhận khi đi
/// LIỀN *cong*: *"long"* đứng một mình là chữ thật (*Long An*, *bánh long*).
final RegExp kTongCongDocNham = RegExp(r'\b[il]ong cong\b');

final RegExp _ngay = RegExp(r'\b(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{4}|\d{2})\b');
final RegExp _gio = RegExp(r'\b(\d{1,2}):(\d{2})(?::\d{2})?(?:\s?([AaPp])[Mm]\b|\b)');

/// *"Sep 28, 2026"* (Starbucks) — so trên chữ bỏ dấu.
final RegExp _ngayAnh = RegExp(r'\b(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\.? (\d{1,2}),? (\d{4})\b');
const List<String> _thangAnh = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];

/// *"Ngày 19 tháng 09 năm 2026"* (KiotViet) — so trên chữ bỏ dấu; OCR hay méo chữ *tháng* / *năm*.
final RegExp _ngayChu = RegExp(r'\bngay (\d{1,2}) th\S* (\d{1,2}) n\S* (\d{4})\b');

/// Dòng dấu ảnh của máy chụp (*"realme Shot on Q3 Pro 5G 2026 10 02 14:46"*) — giờ trên đó là giờ CHỤP, không phải
/// giờ mua (Realme 2026-10-08).
bool _laDauAnh(String bo) => bo.contains('shot on');

String _hai(int v) => v.toString().padLeft(2, '0');

/// Giờ ngay sau NHÃN *"Giờ / Giờ vào / Giờ ra"* mà giữa giờ và phút không có dấu hai chấm — so trên một dòng đã bỏ dấu.
/// ỦA TEA tờ N01 (`/quet` thật, Realme 2026-10-21): *"Giò vào: 1407"* (OCR đọc "Giờ" thành "Giò"), *"Giờ ra: 14.26"*,
/// *"Giò vào::1426"*. Soát mã 2026-10-22: bỏ dấu thì *"Giỏ"* cũng là `gio` — số tiền sau nó (*"Giỏ 120.000"*, *"120 000"*)
/// không phải giờ, nên phút không được dính tiếp một nhóm nghìn; và số MỘT–HAI chữ số ngay trước (*"Tổng đài 24 giờ: 1900
/// 6017"*) là "24 giờ", không phải nhãn — số dài hơn hay đuôi của một ngày thì không chặn (*"Ngày: 02/10/2026 Giờ ra:
/// 14.26"*, R02 bộ spike; *"02/10/26 Giờ ra"*).
final RegExp _gioSauNhan = RegExp(
    r'(?<!(?:^|[^\d/.\-])\d{1,2}\s?)\bgio(?:\s+(?:vao|ra))?\s*[:.]*\s*(\d{1,2})[.:]?(\d{2})\b(?![.,]\d)(?!\s\d{3})');

String? _docGio(String vanBan) {
  for (final m in _gio.allMatches(vanBan)) {
    var h = int.parse(m.group(1)!);
    final p = int.parse(m.group(2)!);
    final ap = m.group(3)?.toLowerCase();
    if (ap != null && h >= 1 && h <= 12) h = ap == 'p' ? h % 12 + 12 : h % 12;
    if (h < 24 && p < 60) return '${_hai(h)}:${m.group(2)}';
  }
  // Đường DỰ PHÒNG (người dùng duyệt 2026-10-22): chỉ khi cả tờ không có HH:MM nào — có thì HH:MM ở trên thắng. Từng
  // dòng một: `boDauHoaDon` gộp cả xuống dòng, nhãn cuối dòng sẽ bắt số của dòng sau.
  for (final dong in vanBan.split('\n')) {
    for (final m in _gioSauNhan.allMatches(boDauHoaDon(dong))) {
      final h = int.parse(m.group(1)!), p = int.parse(m.group(2)!);
      if (h < 24 && p < 60) return '${_hai(h)}:${m.group(2)}';
    }
  }
  return null;
}

/// Ngày in trên hoá đơn → (`dd/MM/yyyy`, in đủ hai chữ số). Dạng số trước, rồi tiếng Anh, rồi chữ.
(String, bool)? _docNgay(String vanBan) {
  // Chữ O sát chữ số là số 0 OCR đọc nhầm (*"Ngay 3O/08/2026"*, eco-shop trên OnePlus 2026-10-08).
  final n = _ngay.firstMatch(vanBan.replaceAll(RegExp(r'(?<=\d)[Oo]|[Oo](?=\d)'), '0'));
  if (n != null) {
    final nam = n.group(3)!.length == 2 ? '20${n.group(3)}' : n.group(3)!;
    return (
      '${n.group(1)!.padLeft(2, '0')}/${n.group(2)!.padLeft(2, '0')}/$nam',
      n.group(1)!.length == 2 && n.group(2)!.length == 2,
    );
  }
  final bo = boDauHoaDon(vanBan);
  final a = _ngayAnh.firstMatch(bo);
  if (a != null) {
    return ('${_hai(int.parse(a.group(2)!))}/${_hai(_thangAnh.indexOf(a.group(1)!) + 1)}/${a.group(3)}', true);
  }
  final c = _ngayChu.firstMatch(bo);
  if (c != null) return ('${_hai(int.parse(c.group(1)!))}/${_hai(int.parse(c.group(2)!))}/${c.group(3)}', true);
  return null;
}

/// Dấu ngăn nghìn mà OCR chèn một dấu cách phía sau (*"30, 000"*, *"99, 000"* — hoá đơn nhiệt Lotteria, máy ảo
/// 2026-12-11): sau dấu cách là ĐÚNG ba chữ số đứng riêng.
final RegExp _nganCoCach = RegExp(r'(?<=\d)([.,]) (?=\d{3}(?!\d))');

/// Nối lại số bị OCR chèn dấu cách sau dấu ngăn nghìn: *"30, 000"* → *"30,000"*. Thiếu bước này cả số tổng lẫn mọi
/// dòng món bị bỏ, và luật lấy số lớn nhất còn viết liền (người dùng báo 2026-12-11: tờ 99.000 ra 12.000 / 30.000).
/// Dùng chung cho bộ tìm tổng và bộ đọc món (`doc_mon_hang.dart`).
String noiNganCach(String d) => d.replaceAllMapped(_nganCoCach, (m) => m[1]!);

/// Dòng đưa cho bộ tìm số tiền: bỏ ngày / giờ (*"20/08/2026 16:43 Thành Tiền"* của Pharmacity từng cho tổng 2026),
/// chữ *O* dính sau chữ số là số 0 OCR đọc nhầm (*"300,24O"*, Dookki), và dấu cách OCR chèn sau dấu ngăn nghìn
/// ([noiNganCach]).
String _dongTien(String d) => noiNganCach(d
    .replaceAll(_ngay, ' ')
    .replaceAll(_gio, ' ')
    .replaceAllMapped(RegExp(r'(?<=\d)[Oo](?![A-Za-z])'), (_) => '0'));

/// Số tiền trên một dòng hoá đơn, đọc như bộ tìm tổng đọc: đã bỏ ngày / giờ, chữ *O* dính sau chữ số là số 0.
List<int> tienTrenDongHoaDon(String dong) => tienTrenDong(_dongTien(dong));

final RegExp _soCoNgan = RegExp(r'\d{1,3}(?:[.,]\d{3})+');

/// Dòng chỉ có một số tiền (kèm đơn vị) — OCR hay để số ở dòng NGAY TRÊN nhãn tổng (*"79.243"* rồi *"Tong tien:"*).
final RegExp _chiSoTien = RegExp(r'^[\d.,\s]+(đ|d|vnd|₫)?$', caseSensitive: false);

/// Chữ OCR (mỗi dòng một dòng) → tổng tiền + tên cửa hàng + ngày + giờ.
///
/// Tổng: dòng mang nhãn tổng (ưu tiên theo [kNhanTongHoaDon], hoà thì dòng SAU thắng — tổng cuối cùng nằm dưới), lấy số
/// lớn nhất trên dòng ấy; dòng nhãn không có số thì nhìn dòng kế (OCR hay tách nhãn và số). Không có nhãn nào → số lớn
/// nhất của cả hoá đơn.
KetQuaHoaDon docHoaDonTuChu(String vanBan) {
  final dong = [for (final d in vanBan.split('\n')) if (d.trim().isNotEmpty) d.trim()];
  if (dong.isEmpty) return const KetQuaHoaDon();
  final bo = [for (final d in dong) boDauHoaDon(d)];

  int? tong;
  String? canCu;
  int? dongTong;
  var hang = kNhanTongHoaDon.length;
  for (var i = 0; i < dong.length; i++) {
    if (kNhanLoaiHoaDon.any(bo[i].contains)) continue;
    final h = hangNhanTong(bo[i]);
    if (h < 0 || h > hang) continue;
    var tien = tienTrenDong(_dongTien(dong[i]));
    var nguon = dong[i];
    var dau = i;
    // Nhãn không có số: dòng TRÊN chỉ có số thắng dòng dưới (BHX, MAXIDI in số cao hơn nhãn một chút; dòng dưới là
    // dòng kế — điểm, chuyển khoản — Realme 2026-10-08).
    if (tien.isEmpty && i > 0 && _chiSoTien.hasMatch(dong[i - 1])) {
      tien = tienTrenDong(noiNganCach(dong[i - 1]));
      nguon = '${dong[i - 1]} ⏎ ${dong[i]}';
      dau = i - 1;
    }
    if (tien.isEmpty && i + 1 < dong.length && !kNhanLoaiHoaDon.any(bo[i + 1].contains)) {
      tien = tienTrenDong(_dongTien(dong[i + 1]));
      nguon = '${dong[i]} ⏎ ${dong[i + 1]}';
    }
    if (tien.isEmpty) continue;
    hang = h;
    tong = tien.reduce((a, b) => a > b ? a : b);
    canCu = nguon;
    dongTong = dau;
  }
  if (tong == null) {
    // Số có NGĂN NGHÌN trước: số trần 5–8 chữ số trên hoá đơn thường là mã (nhân viên *"NV:99184"*, quầy, hoá đơn) —
    // BHX trên OnePlus 2026-10-08 lấy mã nhân viên 99.184 làm tổng. Không có số nào có ngăn nghìn thì mới nhận số trần.
    for (final coNgan in [true, false]) {
      for (var i = 0; i < dong.length; i++) {
        if (kNhanLoaiHoaDon.any(bo[i].contains)) continue;
        final d = _dongTien(dong[i]);
        final soCoNgan = {for (final m in _soCoNgan.allMatches(d)) docSoTrenAnh(m[0]!)};
        for (final v in tienTrenDong(d)) {
          if (coNgan && !soCoNgan.contains(v)) continue;
          if (tong == null || v > tong) {
            tong = v;
            canCu = '(không nhãn — số lớn nhất) ${dong[i]}';
          }
        }
      }
      if (tong != null) break;
    }
  }

  final chuNgay = [for (var i = 0; i < dong.length; i++) if (!_laDauAnh(bo[i])) dong[i]].join('\n');
  final ngay = _docNgay(chuNgay);
  return KetQuaHoaDon(
    tong: tong,
    cuaHang: _cuaHang(dong, bo),
    ngay: ngay?.$1,
    ngayDuHaiSo: ngay?.$2 ?? true,
    gio: _docGio(chuNgay),
    canCu: canCu,
    dongTong: dongTong,
  );
}

/// Chữ trên đồ vật phía sau tờ hoá đơn (nhãn laptop, dấu ảnh) — Realme 2026-10-08 lấy *"ASUS Vivobook"*, *"CORE"*,
/// *"el IRIS"* làm tên cửa hàng.
final RegExp _chuDoVat =
    RegExp(r'\b(intel|core|iris|asus|vivobook|sonicmaster|realme|lenovo|macbook|thinkpad)\b|shot on');

/// Dòng địa chỉ / liên hệ.
final RegExp _diaChi = RegExp(
    r'^(dia ch|dc\b)|\bhcm\b|ha noi|\bquan \d|\bq\. ?\d|\bphuong\b|sdt|hotline|dien thoai|website|www|\bmst\b|^\d+/\d+');

/// Dòng chỉ là TIÊU ĐỀ chứng từ (*"BIÊN LAI"*, *"HÓA ĐƠN THANH TOÁN"*).
final RegExp _tieuDe =
    RegExp(r'^\W*(hoa don( thanh toan| ban hang)?|bien lai|phieu (thanh toan|tinh tien)|receipt)\W*$');

/// Dòng bắt đầu phần thân hoá đơn — tên cửa hàng chỉ nằm TRƯỚC nó.
final RegExp _thanHoaDon =
    RegExp(r'^(sl|stt)\b|\b(so hd|so bien lai|ma hd|order number|ten mon|mat hang|hang hoa|don gia)\b');

final RegExp _tuChu = RegExp(r'\p{L}+', unicode: true);

/// Ký tự không phải chữ / dấu / số ở HAI ĐẦU tên cửa hàng — logo ™ / ® OCR đọc thành dấu nháy (*STARBUCKS"*, Realme
/// 2026-10-21), viền khung thành `|`. Giữ ngoặc (*"Cơm Tấm (Q1)"*); giữ `\p{M}` để tên viết tổ hợp (NFD) không mất dấu.
final RegExp _racDauTen = RegExp(r'^[^\p{L}\p{M}\p{N}(\[]+', unicode: true);
final RegExp _racCuoiTen = RegExp(r'[^\p{L}\p{M}\p{N})\]]+$', unicode: true);

/// Một dòng chắc KHÔNG phải tên cửa hàng: chữ trên đồ vật phía sau, địa chỉ / liên hệ, tiêu đề chứng từ.
bool _khongPhaiTenCuaHang(String dong) {
  final b = boDauHoaDon(dong);
  return _chuDoVat.hasMatch(b) || _diaChi.hasMatch(b) || _tieuDe.hasMatch(b);
}

/// Tên cửa hàng: dòng có chữ đầu tiên TRƯỚC thân hoá đơn (dòng có số tiền, mã HĐ, tiêu đề cột), bỏ chữ trên đồ vật
/// phía sau, mẩu chữ lẻ (một từ ≤ 4 chữ cái — *"tel"*, *"M"*), địa chỉ / liên hệ và tiêu đề chứng từ. Dòng TOÀN CHỮ
/// THƯỜNG xếp sau mọi dòng có chữ hoa — chỉ lấy khi không còn dòng nào khác: G105 (Realme 2026-10-22) — N01 chụp dính
/// mép, OCR dòng đầu *"card n"* (chữ của vật ở mép ảnh), tên *"ỦA TEA 2DEE"* ở dòng 3. ⚠️ Đừng nới thành *"dòng viết hoa
/// thắng"*: bản thử ấy đổi R06 thật (*"NHÀ THUỐc"* — OCR đọc chữ cuối thường) sang dòng khẩu hiệu viết hoa bên dưới, và
/// tên viết thường (*"Quán Phở Hùng"*) thua dòng *DELIVERS*. Không thấy → `null`: ô trống để người dùng gõ tốt hơn một
/// tên đoán sai (MAXIDI bị cắt mất logo chỉ còn dòng địa chỉ chợ). Tên trả về đã cắt ký tự rác ở hai đầu ([_racDauTen],
/// [_racCuoiTen]).
///
/// G105 phần hai (2026-10-28, tờ N01c): tấm thẻ in chữ tiếng Anh ở mép ảnh cho SÁU dòng rác lẫn hoa thường trước *"ỦA
/// TEA"*. Khi các ứng viên ĐẦU TIÊN là một khối ≥ 2 dòng Latin ([_laDongLatin]) và ứng viên NGAY SAU khối viết hoa toàn bộ
/// có chữ ngoài ASCII ([_laDongHoaCoDau]) thì lấy ứng viên ấy. Hai vế hẹp là cố ý: một dòng Latin rồi dòng mô tả tiếng
/// Việt viết hoa (*"Circle K"* / *"CỬA HÀNG TIỆN LỢI"*) giữ thương hiệu; dòng ngay sau khối không viết hoa thì giữ luật
/// cũ. ⚠️ Còn hở biết trước: thương hiệu Latin hai dòng (*"The Coffee"* / *"House"*) mà dòng ngay sau là khẩu hiệu tiếng
/// Việt viết hoa sẽ lấy khẩu hiệu; và chữ rác có dấu / viết hoa vẫn lọt. Hướng chắc hơn là cỡ chữ / độ tin của ML Kit —
/// chưa làm (chữ đã lưu không mang toạ độ).
String? _cuaHang(List<String> dong, List<String> bo) {
  final ungVien = <(String, List<RegExpMatch>)>[];
  for (var i = 0; i < dong.length; i++) {
    final b = bo[i];
    if (_thanHoaDon.hasMatch(b) || tienTrenDong(_dongTien(dong[i])).isNotEmpty) break;
    final tu = _tuChu.allMatches(dong[i]).toList();
    if (tu.isEmpty || (tu.length == 1 && tu.first.group(0)!.length <= 4)) continue;
    if (_khongPhaiTenCuaHang(dong[i])) continue;
    ungVien.add((dong[i], tu));
  }
  var khoiLatin = 0;
  while (khoiLatin < ungVien.length && _laDongLatin(ungVien[khoiLatin].$1, ungVien[khoiLatin].$2)) {
    khoiLatin++;
  }
  if (khoiLatin >= 2 &&
      khoiLatin < ungVien.length &&
      _laDongHoaCoDau(ungVien[khoiLatin].$1, ungVien[khoiLatin].$2)) {
    return _catRacTen(ungVien[khoiLatin].$1);
  }
  String? thuong;
  for (final (d, tu) in ungVien) {
    if (_toanChuThuong(tu)) {
      thuong ??= d;
      continue;
    }
    return _catRacTen(d);
  }
  return thuong == null ? null : _catRacTen(thuong);
}

/// Mọi chữ cái của dòng đều là chữ THƯỜNG (*"card n"* có; *"eco-shop Invoice"*, *"NHÀ THUỐc"* không).
bool _toanChuThuong(List<RegExpMatch> tu) {
  final chu = tu.map((m) => m.group(0)!).join();
  return chu == chu.toLowerCase() && chu != chu.toUpperCase();
}

/// Mọi chữ cái của dòng đều là chữ HOA (*"ỦA TEA"*, *"MAXIDI ORE"* có; *"NHÀ THUỐc"* không).
bool _vietHoaToanBo(List<RegExpMatch> tu) {
  final chu = tu.map((m) => m.group(0)!).join();
  return chu == chu.toUpperCase() && chu != chu.toLowerCase();
}

/// Chữ cái (hoặc dấu tổ hợp) ngoài ASCII — dấu tiếng Việt, và cả chữ Latin có dấu OCR hay đọc nhầm từ chữ Việt (*"Töng"*).
final RegExp _chuNgoaiAscii = RegExp(r'(?![\x00-\x7F])[\p{L}\p{M}]', unicode: true);

/// Dòng chữ Latin trơn, không viết hoa toàn bộ (*"ral Setl Ths cad rd effect"*, *"eflects c"*) — dáng chữ tiếng Anh in
/// trên đồ vật lọt vào mép ảnh.
bool _laDongLatin(String dong, List<RegExpMatch> tu) => !_chuNgoaiAscii.hasMatch(dong) && !_vietHoaToanBo(tu);

/// Dòng viết hoa toàn bộ có chữ ngoài ASCII (*"ỦA TEA"*) — dáng tên cửa hàng Việt in đầu tờ.
bool _laDongHoaCoDau(String dong, List<RegExpMatch> tu) => _chuNgoaiAscii.hasMatch(dong) && _vietHoaToanBo(tu);

String _catRacTen(String dong) => dong.replaceFirst(_racDauTen, '').replaceFirst(_racCuoiTen, '');
