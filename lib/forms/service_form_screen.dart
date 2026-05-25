import 'package:flutter/material.dart';
import '../models/models.dart';
import '../dto/service_dto.dart';
import '../controllers/service_controller.dart';
import '../utils/colors.dart';

class ServiceFormScreen extends StatefulWidget {
  final Service? service;
  const ServiceFormScreen({super.key, this.service});

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _unitCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  final List<String> _validTypes = [
    'FIXED',
    'METER',
    'PER_PERSON',
    'PER_MOTORBIKE',
    'PER_CAR',
  ];
  String _selectedType = 'METER';

  bool _isSaving = false;
  late bool _isEditMode;

  final List<Map<String, String>> _serviceTypes = [
    {'value': 'METER', 'label': 'Theo chỉ số (Điện, Nước...)'},
    {'value': 'FIXED', 'label': 'Cố định (Rác, WiFi...)'},
    {'value': 'PER_PERSON', 'label': 'Theo đầu người'},
    {'value': 'PER_MOTORBIKE', 'label': 'Theo số xe máy'},
    {'value': 'PER_CAR', 'label': 'Theo số ô tô'},
  ];

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.service != null;
    if (_isEditMode) {
      _nameCtrl.text = widget.service!.name;
      _priceCtrl.text = widget.service!.unitPrice.toString();
      _unitCtrl.text = widget.service!.unit;
      _descCtrl.text = widget.service!.description;

      String typeFromServer = widget.service!.serviceType.toUpperCase();
      _selectedType = _validTypes.contains(typeFromServer)
          ? typeFromServer
          : 'METER';
    }
  }

  void _saveData() {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vui lòng nhập tên dịch vụ!")),
      );
      return;
    }

    setState(() => _isSaving = true);
    final request = ServiceRequest(
      name: _nameCtrl.text.trim(),
      serviceType: _selectedType,
      unitPrice: double.tryParse(_priceCtrl.text) ?? 0,
      unit: _unitCtrl.text.trim(),
      description: _descCtrl.text.trim(),
    );

    ServiceController.saveService(
      id: _isEditMode ? widget.service!.id : null,
      request: request,
      onSuccess: () {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditMode ? "Cập nhật thành công!" : "Tạo thành công!",
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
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
        content: const Text("Bạn có chắc chắn muốn xóa dịch vụ này không?"),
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

              ServiceController.deleteService(
                widget.service!.id,
                onSuccess: () {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Đã xóa dịch vụ!"),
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
              "Xóa Dịch Vụ",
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
        title: Text(_isEditMode ? "Sửa Dịch Vụ" : "Thêm Dịch Vụ Mới"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          Builder(
            builder: (context) {
              if (!_isEditMode) return const SizedBox();

              final nameStr = widget.service!.name.toLowerCase();
              final isMandatory =
                  nameStr.contains('điện') || nameStr.contains('nước');

              if (isMandatory) return const SizedBox();

              return IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: "Xóa dịch vụ",
                onPressed: _isSaving ? null : _confirmDelete,
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: "Tên dịch vụ (VD: Tiền Điện, Tiền Rác)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.label_important_outline),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedType,
              decoration: const InputDecoration(
                labelText: "Loại tính phí",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: _serviceTypes
                  .map(
                    (type) => DropdownMenuItem(
                      value: type['value'],
                      child: Text(type['label']!),
                    ),
                  )
                  .toList(),
              onChanged: (val) => setState(() => _selectedType = val!),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Đơn giá (VNĐ)",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _unitCtrl,
                    decoration: const InputDecoration(
                      labelText: "Đơn vị (kWh, khối, xe...)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: "Ghi chú thêm",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.notes),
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
                onPressed: _isSaving ? null : _saveData,
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        _isEditMode ? "LƯU THAY ĐỔI" : "TẠO DỊCH VỤ",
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
