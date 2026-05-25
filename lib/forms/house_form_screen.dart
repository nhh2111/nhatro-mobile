import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/models.dart';
import '../dto/house_dto.dart';
import '../controllers/house_controller.dart';
import '../utils/colors.dart';
import '../services/upload_service.dart';
import '../config/app_config.dart';

class HouseFormScreen extends StatefulWidget {
  final House? house;
  const HouseFormScreen({super.key, this.house});

  @override
  State<HouseFormScreen> createState() => _HouseFormScreenState();
}

class _HouseFormScreenState extends State<HouseFormScreen> {
  final _nameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _wardCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  List<File> _selectedImages = [];
  List<String> _currentImageUrls = [];

  bool _isUploading = false;
  bool _isSaving = false;
  late bool _isEditMode;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.house != null;

    if (_isEditMode) {
      _nameCtrl.text = widget.house!.name;
      _cityCtrl.text = widget.house!.city;
      _districtCtrl.text = widget.house!.district;
      _wardCtrl.text = widget.house!.ward;
      _addressCtrl.text = widget.house!.address;

      if (widget.house!.images.isNotEmpty) {
        _currentImageUrls = widget.house!.images
            .split(',')
            .where((e) => e.trim().isNotEmpty)
            .toList();
      }
    }
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage(imageQuality: 70);

    if (pickedFiles.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(pickedFiles.map((e) => File(e.path)));
      });
    }
  }

  void _removeOldImage(int index) {
    setState(() {
      _currentImageUrls.removeAt(index);
    });
  }

  void _removeNewImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<List<String>?> _uploadMultipleImages(List<File> images) async {
    if (images.isEmpty) return [];

    List<String> uploadedUrls = [];
    for (var file in images) {
      final url = await ApiService.uploadImage(file);
      if (url == null) return null;

      uploadedUrls.add(url);
    }
    return uploadedUrls;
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
    setState(() {
      _isSaving = true;
      _isUploading = _selectedImages.isNotEmpty;
    });

    final newImageUrls = await _uploadMultipleImages(_selectedImages);

    if (!mounted) return;
    if (newImageUrls == null) {
      _showErrorSnackBar("Có lỗi khi tải một số ảnh lên Server!");
      setState(() {
        _isUploading = false;
        _isSaving = false;
      });
      return;
    }

    setState(() => _isUploading = false);

    final allImageUrls = [..._currentImageUrls, ...newImageUrls];
    final mergedImagesString = allImageUrls.join(',');

    final request = HouseRequest(
      name: _nameCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      district: _districtCtrl.text.trim(),
      ward: _wardCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      images: mergedImagesString,
    );

    _submitHouseData(request);
  }

  void _submitHouseData(HouseRequest request) {
    HouseController.saveHouse(
      id: _isEditMode ? widget.house!.id : null,
      request: request,
      onSuccess: () {
        _showSuccessSnackBar(
          _isEditMode ? "Sửa thành công!" : "Thêm thành công!",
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
        content: const Text("Bạn có chắc chắn muốn xóa khu trọ này không?"),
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

              HouseController.deleteHouse(
                widget.house!.id,
                onSuccess: () {
                  _showSuccessSnackBar("Đã xóa khu trọ!");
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
              "Xóa Khu Trọ",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? "Sửa Khu Trọ" : "Thêm Khu Trọ Mới"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if (_isEditMode)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: "Xóa khu trọ",
              onPressed: _isSaving ? null : _confirmDelete,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Hình ảnh khu trọ",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                TextButton.icon(
                  onPressed: _isUploading || _isSaving ? null : _pickImages,
                  icon: const Icon(Icons.add_photo_alternate),
                  label: const Text("Thêm ảnh"),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (_currentImageUrls.isEmpty && _selectedImages.isEmpty)
              GestureDetector(
                onTap: _isUploading || _isSaving ? null : _pickImages,
                child: Container(
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.grey.shade300,
                      width: 2,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.image_search,
                        size: 40,
                        color: AppColors.primary.withOpacity(0.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Chưa có hình ảnh nào",
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              )
            else
              SizedBox(
                height: 120,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ..._currentImageUrls.asMap().entries.map((entry) {
                      int index = entry.key;
                      String url = entry.value;
                      String fullUrl = url.startsWith('http')
                          ? url
                          : '${AppConfig.serverUrl}$url';

                      return _buildImageItem(
                        imageWidget: Image.network(
                          fullUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.broken_image),
                        ),
                        onDelete: () => _removeOldImage(index),
                      );
                    }),

                    ..._selectedImages.asMap().entries.map((entry) {
                      int index = entry.key;
                      File file = entry.value;

                      return _buildImageItem(
                        imageWidget: Image.file(file, fit: BoxFit.cover),
                        onDelete: () => _removeNewImage(index),
                        isNew: true,
                      );
                    }),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: "Tên khu trọ (*)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _addressCtrl,
              decoration: const InputDecoration(
                labelText: "Số nhà/Đường (*)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _wardCtrl,
                    decoration: const InputDecoration(
                      labelText: "Phường/Xã",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _districtCtrl,
                    decoration: const InputDecoration(
                      labelText: "Quận/Huyện",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cityCtrl,
              decoration: const InputDecoration(
                labelText: "Tỉnh/Thành phố",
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
                        _isEditMode ? "LƯU THAY ĐỔI" : "TẠO MỚI",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildImageItem({
    required Widget imageWidget,
    required VoidCallback onDelete,
    bool isNew = false,
  }) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: imageWidget,
            ),
          ),
          if (isNew)
            Positioned(
              bottom: 4,
              left: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  "Mới",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: _isUploading || _isSaving ? null : onDelete,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
