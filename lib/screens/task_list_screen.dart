import 'dart:async';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../controllers/task_controller.dart';
import '../utils/colors.dart';
import '../utils/formatters.dart';
import '../forms/task_form_screen.dart';
import '../utils/search_pagination_utils.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  List<Task> _tasks = [];
  bool _isLoading = true;
  int _page = 1;
  int _totalPages = 1;
  final int _pageSize = 10;
  String _searchQuery = '';
  int _totalRecords = 0;

  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fetchTasks();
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
      helpText: 'CHỌN THÁNG XEM SỰ CỐ',
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _page = 1;
      });
      _fetchTasks();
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
      _fetchTasks();
    });
  }

  Future<void> _fetchTasks() async {
    setState(() => _isLoading = true);

    String formattedMonth =
        "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}";

    final result = await TaskController.fetchTasks(
      page: _page,
      pageSize: _pageSize,
      search: _searchQuery,
      monthYear: formattedMonth,
    );

    if (!mounted) return;
    setState(() {
      _tasks = result.items;
      _totalPages = result.pageCount;
      _totalRecords = result.totalRecords;
      _isLoading = false;
    });
  }

  void _confirmDelete(Task task) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Xác nhận xóa"),
        content: const Text("Bạn có chắc muốn xóa sự cố / nhiệm vụ này?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await TaskController.deleteTask(
                task.id,
                onSuccess: () {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Đã xóa nhiệm vụ!"),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _fetchTasks();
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
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Sự Cố & Công Việc",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TaskFormScreen()),
          ).then((_) => _fetchTasks());
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Tạo sự cố", style: TextStyle(color: Colors.white)),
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
                hintText: "Tìm sự cố, công việc...",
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
                : _tasks.isEmpty
                ? Center(
                    child: Text(
                      "Không có sự cố nào trong tháng ${_selectedDate.month}/${_selectedDate.year}.",
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _tasks.length,
                    itemBuilder: (context, index) {
                      final task = _tasks[index];
                      final isDone = task.status == 'DONE';

                      final imageUrls = task.imageUrl
                          .split(',')
                          .where((e) => e.trim().isNotEmpty)
                          .toList();
                      final hasImages = imageUrls.isNotEmpty;

                      return Card(
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TaskFormScreen(task: task),
                              ),
                            ).then((_) => _fetchTasks());
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  backgroundColor: isDone
                                      ? Colors.green.withValues(alpha: 0.1)
                                      : Colors.orange.withValues(alpha: 0.1),
                                  child: Icon(
                                    isDone ? Icons.check_circle : Icons.build,
                                    color: isDone
                                        ? Colors.green
                                        : Colors.orange,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        task.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "${task.house?.name ?? 'Khu trọ'} - ${task.room?.roomNumber ?? 'Vị trí chung'}",
                                        style: TextStyle(
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                      if (task.cost > 0)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 4.0,
                                          ),
                                          child: Text(
                                            "Chi phí: ${Formatters.currency(task.cost)}",
                                            style: const TextStyle(
                                              color: Colors.red,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                      onPressed: () => _confirmDelete(task),
                                    ),
                                    if (hasImages)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.blue.withValues(
                                            alpha: 0.1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.image,
                                              size: 14,
                                              color: Colors.blue.shade400,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              "Xem ${imageUrls.length} ảnh",
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.blue.shade400,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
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
                _fetchTasks();
              }
            },
            onNextPage: () {
              if (_page < _totalPages) {
                setState(() => _page++);
                _fetchTasks();
              }
            },
            isLoading: _isLoading,
          ),
        ],
      ),
    );
  }
}
