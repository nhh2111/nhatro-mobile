import 'package:flutter/material.dart';
import '../models/models.dart';
import '../controllers/auth_controller.dart';
import '../controllers/service_controller.dart';
import '../utils/colors.dart';
import '../utils/formatters.dart';
import '../utils/search_pagination_utils.dart';
import '../forms/service_form_screen.dart';

class ServiceListScreen extends StatefulWidget {
  const ServiceListScreen({super.key});

  @override
  State<ServiceListScreen> createState() => _ServiceListScreenState();
}

class _ServiceListScreenState extends State<ServiceListScreen>
    with PaginationMixin<ServiceListScreen> {
  List<Service> _services = [];

  @override
  void initState() {
    super.initState();
    initPagination(initialPageSize: 10);
    _fetchServices();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _fetchServices() async {
    setState(() => isLoading = true);

    final result = await ServiceController.fetchServices(
      page: pageNum,
      pageSize: pageSize,
      search: searchQuery,
    );

    if (mounted) {
      setState(() {
        _services = result.items;
        updatePaginationData(
          totalRecords: result.totalRecords,
          pageCount: result.pageCount,
        );
        isLoading = false;
      });
    }
  }

  void _onSearchChanged(String query) {
    onSearchChanged(query, onSearchStart: _fetchServices);
  }

  @override
  Widget build(BuildContext context) {
    final bool isOwner = AuthController.currentRole == 'OWNER';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Bảng giá Dịch vụ",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if (isOwner)
            IconButton(
              icon: const Icon(
                Icons.add_circle_outline,
                size: 28,
                color: Colors.white,
              ),
              tooltip: "Thêm dịch vụ mới",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ServiceFormScreen()),
                ).then((_) => _fetchServices());
              },
            ),
          if (isOwner) const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          SearchBarWidget(
            controller: searchController,
            onChanged: _onSearchChanged,
            hintText: "Tìm tên dịch vụ...",
            debounceMs: 500,
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _fetchServices,
                    child: _services.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 100),
                              Center(
                                child: Text(
                                  "Không tìm thấy dịch vụ nào",
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: _services.length,
                            itemBuilder: (context, index) {
                              final service = _services[index];
                              return Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: AppColors.primary
                                        .withValues(alpha: 0.1),
                                    child: const Icon(
                                      Icons.settings_suggest,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  title: Text(
                                    service.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    "Giá: ${Formatters.currency(service.unitPrice)} / ${service.unit}",
                                  ),
                                  trailing: isOwner
                                      ? const Icon(Icons.edit, size: 20)
                                      : null,
                                  onTap: isOwner
                                      ? () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => ServiceFormScreen(
                                                service: service,
                                              ),
                                            ),
                                          ).then((_) => _fetchServices());
                                        }
                                      : null,
                                ),
                              );
                            },
                          ),
                  ),
          ),
          PaginationControlsWidget(
            paginationData: paginationData,
            onPreviousPage: () {
              goToPreviousPage();
              _fetchServices();
            },
            onNextPage: () {
              goToNextPage();
              _fetchServices();
            },
            isLoading: isLoading,
          ),
        ],
      ),
    );
  }
}
