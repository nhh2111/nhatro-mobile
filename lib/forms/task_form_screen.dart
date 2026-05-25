import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/models.dart';
import '../dto/task_dto.dart';
import '../controllers/task_controller.dart';
import '../controllers/house_controller.dart';
import '../controllers/room_controller.dart';
import '../services/task_api.dart';
import '../utils/colors.dart';
import '../config/app_config.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task;
  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _assigneeCtrl = TextEditingController();
  final _costCtrl = TextEditingController(text: '0');

  List<House> _houses = [];
  List<Room> _allRooms = [];
  List<Room> _filteredRooms = [];

  int? _selectedHouseId;
  int? _selectedRoomId;

  final List<String> _statusList = ['OPEN', 'IN_PROGRESS', 'CANCELLED', 'DONE'];
  String _selectedStatus = 'OPEN';

  bool _isLoadingData = true;
  bool _isSaving = false;
  bool _isUploading = false;
  late bool _isEditMode;

  List<File> _selectedImages = [];
  List<String> _currentImageUrls = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.task != null;
    _loadDropdownData();
  }

  Future<void> _loadDropdownData() async {
    final results = await Future.wait([
      HouseController.fetchHouses(pageSize: 100),
      RoomController.fetchRooms(pageSize: 1000),
    ]);

    setState(() {
      _houses = (results[0] as dynamic).houses as List<House>;
      _allRooms = (results[1] as dynamic).rooms as List<Room>;
      _isLoadingData = false;

      if (_isEditMode) {
        _titleCtrl.text = widget.task!.title;
        _contentCtrl.text = widget.task!.content;
        _assigneeCtrl.text = widget.task!.assignee;
        _costCtrl.text = widget.task!.cost.toString();

        String statusFromServer = widget.task!.status.toUpperCase();
        _selectedStatus = _statusList.contains(statusFromServer)
            ? statusFromServer
            : 'OPEN';

        _selectedHouseId = widget.task!.houseId;
        _selectedRoomId = widget.task!.roomId;
        _filteredRooms = _allRooms
            .where((r) => r.houseId == _selectedHouseId)
            .toList();

        if (widget.task!.imageUrl.isNotEmpty) {
          _currentImageUrls = widget.task!.imageUrl
              .split(',')
              .where((e) => e.trim().isNotEmpty)
              .toList();
        }
      }
    });
  }

  void _filterRoomsByHouse(int houseId) {
    setState(() {
      _filteredRooms = _allRooms.where((r) => r.houseId == houseId).toList();
      if (_selectedRoomId != null &&
          !_filteredRooms.any((r) => r.id == _selectedRoomId)) {
        _selectedRoomId = null;
      }
    });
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
      ).showSnackBar(SnackBar(content: Text("Lỗi khi chọn ảnh: $e")));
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
      final url = await TaskApi.uploadTaskImage(file);
      if (url == null) return null;
      uploadedUrls.add(url);
    }
    return uploadedUrls;
  }

  // String _resolveTaskImageUrl(String imageUrl) {
  //   if (imageUrl.isEmpty) return '';
  //   const String baseUrl = 'http://10.0.2.2:8080';
  //   String safeUrl = imageUrl
  //       .replaceAll('127.0.0.1', '10.0.2.2')
  //       .replaceAll('localhost', '10.0.2.2');
  //   return safeUrl.startsWith('http') ? safeUrl : '$baseUrl$safeUrl';
  // }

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

  Future<void> _saveData() async {
    if (_selectedHouseId == null) {
      _showErrorSnackBar("Chưa chọn Khu trọ!");
      return;
    }
    if (_titleCtrl.text.trim().isEmpty) {
      _showErrorSnackBar("Vui lòng nhập tiêu đề!");
      return;
    }

    setState(() {
      _isSaving = true;
      _isUploading = _selectedImages.isNotEmpty;
    });

    final newImageUrls = await _uploadMultipleImages(_selectedImages);

    if (!mounted) return;

    if (newImageUrls == null) {
      _showErrorSnackBar("Lỗi tải ảnh lên máy chủ. Vui lòng thử lại!");
      setState(() {
        _isSaving = false;
        _isUploading = false;
      });
      return;
    }

    setState(() => _isUploading = false);

    final allImageUrls = [..._currentImageUrls, ...newImageUrls];
    final mergedImagesString = allImageUrls.join(',');

    final request = TaskRequest(
      houseId: _selectedHouseId!,
      roomId: _selectedRoomId,
      title: _titleCtrl.text.trim(),
      content: _contentCtrl.text.trim(),
      imageUrl: mergedImagesString,
      status: _selectedStatus,
      assignee: _assigneeCtrl.text.trim(),
      cost: double.tryParse(_costCtrl.text) ?? 0,
    );

    _submitTaskData(request);
  }

  void _submitTaskData(TaskRequest request) {
    TaskController.saveTask(
      id: _isEditMode ? widget.task!.id : null,
      request: request,
      onSuccess: () {
        _showSuccessSnackBar(
          _isEditMode ? "Cập nhật thành công!" : "Tạo sự cố thành công!",
        );
        if (!mounted) return;
        Navigator.pop(context, true);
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
        content: const Text(
          "Bạn có chắc chắn muốn xóa sự cố này không? Dữ liệu không thể khôi phục!",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _isLoadingData = true);

              TaskController.deleteTask(
                widget.task!.id,
                onSuccess: () {
                  _showSuccessSnackBar("Xóa thành công!");
                  if (!mounted) return;
                  Navigator.pop(context, true);
                },
                onError: (msg) {
                  if (!mounted) return;
                  setState(() => _isLoadingData = false);
                  _showErrorSnackBar(msg);
                },
              );
            },
            child: const Text("Xóa", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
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
              title: const Text('Chụp ảnh mới'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.green),
              title: const Text('Chọn từ thư viện (Nhiều ảnh)'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? "Chi Tiết Sự Cố" : "Báo Cáo Sự Cố"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if (_isEditMode)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.white),
              tooltip: "Xóa sự cố",
              onPressed: _confirmDelete,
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
                  DropdownButtonFormField<int>(
                    value: _houses.any((h) => h.id == _selectedHouseId)
                        ? _selectedHouseId
                        : null,
                    decoration: const InputDecoration(
                      labelText: "Khu trọ (*)",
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
                    onChanged: (val) {
                      setState(() => _selectedHouseId = val);
                      if (val != null) _filterRoomsByHouse(val);
                    },
                  ),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<int?>(
                    value:
                        (_selectedRoomId == null ||
                            _filteredRooms.any((r) => r.id == _selectedRoomId))
                        ? _selectedRoomId
                        : null,
                    decoration: const InputDecoration(
                      labelText: "Phòng (Để trống nếu sự cố chung)",
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text("-- Sự cố chung (Sân, Cổng...) --"),
                      ),
                      ..._filteredRooms.map(
                        (r) => DropdownMenuItem(
                          value: r.id,
                          child: Text("Phòng ${r.roomNumber}"),
                        ),
                      ),
                    ],
                    onChanged: _selectedHouseId == null
                        ? null
                        : (val) => setState(() => _selectedRoomId = val),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                      labelText: "Tiêu đề (*)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _contentCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: "Mô tả chi tiết",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Hình ảnh đính kèm",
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
                            return _buildImageItem(
                              imageWidget: Image.network(
                                '${AppConfig.serverUrl}$url', // Dùng biến $url thay vì $imgUrl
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
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _statusList.contains(_selectedStatus)
                              ? _selectedStatus
                              : 'OPEN',
                          decoration: const InputDecoration(
                            labelText: "Trạng thái",
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'OPEN',
                              child: Text("Mới tiếp nhận"),
                            ),
                            DropdownMenuItem(
                              value: 'IN_PROGRESS',
                              child: Text("Đang xử lý"),
                            ),
                            DropdownMenuItem(
                              value: 'CANCELLED',
                              child: Text("Đã hủy"),
                            ),
                            DropdownMenuItem(
                              value: 'DONE',
                              child: Text("Hoàn thành"),
                            ),
                          ],
                          onChanged: (val) =>
                              setState(() => _selectedStatus = val!),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _assigneeCtrl,
                          decoration: const InputDecoration(
                            labelText: "Người phụ trách",
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _costCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Chi phí sửa chữa (VNĐ)",
                      border: OutlineInputBorder(),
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
                          : const Text(
                              "LƯU THÔNG TIN",
                              style: TextStyle(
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
