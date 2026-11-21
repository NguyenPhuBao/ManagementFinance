import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../auth/domain/dieu_kien_mat_khau.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../core/ui/thong_bao_nhanh.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  String? _errorMessage;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  late final AuthRepository _authRepository = sl<AuthRepository>();

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await _authRepository.changePassword(
        _currentPasswordController.text,
        _newPasswordController.text,
      );
      if (!mounted) return;
      baoNhanh('Đổi mật khẩu thành công! Vui lòng đăng nhập lại.', loai: LoaiThongBao.xong);
      // Repository đã xoá token; phải báo AuthBloc để `dongPhien` dừng đồng bộ / socket / bộ quét / cờ D1. Thiếu bước này
      // state vẫn `AuthSuccess`: `authRedirect` đẩy `/login` ngược về `/home` và app chạy tiếp không token (2026-10-24).
      // `logout()` của Bloc không gọi `/auth/logout` vì token đã hết — chỉ dọn phần còn lại trên máy.
      context.read<AuthBloc>().add(LogoutRequested());
      context.go('/login');
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Một dòng điều kiện: đạt thì dấu tích xanh, chưa đạt thì vòng rỗng xám — đổi theo từng ký tự gõ vào ô mới.
  Widget _buildCheckItem(DieuKienMatKhau dieuKien, bool dat) {
    final mau = dat ? AppColors.income : AppColors.textSecondary;
    return Padding(
      key: Key('dieu-kien-${dieuKien.name}'),
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(dat ? Icons.check_circle : Icons.radio_button_unchecked, color: mau, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              dieuKien.nhan,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: mau),
            ),
          ),
        ],
      ),
    );
  }

  static Color _mauMuc(MucManhMatKhau muc) => switch (muc) {
        MucManhMatKhau.manh => const Color(0xFF006E1C),
        MucManhMatKhau.trungBinh => AppColors.warning,
        MucManhMatKhau.yeu => AppColors.expense,
        MucManhMatKhau.chuaNhap => AppColors.outlineVariant,
      };

  Widget _buildDoManh() {
    final matKhau = _newPasswordController.text;
    final muc = mucManh(matKhau);
    final soDat = dieuKienDat(matKhau).length;
    final mau = _mauMuc(muc);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Mức độ bảo mật',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
            ),
            Text(
              muc.nhan,
              key: const Key('muc-do-manh'),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: mau),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < DieuKienMatKhau.values.length; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: i < soDat ? mau : AppColors.outlineVariant.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Quay lại',
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Đổi Mật Khẩu',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
              // Password Form Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.5)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Nhập mật khẩu hiện tại và mật khẩu mới để bảo mật tài khoản.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Current Password
                    const Text(
                      'MẬT KHẨU HIỆN TẠI',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _currentPasswordController,
                      obscureText: _obscureCurrent,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Vui lòng nhập mật khẩu hiện tại';
                        if (v.length < 6) return 'Mật khẩu tối thiểu 6 ký tự';
                        return null;
                      },
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.lock_outline, color: AppColors.outline),
                        suffixIcon: IconButton(
                          tooltip: 'Hiện / ẩn mật khẩu',
                          icon: Icon(
                            _obscureCurrent ? Icons.visibility : Icons.visibility_off,
                            color: AppColors.outline,
                          ),
                          onPressed: () => setState(() => _obscureCurrent = !_obscureCurrent),
                        ),
                        hintText: '••••••••',
                        hintStyle: const TextStyle(color: AppColors.outlineVariant),
                        filled: true,
                        fillColor: AppColors.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // New Password
                    const Text(
                      'MẬT KHẨU MỚI',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _newPasswordController,
                      obscureText: _obscureNew,
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Vui lòng nhập mật khẩu mới';
                        return loiMatKhauMoi(v);
                      },
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.lock_outline, color: AppColors.outline),
                        suffixIcon: IconButton(
                          tooltip: 'Hiện / ẩn mật khẩu',
                          icon: Icon(
                            _obscureNew ? Icons.visibility : Icons.visibility_off,
                            color: AppColors.outline,
                          ),
                          onPressed: () => setState(() => _obscureNew = !_obscureNew),
                        ),
                        hintText: '••••••••',
                        hintStyle: const TextStyle(color: AppColors.outlineVariant),
                        filled: true,
                        fillColor: AppColors.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Độ mạnh + bốn điều kiện: đọc từ `dieu_kien_mat_khau.dart`, đổi theo ô mật khẩu mới (2026-11-21).
                    _buildDoManh(),
                    const SizedBox(height: 16),
                    for (final d in DieuKienMatKhau.values)
                      _buildCheckItem(d, dieuKienDat(_newPasswordController.text).contains(d)),
                    const SizedBox(height: 16),

                    // Confirm Password
                    const Text(
                      'XÁC NHẬN MẬT KHẨU MỚI',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirm,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Vui lòng xác nhận mật khẩu mới';
                        if (v != _newPasswordController.text) return 'Mật khẩu xác nhận không khớp';
                        return null;
                      },
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.lock_outline, color: AppColors.outline),
                        suffixIcon: IconButton(
                          tooltip: 'Hiện / ẩn mật khẩu',
                          icon: Icon(
                            _obscureConfirm ? Icons.visibility : Icons.visibility_off,
                            color: AppColors.outline,
                          ),
                          onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                        ),
                        hintText: '••••••••',
                        hintStyle: const TextStyle(color: AppColors.outlineVariant),
                        filled: true,
                        fillColor: AppColors.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),

              // Thẻ thông tin (2026-10-24, Stitch `2d791998…`): server LUÔN thu hồi mọi token khi đổi mật khẩu
              // (`auth.service.js` `changePassword`) — công tắc "đăng xuất thiết bị khác" cũ không gửi đi đâu, tắt nó
              // cũng không giữ được máy nào, nên thay bằng câu nói đúng điều sẽ xảy ra.
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.5)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 20, color: Color(0xFF454743)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Đổi mật khẩu sẽ đăng xuất mọi thiết bị, kể cả máy này.',
                        style: TextStyle(fontSize: 14, height: 20 / 14, color: Color(0xFF454743)),
                      ),
                    ),
                  ],
                ),
              ),
              
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.error, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: AppColors.error, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 32),
              
              // Primary Action Button
              ElevatedButton(
                onPressed: _isLoading ? null : _handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Cập Nhật Mật Khẩu',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
