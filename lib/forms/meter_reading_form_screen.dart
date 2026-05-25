import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/models.dart';
import '../dto/meter_reading_dto.dart';
import '../controllers/meter_reading_controller.dart';
import '../controllers/room_controller.dart';
import '../controllers/house_controller.dart';
import '../controllers/service_controller.dart';
import '../services/upload_service.dart';
import '../utils/colors.dart';

class MeterReadingFormScreen extends StatefulWidget {
  final MeterReading? reading;
  const MeterReadingFormScreen({super.key, this.reading});

  @override
  State<MeterReadingFormScreen> createState() => _MeterReadingFormScreenState();
}

class _MeterReadingFormScreenState extends State<MeterReadingFormScreen> {
  final _monthCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _oldIndexCtrl = TextEditingController(text: '0');
  final _newIndexCtrl = TextEditingController();

  List<House> _houses = [];
  List<Room> _allRooms = [];
  List<Service> _services = [];

  int? _selectedHouseId;
  int? _selectedRoomId;
  int? _selectedServiceId;

  bool _isLoadingData = true;
  bool _isSaving = false;
  bool _isUploading = false;
  late bool _isEditMode;

  // QUẢN LÝ ẢNH ĐỒNG HỒ
  List<File> _selectedImages = [];
  List<String> _currentImageUrls = [];
  final ImagePicker _picker = ImagePicker();

  List<Room> get _filteredRooms {
    var validRooms = _allRooms.where((r) {
      if (_selectedRoomId != null && r.id == _selectedRoomId) {
        return true;
      }
      return r.status.toUpperCase() == 'OCCUPIED' ||
          r.status.toUpperCase() == 'RENTED';
    }).toList();

    if (_selectedHouseId == null) return validRooms;
    return validRooms.where((r) => r.houseId == _selectedHouseId).toList();
  }

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.reading != null;

    final now = DateTime.now();
    _monthCtrl.text = "${now.month.toString().padLeft(2, '0')}-${now.year}";
    _dateCtrl.text =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    _loadDropdownData();
  }

  Future<void> _loadDropdownData() async {
    final results = await Future.wait([
      HouseController.fetchHouses(pageSize: 100),
      RoomController.fetchRooms(pageSize: 1000),
      ServiceController.fetchAllServices(),
    ]);

    final tempHouses = (results[0] as dynamic).houses as List<House>;
    final tempAllRooms = (results[1] as dynamic).rooms as List<Room>;
    final tempServices = (results[2] as List<Service>).where((s) {
      if (_isEditMode &&
          widget.reading != null &&
          s.id == widget.reading!.serviceId) {
        return true;
      }

      final type = s.serviceType.toUpperCase();
      final name = s.name.toLowerCase();

      return type == 'ELECTRICITY' ||
          type == 'WATER' ||
          name.contains('điện') ||
          name.contains('nước');
    }).toList();

    int? tempSelectedRoomId;
    int? tempSelectedServiceId;
    int? tempSelectedHouseId;

    if (_isEditMode && widget.reading != null) {
      tempSelectedRoomId = widget.reading!.roomId;
      tempSelectedServiceId = widget.reading!.serviceId;
      _monthCtrl.text = widget.reading!.billingMonth;
      _dateCtrl.text = widget.reading!.readingDate;
      _oldIndexCtrl.text = widget.reading!.oldIndex.toString();
      _newIndexCtrl.text = widget.reading!.newIndex.toString();

      // Load ảnh cũ
      if (widget.reading!.imageUrl.isNotEmpty) {
        _currentImageUrls = widget.reading!.imageUrl
            .split(',')
            .where((e) => e.trim().isNotEmpty)
            .toList();
      }

      try {
        final room = tempAllRooms.firstWhere((r) => r.id == tempSelectedRoomId);
        tempSelectedHouseId = room.houseId;
      } catch (e) {
        tempSelectedRoomId = null;
      }
    }

    setState(() {
      _houses = tempHouses;
      _allRooms = tempAllRooms;
      _services = tempServices;
      _selectedHouseId = tempSelectedHouseId;
      _selectedRoomId = tempSelectedRoomId;
      _selectedServiceId = tempSelectedServiceId;
      _isLoadingData = false;
    });
  }

  Future<void> _fetchOldIndex() async {
    if (_selectedRoomId != null && _selectedServiceId != null && !_isEditMode) {
      final currentDate = _dateCtrl.text.isNotEmpty
          ? _dateCtrl.text
          : DateTime.now().toIso8601String().split('T')[0];

      final oldIndex = await MeterReadingController.fetchLatestIndex(
        _selectedRoomId!,
        _selectedServiceId!,
        currentDate,
      );
      setState(() {
        _oldIndexCtrl.text = oldIndex.toString();
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      if (source == ImageSource.gallery) {
        final List<XFile> pickedFiles = await _picker.pickMultiImage(
          imageQuality: 80,
        );
        if (pickedFiles.isNotEmpty) {
          setState(() {
            _selectedImages.addAll(pickedFiles.map((e) => File(e.path)));
          });
        }
      } else {
        final XFile? pickedFile = await _picker.pickImage(
          source: source,
          maxWidth: 1024,
          imageQuality: 80,
        );
        if (pickedFile != null) {
          setState(() {
            _selectedImages.add(File(pickedFile.path));
          });
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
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

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.blue),
              title: const Text('Chụp ảnh đồng hồ'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.green),
              title: const Text('Chọn từ thư viện'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _saveData() async {
    if (_selectedRoomId == null ||
        _selectedServiceId == null ||
        _newIndexCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Vui lòng điền đủ thông tin bắt buộc (*)"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
      _isUploading = _selectedImages.isNotEmpty;
    });

    final newImageUrls = await _uploadMultipleImages(_selectedImages);

    if (!mounted) return;
    if (newImageUrls == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Lỗi tải ảnh lên máy chủ!"),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _isUploading = false;
        _isSaving = false;
      });
      return;
    }

    setState(() => _isUploading = false);

    final allImageUrls = [..._currentImageUrls, ...newImageUrls];
    final mergedImagesString = allImageUrls.join(',');

    final request = MeterReadingRequest(
      roomId: _selectedRoomId!,
      serviceId: _selectedServiceId!,
      billingMonth: _monthCtrl.text,
      readingDate: _dateCtrl.text,
      oldIndex: double.tryParse(_oldIndexCtrl.text) ?? 0,
      newIndex: double.tryParse(_newIndexCtrl.text) ?? 0,
      imageUrl: mergedImagesString,
    );

    MeterReadingController.saveReading(
      id: _isEditMode ? widget.reading!.id : null,
      request: request,
      onSuccess: () {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditMode ? "Sửa thành công!" : "Chốt số thành công!",
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      },
      onError: (msg) {
        if (!mounted) return;
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg, style: const TextStyle(color: Colors.white)),
            backgroundColor: Colors.red,
          ),
        );
      },
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Xác nhận xóa"),
        content: const Text("Bạn có chắc chắn muốn xóa số đo này không?"),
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

              MeterReadingController.deleteReading(
                widget.reading!.id,
                onSuccess: () {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Đã xóa số đo!"),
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
              "Xóa Số Đo",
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
        title: Text(_isEditMode ? "Sửa Số Đo" : "Chốt Điện Nước"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if (_isEditMode)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: "Xóa số đo",
              onPressed: _isSaving ? null : _confirmDelete,
            ),
        ],
      ),
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Khu Trọ / Tòa Nhà",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int?>(
                    value: _selectedHouseId,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text("-- Chọn khu trọ --"),
                      ),
                      ..._houses.map(
                        (h) =>
                            DropdownMenuItem(value: h.id, child: Text(h.name)),
                      ),
                    ],
                    onChanged: (val) {
                      setState(() {
                        _selectedHouseId = val;
                        _selectedRoomId = null;
                        _oldIndexCtrl.text = "0";
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    "Chọn Phòng (Đang thuê)",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int?>(
                    value: _selectedRoomId,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    onChanged: _filteredRooms.isEmpty
                        ? null
                        : (val) {
                            setState(() => _selectedRoomId = val);
                            _fetchOldIndex();
                          },
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text("-- Chọn phòng --"),
                      ),
                      ..._filteredRooms.map(
                        (r) => DropdownMenuItem(
                          value: r.id,
                          child: Text("Phòng ${r.roomNumber}"),
                        ),
                      ),
                    ],
                  ),
                  if (_selectedHouseId != null && _filteredRooms.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 8.0),
                      child: Text(
                        "Khu trọ này chưa có phòng nào đang thuê.",
                        style: TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ),
                  const SizedBox(height: 16),

                  const Text(
                    "Chọn Dịch Vụ",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int?>(
                    value: _selectedServiceId,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text("-- Chọn dịch vụ --"),
                      ),
                      ..._services.map(
                        (s) =>
                            DropdownMenuItem(value: s.id, child: Text(s.name)),
                      ),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedServiceId = val);
                      _fetchOldIndex();
                    },
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Tháng chốt",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _monthCtrl,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Ngày ghi",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _dateCtrl,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                suffixIcon: Icon(
                                  Icons.calendar_today,
                                  size: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Chỉ Số Cũ",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _oldIndexCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: Colors.green,
                                    width: 2,
                                  ),
                                ),
                              ),
                              readOnly: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Chỉ Số Mới",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _newIndexCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: Colors.green,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Thêm ảnh đồng hồ (tùy chọn)",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _isUploading || _isSaving
                            ? null
                            : _showImagePickerOptions,
                        icon: const Icon(Icons.add_photo_alternate),
                        label: const Text("Thêm ảnh"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  if (_currentImageUrls.isEmpty && _selectedImages.isEmpty)
                    GestureDetector(
                      onTap: _isUploading || _isSaving
                          ? null
                          : _showImagePickerOptions,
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
                              Icons.camera_alt_outlined,
                              size: 40,
                              color: AppColors.primary.withOpacity(0.5),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Nhấn để chụp đồng hồ",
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
                              _isEditMode ? "LƯU THAY ĐỔI" : "CHỐT SỐ",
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
