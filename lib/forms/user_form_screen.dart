import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/models.dart';
import '../dto/user_dto.dart';
import '../controllers/user_controller.dart';
import '../utils/colors.dart';
import '../services/upload_service.dart';

class UserFormScreen extends StatefulWidget {
  final User? user;
  const UserFormScreen({super.key, this.user});

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _cccdCtrl = TextEditingController();

  bool _status = true;
  File? _selectedImage;
  String? _currentImageUrl;
  bool _isUploading = false;

  bool _isSaving = false;
  late bool _isEditMode;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.user != null;

    if (_isEditMode) {
      _nameCtrl.text = widget.user!.fullName;
      _emailCtrl.text = widget.user!.email;
      _phoneCtrl.text = widget.user!.phone;
      _cccdCtrl.text = widget.user!.cccd;
      _status = widget.user!.status;

      _currentImageUrl = widget.user!.avatar.isNotEmpty
          ? widget.user!.avatar
          : null;
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 60,
    );

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _currentImageUrl = null;
      });
    }
  }

  Future<String?> _uploadSingleImage(File? imageFile) async {
    if (imageFile == null) return null;

    setState(() => _isUploading = true);
    final uploadedUrl = await ApiService.uploadImage(imageFile);
    setState(() => _isUploading = false);

    return uploadedUrl;
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _saveData() async {
    setState(() => _isSaving = true);

    final uploadedImageUrl = await _uploadSingleImage(_selectedImage);
    if (!mounted) return;

    if (_selectedImage != null && uploadedImageUrl == null) {
      _showErrorSnackBar("Lỗi tải ảnh lên Server!");
      setState(() => _isSaving = false);
      return;
    }

    String finalImageUrl = _currentImageUrl ?? '';
    if (uploadedImageUrl != null) {
      finalImageUrl = uploadedImageUrl;
    }

    final request = UserRequest(
      fullName: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      cccd: _cccdCtrl.text.trim(),
      role: 'STAFF',
      status: _status,
      avatar: finalImageUrl,
      password: _isEditMode ? null : "123456",
    );

    _submitUserData(request);
  }

  void _submitUserData(UserRequest request) {
    UserController.saveUser(
      id: _isEditMode ? widget.user!.id : null,
      request: request,
      onSuccess: () {
        _showSuccessSnackBar(
          _isEditMode
              ? "Cập nhật thành công!"
              : "Tạo tài khoản thành công! Mật khẩu mặc định: 123456",
        );
        if (!mounted) return;
        Navigator.pop(context);
      },
      onError: (msg) {
        if (!mounted) return;
        setState(() => _isSaving = false);
        _showErrorSnackBar(msg);
      },
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Xác nhận xóa"),
        content: const Text("Bạn có chắc chắn muốn xóa nhân viên này không?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _isSaving = true);
              UserController.deleteUser(
                widget.user!.id,
                onSuccess: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Đã xóa nhân viên!"),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Navigator.pop(context, true);
                },
                onError: (msg) {
                  if (!mounted) return;
                  setState(() => _isSaving = false);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(msg), backgroundColor: Colors.red),
                  );
                },
              );
            },
            child: const Text(
              "Xóa Nhân Viên",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String? displayUrl;
    if (_currentImageUrl != null && _currentImageUrl!.isNotEmpty) {
      displayUrl = _currentImageUrl!.startsWith('http')
          ? _currentImageUrl
          : 'http://10.0.2.2:8080$_currentImageUrl';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? "Cập Nhật Nhân Viên" : "Thêm Nhân Viên"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if (_isEditMode)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: "Xóa nhân viên",
              onPressed: _isSaving ? null : _confirmDelete,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: GestureDetector(
                onTap: _isUploading || _isSaving ? null : _pickImage,
                child: Stack(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.5),
                          width: 2,
                        ),
                        image: _selectedImage != null
                            ? DecorationImage(
                                image: FileImage(_selectedImage!),
                                fit: BoxFit.cover,
                              )
                            : (displayUrl != null)
                            ? DecorationImage(
                                image: NetworkImage(displayUrl),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: _selectedImage == null && displayUrl == null
                          ? Icon(
                              Icons.admin_panel_settings,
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
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: "Họ và Tên (*)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: "Email đăng nhập (*)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              enabled: !_isEditMode,
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: "Số điện thoại",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _cccdCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "CCCD",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (!_isEditMode)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Vai trò mặc định là Nhân viên. Mật khẩu khởi tạo sẽ là 123456.",
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),

            SwitchListTile(
              title: const Text(
                "Trạng thái hoạt động",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                _status
                    ? "Tài khoản đang hoạt động"
                    : "Tài khoản đang bị khóa tạm thời",
                style: TextStyle(color: _status ? Colors.green : Colors.red),
              ),
              value: _status,
              activeThumbColor: Colors.green,
              onChanged: (val) => setState(() => _status = val),
            ),

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                onPressed: _isSaving || _isUploading ? null : _saveData,
                child: _isSaving || _isUploading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        _isEditMode ? "LƯU THAY ĐỔI" : "TẠO TÀI KHOẢN",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
