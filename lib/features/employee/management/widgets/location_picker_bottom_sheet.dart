import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_text.dart';

class LocationPickerItem {
  final int id;
  final String name;
  final String? subtitle;

  const LocationPickerItem({
    required this.id,
    required this.name,
    this.subtitle,
  });
}

class LocationPickerBottomSheet extends StatefulWidget {
  final String title;
  final String hintText;
  final IconData headerIcon;
  final List<LocationPickerItem> items;
  final int? selectedId;
  final String? selectedName;
  final bool isLoading;
  final ValueChanged<LocationPickerItem> onItemSelected;
  final bool allowCustomEntry;

  const LocationPickerBottomSheet({
    super.key,
    required this.title,
    required this.hintText,
    required this.headerIcon,
    required this.items,
    this.selectedId,
    this.selectedName,
    this.isLoading = false,
    required this.onItemSelected,
    this.allowCustomEntry = true,
  });

  static Future<LocationPickerItem?> show(
    BuildContext context, {
    required String title,
    required String hintText,
    required IconData headerIcon,
    required List<LocationPickerItem> items,
    int? selectedId,
    String? selectedName,
    bool isLoading = false,
    ValueChanged<LocationPickerItem>? onSelect,
    bool allowCustomEntry = true,
  }) async {
    return await Get.bottomSheet<LocationPickerItem>(
      LocationPickerBottomSheet(
        title: title,
        hintText: hintText,
        headerIcon: headerIcon,
        items: items,
        selectedId: selectedId,
        selectedName: selectedName,
        isLoading: isLoading,
        onItemSelected: onSelect ?? (_) {},
        allowCustomEntry: allowCustomEntry,
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  State<LocationPickerBottomSheet> createState() => _LocationPickerBottomSheetState();
}

class _LocationPickerBottomSheetState extends State<LocationPickerBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    final filteredItems = widget.items.where((item) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.trim().toLowerCase();
      return item.name.toLowerCase().contains(q) ||
          (item.subtitle != null && item.subtitle!.toLowerCase().contains(q));
    }).toList();

    return AnimatedPadding(
      duration: const Duration(milliseconds: 150),
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: Container(
        height: screenHeight * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(widget.headerIcon, color: AppColors.primaryColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          widget.title,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textColorPrimary,
                        ),
                        AppText(
                          '${widget.items.length} options available',
                          fontSize: 11,
                          color: AppColors.textColorSecondary,
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => Get.back(),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: AppColors.slate100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded, size: 18, color: AppColors.textColorSecondary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: TextField(
                  controller: _searchController,
                  autofocus: false,
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    hintStyle: const TextStyle(fontSize: 13, color: AppColors.textColorHint),
                    prefixIcon: const Icon(Iconsax.search_normal, size: 18, color: AppColors.textColorHint),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 16, color: AppColors.textColorHint),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Divider(height: 1, color: AppColors.slate100),

            // List or Loader
            Expanded(
              child: widget.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primaryColor, strokeWidth: 2.5),
                    )
                  : filteredItems.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Iconsax.location_slash, size: 40, color: AppColors.textColorHint),
                                const SizedBox(height: 12),
                                AppText(
                                  _searchQuery.isNotEmpty
                                      ? 'No matching results for "$_searchQuery"'
                                      : 'No options available',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textColorSecondary,
                                  textAlign: TextAlign.center,
                                ),
                                if (widget.allowCustomEntry && _searchQuery.trim().isNotEmpty) ...[
                                  const SizedBox(height: 14),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      final customItem = LocationPickerItem(
                                        id: 0,
                                        name: _searchQuery.trim(),
                                      );
                                      Get.back(result: customItem);
                                      widget.onItemSelected(customItem);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryColor,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    icon: const Icon(Icons.check, size: 16, color: Colors.white),
                                    label: AppText(
                                      'Use "${_searchQuery.trim()}"',
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          itemCount: filteredItems.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 6),
                          itemBuilder: (context, index) {
                            final item = filteredItems[index];
                            final isSelected = (widget.selectedId != null && widget.selectedId == item.id) ||
                                (widget.selectedName != null &&
                                    widget.selectedName!.trim().toLowerCase() == item.name.trim().toLowerCase());

                            return Material(
                              color: isSelected ? AppColors.primaryLight : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                onTap: () {
                                  Get.back(result: item);
                                  widget.onItemSelected(item);
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primaryColor.withValues(alpha: 0.4)
                                          : AppColors.slate100,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            AppText(
                                              item.name,
                                              fontSize: 13.5,
                                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                              color: isSelected ? AppColors.primaryColor : AppColors.textColorPrimary,
                                            ),
                                            if (item.subtitle != null && item.subtitle!.isNotEmpty) ...[
                                              const SizedBox(height: 2),
                                              AppText(
                                                item.subtitle!,
                                                fontSize: 11,
                                                color: AppColors.textColorSecondary,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      if (isSelected)
                                        const Icon(
                                          Icons.check_circle_rounded,
                                          size: 18,
                                          color: AppColors.primaryColor,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
