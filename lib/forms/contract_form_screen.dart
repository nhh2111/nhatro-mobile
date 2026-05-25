import 'package:flutter/material.dart';
import '../models/models.dart';
import '../dto/contract_dto.dart';
import '../controllers/contract_controller.dart';
import '../controllers/room_controller.dart';
import '../controllers/tenant_controller.dart';
import '../controllers/house_controller.dart';
import '../utils/colors.dart';

class ContractFormScreen extends StatefulWidget {
  const ContractFormScreen({super.key});

  @override
  State<ContractFormScreen> createState() => _ContractFormScreenState();
}

class _ContractFormScreenState extends State<ContractFormScreen> {
  final _depositCtrl = TextEditingController(text: '0');
  final _termsCtrl = TextEditingController();
  final _startDateCtrl = TextEditingController();
  final _endDateCtrl = TextEditingController();

  List<House> _houses = [];
  List<Room> _allRoomsFetched = [];
  List<Room> _filteredRooms = [];
  List<Tenant> _tenants = [];

  int? _selectedHouseId;
  int? _selectedRoomId;
  int? _selectedTenantId;

  bool _isLoadingData = true;
  bool _isLoadingRooms = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final houseResult = await HouseController.fetchHouses(pageSize: 100);
    final tenantResult = await TenantController.fetchTenants(pageSize: 1000);

    if (mounted) {
      setState(() {
        _houses = houseResult.houses;
        _tenants = tenantResult.tenants;

        _isLoadingData = false;
      });
    }
  }

  void _filterRooms() {
    if (_selectedHouseId == null) {
      setState(() => _filteredRooms = []);
      return;
    }

    setState(() {
      _filteredRooms = _allRoomsFetched.where((r) {
        bool hasSpace =
            r.status.toUpperCase() == 'AVAILABLE' ||
            (r.status.toUpperCase() == 'OCCUPIED' &&
                r.currentOccupants < r.maxOccupants);

        bool genderMatch = true;
        if (_selectedTenantId != null) {
          final tenant = _tenants.firstWhere((t) => t.id == _selectedTenantId);
          String roomGender = r.genderRestriction.toUpperCase();
          String tenantGender = tenant.gender.toUpperCase();

          if (roomGender != 'ALL' && roomGender != tenantGender) {
            genderMatch = false;
          }
        }

        return hasSpace && genderMatch;
      }).toList();

      if (_selectedRoomId != null &&
          !_filteredRooms.any((r) => r.id == _selectedRoomId)) {
        _selectedRoomId = null;
      }
    });
  }

  void _onTenantSelected(Tenant selection) {
    setState(() {
      _selectedTenantId = selection.id;
    });
    _filterRooms();
    FocusScope.of(context).unfocus();
  }

  Future<void> _onHouseSelected(int? houseId) async {
    if (houseId == null) return;

    setState(() {
      _selectedHouseId = houseId;
      _selectedRoomId = null;
      _isLoadingRooms = true;
    });

    final result = await RoomController.fetchRooms(
      houseId: houseId,
      pageSize: 100,
    );

    if (mounted) {
      _allRoomsFetched = result.rooms;
      _filterRooms();
      setState(() {
        _isLoadingRooms = false;
      });
    }
  }

  Future<void> _selectDate(TextEditingController controller) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        controller.text =
            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  void _saveData() {
    if (_selectedRoomId == null || _selectedTenantId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Chưa chọn Phòng hoặc Khách thuê!")),
      );
      return;
    }

    setState(() => _isSaving = true);

    final request = ContractRequest(
      roomId: _selectedRoomId!,
      tenantId: _selectedTenantId!,
      startDate: _startDateCtrl.text,
      endDate: _endDateCtrl.text,
      depositAmount: double.tryParse(_depositCtrl.text) ?? 0,
      terms: _termsCtrl.text,
    );

    ContractController.createContract(
      request: request,
      onSuccess: () {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Tạo Hợp đồng thành công!"),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Lập Hợp Đồng Mới",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Đại diện thuê (*)",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Autocomplete<Tenant>(
                    displayStringForOption: (t) => "${t.fullName} - ${t.phone}",
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      if (textEditingValue.text.isEmpty) {
                        return const Iterable<Tenant>.empty();
                      }
                      return _tenants.where(
                        (t) =>
                            t.fullName.toLowerCase().contains(
                              textEditingValue.text.toLowerCase(),
                            ) ||
                            t.phone.contains(textEditingValue.text),
                      );
                    },
                    onSelected: _onTenantSelected,
                    fieldViewBuilder:
                        (
                          context,
                          textEditingController,
                          focusNode,
                          onFieldSubmitted,
                        ) {
                          return TextField(
                            controller: textEditingController,
                            focusNode: focusNode,
                            decoration: const InputDecoration(
                              hintText: "Nhập Tên hoặc SĐT để tìm...",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.search),
                            ),
                          );
                        },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    value: _selectedHouseId,
                    decoration: const InputDecoration(
                      labelText: "Thuộc Khu Trọ (*)",
                      border: OutlineInputBorder(),
                    ),
                    items: _houses.isEmpty
                        ? null
                        : _houses
                              .map(
                                (h) => DropdownMenuItem(
                                  value: h.id,
                                  child: Text(h.name),
                                ),
                              )
                              .toList(),
                    onChanged: _onHouseSelected,
                  ),
                  const SizedBox(height: 16),

                  _isLoadingRooms
                      ? const Center(child: CircularProgressIndicator())
                      : DropdownButtonFormField<int>(
                          value: _selectedRoomId,
                          decoration: InputDecoration(
                            labelText: _selectedHouseId == null
                                ? "Vui lòng chọn Khu trọ trước"
                                : "Chọn phòng trống (*)",
                            border: const OutlineInputBorder(),
                          ),
                          items:
                              _selectedHouseId == null || _filteredRooms.isEmpty
                              ? null
                              : _filteredRooms
                                    .map(
                                      (r) => DropdownMenuItem(
                                        value: r.id,
                                        child: Text(
                                          "Phòng ${r.roomNumber} - Trống: ${r.maxOccupants - r.currentOccupants} chỗ - Giá: ${r.basePrice}",
                                        ),
                                      ),
                                    )
                                    .toList(),
                          onChanged: (val) =>
                              setState(() => _selectedRoomId = val),
                        ),

                  if (_selectedHouseId != null &&
                      _filteredRooms.isEmpty &&
                      !_isLoadingRooms)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        _selectedTenantId == null
                            ? "Khu trọ này không có phòng trống nào."
                            : "Không có phòng trống phù hợp giới tính của khách này.",
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _startDateCtrl,
                          readOnly: true,
                          onTap: () => _selectDate(_startDateCtrl),
                          decoration: const InputDecoration(
                            labelText: "Ngày bắt đầu",
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_month),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _endDateCtrl,
                          readOnly: true,
                          onTap: () => _selectDate(_endDateCtrl),
                          decoration: const InputDecoration(
                            labelText: "Ngày kết thúc",
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_month),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _depositCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Tiền cọc (VNĐ)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _termsCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: "Điều khoản bổ sung (Không bắt buộc)",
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
                      onPressed: _isSaving ? null : _saveData,
                      child: _isSaving
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "KÝ HỢP ĐỒNG",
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
}
