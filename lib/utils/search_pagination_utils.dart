import 'dart:async';
import 'package:flutter/material.dart';
import '../models/models.dart';
import 'colors.dart';

class PaginationData {
  final int totalRecords;
  final int pageCount;
  final int currentPage;
  final int pageSize;

  const PaginationData({
    required this.totalRecords,
    required this.pageCount,
    required this.currentPage,
    required this.pageSize,
  });

  bool get hasNextPage => currentPage < pageCount;
  bool get hasPreviousPage => currentPage > 1;
  int get remainingItems => totalRecords - (currentPage * pageSize);
}

class PaginationResult<T> {
  final List<T> items;
  final int totalRecords;
  final int pageCount;

  const PaginationResult({
    required this.items,
    required this.totalRecords,
    required this.pageCount,
  });

  factory PaginationResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final resultData = json['result'];

    final List records = resultData['records'] ?? [];

    final items = records
        .map((e) => fromJson(e as Map<String, dynamic>))
        .toList();

    return PaginationResult(
      items: items,
      totalRecords: resultData['recordCount'] ?? 0,
      pageCount: resultData['pageCount'] ?? 1,
    );
  }
}

class ServicePaginationResult extends PaginationResult<Service> {
  ServicePaginationResult({
    required super.items,
    required super.totalRecords,
    required super.pageCount,
  });

  factory ServicePaginationResult.fromJson(Map<String, dynamic> json) {
    return PaginationResult.fromJson(json, (json) => Service.fromJson(json))
        as ServicePaginationResult;
  }
}

class ContractPaginationResult extends PaginationResult<Contract> {
  ContractPaginationResult({
    required super.items,
    required super.totalRecords,
    required super.pageCount,
  });

  factory ContractPaginationResult.fromJson(Map<String, dynamic> json) {
    return PaginationResult.fromJson(json, (json) => Contract.fromJson(json))
        as ContractPaginationResult;
  }
}

class MeterReadingPaginationResult extends PaginationResult<MeterReading> {
  MeterReadingPaginationResult({
    required super.items,
    required super.totalRecords,
    required super.pageCount,
  });

  factory MeterReadingPaginationResult.fromJson(Map<String, dynamic> json) {
    return PaginationResult.fromJson(
          json,
          (json) => MeterReading.fromJson(json),
        )
        as MeterReadingPaginationResult;
  }
}

class InvoicePaginationResult extends PaginationResult<Invoice> {
  InvoicePaginationResult({
    required super.items,
    required super.totalRecords,
    required super.pageCount,
  });

  factory InvoicePaginationResult.fromJson(Map<String, dynamic> json) {
    return PaginationResult.fromJson(json, (json) => Invoice.fromJson(json))
        as InvoicePaginationResult;
  }
}

class TransactionPaginationResult extends PaginationResult<Transaction> {
  TransactionPaginationResult({
    required super.items,
    required super.totalRecords,
    required super.pageCount,
  });

  factory TransactionPaginationResult.fromJson(Map<String, dynamic> json) {
    return PaginationResult.fromJson(json, (json) => Transaction.fromJson(json))
        as TransactionPaginationResult;
  }
}

class UserPaginationResult extends PaginationResult<User> {
  UserPaginationResult({
    required super.items,
    required super.totalRecords,
    required super.pageCount,
  });

  factory UserPaginationResult.fromJson(Map<String, dynamic> json) {
    return PaginationResult.fromJson(json, (json) => User.fromJson(json))
        as UserPaginationResult;
  }
}

class TaskPaginationResult extends PaginationResult<Task> {
  TaskPaginationResult({
    required super.items,
    required super.totalRecords,
    required super.pageCount,
  });

  factory TaskPaginationResult.fromJson(Map<String, dynamic> json) {
    return PaginationResult.fromJson(json, (json) => Task.fromJson(json))
        as TaskPaginationResult;
  }
}

class SearchBarWidget extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;
  final int debounceMs;
  final VoidCallback? onClear;

  const SearchBarWidget({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hintText = "Tìm kiếm...",
    this.debounceMs = 500,
    this.onClear,
  });

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
    }
    _debounce = Timer(Duration(milliseconds: widget.debounceMs), () {
      widget.onChanged(query.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isNotEmpty = widget.controller.text.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: TextField(
        controller: widget.controller,
        onChanged: _onSearchChanged,
        decoration: InputDecoration(
          hintText: widget.hintText,
          prefixIcon: const Icon(Icons.search, color: AppColors.primary),
          suffixIcon: isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    widget.controller.clear();
                    _onSearchChanged('');
                    widget.onClear?.call();
                    FocusScope.of(context).unfocus();
                  },
                )
              : null,
          filled: true,
          fillColor: theme.cardColor,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
        ),
      ),
    );
  }
}

class PaginationControlsWidget extends StatelessWidget {
  final PaginationData paginationData;
  final VoidCallback onPreviousPage;
  final VoidCallback onNextPage;
  final bool isLoading;

  const PaginationControlsWidget({
    super.key,
    required this.paginationData,
    required this.onPreviousPage,
    required this.onNextPage,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              "Tổng: ${paginationData.totalRecords}",
              style: const TextStyle(color: Colors.grey, fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: AppColors.primary,
                ),
                onPressed: paginationData.hasPreviousPage && !isLoading
                    ? onPreviousPage
                    : null,
                child: const Text("< Trước"),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  "Trang ${paginationData.currentPage}/${paginationData.pageCount == 0 ? 1 : paginationData.pageCount}",
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: AppColors.primary,
                ),
                onPressed: paginationData.hasNextPage && !isLoading
                    ? onNextPage
                    : null,
                child: const Text("Sau >"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

mixin PaginationMixin<T extends StatefulWidget> on State<T> {
  int get initialPage => 1;
  int get initialPageSize => 10;

  late int pageNum = initialPage;
  late int pageSize = initialPageSize;
  int totalRecords = 0;
  int pageCount = 1;

  late TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  Timer? searchDebounce;
  bool isLoading = false;

  void initPagination({int? initialPageSize}) {
    pageNum = initialPage;
    pageSize = initialPageSize ?? this.initialPageSize;
    totalRecords = 0;
    pageCount = 1;
  }

  void updatePaginationData({
    required int totalRecords,
    required int pageCount,
  }) {
    this.totalRecords = totalRecords;
    this.pageCount = pageCount;
  }

  PaginationData get paginationData => PaginationData(
    totalRecords: totalRecords,
    pageCount: pageCount,
    currentPage: pageNum,
    pageSize: pageSize,
  );

  void goToPreviousPage() {
    if (pageNum > 1) {
      setState(() => pageNum--);
    }
  }

  void goToNextPage() {
    if (pageNum < pageCount) {
      setState(() => pageNum++);
    }
  }

  void goToPage(int page) {
    if (page >= 1 && page <= pageCount) {
      setState(() => pageNum = page);
    }
  }

  void resetToFirstPage() {
    setState(() => pageNum = 1);
  }

  void onSearchChanged(
    String query, {
    int debounceMs = 500,
    VoidCallback? onSearchStart,
  }) {
    if (searchDebounce?.isActive ?? false) {
      searchDebounce!.cancel();
    }
    searchDebounce = Timer(Duration(milliseconds: debounceMs), () {
      setState(() {
        searchQuery = query.trim();
        pageNum = 1;
      });
      onSearchStart?.call();
    });
  }

  void clearSearch({VoidCallback? onClear}) {
    searchController.clear();
    setState(() {
      searchQuery = '';
      pageNum = 1;
    });
    onClear?.call();
  }

  @override
  void dispose() {
    searchController.dispose();
    searchDebounce?.cancel();
    super.dispose();
  }
}

class PaginationHelper {
  static int calculatePageCount(int totalRecords, int pageSize) {
    if (totalRecords == 0) return 1;
    return (totalRecords / pageSize).ceil();
  }

  static bool hasNextPage(int currentPage, int pageCount) {
    return currentPage < pageCount;
  }

  static bool hasPreviousPage(int currentPage) {
    return currentPage > 1;
  }

  static int calculateOffset(int currentPage, int pageSize) {
    return (currentPage - 1) * pageSize;
  }

  static bool isNearEnd(ScrollPosition position, {double threshold = 100}) {
    return position.pixels >= position.maxScrollExtent - threshold;
  }

  static String getEmptyListMessage(String itemType) {
    return "Không tìm thấy $itemType nào";
  }

  static String formatPaginationInfo(
    int currentPage,
    int pageCount,
    int totalRecords,
  ) {
    if (totalRecords == 0) return "Không có dữ liệu";
    return "Trang $currentPage/$pageCount • Tổng cộng: $totalRecords";
  }
}

mixin InfiniteScrollPaginationMixin<T extends StatefulWidget>
    on State<T>, PaginationMixin<T> {
  late ScrollController scrollController = ScrollController();
  bool isFetchingMore = false;
  bool hasMore = true;

  void initInfiniteScrollListener({
    required VoidCallback onLoadMore,
    double threshold = 200,
  }) {
    scrollController.addListener(() {
      if (PaginationHelper.isNearEnd(
        scrollController.position,
        threshold: threshold,
      )) {
        if (!isLoading && !isFetchingMore && hasMore) {
          onLoadMore();
        }
      }
    });
  }

  void checkAndLoadMore(
    List<dynamic> newData, {
    required VoidCallback onLoadMore,
  }) {
    if (newData.length < pageSize) {
      hasMore = false;
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }
}
