import 'dart:async';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../controllers/auth_controller.dart';
import '../controllers/room_controller.dart';
import '../utils/colors.dart';
import '../utils/formatters.dart';
import '../utils/search_pagination_utils.dart';
import '../forms/room_form_screen.dart';
import 'assign_service_dialog.dart';

class RoomListScreen extends StatefulWidget {
  final int? houseId;
  const RoomListScreen({super.key, this.houseId});

  @override
  State<RoomListScreen> createState() => _RoomListScreenState();
}

class _RoomListScreenState extends State<RoomListScreen> {
  List<Room> _rooms = [];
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
    _fetchRooms();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchRooms() async {
    setState(() => _isLoading = true);

    final result = await RoomController.fetchRooms(
      houseId: widget.houseId,
      page: _page,
      pageSize: _pageSize,
      search: _searchQuery,
    );

    if (mounted) {
      setState(() {
        _rooms = result.rooms;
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
    _fetchRooms();
  }

  List<String> _parseImages(String imageString) {
    if (imageString.isEmpty) return [];
    final paths = imageString
        .split(',')
        .where((e) => e.trim().isNotEmpty)
        .toList();
    final String baseUrl = 'http://10.0.2.2:8080';
    return paths.map((path) {
      String safeUrl = path
          .replaceAll('127.0.0.1', '10.0.2.2')
          .replaceAll('localhost', '10.0.2.2');
      return safeUrl.startsWith('http') ? safeUrl : '$baseUrl$safeUrl';
    }).toList();
  }

  void _showImageGallery(
    BuildContext context,
    List<String> imageUrls,
    String roomNumber,
  ) {
    if (imageUrls.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Phòng này chưa có ảnh nào để xem.")),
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
            title: Text(
              "Phòng $roomNumber",
              style: const TextStyle(fontSize: 16),
            ),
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

  @override
  Widget build(BuildContext context) {
    final bool isOwner = AuthController.currentRole == 'OWNER';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Danh sách Phòng",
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
              tooltip: "Thêm phòng mới",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RoomFormScreen()),
                ).then((_) => _fetchRooms());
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
            hintText: "Tìm mã phòng, trạng thái...",
            debounceMs: 500,
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _fetchRooms,
                    child: _rooms.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 100),
                              Center(
                                child: Text(
                                  "Không tìm thấy phòng nào",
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
                            itemCount: _rooms.length,
                            itemBuilder: (context, index) {
                              final room = _rooms[index];
                              bool isEmpty = room.status == 'AVAILABLE';
                              bool isMaintenance = room.status == 'MAINTENANCE';
                              final imageUrls = _parseImages(room.images);

                              bool isFull =
                                  room.currentOccupants >= room.maxOccupants;

                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(12),
                                  leading: GestureDetector(
                                    onTap: () => _showImageGallery(
                                      context,
                                      imageUrls,
                                      room.roomNumber,
                                    ),
                                    child: Container(
                                      width: 55,
                                      height: 55,
                                      decoration: BoxDecoration(
                                        color: isEmpty
                                            ? Colors.green.withOpacity(0.1)
                                            : Colors.orange.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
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
                                          ? Icon(
                                              Icons.meeting_room,
                                              color: isEmpty
                                                  ? Colors.green
                                                  : Colors.orange,
                                            )
                                          : null,
                                    ),
                                  ),
                                  title: Text(
                                    "Phòng ${room.roomNumber}",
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
                                          "${room.house?.name ?? 'Khu trọ n/a'} - Tầng ${room.floor}",
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          "Giá: ${Formatters.currency(room.basePrice)}",
                                          style: const TextStyle(
                                            color: Colors.redAccent,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 6),

                                        if (isMaintenance)
                                          const Row(
                                            children: [
                                              Icon(
                                                Icons.build_circle,
                                                size: 16,
                                                color: Colors.orange,
                                              ),
                                              SizedBox(width: 4),
                                              Text(
                                                "Đang bảo trì",
                                                style: TextStyle(
                                                  color: Colors.orange,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          )
                                        else
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.people_alt_rounded,
                                                size: 16,
                                                color: isFull
                                                    ? Colors.red
                                                    : Colors.green,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                "Người thuê: ${room.currentOccupants} / ${room.maxOccupants}",
                                                style: TextStyle(
                                                  color: isFull
                                                      ? Colors.red
                                                      : Colors.green,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: Icon(
                                          Icons.photo_library_rounded,
                                          color: imageUrls.isNotEmpty
                                              ? const Color.fromARGB(
                                                  255,
                                                  47,
                                                  128,
                                                  237,
                                                )
                                              : Colors.grey,
                                          size: 20,
                                        ),
                                        tooltip: "Xem ảnh",
                                        onPressed: () => _showImageGallery(
                                          context,
                                          imageUrls,
                                          room.roomNumber,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.electrical_services,
                                          color: Colors.blue,
                                        ),
                                        tooltip: "Gán dịch vụ",
                                        onPressed: () async {
                                          final result = await showDialog<bool>(
                                            context: context,
                                            builder: (context) =>
                                                AssignServiceDialog(room: room),
                                          );
                                          if (result == true) {
                                            _fetchRooms();
                                          }
                                        },
                                      ),
                                      if (isOwner)
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            size: 20,
                                          ),
                                          tooltip: "Sửa phòng",
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    RoomFormScreen(room: room),
                                              ),
                                            ).then((_) => _fetchRooms());
                                          },
                                        ),
                                    ],
                                  ),
                                  onTap: isOwner
                                      ? () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  RoomFormScreen(room: room),
                                            ),
                                          ).then((_) => _fetchRooms());
                                        }
                                      : null,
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
                _fetchRooms();
              }
            },
            onNextPage: () {
              if (_page < _pageCount) {
                setState(() => _page++);
                _fetchRooms();
              }
            },
            isLoading: _isLoading,
          ),
        ],
      ),
    );
  }
}
