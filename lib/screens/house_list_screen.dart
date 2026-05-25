import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../models/models.dart';
import '../controllers/house_controller.dart';
import '../utils/colors.dart';
import '../utils/search_pagination_utils.dart';
import '../forms/house_form_screen.dart';
import 'room_list_screen.dart';

class HouseListScreen extends StatefulWidget {
  const HouseListScreen({super.key});
  @override
  State<HouseListScreen> createState() => _HouseListScreenState();
}

class _HouseListScreenState extends State<HouseListScreen> {
  List<House> _houses = [];
  bool _isLoading = true;
  String _userRole = '';

  int _page = 1;
  final int _pageSize = 10;
  int _totalRecords = 0;
  int _pageCount = 1;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadRoleAndData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadRoleAndData() {
    setState(() {
      _userRole = AuthController.currentRole;
    });
    _fetchHouses();
  }

  void _fetchHouses() async {
    setState(() => _isLoading = true);
    final result = await HouseController.fetchHouses(
      page: _page,
      pageSize: _pageSize,
      search: _searchQuery,
    );

    if (mounted) {
      setState(() {
        _houses = result.houses;
        _totalRecords = result.totalRecords;
        _pageCount = result.pageCount;
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.trim();
      _page = 1;
    });
    _fetchHouses();
  }

  List<String> _parseImages(String imageString) {
    if (imageString.isEmpty) return [];

    final paths = imageString
        .split(',')
        .where((e) => e.trim().isNotEmpty)
        .toList();

    final String baseUrl = 'http://10.0.2.2:8080';

    return paths.map((path) {
      return path.startsWith('http') ? path : '$baseUrl$path';
    }).toList();
  }

  void _showImageGallery(
    BuildContext context,
    List<String> imageUrls,
    String houseName,
  ) {
    if (imageUrls.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Khu trọ này chưa có ảnh nào để xem.")),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            title: Text(houseName, style: const TextStyle(fontSize: 16)),
          ),
          body: PageView.builder(
            itemCount: imageUrls.length,
            itemBuilder: (context, index) {
              return InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Center(
                  child: Image.network(
                    imageUrls[index],
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.broken_image, color: Colors.grey, size: 60),
                        SizedBox(height: 12),
                        Text(
                          "Lỗi tải ảnh",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              color: Colors.black,
              padding: const EdgeInsets.all(16),
              child: Text(
                "Vuốt để xem thêm • ${imageUrls.length} ảnh",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(House house) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Xác nhận xóa"),
        content: Text("Bạn có chắc muốn xóa khu trọ '${house.name}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              HouseController.deleteHouse(
                house.id,
                onSuccess: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Xóa thành công!"),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _fetchHouses();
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
    final bool isOwner = _userRole == 'OWNER';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Danh sách Khu trọ",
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
              tooltip: "Thêm khu trọ",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HouseFormScreen()),
                ).then((_) => _fetchHouses());
              },
            ),
          if (isOwner) const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          SearchBarWidget(
            controller: _searchController,
            onChanged: _onSearchChanged,
            hintText: "Tìm tên, địa chỉ...",
            debounceMs: 500,
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () async => _fetchHouses(),
                    child: _houses.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 100),
                              Center(
                                child: Text(
                                  "Không tìm thấy khu trọ nào",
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
                            itemCount: _houses.length,
                            itemBuilder: (context, index) {
                              final house = _houses[index];
                              final imageUrls = _parseImages(house.images);

                              final emptyCount = house.emptyRooms;
                              final totalCount = house.totalRooms;

                              return Card(
                                elevation: 2,
                                margin: const EdgeInsets.only(bottom: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
                                  ),
                                  leading: GestureDetector(
                                    onTap: () => _showImageGallery(
                                      context,
                                      imageUrls,
                                      house.name,
                                    ),
                                    child: Container(
                                      width: 55,
                                      height: 55,
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade50,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: Colors.black12,
                                        ),
                                        image: imageUrls.isNotEmpty
                                            ? DecorationImage(
                                                image: NetworkImage(
                                                  imageUrls.first,
                                                ),
                                                fit: BoxFit.cover,
                                              )
                                            : null,
                                      ),
                                      child: imageUrls.isEmpty
                                          ? const Icon(
                                              Icons.house,
                                              color: Colors.blue,
                                            )
                                          : null,
                                    ),
                                  ),
                                  title: Text(
                                    house.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 6.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "${house.address}, ${house.district}",
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.meeting_room_outlined,
                                              size: 16,
                                              color: Colors.blue,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              "Phòng trống: $emptyCount / $totalCount",
                                              style: const TextStyle(
                                                color: Colors.blue,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            RoomListScreen(houseId: house.id),
                                      ),
                                    );
                                  },
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.photo_library_rounded,
                                          color: AppColors.primary,
                                        ),
                                        tooltip: "Xem thư viện ảnh",
                                        onPressed: () => _showImageGallery(
                                          context,
                                          imageUrls,
                                          house.name,
                                        ),
                                      ),
                                      if (isOwner)
                                        PopupMenuButton<String>(
                                          onSelected: (value) {
                                            if (value == 'edit') {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      HouseFormScreen(
                                                        house: house,
                                                      ),
                                                ),
                                              ).then((_) => _fetchHouses());
                                            } else if (value == 'delete') {
                                              _confirmDelete(house);
                                            }
                                          },
                                          itemBuilder: (context) => [
                                            const PopupMenuItem(
                                              value: 'edit',
                                              child: Text("Sửa thông tin"),
                                            ),
                                            const PopupMenuItem(
                                              value: 'delete',
                                              child: Text(
                                                "Xóa",
                                                style: TextStyle(
                                                  color: Colors.red,
                                                ),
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
          ),
          PaginationControlsWidget(
            paginationData: PaginationData(
              totalRecords: _totalRecords,
              pageCount: _pageCount,
              currentPage: _page,
              pageSize: _pageSize,
            ),
            onPreviousPage: () {
              if (_page > 1) {
                setState(() => _page--);
                _fetchHouses();
              }
            },
            onNextPage: () {
              if (_page < _pageCount) {
                setState(() => _page++);
                _fetchHouses();
              }
            },
            isLoading: _isLoading,
          ),
        ],
      ),
    );
  }
}
