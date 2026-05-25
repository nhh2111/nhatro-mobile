import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/models.dart';
import '../dto/tenant_dto.dart';
import '../controllers/tenant_controller.dart';
import '../utils/colors.dart';
import '../services/upload_service.dart';

class TenantFormScreen extends StatefulWidget {
  final Tenant? tenant;
  const TenantFormScreen({super.key, this.tenant});

  @override
  State<TenantFormScreen> createState() => _TenantFormScreenState();
}

class _TenantFormScreenState extends State<TenantFormScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _cccdCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _motorbikeCtrl = TextEditingController(text: '0');
  final _carCtrl = TextEditingController(text: '0');
  final _licensePlateCtrl = TextEditingController();

  String _selectedGender = 'MALE';
  File? _selectedImage;
  String? _currentImageUrl;
  bool _isUploading = false;
  bool _isSaving = false;
  late bool _isEditMode;

  final List<String> _validGenders = ['MALE', 'FEMALE', 'OTHER'];

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.tenant != null;

    if (_isEditMode) {
      _nameCtrl.text = widget.tenant!.fullName;
      _phoneCtrl.text = widget.tenant!.phone;
      _cccdCtrl.text = widget.tenant!.cccd;

      String rawDob = widget.tenant!.dob;
      if (rawDob.contains('T')) {
        _dobCtrl.text = rawDob.split('T')[0];
      } else {
        _dobCtrl.text = rawDob;
      }

      _addressCtrl.text = widget.tenant!.address;
      _motorbikeCtrl.text = widget.tenant!.motorbikeCount.toString();
      _carCtrl.text = widget.tenant!.carCount.toString();
      _licensePlateCtrl.text = widget.tenant!.licensePlates;

      String genderFromServer = widget.tenant!.gender.toUpperCase();
      if (_validGenders.contains(genderFromServer)) {
        _selectedGender = genderFromServer;
      } else {
        _selectedGender = 'MALE';
      }

      _currentImageUrl = widget.tenant!.imageUrl.isNotEmpty
          ? widget.tenant!.imageUrl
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
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  void _saveData() async {
    if (_dobCtrl.text.isEmpty) {
      _showErrorSnackBar("Vui lòng chọn ngày sinh!");
      return;
    }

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

    final request = TenantRequest(
      fullName: _nameCtrl.text.trim(),
      cccd: _cccdCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      dob: _dobCtrl.text.trim(),
      gender: _selectedGender,
      address: _addressCtrl.text.trim(),
      motorbikeCount: int.tryParse(_motorbikeCtrl.text) ?? 0,
      carCount: int.tryParse(_carCtrl.text) ?? 0,
      licensePlates: _licensePlateCtrl.text.trim(),
      imageUrl: finalImageUrl,
    );

    _submitTenantData(request);
  }

  void _submitTenantData(TenantRequest request) {
    TenantController.saveTenant(
      id: _isEditMode ? widget.tenant!.id : null,
      request: request,
      onSuccess: () {
        _showSuccessSnackBar(
          _isEditMode ? "Cập nhật thành công!" : "Đã thêm khách thuê!",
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

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobCtrl.text =
            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Xác nhận xóa"),
        content: const Text("Bạn có chắc chắn muốn xóa khách thuê này không?"),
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

              TenantController.deleteTenant(
                widget.tenant!.id,
                onSuccess: () {
                  _showSuccessSnackBar("Đã xóa khách thuê!");
                  if (!mounted) return;
                  Navigator.pop(context, true);
                },
                onError: (msg) {
                  if (!mounted) return;
                  setState(() => _isSaving = false);
                  _showErrorSnackBar(msg);
                },
              );
            },
            child: const Text(
              "Xóa Khách Thuê",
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
        title: Text(_isEditMode ? "Sửa Khách Thuê" : "Thêm Khách Mới"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if (_isEditMode)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: "Xóa khách thuê",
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
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              "THÔNG TIN CÁ NHÂN",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const Divider(),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: "Họ và Tên (*)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: "Số điện thoại (*)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedGender,
                    decoration: const InputDecoration(
                      labelText: "Giới tính",
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'MALE', child: Text("Nam")),
                      DropdownMenuItem(value: 'FEMALE', child: Text("Nữ")),
                      DropdownMenuItem(value: 'OTHER', child: Text("Khác")),
                    ],
                    onChanged: (val) => setState(() => _selectedGender = val!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cccdCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Số CCCD (*)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _dobCtrl,
                    readOnly: true,
                    onTap: _selectDate,
                    decoration: const InputDecoration(
                      labelText: "Ngày sinh (*)",
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_month),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _addressCtrl,
              decoration: const InputDecoration(
                labelText: "Quê quán / Địa chỉ TT",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),
            const Text(
              "THÔNG TIN PHƯƠNG TIỆN",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const Divider(),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _motorbikeCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Số lượng Xe máy",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _carCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Số lượng Ô tô",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _licensePlateCtrl,
              decoration: const InputDecoration(
                labelText: "Biển số xe (Cách nhau bằng dấu phẩy)",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: _isSaving || _isUploading ? null : _saveData,
                child: _isSaving || _isUploading
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            "Đang lưu...",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        _isEditMode ? "LƯU THAY ĐỔI" : "TẠO KHÁCH THUÊ",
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
