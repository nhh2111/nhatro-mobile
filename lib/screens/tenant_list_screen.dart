import 'dart:async';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../controllers/tenant_controller.dart';
import '../utils/colors.dart';
import '../utils/search_pagination_utils.dart';
import '../forms/tenant_form_screen.dart';

class TenantListScreen extends StatefulWidget {
  const TenantListScreen({super.key});

  @override
  State<TenantListScreen> createState() => _TenantListScreenState();
}

class _TenantListScreenState extends State<TenantListScreen> {
  List<Tenant> _tenants = [];
  bool _isLoading = true;

  int _page = 1;
  final int _pageSize = 10;
  int _totalRecords = 0;
  int _pageCount = 1;

  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTenants(isRefresh: true);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTenants({bool isRefresh = false}) async {
    if (isRefresh) {
      setState(() {
        _isLoading = true;
        _page = 1;
      });
    }

    final data = await TenantController.fetchTenants(
      page: _page,
      pageSize: _pageSize,
      search: _searchQuery,
    );

    if (!mounted) return;
    setState(() {
      _tenants = data.tenants;
      _totalRecords = data.totalRecords;
      _pageCount = data.pageCount;
      _isLoading = false;
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.trim();
      _page = 1;
    });
    _loadTenants(isRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Khách Thuê", style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add, size: 28, color: Colors.white),
            tooltip: "Thêm khách thuê",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TenantFormScreen()),
              ).then((_) => _loadTenants(isRefresh: true));
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          SearchBarWidget(
            controller: _searchController,
            onChanged: _onSearchChanged,
            hintText: "Tìm theo tên, SĐT, CCCD...",
            debounceMs: 500,
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () => _loadTenants(isRefresh: true),
                    child: _tenants.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 100),
                              Center(
                                child: Text(
                                  "Không tìm thấy khách thuê nào",
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            itemCount: _tenants.length,
                            itemBuilder: (context, index) {
                              final tenant = _tenants[index];

                              String? avatarUrl;
                              if (tenant.imageUrl.isNotEmpty) {
                                String safeUrl = tenant.imageUrl
                                    .replaceAll('127.0.0.1', '10.0.2.2')
                                    .replaceAll('localhost', '10.0.2.2');
                                avatarUrl = safeUrl.startsWith('http')
                                    ? safeUrl
                                    : 'http://10.0.2.2:8080$safeUrl';
                              }

                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(8),
                                  leading: CircleAvatar(
                                    radius: 25,
                                    backgroundColor: Colors.blue.shade50,
                                    backgroundImage: avatarUrl != null
                                        ? NetworkImage(avatarUrl)
                                        : null,
                                    child: avatarUrl == null
                                        ? const Icon(
                                            Icons.person,
                                            color: Colors.blue,
                                          )
                                        : null,
                                  ),
                                  title: Text(
                                    tenant.fullName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  subtitle: Text(
                                    "SĐT: ${tenant.phone.isEmpty ? 'Trống' : tenant.phone}\nCCCD: ${tenant.cccd}",
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      height: 1.4,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right,
                                    color: Colors.grey,
                                  ),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            TenantFormScreen(tenant: tenant),
                                      ),
                                    ).then(
                                      (_) => _loadTenants(isRefresh: true),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: PaginationControlsWidget(
              paginationData: PaginationData(
                totalRecords: _totalRecords,
                pageCount: _pageCount,
                currentPage: _page,
                pageSize: _pageSize,
              ),
              onPreviousPage: () {
                if (_page > 1) {
                  setState(() => _page--);
                  _loadTenants(isRefresh: true);
                }
              },
              onNextPage: () {
                if (_page < _pageCount) {
                  setState(() => _page++);
                  _loadTenants(isRefresh: true);
                }
              },
              isLoading: _isLoading,
            ),
          ),
        ],
      ),
    );
  }
}
