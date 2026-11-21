/// Điều kiện của mật khẩu MỚI (màn Đổi mật khẩu, 2026-11-21) — một định nghĩa cho cả danh sách điều kiện hiện trên màn,
/// thanh độ mạnh và phép kiểm khi bấm Cập nhật. Trước đó màn in sẵn bốn dòng "đạt" và thanh "Mật khẩu mạnh" cố định
/// trong khi ô chỉ đòi 6 ký tự.
///
/// Server (`auth.validation.js`) chỉ đòi ≥ 6 ký tự, nên app siết hơn là an toàn. Mật khẩu HIỆN TẠI không đi qua đây:
/// tài khoản cũ có thể đang dùng mật khẩu 6 ký tự hợp lệ.
library;

enum DieuKienMatKhau {
  du8KyTu('Tối thiểu 8 ký tự', 'Mật khẩu tối thiểu 8 ký tự'),
  chuHoaVaThuong('Chứa chữ hoa và chữ thường', 'Mật khẩu phải chứa cả chữ hoa và chữ thường'),
  coChuSo('Chứa ít nhất 1 chữ số', 'Mật khẩu phải chứa ít nhất 1 chữ số'),
  coKyTuDacBiet('Chứa ít nhất 1 ký tự đặc biệt', 'Mật khẩu phải chứa ít nhất 1 ký tự đặc biệt');

  const DieuKienMatKhau(this.nhan, this.loi);

  /// Dòng trong danh sách điều kiện trên màn.
  final String nhan;

  /// Câu báo dưới ô khi điều kiện chưa đạt.
  final String loi;
}

const int kDoDaiMatKhauToiThieu = 8;

final RegExp _chuSo = RegExp(r'[0-9]');
final RegExp _khoangTrang = RegExp(r'\s');

bool _laChu(String c) => c.toLowerCase() != c.toUpperCase();

/// Các điều kiện [matKhau] đã đạt. Đếm ký tự theo code point (chữ có dấu dựng sẵn là một ký tự); chữ hoa / thường xét
/// cả chữ tiếng Việt có dấu; ký tự đặc biệt = không phải chữ, không phải chữ số, không phải khoảng trắng.
Set<DieuKienMatKhau> dieuKienDat(String matKhau) {
  final kyTu = matKhau.runes.map(String.fromCharCode).toList();
  final dat = <DieuKienMatKhau>{};
  if (kyTu.length >= kDoDaiMatKhauToiThieu) dat.add(DieuKienMatKhau.du8KyTu);
  final coHoa = kyTu.any((c) => _laChu(c) && c == c.toUpperCase());
  final coThuong = kyTu.any((c) => _laChu(c) && c == c.toLowerCase());
  if (coHoa && coThuong) dat.add(DieuKienMatKhau.chuHoaVaThuong);
  if (kyTu.any(_chuSo.hasMatch)) dat.add(DieuKienMatKhau.coChuSo);
  if (kyTu.any((c) => !_laChu(c) && !_chuSo.hasMatch(c) && !_khoangTrang.hasMatch(c))) {
    dat.add(DieuKienMatKhau.coKyTuDacBiet);
  }
  return dat;
}

/// Câu lỗi của điều kiện đầu tiên chưa đạt (theo thứ tự trên màn), `null` khi đủ cả bốn.
String? loiMatKhauMoi(String matKhau) {
  final dat = dieuKienDat(matKhau);
  for (final d in DieuKienMatKhau.values) {
    if (!dat.contains(d)) return d.loi;
  }
  return null;
}

enum MucManhMatKhau {
  chuaNhap(''),
  yeu('Mật khẩu yếu'),
  trungBinh('Mật khẩu trung bình'),
  manh('Mật khẩu mạnh');

  const MucManhMatKhau(this.nhan);
  final String nhan;
}

/// Mức độ mạnh hiện trên thanh: chỉ "mạnh" khi đủ cả bốn điều kiện — cùng nghĩa với [loiMatKhauMoi] trả `null`.
MucManhMatKhau mucManh(String matKhau) {
  if (matKhau.isEmpty) return MucManhMatKhau.chuaNhap;
  final n = dieuKienDat(matKhau).length;
  if (n == DieuKienMatKhau.values.length) return MucManhMatKhau.manh;
  if (n == DieuKienMatKhau.values.length - 1) return MucManhMatKhau.trungBinh;
  return MucManhMatKhau.yeu;
}
