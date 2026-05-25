import 'package:flutter/material.dart';
import '../models/models.dart';
import '../controllers/contract_controller.dart';
import '../utils/colors.dart';
import '../utils/formatters.dart';
import '../utils/search_pagination_utils.dart';
import '../forms/contract_form_screen.dart';
import '../services/pdf_export_service.dart';

class ContractListScreen extends StatefulWidget {
  const ContractListScreen({super.key});

  @override
  State<ContractListScreen> createState() => _ContractListScreenState();
}

class _ContractListScreenState extends State<ContractListScreen>
    with PaginationMixin<ContractListScreen> {
  List<Contract> _contracts = [];

  @override
  void initState() {
    super.initState();
    initPagination(initialPageSize: 10);
    _fetchContracts();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _fetchContracts() async {
    setState(() => isLoading = true);

    final result = await ContractController.fetchContracts(
      page: pageNum,
      pageSize: pageSize,
      search: searchQuery,
    );

    if (mounted) {
      setState(() {
        _contracts = result.items;
        updatePaginationData(
          totalRecords: result.totalRecords,
          pageCount: result.pageCount,
        );
        isLoading = false;
      });
    }
  }

  void _onSearchChanged(String query) {
    onSearchChanged(query, onSearchStart: _fetchContracts);
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Hợp đồng Thuê",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.add_circle_outline,
              size: 28,
              color: Colors.white,
            ),
            tooltip: "Thêm hợp đồng mới",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ContractFormScreen()),
              ).then((_) => _fetchContracts());
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          SearchBarWidget(
            controller: searchController,
            onChanged: _onSearchChanged,
            hintText: "Tìm tên khách, phòng...",
            debounceMs: 500,
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _fetchContracts,
                    child: _contracts.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 100),
                              Center(
                                child: Text(
                                  "Không tìm thấy hợp đồng nào",
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            itemCount: _contracts.length,
                            itemBuilder: (context, index) {
                              return _ContractTile(
                                contract: _contracts[index],
                                isDarkMode: isDarkMode,
                                onRefresh: _fetchContracts,
                              );
                            },
                          ),
                  ),
          ),
          PaginationControlsWidget(
            paginationData: paginationData,
            onPreviousPage: () {
              goToPreviousPage();
              _fetchContracts();
            },
            onNextPage: () {
              goToNextPage();
              _fetchContracts();
            },
            isLoading: isLoading,
          ),
        ],
      ),
    );
  }
}

class _ContractTile extends StatefulWidget {
  final Contract contract;
  final bool isDarkMode;
  final VoidCallback onRefresh;

  const _ContractTile({
    required this.contract,
    required this.isDarkMode,
    required this.onRefresh,
  });

  @override
  State<_ContractTile> createState() => _ContractTileState();
}

class _ContractTileState extends State<_ContractTile> {
  bool _isSharing = false;

  void _confirmTerminate() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Thanh lý hợp đồng"),
        content: const Text(
          "Bạn có chắc chắn muốn thanh lý hợp đồng này không? Phòng sẽ được chuyển sang trạng thái trống.",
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
              ContractController.terminateContract(
                widget.contract.id,
                onSuccess: widget.onRefresh,
                onError: (msg) => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(msg), backgroundColor: Colors.red),
                ),
              );
            },
            child: const Text(
              "Thanh lý",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contract = widget.contract;
    bool isActive = contract.status == 'ACTIVE';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: widget.isDarkMode ? 0 : 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: widget.isDarkMode ? Colors.white12 : Colors.transparent,
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          title: Text(
            "Phòng ${contract.room?.roomNumber} - ${contract.tenant?.fullName}",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6.0),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_month,
                  size: 14,
                  color: widget.isDarkMode
                      ? Colors.grey.shade400
                      : Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Text(
                  "${contract.startDate} -> ${contract.endDate}",
                  style: TextStyle(
                    color: widget.isDarkMode
                        ? Colors.grey.shade400
                        : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isActive
                  ? (widget.isDarkMode
                        ? Colors.green.withOpacity(0.2)
                        : Colors.green.shade100)
                  : (widget.isDarkMode ? Colors.white12 : Colors.grey.shade200),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isActive ? "Hiệu lực" : "Đã xong",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isActive
                    ? (widget.isDarkMode
                          ? Colors.greenAccent
                          : Colors.green.shade800)
                    : (widget.isDarkMode
                          ? Colors.grey.shade300
                          : Colors.grey.shade700),
              ),
            ),
          ),
          children: [
            Container(
              width: double.infinity,
              color: Theme.of(context).cardColor,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      "CHI TIẾT HỢP ĐỒNG",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: widget.isDarkMode
                            ? Colors.blue.shade300
                            : AppColors.primary,
                      ),
                    ),
                  ),
                  const Divider(height: 24),
                  _buildDetailRow(
                    "Khách thuê:",
                    contract.tenant?.fullName ?? "N/A",
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    "Tiền cọc:",
                    Formatters.currency(contract.depositAmount),
                    isHighlight: true,
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow("Bắt đầu:", contract.startDate),
                  const SizedBox(height: 8),
                  _buildDetailRow("Kết thúc:", contract.endDate),
                  const SizedBox(height: 16),
                  const Text(
                    "ĐIỀU KHOẢN BỔ SUNG:",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: widget.isDarkMode
                          ? Colors.grey.shade900
                          : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: widget.isDarkMode
                            ? Colors.white12
                            : Colors.black12,
                      ),
                    ),
                    child: Text(
                      contract.terms.isNotEmpty
                          ? contract.terms
                          : "Không có điều khoản bổ sung nào.",
                      style: TextStyle(
                        fontStyle: contract.terms.isNotEmpty
                            ? FontStyle.normal
                            : FontStyle.italic,
                        color: contract.terms.isNotEmpty
                            ? (widget.isDarkMode
                                  ? Colors.white
                                  : Colors.black87)
                            : Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: _isSharing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(
                              Icons.picture_as_pdf_rounded,
                              size: 18,
                              color: Colors.redAccent,
                            ),
                      label: Text(
                        _isSharing ? "Đang tạo..." : "Tải PDF",
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.redAccent),
                      ),
                      onPressed: _isSharing
                          ? null
                          : () async {
                              setState(() => _isSharing = true);
                              try {
                                await PdfExportService.generateAndShareContract(
                                  contract,
                                );
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Lỗi xuất PDF! Vui lòng thử lại.",
                                      ),
                                    ),
                                  );
                                }
                              } finally {
                                if (mounted) setState(() => _isSharing = false);
                              }
                            },
                    ),
                  ),
                  if (isActive) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.no_accounts, size: 18),
                        label: const Text("Thanh lý"),
                        onPressed: _confirmTerminate,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    bool isHighlight = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(label, style: const TextStyle(color: Colors.grey)),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
              color: isHighlight ? Colors.redAccent : null,
            ),
          ),
        ),
      ],
    );
  }
}
