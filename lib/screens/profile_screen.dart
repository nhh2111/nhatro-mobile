import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/auth_controller.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/colors.dart';
import '../utils/theme_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? _user;
  bool _isLoading = true;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() async {
    setState(() => _isLoading = true);
    final user = await ApiService.getProfile();
    if (mounted) {
      setState(() {
        _user = user;
        _isLoading = false;
      });
    }
  }

  void _showChangePasswordDialog() {
    final oldPassCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();
    bool obscureOld = true;
    bool obscureNew = true;
    bool obscureConfirm = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("Đổi Mật Khẩu"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: oldPassCtrl,
                  obscureText: obscureOld,
                  decoration: InputDecoration(
                    labelText: "Mật khẩu hiện tại",
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscureOld ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () =>
                          setDialogState(() => obscureOld = !obscureOld),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: newPassCtrl,
                  obscureText: obscureNew,
                  decoration: InputDecoration(
                    labelText: "Mật khẩu mới",
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscureNew ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () =>
                          setDialogState(() => obscureNew = !obscureNew),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: confirmPassCtrl,
                  obscureText: obscureConfirm,
                  decoration: InputDecoration(
                    labelText: "Xác nhận mật khẩu mới",
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscureConfirm
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () => setDialogState(
                        () => obscureConfirm = !obscureConfirm,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              onPressed: _isProcessing
                  ? null
                  : () async {
                      final oldPass = oldPassCtrl.text.trim();
                      final newPass = newPassCtrl.text.trim();
                      final confirmPass = confirmPassCtrl.text.trim();

                      if (oldPass.isEmpty ||
                          newPass.isEmpty ||
                          confirmPass.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Vui lòng nhập đầy đủ thông tin"),
                            backgroundColor: Colors.orange,
                          ),
                        );
                        return;
                      }
                      if (newPass.length < 6) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Mật khẩu mới phải có ít nhất 6 ký tự",
                            ),
                            backgroundColor: Colors.orange,
                          ),
                        );
                        return;
                      }
                      if (newPass != confirmPass) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Mật khẩu xác nhận không khớp"),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      setDialogState(() => _isProcessing = true);
                      final success = await ApiService.changePassword(
                        oldPass,
                        newPass,
                      );
                      setDialogState(() => _isProcessing = false);

                      if (!mounted) return;
                      if (success) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Đổi mật khẩu thành công!"),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Đổi mật khẩu thất bại. Kiểm tra lại mật khẩu cũ.",
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
              child: _isProcessing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      "Xác nhận",
                      style: TextStyle(color: Colors.white),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditProfileDialog() {
    final nameCtrl = TextEditingController(text: _user?.fullName);
    final phoneCtrl = TextEditingController(text: _user?.phone);
    final cccdCtrl = TextEditingController(text: _user?.cccd);

    File? selectedImage;
    String? currentImageUrl = _user?.avatar.isNotEmpty == true
        ? _user!.avatar
        : null;
    bool isUploadingImage = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          String? displayUrl;
          if (currentImageUrl != null && currentImageUrl!.isNotEmpty) {
            String safeUrl = currentImageUrl!
                .replaceAll('127.0.0.1', '10.0.2.2')
                .replaceAll('localhost', '10.0.2.2');
            displayUrl = safeUrl.startsWith('http')
                ? safeUrl
                : 'http://10.0.2.2:8080$safeUrl';
          }

          return AlertDialog(
            title: const Text("Sửa Thông Tin"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: isUploadingImage || _isProcessing
                        ? null
                        : () async {
                            final picker = ImagePicker();
                            final pickedFile = await picker.pickImage(
                              source: ImageSource.gallery,
                              imageQuality: 60,
                            );
                            if (pickedFile != null) {
                              setDialogState(() {
                                selectedImage = File(pickedFile.path);
                                currentImageUrl = null;
                              });
                            }
                          },
                    child: Stack(
                      children: [
                        Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.5),
                              width: 2,
                            ),
                            image: selectedImage != null
                                ? DecorationImage(
                                    image: FileImage(selectedImage!),
                                    fit: BoxFit.cover,
                                  )
                                : (displayUrl != null)
                                ? DecorationImage(
                                    image: NetworkImage(displayUrl),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: selectedImage == null && displayUrl == null
                              ? Icon(
                                  Icons.person,
                                  size: 50,
                                  color: Colors.grey.shade400,
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: "Họ và tên (*)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: "Số điện thoại",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: cccdCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Số CCCD",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                onPressed: _isProcessing || isUploadingImage
                    ? null
                    : () async {
                        if (nameCtrl.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Họ tên không được để trống"),
                              backgroundColor: Colors.orange,
                            ),
                          );
                          return;
                        }

                        setDialogState(() => _isProcessing = true);

                        String finalAvatarUrl = currentImageUrl ?? '';

                        if (selectedImage != null) {
                          setDialogState(() => isUploadingImage = true);
                          final uploadedUrl = await ApiService.uploadImage(
                            selectedImage!,
                          );
                          setDialogState(() => isUploadingImage = false);

                          if (uploadedUrl != null) {
                            finalAvatarUrl = uploadedUrl;
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Lỗi tải ảnh lên Server!"),
                                backgroundColor: Colors.red,
                              ),
                            );
                            setDialogState(() => _isProcessing = false);
                            return;
                          }
                        }

                        final success = await ApiService.updateProfile({
                          "full_name": nameCtrl.text.trim(),
                          "phone": phoneCtrl.text.trim(),
                          "cccd": cccdCtrl.text.trim(),
                          "avatar": finalAvatarUrl,
                        });

                        setDialogState(() => _isProcessing = false);

                        if (!mounted) return;
                        if (success) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Cập nhật thông tin thành công!"),
                              backgroundColor: Colors.green,
                            ),
                          );
                          _loadProfile();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Cập nhật thất bại. Thử lại sau."),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                child: _isProcessing || isUploadingImage
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text("Lưu", style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String? mainAvatarUrl;
    if (_user != null && _user!.avatar.isNotEmpty) {
      String safeUrl = _user!.avatar
          .replaceAll('127.0.0.1', '10.0.2.2')
          .replaceAll('localhost', '10.0.2.2');
      mainAvatarUrl = safeUrl.startsWith('http')
          ? safeUrl
          : 'http://10.0.2.2:8080$safeUrl';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tài Khoản", style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (_user != null)
            IconButton(
              icon: const Icon(Icons.edit_note_rounded),
              tooltip: "Sửa thông tin",
              onPressed: _showEditProfileDialog,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 30),

                  Center(
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      backgroundImage: mainAvatarUrl != null
                          ? NetworkImage(mainAvatarUrl)
                          : null,
                      child: mainAvatarUrl == null
                          ? const Icon(
                              Icons.person,
                              size: 50,
                              color: AppColors.primary,
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    _user?.fullName ?? "N/A",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _user?.email ?? "",
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const Divider(height: 40),

                  _buildInfoTile(
                    Icons.phone,
                    "Số điện thoại",
                    _user?.phone ?? "Chưa cập nhật",
                  ),
                  _buildInfoTile(
                    Icons.badge,
                    "CCCD",
                    _user?.cccd ?? "Chưa cập nhật",
                  ),
                  _buildInfoTile(
                    Icons.admin_panel_settings,
                    "Vai trò",
                    _user?.role ?? "N/A",
                  ),

                  const Divider(height: 20),

                  ListTile(
                    leading: const Icon(
                      Icons.lock_reset_rounded,
                      color: Colors.orange,
                    ),
                    title: const Text(
                      "Đổi mật khẩu",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _showChangePasswordDialog,
                  ),

                  ListTile(
                    leading: const Icon(
                      Icons.brightness_4,
                      color: AppColors.primary,
                    ),
                    title: const Text(
                      "Chế độ tối",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: ValueListenableBuilder<ThemeMode>(
                      valueListenable: AppThemeProvider.themeModeNotifier,
                      builder: (context, currentMode, child) {
                        final isDark = currentMode == ThemeMode.dark;
                        return Switch(
                          value: isDark,
                          onChanged: (value) =>
                              AppThemeProvider.toggleTheme(value),
                        );
                      },
                    ),
                  ),
                  const Divider(),

                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade50,
                        foregroundColor: Colors.red,
                        elevation: 0,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: Colors.red),
                        ),
                      ),
                      onPressed: () async {
                        await AuthController.logout();
                        if (!mounted) return;
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                          (r) => false,
                        );
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text(
                        "ĐĂNG XUẤT",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String value) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13, color: Colors.grey),
      ),
      subtitle: Text(
        value.isEmpty ? "Chưa cập nhật" : value,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white : Colors.black87,
        ),
      ),
    );
  }
}
