import 'package:flutter/material.dart';
import '../models/models.dart';
import '../controllers/meter_reading_controller.dart';
import '../controllers/house_controller.dart';
import '../utils/colors.dart';
import '../utils/search_pagination_utils.dart';
import '../forms/meter_reading_form_screen.dart';

class MeterReadingListScreen extends StatefulWidget {
  const MeterReadingListScreen({super.key});

  @override
  State<MeterReadingListScreen> createState() => _MeterReadingListScreenState();
}

class _MeterReadingListScreenState extends State<MeterReadingListScreen>
    with PaginationMixin<MeterReadingListScreen> {
  List<MeterReading> _readings = [];
  List<House> _houses = [];
  int? _selectedHouseId;
  DateTime _selectedDate = DateTime.now();

  Future<void> _selectMonthYear(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2050),
      initialDatePickerMode: DatePickerMode.year,
      helpText: 'CHỌN THÁNG GHI CHỈ SỐ',
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        resetToFirstPage();
      });
      _loadData();
    }
  }

  @override
  void initState() {
    super.initState();
    initPagination(initialPageSize: 10);
    _loadData();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _loadData() async {
    setState(() => isLoading = true);

    if (_houses.isEmpty) {
      final result = await HouseController.fetchHouses(pageSize: 100);
      if (mounted) {
        setState(() => _houses = result.houses);
      }
    }

    String formattedMonth =
        "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}";

    final result = await MeterReadingController.fetchReadings(
      houseId: _selectedHouseId,
      billingMonth: formattedMonth,
      page: pageNum,
      pageSize: pageSize,
      search: searchQuery,
    );

    if (mounted) {
      setState(() {
        _readings = result.items;
        updatePaginationData(
          totalRecords: result.totalRecords,
          pageCount: result.pageCount,
        );
        isLoading = false;
      });
    }
  }

  void _onSearchChanged(String query) {
    onSearchChanged(query, onSearchStart: _loadData);
  }

  List<String> _parseImages(String imageString) {
    if (imageString.isEmpty) return [];
    final paths = imageString
        .split(',')
        .where((e) => e.trim().isNotEmpty)
        .toList();
    const String baseUrl = 'http://10.0.2.2:8080';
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
    String title,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            title: Text(title, style: const TextStyle(fontSize: 16)),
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
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Chỉ số Điện & Nước",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.add_circle_outline,
              size: 28,
              color: Colors.white,
            ),
            tooltip: "Ghi số mới",
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MeterReadingFormScreen()),
            ).then((_) => _loadData()),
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
                  flex: 3,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDarkMode ? Colors.white12 : Colors.black12,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int?>(
                        isExpanded: true,
                        value: _selectedHouseId,
                        dropdownColor: Theme.of(context).cardColor,
                        icon: Icon(
                          Icons.filter_list,
                          color: isDarkMode ? Colors.white70 : Colors.black54,
                        ),
                        items: [
                          DropdownMenuItem<int?>(
                            value: null,
                            child: Text(
                              "Tất cả Khu",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isDarkMode
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            ),
                          ),
                          ..._houses.map(
                            (h) => DropdownMenuItem<int?>(
                              value: h.id,
                              child: Text(
                                h.name,
                                style: TextStyle(
                                  color: isDarkMode
                                      ? Colors.white70
                                      : Colors.black87,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _selectedHouseId = val;
                            resetToFirstPage();
                          });
                          _loadData();
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                Expanded(
                  flex: 2,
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
                          const SizedBox(width: 6),
                          Text(
                            "T${_selectedDate.month}/${_selectedDate.year}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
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
            hintText: "Tìm mã phòng, tháng...",
            debounceMs: 500,
          ),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : _readings.isEmpty
                ? const Center(child: Text("Chưa có chỉ số nào được ghi."))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _readings.length,
                    itemBuilder: (context, index) {
                      final item = _readings[index];
                      final serviceName = (item.service?.name ?? '')
                          .toLowerCase();
                      final isDien = serviceName.contains('điện');
                      final imageUrls = _parseImages(item.imageUrl);

                      return Card(
                        elevation: isDarkMode ? 0 : 1,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isDarkMode
                                ? Colors.white12
                                : Colors.transparent,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: isDien
                                ? Colors.orange.withOpacity(0.15)
                                : Colors.blue.withOpacity(0.15),
                            child: Icon(
                              isDien ? Icons.electric_bolt : Icons.water_drop,
                              color: isDien ? Colors.orange : Colors.blue,
                            ),
                          ),
                          title: Text(
                            "Phòng ${item.room?.roomNumber ?? 'N/A'} - ${item.service?.name}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              "Tháng: ${item.billingMonth}\nChỉ số: ${item.oldIndex} -> ${item.newIndex}",
                              style: TextStyle(
                                color: isDarkMode
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                                height: 1.4,
                              ),
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (imageUrls.isNotEmpty)
                                IconButton(
                                  icon: Icon(
                                    Icons.image,
                                    color: isDien ? Colors.orange : Colors.blue,
                                  ),
                                  tooltip: "Xem ảnh",
                                  onPressed: () => _showImageGallery(
                                    context,
                                    imageUrls,
                                    "Phòng ${item.room?.roomNumber ?? 'N/A'} - ${item.service?.name}",
                                  ),
                                ),
                              const SizedBox(width: 8),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Tiêu thụ",
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: isDarkMode
                                          ? Colors.grey.shade400
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                  Text(
                                    "${item.usageValue}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isDarkMode
                                          ? Colors.blueAccent
                                          : AppColors.primary,
                                      fontSize: 18,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  MeterReadingFormScreen(reading: item),
                            ),
                          ).then((_) => _loadData()),
                        ),
                      );
                    },
                  ),
          ),

          PaginationControlsWidget(
            paginationData: paginationData,
            onPreviousPage: () {
              goToPreviousPage();
              _loadData();
            },
            onNextPage: () {
              goToNextPage();
              _loadData();
            },
            isLoading: isLoading,
          ),
        ],
      ),
    );
  }
}
