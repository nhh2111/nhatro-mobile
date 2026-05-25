import 'dart:async';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../controllers/auth_controller.dart';
import '../controllers/user_controller.dart';
import '../utils/colors.dart';
import '../forms/user_form_screen.dart';
import '../utils/search_pagination_utils.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  List<User> _users = [];
  bool _isLoading = true;
  int _page = 1;
  int _totalPages = 1;
  final int _pageSize = 10;
  String _searchQuery = '';
  int _totalRecords = 0;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (_searchQuery == query) return;
      setState(() {
        _searchQuery = query;
        _page = 1;
      });
      _fetchUsers();
    });
  }

  Future<void> _fetchUsers() async {
    setState(() => _isLoading = true);
    final result = await UserController.fetchUsers(
      page: _page,
      pageSize: _pageSize,
      search: _searchQuery,
    );
    if (!mounted) return;
    setState(() {
      _users = result.items;
      _totalPages = result.pageCount;
      _totalRecords = result.totalRecords;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isOwner = AuthController.currentRole == 'OWNER';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Quản lý Nhân sự",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if (isOwner)
            IconButton(
              icon: const Icon(Icons.person_add, size: 28, color: Colors.white),
              tooltip: "Thêm nhân sự",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const UserFormScreen()),
                ).then((_) => _fetchUsers());
              },
            ),
          if (isOwner) const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: "Tìm theo tên, SĐT, Email...",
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
                : _users.isEmpty
                ? const Center(child: Text("Không tìm thấy nhân sự nào."))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _users.length,
                    itemBuilder: (context, index) {
                      final user = _users[index];
                      String? avatarUrl;
                      if (user.avatar.isNotEmpty) {
                        String safeUrl = user.avatar
                            .replaceAll('127.0.0.1', '10.0.2.2')
                            .replaceAll('localhost', '10.0.2.2');
                        avatarUrl = safeUrl.startsWith('http')
                            ? safeUrl
                            : 'http://10.0.2.2:8080$safeUrl';
                      }

                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.shade50,
                            backgroundImage: avatarUrl != null
                                ? NetworkImage(avatarUrl)
                                : null,
                            child: avatarUrl == null
                                ? const Icon(
                                    Icons.admin_panel_settings,
                                    color: Colors.blue,
                                  )
                                : null,
                          ),
                          title: Text(
                            user.fullName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text("${user.role} - ${user.email}"),
                          trailing: Icon(
                            Icons.circle,
                            color: user.status ? Colors.green : Colors.red,
                            size: 12,
                          ),
                          onTap: isOwner
                              ? () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => UserFormScreen(user: user),
                                  ),
                                ).then((_) => _fetchUsers())
                              : null,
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
                _fetchUsers();
              }
            },
            onNextPage: () {
              if (_page < _totalPages) {
                setState(() => _page++);
                _fetchUsers();
              }
            },
            isLoading: _isLoading,
          ),
        ],
      ),
    );
  }
}
