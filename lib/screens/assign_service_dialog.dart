import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/service_api.dart';
import '../services/room_service.dart';
import '../utils/colors.dart';
import '../utils/theme_provider.dart';
import '../utils/formatters.dart';

class AssignServiceDialog extends StatefulWidget {
  final Room room;

  const AssignServiceDialog({super.key, required this.room});

  @override
  State<AssignServiceDialog> createState() => _AssignServiceDialogState();
}

class _AssignServiceDialogState extends State<AssignServiceDialog> {
  bool _isLoading = true;
  List<Service> _allServices = [];
  final List<int> _selectedServiceIds = [];

  bool get _isDarkMode => AppThemeProvider.isDarkMode;
  Color get _textColor => _isDarkMode ? Colors.white : AppColors.textMain;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        ServiceApi.getAllServices(),
        RoomApiService.getServicesForRoom(widget.room.id),
      ]);

      final allServices = results[0];
      final currentServices = results[1];

      setState(() {
        _allServices = allServices;
        _selectedServiceIds.addAll(currentServices.map((s) => s.id));

        for (var service in _allServices) {
          final nameStr = service.name.toLowerCase();
          bool isMandatory =
              nameStr.contains('điện') || nameStr.contains('nước');

          if (isMandatory && !_selectedServiceIds.contains(service.id)) {
            _selectedServiceIds.add(service.id);
          }
        }

        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveServices() async {
    setState(() => _isLoading = true);
    final success = await RoomApiService.assignServicesToRoom(
      widget.room.id,
      _selectedServiceIds,
    );

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã cập nhật dịch vụ cho phòng thành công!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lỗi khi cập nhật dịch vụ. Vui lòng thử lại.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        "Gán dịch vụ - P.${widget.room.roomNumber}",
        style: TextStyle(
          color: _textColor,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: _isLoading
            ? const SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator()),
              )
            : _allServices.isEmpty
            ? const Text("Chưa có dịch vụ nào trong hệ thống.")
            : ListView.builder(
                shrinkWrap: true,
                itemCount: _allServices.length,
                itemBuilder: (context, index) {
                  final service = _allServices[index];
                  final isSelected = _selectedServiceIds.contains(service.id);
                  final nameStr = service.name.toLowerCase();
                  final isMandatory =
                      nameStr.contains('điện') || nameStr.contains('nước');

                  return CheckboxListTile(
                    activeColor: isMandatory ? Colors.grey : Colors.blue,
                    checkColor: Colors.white,
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            service.name,
                            style: TextStyle(
                              color: _textColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (isMandatory)
                          const Text(
                            "(Bắt buộc)",
                            style: TextStyle(
                              color: Colors.redAccent,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                      ],
                    ),
                    subtitle: Text(
                      "${Formatters.currency(service.unitPrice)} đ / ${service.unit}",
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    value: isSelected,
                    onChanged: isMandatory
                        ? null
                        : (bool? checked) {
                            setState(() {
                              if (checked == true) {
                                _selectedServiceIds.add(service.id);
                              } else {
                                _selectedServiceIds.remove(service.id);
                              }
                            });
                          },
                  );
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: _isLoading ? null : _saveServices,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Text("Lưu lại"),
        ),
      ],
    );
  }
}
