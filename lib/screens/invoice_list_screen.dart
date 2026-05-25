import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../controllers/invoice_controller.dart';
import '../controllers/auth_controller.dart';
import '../utils/colors.dart';
import '../utils/formatters.dart';
import '../utils/search_pagination_utils.dart';
import 'invoice_detail_screen.dart';

class InvoiceListScreen extends StatefulWidget {
  const InvoiceListScreen({super.key});

  @override
  State<InvoiceListScreen> createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends State<InvoiceListScreen>
    with PaginationMixin<InvoiceListScreen> {
  List<Invoice> _invoices = [];
  String _userRole = '';

  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    initPagination(initialPageSize: 10);
    _userRole = AuthController.currentRole;
    _fetchInvoices();
  }

  Future<void> _selectMonthYear(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2050),
      initialDatePickerMode: DatePickerMode.year,
      helpText: 'CHỌN KỲ HÓA ĐƠN',
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        resetToFirstPage();
      });
      _fetchInvoices();
    }
  }

  void _fetchInvoices() async {
    setState(() => isLoading = true);

    String formattedMonth =
        "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}";

    final result = await InvoiceController.fetchInvoices(
      monthYear: formattedMonth,
      page: pageNum,
      pageSize: pageSize,
      search: searchQuery,
    );

    if (mounted) {
      setState(() {
        _invoices = result.items;
        updatePaginationData(
          totalRecords: result.totalRecords,
          pageCount: result.pageCount,
        );
        isLoading = false;
      });
    }
  }

  void _onSearchChanged(String query) {
    onSearchChanged(query, onSearchStart: _fetchInvoices);
  }

  void _showGenerateDialog() {
    final monthCtrl = TextEditingController(
      text: DateFormat('yyyy-MM').format(DateTime.now()),
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Chốt sổ"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Hệ thống sẽ tự động tổng hợp tiền phòng, Điện, Nước và các dịch vụ khác cho tất cả các phòng đang có khách thuê.",
            ),
            const SizedBox(height: 16),
            TextField(
              controller: monthCtrl,
              decoration: const InputDecoration(
                labelText: "Kỳ thu (yyyy-MM)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_month),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              Navigator.pop(ctx);
              _handleGenerateInvoices(monthCtrl.text.trim());
            },
            child: const Text(
              "Bắt đầu chốt sổ",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _handleGenerateInvoices(String monthYear) {
    setState(() => isLoading = true);
    InvoiceController.generateAutoInvoices(
      monthYear: monthYear,
      onSuccess: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Đã tạo hóa đơn hàng loạt!"),
            backgroundColor: Colors.green,
          ),
        );
        _fetchInvoices();
      },
      onError: (msg) {
        if (!mounted) return;
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red),
        );
      },
    );
  }

  void _confirmDelete(Invoice invoice) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Xác nhận xóa"),
        content: const Text("Bạn có chắc muốn xóa hóa đơn này?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              InvoiceController.delete(
                invoice.id,
                onSuccess: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Đã xóa hóa đơn!"),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _fetchInvoices();
                },
                onError: (msg) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(msg), backgroundColor: Colors.red),
                  );
                },
              );
            },
            child: const Text("Xóa", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOwner = _userRole == 'OWNER';
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Quản lý Hóa Đơn",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if (isOwner)
            IconButton(
              icon: const Icon(Icons.receipt_long, color: Colors.white),
              tooltip: "Chốt sổ hóa đơn",
              onPressed: _showGenerateDialog,
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Theme.of(context).cardColor,
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectMonthYear(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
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
                          const SizedBox(width: 8),
                          Text(
                            "HÓA ĐƠN THÁNG ${_selectedDate.month}/${_selectedDate.year}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: isDarkMode ? Colors.white : Colors.black87,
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
          Divider(
            height: 1,
            color: isDarkMode ? Colors.white12 : Colors.black12,
          ),

          SearchBarWidget(
            controller: searchController,
            onChanged: _onSearchChanged,
            hintText: "Tìm mã phòng...",
            debounceMs: 500,
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : _invoices.isEmpty
                ? Center(
                    child: Text(
                      "Chưa có hóa đơn nào trong tháng ${_selectedDate.month}/${_selectedDate.year}.",
                      style: const TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _invoices.length,
                    itemBuilder: (context, index) {
                      final invoice = _invoices[index];
                      final isPaid = invoice.status == 'PAID';
                      final hasCollectedMoney = invoice.paidAmount > 0;

                      return Card(
                        elevation: isDarkMode ? 0 : 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isDarkMode
                                ? Colors.white12
                                : Colors.transparent,
                          ),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isPaid
                                ? Colors.green.withAlpha((0.1 * 255).round())
                                : Colors.orange.withAlpha((0.1 * 255).round()),
                            child: Icon(
                              isPaid
                                  ? Icons.check_circle
                                  : Icons.pending_actions,
                              color: isPaid ? Colors.green : Colors.orange,
                            ),
                          ),
                          title: Text(
                            "Phòng ${invoice.contract?.room?.roomNumber ?? 'N/A'}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "Tháng: ${invoice.monthYear}\nTổng: ${Formatters.currency(invoice.totalAmount)}",
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isPaid
                                    ? "ĐÃ THU"
                                    : "NỢ: ${Formatters.currency(invoice.totalAmount - invoice.paidAmount)}",
                                style: TextStyle(
                                  color: isPaid ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              if (isOwner)
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'delete') {
                                      if (hasCollectedMoney) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Không thể xóa Hóa đơn đã thu tiền!",
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                        return;
                                      }
                                      _confirmDelete(invoice);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Text(
                                        "Xóa hóa đơn",
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    InvoiceDetailScreen(invoice: invoice),
                              ),
                            ).then((_) => _fetchInvoices());
                          },
                        ),
                      );
                    },
                  ),
          ),
          PaginationControlsWidget(
            paginationData: paginationData,
            onPreviousPage: () {
              goToPreviousPage();
              _fetchInvoices();
            },
            onNextPage: () {
              goToNextPage();
              _fetchInvoices();
            },
            isLoading: isLoading,
          ),
        ],
      ),
    );
  }
}
