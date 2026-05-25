import 'dart:async';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../controllers/transaction_controller.dart';
import '../controllers/auth_controller.dart';
import '../utils/colors.dart';
import '../utils/formatters.dart';
import '../utils/search_pagination_utils.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({super.key});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  List<Transaction> _transactions = [];
  bool _isLoading = true;
  int _page = 1;
  int _totalPages = 1;
  final int _pageSize = 10;
  String _searchQuery = '';
  String _userRole = '';
  int _totalRecords = 0;

  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _userRole = AuthController.currentRole;
    _fetchTransactions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _selectMonthYear(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2050),
      initialDatePickerMode: DatePickerMode.year,
      helpText: 'CHỌN THÁNG XEM SỔ QUỸ',
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _page = 1;
      });
      _fetchTransactions();
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (_searchQuery == query) return;
      setState(() {
        _searchQuery = query;
        _page = 1;
      });
      _fetchTransactions();
    });
  }

  Future<void> _fetchTransactions() async {
    setState(() => _isLoading = true);

    String formattedMonth =
        "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}";

    final result = await TransactionController.fetchTransactions(
      page: _page,
      pageSize: _pageSize,
      search: _searchQuery,
      monthYear: formattedMonth,
    );

    if (!mounted) return;
    setState(() {
      _transactions = result.items;
      _totalPages = result.pageCount;
      _totalRecords = result.totalRecords;
      _isLoading = false;
    });
  }

  void _confirmDelete(Transaction tx, bool isAuto) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isAuto ? "CẢNH BÁO HỆ THỐNG!" : "Xác nhận xóa",
          style: TextStyle(
            color: isAuto ? Colors.red : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          isAuto
              ? "Phiếu này được tạo TỰ ĐỘNG. Bạn có CHẮC CHẮN muốn xóa?"
              : "Bạn có chắc muốn xóa khoản thu/chi này không?",
          style: TextStyle(
            fontWeight: isAuto ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await TransactionController.deleteTransaction(
                tx.id,
                onSuccess: () {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Xóa thành công!"),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _fetchTransactions();
                },
                onError: (error) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(error), backgroundColor: Colors.red),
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
          "Sổ Quỹ (Thu / Chi)",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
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
                            "THÁNG ${_selectedDate.month}/${_selectedDate.year}",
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

          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: "Tìm loại, danh mục, mô tả...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _transactions.isEmpty
                ? Center(
                    child: Text(
                      "Chưa có giao dịch nào trong tháng ${_selectedDate.month}/${_selectedDate.year}.",
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _transactions.length,
                    itemBuilder: (context, index) {
                      final tx = _transactions[index];
                      final isIncome = tx.type == 'INCOME';
                      final descLower = tx.description.toLowerCase();
                      final isAuto =
                          descLower.contains('thu tiền') ||
                          descLower.contains('tự động');

                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isIncome
                                ? Colors.green.withValues(alpha: 0.1)
                                : Colors.red.withValues(alpha: 0.1),
                            child: Icon(
                              isIncome
                                  ? Icons.arrow_downward
                                  : Icons.arrow_upward,
                              color: isIncome ? Colors.green : Colors.red,
                            ),
                          ),
                          title: Text(
                            tx.category,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "${Formatters.formatDate(tx.transactionDate)}\n${tx.description}",
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "${isIncome ? '+' : '-'}${Formatters.currency(tx.amount)}",
                                style: TextStyle(
                                  color: isIncome ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              if (isOwner)
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'delete') {
                                      _confirmDelete(tx, isAuto);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Text(
                                        "Xóa Phiếu",
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          PaginationControlsWidget(
            paginationData: PaginationData(
              totalRecords: _totalRecords,
              pageCount: _totalPages,
              currentPage: _page,
              pageSize: _pageSize,
            ),
            onPreviousPage: () {
              if (_page > 1) {
                setState(() => _page--);
                _fetchTransactions();
              }
            },
            onNextPage: () {
              if (_page < _totalPages) {
                setState(() => _page++);
                _fetchTransactions();
              }
            },
            isLoading: _isLoading,
          ),
        ],
      ),
    );
  }
}
