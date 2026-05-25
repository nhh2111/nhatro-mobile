import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/models.dart';
import '../dto/room_dto.dart';
import '../controllers/room_controller.dart';
import '../controllers/house_controller.dart';
import '../utils/colors.dart';
import '../services/upload_service.dart';

class RoomFormScreen extends StatefulWidget {
  final Room? room;
  const RoomFormScreen({super.key, this.room});

  @override
  State<RoomFormScreen> createState() => _RoomFormScreenState();
}

class _RoomFormScreenState extends State<RoomFormScreen> {
  final _roomNumberCtrl = TextEditingController();
  final _floorCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _maxOccupantsCtrl = TextEditingController();
  final _widthCtrl = TextEditingController();
  final _lengthCtrl = TextEditingController();

  int? _selectedHouseId;
  String _selectedGender = 'ALL';
  String _selectedStatus = 'AVAILABLE';

  List<File> _selectedImages = [];
  List<String> _currentImageUrls = [];
  bool _isUploading = false;

  List<House> _houses = [];
  bool _isLoadingHouses = true;
  bool _isSaving = false;
  late bool _isEditMode;

  // Biến kiểm tra xem phòng có đang có người ở không
  bool _hasOccupants = false;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.room != null;
    _loadHouses();

    if (_isEditMode) {
      _selectedHouseId = widget.room!.houseId;
      _roomNumberCtrl.text = widget.room!.roomNumber;
      _floorCtrl.text = widget.room!.floor.toString();
      _priceCtrl.text = widget.room!.basePrice.toString();
      _maxOccupantsCtrl.text = widget.room!.maxOccupants.toString();
      _widthCtrl.text = widget.room!.width.toString();
      _lengthCtrl.text = widget.room!.length.toString();

      List<String> validGenders = ['ALL', 'MALE', 'FEMALE'];
      String genderFromServer = widget.room!.genderRestriction.toUpperCase();
      _selectedGender = validGenders.contains(genderFromServer)
          ? genderFromServer
          : 'ALL';

      // Kiểm tra nếu phòng đang có khách (OCCUPIED hoặc số người > 0)
      if (widget.room!.status == 'OCCUPIED' ||
          widget.room!.currentOccupants > 0) {
        _hasOccupants = true;
        _selectedStatus = 'OCCUPIED'; // Ép cứng trạng thái là OCCUPIED
      } else {
        // Nếu phòng không có người, chỉ nhận AVAILABLE hoặc MAINTENANCE
        String statusFromServer = widget.room!.status.toUpperCase();
        _selectedStatus = statusFromServer == 'MAINTENANCE'
            ? 'MAINTENANCE'
            : 'AVAILABLE';
      }

      if (widget.room!.images.isNotEmpty) {
        _currentImageUrls = widget.room!.images
            .split(',')
            .where((e) => e.trim().isNotEmpty)
            .toList();
      }
    }
  }

  Future<void> _loadHouses() async {
    final result = await HouseController.fetchHouses(pageSize: 100);

    if (mounted) {
      setState(() {
        _houses = result.houses;
        _isLoadingHouses = false;

        if (!_isEditMode && _houses.isNotEmpty) {
          _selectedHouseId = _houses.first.id;
        }
      });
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

  void _removeOldImage(int index) =>
      setState(() => _currentImageUrls.removeAt(index));
  void _removeNewImage(int index) =>
      setState(() => _selectedImages.removeAt(index));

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
    if (_selectedHouseId == null) {
      _showErrorSnackBar("Chưa chọn Khu trọ!");
      return;
    }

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

    final request = RoomRequest(
      houseId: _selectedHouseId!,
      roomNumber: _roomNumberCtrl.text.trim(),
      floor: int.tryParse(_floorCtrl.text) ?? 1,
      width: double.tryParse(_widthCtrl.text) ?? 0,
      length: double.tryParse(_lengthCtrl.text) ?? 0,
      basePrice: double.tryParse(_priceCtrl.text) ?? 0,
      maxOccupants: int.tryParse(_maxOccupantsCtrl.text) ?? 2,
      genderRestriction: _selectedGender,
      status: _selectedStatus,
      description: "Phòng trọ hệ thống",
      images: mergedImagesString,
    );

    _submitRoomData(request);
  }

  void _submitRoomData(RoomRequest request) {
    RoomController.saveRoom(
      id: _isEditMode ? widget.room!.id : null,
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
        content: const Text("Bạn có chắc chắn muốn xóa phòng này không?"),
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

              RoomController.deleteRoom(
                widget.room!.id,
                onSuccess: () {
                  _showSuccessSnackBar("Đã xóa phòng!");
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
              "Xóa Phòng",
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
        title: Text(_isEditMode ? "Sửa Thông Tin Phòng" : "Thêm Phòng Mới"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if (_isEditMode)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: "Xóa phòng",
              onPressed: _isSaving ? null : _confirmDelete,
            ),
        ],
      ),
      body: _isLoadingHouses
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Hình ảnh phòng",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _isUploading || _isSaving
                            ? null
                            : _pickImages,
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
                                : 'http://10.0.2.2:8080$url';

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

                  DropdownButtonFormField<int>(
                    value: _houses.any((h) => h.id == _selectedHouseId)
                        ? _selectedHouseId
                        : null,
                    decoration: const InputDecoration(
                      labelText: "Thuộc khu trọ (*)",
                      border: OutlineInputBorder(),
                    ),
                    items: _houses
                        .map(
                          (h) => DropdownMenuItem(
                            value: h.id,
                            child: Text(h.name),
                          ),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => _selectedHouseId = val),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _roomNumberCtrl,
                          decoration: const InputDecoration(
                            labelText: "Mã phòng (*)",
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _floorCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: "Tầng",
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Giá thuê cơ bản (VNĐ)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _widthCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: "Rộng (m)",
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _lengthCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: "Dài (m)",
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _maxOccupantsCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: "Số người TĐ",
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedGender,
                          decoration: const InputDecoration(
                            labelText: "Giới tính",
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'ALL',
                              child: Text("Tất cả"),
                            ),
                            DropdownMenuItem(
                              value: 'MALE',
                              child: Text("Chỉ Nam"),
                            ),
                            DropdownMenuItem(
                              value: 'FEMALE',
                              child: Text("Chỉ Nữ"),
                            ),
                          ],
                          onChanged: (val) =>
                              setState(() => _selectedGender = val!),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // --- LOGIC KHÓA DROPDOWN TRẠNG THÁI ---
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedStatus,
                          decoration: InputDecoration(
                            labelText: "Trạng thái",
                            border: const OutlineInputBorder(),
                            // Làm mờ viền nếu bị khóa
                            enabledBorder: _hasOccupants
                                ? OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                  )
                                : const OutlineInputBorder(),
                          ),
                          items: _hasOccupants
                              ? const [
                                  DropdownMenuItem(
                                    value: 'OCCUPIED',
                                    child: Text(
                                      "Đã có khách",
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ]
                              : const [
                                  DropdownMenuItem(
                                    value: 'AVAILABLE',
                                    child: Text("Phòng trống"),
                                  ),
                                  DropdownMenuItem(
                                    value: 'MAINTENANCE',
                                    child: Text("Đang bảo trì"),
                                  ),
                                ],
                          onChanged: _hasOccupants
                              ? null
                              : (val) => setState(() => _selectedStatus = val!),
                        ),
                      ),
                    ],
                  ),

                  if (_hasOccupants)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        "* Không thể sửa trạng thái vì phòng đang có Khách thuê.",
                        style: TextStyle(
                          color: Colors.red.shade300,
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),

                  const SizedBox(height: 32),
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
                              _isEditMode ? "LƯU THAY ĐỔI" : "TẠO PHÒNG MỚI",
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
