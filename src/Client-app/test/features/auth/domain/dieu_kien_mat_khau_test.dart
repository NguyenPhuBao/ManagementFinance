import 'package:flowmoney/features/auth/domain/dieu_kien_mat_khau.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('dieuKienDat', () {
    test('mật khẩu đủ bốn điều kiện', () {
      expect(dieuKienDat('Moi@12345'), DieuKienMatKhau.values.toSet());
    });

    test('đúng 8 ký tự là đủ độ dài, 7 thì chưa', () {
      expect(dieuKienDat('Ab@12345'), contains(DieuKienMatKhau.du8KyTu));
      expect(dieuKienDat('Ab@1234'), isNot(contains(DieuKienMatKhau.du8KyTu)));
    });

    test('đếm ký tự theo chữ, không theo byte — chữ có dấu tính là một', () {
      // "Đặ" dựng sẵn: mỗi chữ một code point; 8 ký tự tất cả.
      expect(dieuKienDat('Đặt@1234'), contains(DieuKienMatKhau.du8KyTu));
    });

    test('thiếu chữ hoa hoặc thiếu chữ thường đều chưa đạt', () {
      expect(dieuKienDat('moi@12345'), isNot(contains(DieuKienMatKhau.chuHoaVaThuong)));
      expect(dieuKienDat('MOI@12345'), isNot(contains(DieuKienMatKhau.chuHoaVaThuong)));
      expect(dieuKienDat('Đặt@1234'), contains(DieuKienMatKhau.chuHoaVaThuong),
          reason: 'chữ hoa / thường tiếng Việt có dấu cũng tính');
    });

    test('chữ số', () {
      expect(dieuKienDat('Moi@abcde'), isNot(contains(DieuKienMatKhau.coChuSo)));
      expect(dieuKienDat('Moi@abcd1'), contains(DieuKienMatKhau.coChuSo));
    });

    test('ký tự đặc biệt: không phải chữ, không phải số, không phải khoảng trắng', () {
      expect(dieuKienDat('Moi12345'), isNot(contains(DieuKienMatKhau.coKyTuDacBiet)));
      expect(dieuKienDat('Moi 12345'), isNot(contains(DieuKienMatKhau.coKyTuDacBiet)),
          reason: 'dấu cách không được tính là ký tự đặc biệt');
      expect(dieuKienDat('Đặt12345'), isNot(contains(DieuKienMatKhau.coKyTuDacBiet)),
          reason: 'chữ có dấu là chữ, không phải ký tự đặc biệt');
      for (final k in ['!', '@', '#', r'$', '%', '_', '-', '.', '?', '*']) {
        expect(dieuKienDat('Moi12345$k'), contains(DieuKienMatKhau.coKyTuDacBiet), reason: k);
      }
    });

    test('chuỗi rỗng không đạt điều kiện nào', () {
      expect(dieuKienDat(''), isEmpty);
    });
  });

  group('loiMatKhauMoi', () {
    test('đủ điều kiện thì không có lỗi', () {
      expect(loiMatKhauMoi('Moi@12345'), isNull);
    });

    test('6 ký tự — mức server nhận — vẫn bị app từ chối', () {
      expect(loiMatKhauMoi('Ab@123'), 'Mật khẩu tối thiểu 8 ký tự');
    });

    test('báo điều kiện đầu tiên chưa đạt theo thứ tự danh sách', () {
      expect(loiMatKhauMoi('moi@12345'), 'Mật khẩu phải chứa cả chữ hoa và chữ thường');
      expect(loiMatKhauMoi('Moi@abcde'), 'Mật khẩu phải chứa ít nhất 1 chữ số');
      expect(loiMatKhauMoi('Moi123456'), 'Mật khẩu phải chứa ít nhất 1 ký tự đặc biệt');
    });
  });

  group('mucManh', () {
    test('theo số điều kiện đạt', () {
      expect(mucManh(''), MucManhMatKhau.chuaNhap);
      expect(mucManh('a'), MucManhMatKhau.yeu); // 0 điều kiện nhưng đã gõ
      expect(mucManh('abcdefgh'), MucManhMatKhau.yeu); // 1
      expect(mucManh('abcdefg1'), MucManhMatKhau.yeu); // 2
      expect(mucManh('Abcdefg1'), MucManhMatKhau.trungBinh); // 3
      expect(mucManh('Abcdef@1'), MucManhMatKhau.manh); // 4
    });

    test('chỉ "mạnh" khi đủ cả bốn — khớp phép kiểm khi bấm Cập nhật', () {
      for (final mk in ['Abcdefg1', 'abcdef@1', 'Abcdefg@', 'Ab@1']) {
        expect(mucManh(mk) == MucManhMatKhau.manh, loiMatKhauMoi(mk) == null, reason: mk);
      }
    });
  });
}
