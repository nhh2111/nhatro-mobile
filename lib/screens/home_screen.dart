import 'package:flutter/material.dart';
import '../models/models.dart';
import '../controllers/auth_controller.dart';
import '../controllers/room_controller.dart';
import '../controllers/task_controller.dart';
import '../controllers/invoice_controller.dart';
import '../controllers/house_controller.dart';
import '../services/report_api.dart';
import '../utils/colors.dart';
import '../utils/formatters.dart';
import '../utils/theme_provider.dart';
import 'login_screen.dart';

import '../services/room_service.dart';
import '../services/task_api.dart';

import 'contact_screen.dart';

import 'house_list_screen.dart';
import 'room_list_screen.dart';
import 'tenant_list_screen.dart';
import 'task_list_screen.dart';
import 'transaction_list_screen.dart';
import 'meter_reading_list_screen.dart';
import 'contract_list_screen.dart';
import 'invoice_list_screen.dart';
import 'invoice_detail_screen.dart';
import 'profile_screen.dart';
import 'service_list_screen.dart';
import 'user_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _actualIncome = 0;
  double _actualExpense = 0;
  double _netProfit = 0;
  double _estimatedProfit = 0;

  int _emptyRooms = 0;
  int _pendingTasks = 0;
  DateTime _selectedDate = DateTime.now();

  List<Invoice> _unpaidInvoices = [];
  bool _isLoading = true;

  List<House> _houses = [];
  int? _selectedHouseId;

  bool get _isDarkMode => AppThemeProvider.isDarkMode;

  Color get _bgColor =>
      _isDarkMode ? const Color(0xFF121212) : AppColors.background;
  Color get _surfaceColor =>
      _isDarkMode ? const Color(0xFF1E1E1E) : AppColors.surface;
  Color get _textColor => _isDarkMode ? Colors.white : AppColors.textMain;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _selectMonthYear(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2050),
      initialDatePickerMode: DatePickerMode.year,
      helpText: 'CHỌN THÁNG LÀM VIỆC (Chọn một ngày bất kỳ)',
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _loadDashboardData();
    }
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    try {
      if (_houses.isEmpty) {
        final houseResult = await HouseController.fetchHouses(pageSize: 100);
        if (mounted) setState(() => _houses = houseResult.houses);
      }

      final now = _selectedDate;
      final month = now.month.toString().padLeft(2, '0');
      final year = now.year.toString();

      final results = await Future.wait([
        RoomController.fetchRooms(pageSize: 1000),
        TaskController.fetchTasks(pageSize: 100),
        InvoiceController.fetchAllInvoices(),
        ReportApi.getProfitLoss(month, year, houseId: _selectedHouseId),
      ]);

      final roomsResult = results[0] as RoomPaginationResult;
      final rooms = roomsResult.rooms;

      final taskResult = results[1] as TaskPagedResult;
      final tasks = taskResult.items;

      final invoices = results[2] as List<Invoice>;
      final reportData = results[3] as Map<String, dynamic>?;

      int tempEmptyRooms = 0;
      for (var room in rooms) {
        if (_selectedHouseId != null && room.houseId != _selectedHouseId) {
          continue;
        }
        if (room.status.toUpperCase() == 'AVAILABLE') {
          tempEmptyRooms++;
        }
      }

      int tempPendingTasks = tasks
          .where((t) => t.status == 'OPEN' || t.status == 'IN_PROGRESS')
          .length;

      double totalInvoiceAmount = 0;
      String mY1 = "$month-$year";
      String mY2 = "$month/$year";
      String mY3 = "$year-$month";

      List<Invoice> tempUnpaid = [];

      for (var invoice in invoices) {
        if (_selectedHouseId != null) {
          final hId = invoice.contract?.room?.houseId;
          if (hId != null && hId != _selectedHouseId) {
            continue;
          }
        }

        if (invoice.monthYear == mY1 ||
            invoice.monthYear == mY2 ||
            invoice.monthYear == mY3) {
          totalInvoiceAmount += invoice.totalAmount;
        }
        if (invoice.status != 'PAID' &&
            (invoice.totalAmount - invoice.paidAmount) > 0) {
          tempUnpaid.add(invoice);
        }
      }

      double tempRevenue = 0;
      double tempExpense = 0;

      if (reportData != null) {
        final coreData = reportData.containsKey('data')
            ? reportData['data']
            : reportData;
        tempRevenue =
            double.tryParse(coreData['total_income']?.toString() ?? '0') ?? 0.0;
        tempExpense =
            double.tryParse(coreData['total_expense']?.toString() ?? '0') ??
            0.0;
      }

      if (mounted) {
        setState(() {
          _emptyRooms = tempEmptyRooms;
          _pendingTasks = tempPendingTasks;
          _actualIncome = tempRevenue;
          _actualExpense = tempExpense;
          _netProfit = tempRevenue - tempExpense;

          tempUnpaid.sort((a, b) {
            DateTime dateA =
                a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            DateTime dateB =
                b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            return dateB.compareTo(dateA);
          });
          _unpaidInvoices = tempUnpaid.take(5).toList();
          _estimatedProfit = totalInvoiceAmount - tempExpense;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Lỗi Dashboard: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleLogout(BuildContext context) async {
    await AuthController.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      drawer: _buildDrawer(context),
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "QL Nhà Trọ",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: _isDarkMode
            ? const Color(0xFF111C2B)
            : AppColors.primary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => _handleLogout(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: _isLoading && _houses.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        children: [
                          // 1. Nút chọn Khu trọ
                          Expanded(
                            flex: 3,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: _surfaceColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _isDarkMode
                                      ? Colors.white12
                                      : Colors.black12,
                                ),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<int?>(
                                  isExpanded: true,
                                  value: _selectedHouseId,
                                  dropdownColor: _surfaceColor,
                                  icon: Icon(
                                    Icons.filter_list,
                                    color: _textColor,
                                  ),
                                  items: [
                                    DropdownMenuItem<int?>(
                                      value: null,
                                      child: Text(
                                        "Tất cả Khu",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: _textColor,
                                        ),
                                      ),
                                    ),
                                    ..._houses.map(
                                      (h) => DropdownMenuItem<int?>(
                                        value: h.id,
                                        child: Text(
                                          h.name,
                                          style: TextStyle(color: _textColor),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ],
                                  onChanged: (val) {
                                    setState(() => _selectedHouseId = val);
                                    _loadDashboardData();
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // 2. Nút chọn Tháng/Năm
                          Expanded(
                            flex: 2,
                            child: GestureDetector(
                              onTap: () => _selectMonthYear(context),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: _surfaceColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.primary.withOpacity(0.5),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.calendar_month,
                                      color: AppColors.primary,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      "T${_selectedDate.month}/${_selectedDate.year}",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: _textColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (AuthController.currentRole == 'OWNER')
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: _buildMainRevenueCard(),
                      ),
                    if (AuthController.currentRole == 'OWNER')
                      const SizedBox(height: 24),

                    _buildQuickActionsRow(),
                    const SizedBox(height: 24),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildStatusCard(
                              "Đang trống",
                              "$_emptyRooms phòng",
                              Icons.door_front_door_outlined,
                              Colors.green,
                              () => _navigationLogic(context, "Phòng"),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatusCard(
                              "Việc cần làm",
                              "$_pendingTasks",
                              Icons.assignment_late_rounded,
                              Colors.orange,
                              () => _navigationLogic(context, "Công việc"),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Cần thu tiền gấp",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _textColor,
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                _navigationLogic(context, "Hóa đơn"),
                            child: const Text("Xem tất cả"),
                          ),
                        ],
                      ),
                    ),
                    _buildUnpaidInvoicesList(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildQuickActionsRow() {
    return SizedBox(
      height: 90,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          _buildQuickActionBtn(
            Icons.business,
            "Khu trọ",
            Colors.purple,
            "Khu trọ",
          ),
          _buildQuickActionBtn(
            Icons.bolt_rounded,
            "Ghi điện",
            Colors.amber.shade600,
            "Điện nước",
          ),
          _buildQuickActionBtn(
            Icons.people,
            "Khách thuê",
            Colors.blue,
            "Khách thuê",
          ),
          _buildQuickActionBtn(
            Icons.description,
            "Hợp đồng",
            Colors.indigo,
            "Hợp đồng",
          ),
          _buildQuickActionBtn(
            Icons.build_circle_rounded,
            "Sự cố",
            Colors.teal,
            "Công việc",
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionBtn(
    IconData icon,
    String label,
    Color color,
    String navKey,
  ) {
    return GestureDetector(
      onTap: () => _navigationLogic(context, navKey),
      child: Container(
        width: 80,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _isDarkMode
                    ? color.withOpacity(0.15)
                    : color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnpaidInvoicesList() {
    if (_unpaidInvoices.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: _surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isDarkMode ? Colors.white12 : Colors.black12,
            ),
          ),
          child: const Column(
            children: [
              Icon(
                Icons.check_circle_outline_rounded,
                size: 48,
                color: Colors.green,
              ),
              SizedBox(height: 8),
              Text(
                "Không có hóa đơn nào nợ.",
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      itemCount: _unpaidInvoices.length,
      itemBuilder: (context, index) {
        final invoice = _unpaidInvoices[index];
        final remainAmount = invoice.totalAmount - invoice.paidAmount;

        return Card(
          color: _surfaceColor,
          elevation: _isDarkMode ? 0 : 1,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: _isDarkMode ? Colors.white12 : Colors.transparent,
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            leading: CircleAvatar(
              backgroundColor: Colors.red.withOpacity(0.1),
              child: const Icon(Icons.warning_rounded, color: Colors.red),
            ),
            title: Text(
              "Phòng ${invoice.contract?.room?.roomNumber ?? 'N/A'}",
              style: TextStyle(fontWeight: FontWeight.bold, color: _textColor),
            ),
            subtitle: Text(
              "Kỳ: ${invoice.monthYear}",
              style: TextStyle(
                color: _isDarkMode ? Colors.white60 : Colors.black54,
              ),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Formatters.currency(remainAmount),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                    fontSize: 15,
                  ),
                ),
                const Text(
                  "Còn nợ",
                  style: TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => InvoiceDetailScreen(invoice: invoice),
                ),
              ).then((_) => _loadDashboardData());
            },
          ),
        );
      },
    );
  }

  Widget _buildMainRevenueCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _isDarkMode
              ? [const Color(0xFF1E3A8A), const Color(0xFF1E40AF)]
              : [const Color(0xFF1E40AF), const Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Lợi nhuận (Sổ quỹ)",
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            Formatters.currency(_netProfit),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(color: Colors.white30, height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Tổng thu: ${Formatters.currency(_actualIncome)}",
                style: const TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "Tổng chi: ${Formatters.currency(_actualExpense)}",
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Lợi nhuận dự kiến:",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              Text(
                Formatters.currency(_estimatedProfit),
                style: const TextStyle(
                  color: Colors.yellowAccent,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(
    String title,
    String value,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _surfaceColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_isDarkMode ? 0.2 : 0.03),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _textColor,
              ),
            ),
            Text(
              title,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final drawerBg = _isDarkMode
        ? const Color(0xFF0F172A)
        : const Color(0xFF1E293B);
    return Drawer(
      backgroundColor: drawerBg,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(top: 60, bottom: 20, left: 20),
            width: double.infinity,
            color: drawerBg,
            child: const Row(
              children: [
                Icon(
                  Icons.maps_home_work_rounded,
                  color: Colors.white,
                  size: 30,
                ),
                SizedBox(width: 12),
                Text(
                  "QL Nhà Trọ",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white24, height: 1),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _drawerItem(Icons.business, "Khu trọ / Tòa nhà", "Khu trọ"),
                _drawerItem(Icons.meeting_room, "Danh sách Phòng", "Phòng"),
                _drawerItem(Icons.settings, "Dịch vụ", "Dịch vụ"),
                _drawerItem(Icons.people, "Khách thuê", "Khách thuê"),
                _drawerItem(Icons.description, "Hợp đồng", "Hợp đồng"),
                _drawerItem(Icons.bolt, "Ghi Điện/Nước", "Điện nước"),
                _drawerItem(Icons.receipt, "Chốt sổ & Hóa đơn", "Hóa đơn"),
                _drawerItem(
                  Icons.account_balance_wallet,
                  "Sổ Quỹ (Thu/Chi)",
                  "Thu chi",
                ),
                _drawerItem(
                  Icons.report_problem,
                  "Sự cố & Công việc",
                  "Công việc",
                ),
                if (AuthController.currentRole == 'OWNER')
                  _drawerItem(
                    Icons.manage_accounts_rounded,
                    "Quản lý Nhân viên",
                    "Nhân sự",
                  ),
                _drawerItem(Icons.person, "Cá nhân", "Cá nhân"),
                _drawerItem(
                  Icons.headset_mic_rounded,
                  "Liên hệ Hỗ trợ",
                  "Liên hệ",
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white24),
          SwitchListTile(
            title: const Text(
              "Chế độ Ban đêm",
              style: TextStyle(color: Colors.white),
            ),
            secondary: Icon(
              _isDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: Colors.white,
            ),
            value: AppThemeProvider.isDarkMode,
            activeColor: Colors.blue,
            onChanged: (v) {
              setState(() {
                AppThemeProvider.toggleTheme(v);
              });
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, String navKey) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey.shade400, size: 22),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ),
      onTap: () {
        Navigator.pop(context);
        _navigationLogic(context, navKey);
      },
    );
  }

  void _navigationLogic(BuildContext context, String title) {
    Widget? target;
    switch (title) {
      case "Khu trọ":
        target = const HouseListScreen();
        break;
      case "Phòng":
        target = const RoomListScreen();
        break;
      case "Khách thuê":
        target = const TenantListScreen();
        break;
      case "Công việc":
        target = const TaskListScreen();
        break;
      case "Hợp đồng":
        target = const ContractListScreen();
        break;
      case "Hóa đơn":
        target = const InvoiceListScreen();
        break;
      case "Thu chi":
        target = const TransactionListScreen();
        break;
      case "Điện nước":
        target = const MeterReadingListScreen();
        break;
      case "Nhân sự":
        target = const UserListScreen();
        break;
      case "Cá nhân":
        target = const ProfileScreen();
        break;
      case "Dịch vụ":
        target = const ServiceListScreen();
        break;
      case "Liên hệ":
        target = const ContactScreen();
        break;
    }
    if (target != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => target!),
      ).then((_) => _loadDashboardData());
    }
  }
}
