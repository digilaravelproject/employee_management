import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/services/network/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/custom_snackbar.dart';
import '../../../../core/widgets/app_text.dart';
import '../controllers/employee_controller.dart';
import '../models/employee_model.dart';
import 'add_employee_screen.dart';
import '../../../attendance/views/attendance_history_screen.dart';
import '../../../payroll/controllers/payroll_controller.dart';
import '../../../payroll/repositories/payroll_repository.dart';
import '../../../payroll/views/salary_overview_screen.dart';
import '../../../performance/models/performance_model.dart';
import '../../../performance/views/team_member_performance_screen.dart';

class EmployeeDetailScreen extends StatefulWidget {
  final EmployeeModel employee;
  const EmployeeDetailScreen({super.key, required this.employee});

  @override
  State<EmployeeDetailScreen> createState() => _EmployeeDetailScreenState();
}

class _EmployeeDetailScreenState extends State<EmployeeDetailScreen>
    with SingleTickerProviderStateMixin {
  late final EmployeeController _controller;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _controller = Get.isRegistered<EmployeeController>()
        ? Get.find<EmployeeController>()
        : Get.put(EmployeeController());

    _controller.setEmployeeDetail(widget.employee);
    if (widget.employee.id.isNotEmpty) {
      _controller.fetchEmployeeDetail(widget.employee.id, showLoader: true);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatDate(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return '—';
    try {
      final parsed = DateTime.tryParse(rawDate);
      if (parsed != null) {
        return DateFormat('dd MMM yyyy').format(parsed);
      }
    } catch (_) {}
    return rawDate;
  }

  String _formatDateTime(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return '—';
    try {
      final parsed = DateTime.tryParse(rawDate);
      if (parsed != null) {
        return DateFormat('dd MMM yyyy, hh:mm a').format(parsed.toLocal());
      }
    } catch (_) {}
    return rawDate;
  }

  String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    return formatter.format(amount);
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final clean = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '').trim();
    if (clean.isEmpty) {
      CustomSnackbar.showInfo('Phone number not available');
      return;
    }
    final uri = Uri.parse('tel:$clean');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    } catch (_) {}
    Clipboard.setData(ClipboardData(text: phoneNumber));
    CustomSnackbar.showSuccess('Phone number copied to clipboard: $phoneNumber');
  }

  Future<void> _sendEmail(String email) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty) {
      CustomSnackbar.showInfo('Email address not available');
      return;
    }
    final mailUri = Uri.parse('mailto:$cleanEmail');
    try {
      if (await canLaunchUrl(mailUri)) {
        await launchUrl(mailUri, mode: LaunchMode.externalApplication);
        return;
      }
      final launched = await launchUrl(mailUri, mode: LaunchMode.externalApplication);
      if (launched) return;
    } catch (_) {}

    Clipboard.setData(ClipboardData(text: email));
    CustomSnackbar.showSuccess('Email address copied to clipboard: $email');
  }

  Future<void> _openWhatsApp(String phone, {String text = ''}) async {
    final trimmed = phone.trim();
    if (trimmed.isEmpty) {
      CustomSnackbar.showInfo('Phone number not available');
      return;
    }
    String cleanNumber = trimmed.replaceAll(RegExp(r'[^0-9+]'), '');
    if (!cleanNumber.startsWith('+') && cleanNumber.length == 10) {
      cleanNumber = '+91$cleanNumber';
    }
    final appUri = Uri.parse('whatsapp://send?phone=$cleanNumber&text=${Uri.encodeComponent(text)}');
    final webUri = Uri.parse('https://wa.me/${cleanNumber.replaceAll('+', '')}?text=${Uri.encodeComponent(text)}');

    try {
      if (await canLaunchUrl(appUri)) {
        await launchUrl(appUri, mode: LaunchMode.externalApplication);
        return;
      }
    } catch (_) {}

    try {
      if (await canLaunchUrl(webUri)) {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
        return;
      }
    } catch (_) {}

    try {
      // Direct intent attempt as fallback
      final launched = await launchUrl(appUri, mode: LaunchMode.externalApplication);
      if (launched) return;
    } catch (_) {}

    try {
      final launched = await launchUrl(webUri, mode: LaunchMode.externalApplication);
      if (launched) return;
    } catch (_) {}

    Clipboard.setData(ClipboardData(text: phone));
    CustomSnackbar.showInfo('WhatsApp not available, phone number copied: $phone');
  }

  void _navigateToSalaryScreen(EmployeeModel emp) {
    if (!Get.isRegistered<PayrollController>()) {
      Get.put(PayrollController(repository: PayrollRepository(apiClient: Get.find<ApiClient>())));
    }
    Get.to(() => SalaryOverviewScreen(employee: emp));
  }

  void _showImagePickerSheet(BuildContext context, EmployeeModel emp) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.slate300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const AppText(
              'Change Profile Picture',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textColorPrimary,
            ),
            const SizedBox(height: 4),
            const AppText(
              'Select an image source to update profile avatar',
              fontSize: 12,
              color: AppColors.textColorSecondary,
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Iconsax.gallery, color: AppColors.primaryColor, size: 22),
              ),
              title: const AppText('Choose from Gallery', fontSize: 14, fontWeight: FontWeight.w700),
              subtitle: const AppText('Select an existing photo from gallery', fontSize: 11, color: AppColors.textColorHint),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textColorHint),
              onTap: () {
                Get.back();
                _pickAndUploadImage(ImageSource.gallery, emp);
              },
            ),
            const Divider(height: 1, color: AppColors.slate100),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Iconsax.camera, color: Color(0xFF10B981), size: 22),
              ),
              title: const AppText('Take Photo with Camera', fontSize: 14, fontWeight: FontWeight.w700),
              subtitle: const AppText('Capture a new photo right away', fontSize: 11, color: AppColors.textColorHint),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textColorHint),
              onTap: () {
                Get.back();
                _pickAndUploadImage(ImageSource.camera, emp);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUploadImage(ImageSource source, EmployeeModel emp) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (pickedFile != null) {
        final file = File(pickedFile.path);
        await _controller.updateEmployeeAvatar(emp.id, file);
      }
    } catch (e) {
      CustomSnackbar.showError('Could not select image: $e', title: 'Error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final emp = _controller.employeeDetail.value ?? widget.employee;
      final isRefreshing = _controller.isLoadingDetail.value;

      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: AppColors.textColorPrimary, size: 18),
            onPressed: () => Get.back(),
          ),
          title: const AppText(
            'Employee Profile',
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.textColorPrimary,
          ),
          actions: [
            IconButton(
              tooltip: 'Salary Details',
              onPressed: () => _navigateToSalaryScreen(emp),
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F3FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Iconsax.wallet_money, color: Color(0xFF8B5CF6), size: 18),
              ),
            ),
            IconButton(
              onPressed: () async {
                final res = await Get.to(() => AddEmployeeScreen(employee: emp));
                if (res == true && emp.id.isNotEmpty) {
                  _controller.fetchEmployeeDetail(emp.id, showLoader: false);
                }
              },
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.slate100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Iconsax.edit, color: AppColors.primaryColor, size: 18),
              ),
            ),
            IconButton(
              onPressed: () => _showDeleteConfirmationDialog(context, _controller, emp),
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Iconsax.trash, color: Color(0xFFDC2626), size: 18),
              ),
            ),
            const SizedBox(width: 6),
          ],
          bottom: isRefreshing
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(2),
                  child: LinearProgressIndicator(
                    minHeight: 2,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
                  ),
                )
              : null,
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            if (emp.id.isNotEmpty) {
              await _controller.fetchEmployeeDetail(emp.id, showLoader: false);
            }
          },
          color: AppColors.primaryColor,
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Column(
                      children: [
                        // Profile Card
                        _buildProfileCard(context, emp),
                        const SizedBox(height: 12),
                        // Quick Stats Strip
                        _buildSummaryStrip(emp),
                      ],
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverTabBarDelegate(
                    height: 54,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.slate200.withValues(alpha: 0.9),
                          width: 1,
                        ),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        dividerColor: Colors.transparent,
                        labelPadding: const EdgeInsets.symmetric(horizontal: 14),
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primaryGradientLight, AppColors.primaryGradientDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryGradientLight.withValues(alpha: 0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        labelColor: Colors.white,
                        unselectedLabelColor: AppColors.textColorSecondary,
                        labelStyle: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                        ),
                        unselectedLabelStyle: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                        tabs: const [
                          Tab(
                            height: 36,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.dashboard_rounded, size: 15),
                                SizedBox(width: 6),
                                Text('Overview'),
                              ],
                            ),
                          ),
                          Tab(
                            height: 36,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.business_center_rounded, size: 15),
                                SizedBox(width: 6),
                                Text('Job & Organization'),
                              ],
                            ),
                          ),
                          Tab(
                            height: 36,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.person_rounded, size: 15),
                                SizedBox(width: 6),
                                Text('Personal & Contact'),
                              ],
                            ),
                          ),
                          Tab(
                            height: 36,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.payments_rounded, size: 15),
                                SizedBox(width: 6),
                                Text('Payroll & Compensation'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(context, emp),
                _buildJobAndOrgTab(emp),
                _buildPersonalAndContactTab(emp),
                _buildPayrollAndTargetTab(emp),
              ],
            ),
          ),
        ),
      );
    });
  }

  // ── 1. COMPACT PROFILE CARD ──
  Widget _buildProfileCard(BuildContext context, EmployeeModel emp) {
    String initial = '';
    if (emp.name.trim().isNotEmpty) {
      final parts = emp.name.trim().split(' ');
      initial = parts.map((n) => n.isNotEmpty ? n[0] : '').take(2).join().toUpperCase();
    }
    if (initial.isEmpty) initial = 'EM';

    ImageProvider? imageProvider;
    if (emp.profilePic != null && emp.profilePic!.trim().isNotEmpty) {
      final pic = emp.profilePic!.trim();
      if (pic.startsWith('http://') || pic.startsWith('https://')) {
        imageProvider = NetworkImage(pic);
      } else {
        try {
          final f = File(pic);
          if (f.existsSync()) {
            imageProvider = FileImage(f);
          }
        } catch (_) {}
      }
    }

    final statusText = emp.employmentStatus.isNotEmpty
        ? emp.employmentStatus
        : (emp.isActive ? 'Active' : 'Inactive');

    Color statusBgColor = const Color(0xFFDCFCE7);
    Color statusTextColor = const Color(0xFF16A34A);
    if (statusText.toLowerCase() == 'inactive' || statusText.toLowerCase() == 'terminated') {
      statusBgColor = const Color(0xFFFEE2E2);
      statusTextColor = const Color(0xFFDC2626);
    } else if (statusText.toLowerCase() == 'probation' || statusText.toLowerCase() == 'notice period') {
      statusBgColor = const Color(0xFFFEF3C7);
      statusTextColor = const Color(0xFFD97706);
    }

    final isUploading = _controller.isUploadingAvatar.value;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar with camera icon overlay
              Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primaryColor.withValues(alpha: 0.2), width: 2),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: AppColors.primaryLight,
                          backgroundImage: imageProvider,
                          onBackgroundImageError: imageProvider != null ? (_, _) {} : null,
                          child: imageProvider == null
                              ? AppText(
                                  initial,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.primaryColor,
                                )
                              : null,
                        ),
                        if (isUploading)
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.5),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: () => _showImagePickerSheet(context, emp),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Iconsax.camera,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),

              // Name, designation & ID
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: AppText(
                            emp.name.isNotEmpty ? emp.name : 'Unnamed Employee',
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textColorPrimary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: statusBgColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: AppText(
                            statusText,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: statusTextColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    AppText(
                      emp.designation.isNotEmpty
                          ? emp.designation
                          : (emp.role.isNotEmpty ? emp.role.toUpperCase() : 'Employee'),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textColorSecondary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (emp.employeeId.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.slate100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: AppText(
                              emp.employeeId,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryColor,
                            ),
                          ),
                        if (emp.department.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.slate100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: AppText(
                              emp.department,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textColorSecondary,
                            ),
                          ),
                        if (emp.team.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: AppText(
                              emp.team,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF15803D),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.slate100),
          const SizedBox(height: 12),

          // Quick Action Buttons Row (only show buttons if data exists)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              if (emp.mobile.isNotEmpty) ...[
                _buildQuickActionButton(
                  icon: Iconsax.call,
                  label: 'Call',
                  color: const Color(0xFF10B981),
                  bgColor: const Color(0xFFECFDF5),
                  onTap: () => _makePhoneCall(emp.mobile),
                ),
                _buildQuickActionButton(
                  icon: Icons.chat_bubble_rounded,
                  label: 'WhatsApp',
                  color: const Color(0xFF16A34A),
                  bgColor: const Color(0xFFDCFCE7),
                  onTap: () => _openWhatsApp(emp.mobile),
                ),
              ],
              if (emp.email.isNotEmpty)
                _buildQuickActionButton(
                  icon: Iconsax.sms,
                  label: 'Email',
                  color: const Color(0xFFF97316),
                  bgColor: const Color(0xFFFFF7ED),
                  onTap: () => _sendEmail(emp.email),
                ),
              _buildQuickActionButton(
                icon: Iconsax.wallet_money,
                label: 'Salary',
                color: const Color(0xFF8B5CF6),
                bgColor: const Color(0xFFF5F3FF),
                onTap: () => _navigateToSalaryScreen(emp),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 4),
            AppText(label, fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textColorSecondary),
          ],
        ),
      ),
    );
  }

  // ── 2. SUMMARY METRICS STRIP (Only displays metrics present in API) ──
  Widget _buildSummaryStrip(EmployeeModel emp) {
    final shiftSubtitle = emp.assignedShift?.timingDisplay.isNotEmpty == true
        ? emp.assignedShift!.timingDisplay
        : (emp.shift.isNotEmpty ? 'Schedule' : '');

    final tiles = <Widget>[];

    if (emp.salary > 0) {
      tiles.add(
        Expanded(
          child: _buildMetricTile(
            title: 'Base Salary',
            value: _formatCurrency(emp.salary),
            subtitle: emp.salaryType.isNotEmpty ? emp.salaryType : 'Monthly',
            icon: Iconsax.wallet_3,
            bgColors: [const Color(0xFFF0FDF4), const Color(0xFFDCFCE7)],
            borderColor: const Color(0xFF86EFAC),
            iconColor: const Color(0xFF059669),
            textColor: const Color(0xFF14532D),
          ),
        ),
      );
    }

    if (emp.workMode.isNotEmpty) {
      if (tiles.isNotEmpty) tiles.add(const SizedBox(width: 8));
      tiles.add(
        Expanded(
          child: _buildMetricTile(
            title: 'Work Mode',
            value: emp.workMode,
            subtitle: emp.employeeType.isNotEmpty ? emp.employeeType : 'Full-time',
            icon: Iconsax.briefcase,
            bgColors: [AppColors.primaryLight, AppColors.primaryShade100],
            borderColor: AppColors.primaryShade300,
            iconColor: AppColors.primaryColor,
            textColor: AppColors.primaryShade900,
          ),
        ),
      );
    }

    if (emp.shift.isNotEmpty) {
      if (tiles.isNotEmpty) tiles.add(const SizedBox(width: 8));
      tiles.add(
        Expanded(
          child: _buildMetricTile(
            title: 'Assigned Shift',
            value: emp.shift,
            subtitle: shiftSubtitle.isNotEmpty ? shiftSubtitle : 'Schedule',
            icon: Iconsax.clock,
            bgColors: [const Color(0xFFFAF5FF), const Color(0xFFEDE9FE)],
            borderColor: const Color(0xFFC4B5FD),
            iconColor: const Color(0xFF7C3AED),
            textColor: const Color(0xFF4C1D95),
          ),
        ),
      );
    }

    if (tiles.isEmpty) return const SizedBox.shrink();

    return Row(children: tiles);
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required List<Color> bgColors,
    required Color borderColor,
    required Color iconColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: bgColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor.withValues(alpha: 0.8), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.2),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 13, color: iconColor),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: AppText(
                  title,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: textColor.withValues(alpha: 0.8),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AppText(
            value,
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: textColor,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          AppText(
            subtitle,
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: textColor.withValues(alpha: 0.7),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ── TAB 1: OVERVIEW ──
  Widget _buildOverviewTab(BuildContext context, EmployeeModel emp) {
    // Collect Quick Information items that actually have data
    final quickInfoTiles = <Widget>[];
    if (emp.joiningDate.isNotEmpty) {
      quickInfoTiles.add(_buildInfoTile('Date of Joining', _formatDate(emp.joiningDate), icon: Iconsax.calendar));
    }
    if (emp.department.isNotEmpty) {
      quickInfoTiles.add(_buildInfoTile('Department', emp.department, icon: Iconsax.building));
    }
    if (emp.team.isNotEmpty) {
      quickInfoTiles.add(_buildInfoTile('Team', emp.team, icon: Iconsax.people));
    }
    if (emp.reportingManager.isNotEmpty) {
      quickInfoTiles.add(_buildInfoTile('Reporting Manager', emp.reportingManager, icon: Iconsax.user_tag));
    }
    if (emp.workMode.isNotEmpty) {
      quickInfoTiles.add(_buildInfoTile('Work Mode', emp.workMode, icon: Iconsax.buildings));
    }
    if (emp.employmentStatus.isNotEmpty) {
      quickInfoTiles.add(_buildInfoTile('Lifecycle Status', emp.employmentStatus, icon: Iconsax.status_up, isLast: true));
    }

    final att = emp.summary?.attendance;
    final attTotal = att?.totalRecords ?? 0;
    final attPct = emp.attendancePercentageString;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      physics: const BouncingScrollPhysics(),
      children: [
        // Top Metrics Summary Cards (Attendance & Performance)
        Row(
          children: [
            Expanded(
              child: _buildInteractiveScoreCard(
                title: 'Attendance Record',
                score: attPct,
                badge: '$attTotal Records',
                icon: Iconsax.user_tick,
                color: const Color(0xFF0D9488),
                onTap: () => _openEmployeeAttendance(context, emp),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildInteractiveScoreCard(
                title: 'View Scorecard',
                score: 'Performance',
                badge: 'Analytics',
                icon: Iconsax.chart_21,
                color: const Color(0xFF8B5CF6),
                onTap: () => _openEmployeePerformance(context, emp),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Attendance Percentage & Summary Breakdown Card
        _buildAttendanceBreakdownCard(context, emp),
        const SizedBox(height: 16),

        // Quick Highlights Card (only showing fields with data)
        if (quickInfoTiles.isNotEmpty) ...[
          _buildCardWrapper(
            title: 'Quick Information',
            icon: Iconsax.info_circle,
            iconColor: AppColors.primaryColor,
            children: quickInfoTiles,
          ),
          const SizedBox(height: 16),
        ],

        // Technical Skills (only if skills are present)
        if (emp.skills.isNotEmpty) ...[
          _buildCardWrapper(
            title: 'Technical Skills & Expertise',
            icon: Iconsax.code,
            iconColor: AppColors.primaryGradientLight,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: AppText(
                '${emp.skills.length} listed',
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryColor,
              ),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 4),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(
                    emp.skills.length,
                    (idx) => _buildSkillTag(emp.skills[idx], idx),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],

        // Record Audit Timestamps (only if available)
        if ((emp.createdAt != null && emp.createdAt!.isNotEmpty) ||
            (emp.updatedAt != null && emp.updatedAt!.isNotEmpty))
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.slate200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (emp.createdAt != null && emp.createdAt!.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppText('Created At', fontSize: 10, color: AppColors.textColorHint, fontWeight: FontWeight.w600),
                      const SizedBox(height: 2),
                      AppText(_formatDateTime(emp.createdAt), fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textColorSecondary),
                    ],
                  ),
                if (emp.updatedAt != null && emp.updatedAt!.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const AppText('Last Updated', fontSize: 10, color: AppColors.textColorHint, fontWeight: FontWeight.w600),
                      const SizedBox(height: 2),
                      AppText(_formatDateTime(emp.updatedAt), fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textColorSecondary),
                    ],
                  ),
              ],
            ),
          ),
      ],
    );
  }

  // ── ATTENDANCE BREAKDOWN CARD ──
  Widget _buildAttendanceBreakdownCard(BuildContext context, EmployeeModel emp) {
    final att = emp.summary?.attendance;
    final total = att?.totalRecords ?? 0;
    final present = att?.present ?? 0;
    final absent = att?.absent ?? 0;
    final halfDay = att?.halfDay ?? 0;
    final late = att?.late ?? 0;
    final pctString = emp.attendancePercentageString;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D9488).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Iconsax.calendar_2, color: Color(0xFF0D9488), size: 16),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: AppText(
                  'Attendance Summary',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textColorPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D9488).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AppText(
                  pctString,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0D9488),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Row of stats: Total Records, Present, Absent
          Row(
            children: [
              Expanded(
                child: _buildAttendanceStatTile(
                  label: 'Total Days',
                  value: '$total',
                  color: AppColors.primaryColor,
                  bgColor: AppColors.primaryLight,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildAttendanceStatTile(
                  label: 'Present',
                  value: '$present',
                  color: const Color(0xFF16A34A),
                  bgColor: const Color(0xFFDCFCE7),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildAttendanceStatTile(
                  label: 'Absent',
                  value: '$absent',
                  color: const Color(0xFFDC2626),
                  bgColor: const Color(0xFFFEE2E2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Row of stats: Half Day, Late, View Log action
          Row(
            children: [
              Expanded(
                child: _buildAttendanceStatTile(
                  label: 'Half Day',
                  value: '$halfDay',
                  color: const Color(0xFFD97706),
                  bgColor: const Color(0xFFFEF3C7),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildAttendanceStatTile(
                  label: 'Late Arrival',
                  value: '$late',
                  color: const Color(0xFF9333EA),
                  bgColor: const Color(0xFFF3E8FF),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: () => _openEmployeeAttendance(context, emp),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.slate100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.slate200),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.primaryColor),
                        SizedBox(height: 2),
                        AppText(
                          'View Log',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceStatTile({
    required String label,
    required String value,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            value,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: color,
          ),
          const SizedBox(height: 2),
          AppText(
            label,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: color.withValues(alpha: 0.8),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildInteractiveScoreCard({
    required String title,
    required String score,
    required String badge,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.25)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                Icon(Icons.arrow_forward_ios_rounded, size: 12, color: color),
              ],
            ),
            const SizedBox(height: 12),
            AppText(
              score,
              fontSize: score.length > 8 ? 16 : 20,
              fontWeight: FontWeight.w900,
              color: AppColors.textColorPrimary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            AppText(
              title,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textColorSecondary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillTag(String skill, int index) {
    final palettes = [
      {'bg': AppColors.primaryLight, 'border': AppColors.primaryShade200, 'text': AppColors.primaryDark, 'dot': AppColors.primaryColor},
      {'bg': const Color(0xFFF0FDF4), 'border': const Color(0xFFBBF7D0), 'text': const Color(0xFF15803D), 'dot': const Color(0xFF16A34A)},
      {'bg': const Color(0xFFFAF5FF), 'border': const Color(0xFFE9D5FF), 'text': const Color(0xFF7E22CE), 'dot': const Color(0xFF9333EA)},
      {'bg': const Color(0xFFFFF7ED), 'border': const Color(0xFFFED7AA), 'text': const Color(0xFFC2410C), 'dot': const Color(0xFFEA580C)},
      {'bg': const Color(0xFFECFEFF), 'border': const Color(0xFFA5F3FC), 'text': const Color(0xFF0E7490), 'dot': const Color(0xFF06B6D4)},
    ];
    final p = palettes[index % palettes.length];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: p['bg'],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p['border']!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: p['dot'],
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          AppText(
            skill,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: p['text'],
          ),
        ],
      ),
    );
  }

  // ── TAB 2: JOB & ORG ──
  Widget _buildJobAndOrgTab(EmployeeModel emp) {
    final orgTiles = <Widget>[];
    if (emp.employeeId.isNotEmpty) {
      orgTiles.add(_buildInfoTile('Employee ID', emp.employeeId, icon: Iconsax.personalcard, isHighlight: true));
    }
    if (emp.role.isNotEmpty) {
      orgTiles.add(_buildInfoTile('System Role', emp.role.toUpperCase(), icon: Iconsax.user_tag));
    }
    if (emp.department.isNotEmpty) {
      orgTiles.add(_buildInfoTile('Department', emp.department, icon: Iconsax.building));
    }
    if (emp.team.isNotEmpty) {
      orgTiles.add(_buildInfoTile('Team', emp.team, icon: Iconsax.people));
    }
    if (emp.designation.isNotEmpty) {
      orgTiles.add(_buildInfoTile('Designation', emp.designation, icon: Iconsax.award));
    }
    if (emp.label.isNotEmpty) {
      orgTiles.add(_buildInfoTile('Level / Label', emp.label, icon: Iconsax.tag));
    }
    if (emp.designationDetails?.hierarchyLevel.isNotEmpty == true) {
      orgTiles.add(_buildInfoTile('Hierarchy Level', emp.designationDetails!.hierarchyLevel.toUpperCase(), icon: Iconsax.hierarchy));
    }
    if (emp.shift.isNotEmpty) {
      final shiftDisplay = emp.assignedShift?.timingDisplay.isNotEmpty == true
          ? '${emp.shift} (${emp.assignedShift!.timingDisplay})'
          : emp.shift;
      orgTiles.add(_buildInfoTile('Assigned Shift', shiftDisplay, icon: Iconsax.clock));
    }
    if (emp.reportingManager.isNotEmpty) {
      orgTiles.add(_buildInfoTile('Reporting Manager', emp.reportingManager, icon: Iconsax.user_cirlce_add));
    }

    final lifecycleTiles = <Widget>[];
    if (emp.workMode.isNotEmpty) {
      lifecycleTiles.add(_buildInfoTile('Work Mode', emp.workMode, icon: Iconsax.category));
    }
    if (emp.employeeType.isNotEmpty) {
      lifecycleTiles.add(_buildInfoTile('Employment Type', emp.employeeType, icon: Iconsax.briefcase));
    }
    if (emp.joiningDate.isNotEmpty) {
      lifecycleTiles.add(_buildInfoTile('Date of Joining', _formatDate(emp.joiningDate), icon: Iconsax.calendar_tick));
    }
    if (emp.employmentStatus.isNotEmpty) {
      lifecycleTiles.add(_buildInfoTile('Status', emp.employmentStatus, icon: Iconsax.status_up));
    }
    if (emp.probationPeriod.isNotEmpty && emp.probationPeriod.toLowerCase() != 'none') {
      lifecycleTiles.add(_buildInfoTile('Probation Period', emp.probationPeriod, icon: Iconsax.timer));
    }
    if (emp.noticePeriod.isNotEmpty && emp.noticePeriod.toLowerCase() != 'none') {
      lifecycleTiles.add(_buildInfoTile('Notice Period', emp.noticePeriod, icon: Iconsax.timer_1));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      physics: const BouncingScrollPhysics(),
      children: [
        if (orgTiles.isNotEmpty) ...[
          _buildCardWrapper(
            title: 'Organization Details',
            icon: Iconsax.briefcase,
            iconColor: AppColors.primaryColor,
            children: orgTiles,
          ),
          const SizedBox(height: 16),
        ],

        if (lifecycleTiles.isNotEmpty) ...[
          _buildCardWrapper(
            title: 'Employment Lifecycle',
            icon: Iconsax.timer,
            iconColor: const Color(0xFF8B5CF6),
            children: lifecycleTiles,
          ),
          const SizedBox(height: 16),
        ],

        // Roles from API
        if (emp.roles.isNotEmpty) ...[
          _buildCardWrapper(
            title: 'Assigned Roles',
            icon: Iconsax.shield_tick,
            iconColor: const Color(0xFF0D9488),
            children: emp.roles.map((r) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.slate50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.slate200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: AppText(r.name, fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primaryColor),
                      ),
                      if (r.department.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        AppText(r.department, fontSize: 11, color: AppColors.textColorHint, fontWeight: FontWeight.w600),
                      ],
                    ],
                  ),
                  if (r.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    AppText(r.description, fontSize: 11.5, color: AppColors.textColorSecondary),
                  ],
                ],
              ),
            )).toList(),
          ),
        ],
      ],
    );
  }

  // ── TAB 3: PERSONAL & CONTACT ──
  Widget _buildPersonalAndContactTab(EmployeeModel emp) {
    final addressParts = [
      emp.address,
      if (emp.city.isNotEmpty) emp.city,
      if (emp.state.isNotEmpty) emp.state,
      if (emp.pincode.isNotEmpty) 'PIN: ${emp.pincode}',
      if (emp.country.isNotEmpty) emp.country,
    ].where((s) => s.trim().isNotEmpty).toList();

    final fullAddress = addressParts.isNotEmpty ? addressParts.join(', ') : '';

    final contactTiles = <Widget>[];
    if (emp.email.isNotEmpty) {
      contactTiles.add(_buildInfoTile(
        'Work Email',
        emp.email,
        icon: Iconsax.sms,
        onTap: () => _sendEmail(emp.email),
      ));
    }
    if (emp.mobile.isNotEmpty) {
      contactTiles.add(_buildInfoTile(
        'Mobile Number',
        emp.mobile,
        icon: Iconsax.call,
        onTap: () => _makePhoneCall(emp.mobile),
      ));
    }
    if (emp.alternateMobile.isNotEmpty) {
      contactTiles.add(_buildInfoTile(
        'Alternate Mobile',
        emp.alternateMobile,
        icon: Iconsax.call_calling,
        onTap: () => _makePhoneCall(emp.alternateMobile),
      ));
    }
    if (emp.emergencyContact.isNotEmpty) {
      contactTiles.add(_buildInfoTile(
        'Emergency Contact',
        emp.emergencyContact,
        icon: Iconsax.security_user,
        onTap: () => _makePhoneCall(emp.emergencyContact),
      ));
    }
    if (fullAddress.isNotEmpty) {
      contactTiles.add(_buildInfoTile('Complete Address', fullAddress, icon: Iconsax.location));
    }

    final personalTiles = <Widget>[];
    if (emp.gender.isNotEmpty) {
      personalTiles.add(_buildInfoTile('Gender', emp.gender, icon: Iconsax.man));
    }
    if (emp.dob.isNotEmpty) {
      personalTiles.add(_buildInfoTile('Date of Birth', _formatDate(emp.dob), icon: Iconsax.calendar_1));
    }
    if (emp.maritalStatus.isNotEmpty) {
      personalTiles.add(_buildInfoTile('Marital Status', emp.maritalStatus, icon: Iconsax.heart));
    }
    if (emp.bloodGroup.isNotEmpty) {
      personalTiles.add(_buildInfoTile('Blood Group', emp.bloodGroup, icon: Iconsax.drop));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      physics: const BouncingScrollPhysics(),
      children: [
        if (contactTiles.isNotEmpty) ...[
          _buildCardWrapper(
            title: 'Contact Information',
            icon: Iconsax.call,
            iconColor: const Color(0xFFF97316),
            children: contactTiles,
          ),
          const SizedBox(height: 16),
        ],

        if (personalTiles.isNotEmpty) ...[
          _buildCardWrapper(
            title: 'Personal Details',
            icon: Iconsax.user,
            iconColor: const Color(0xFF0D9488),
            children: personalTiles,
          ),
        ],
      ],
    );
  }

  // ── TAB 4: PAYROLL & TARGET ──
  Widget _buildPayrollAndTargetTab(EmployeeModel emp) {
    final compTiles = <Widget>[];
    if (emp.salary > 0) {
      compTiles.add(_buildInfoTile(
        'Monthly Base Salary',
        _formatCurrency(emp.salary),
        icon: Iconsax.money_recive,
        isHighlight: true,
      ));
    }
    if (emp.salaryType.isNotEmpty) {
      compTiles.add(_buildInfoTile('Salary Type', emp.salaryType, icon: Iconsax.calendar));
    }
    if (emp.hasSalesTarget) {
      compTiles.add(_buildInfoTile(
        'Sales Target Status',
        'Enabled',
        icon: Iconsax.chart_2,
      ));
      final targetDisplay = emp.targetType == 'Revenue'
          ? '₹${emp.targetAmount}'
          : '${emp.targetAmount} ${emp.targetType}';
      compTiles.add(_buildInfoTile(
        'Target Metric (${emp.targetPeriod.isNotEmpty ? emp.targetPeriod : "Monthly"})',
        targetDisplay,
        icon: Iconsax.radar,
      ));
      if (emp.incentivePercent.isNotEmpty && emp.incentivePercent != '0') {
        compTiles.add(_buildInfoTile(
          'Incentive Commission',
          '${emp.incentivePercent}% on achievement',
          icon: Iconsax.percentage_circle,
        ));
      }
    } else {
      compTiles.add(_buildInfoTile(
        'Sales Target Status',
        'Disabled / Not Applicable',
        icon: Iconsax.chart_2,
      ));
    }

    final bankTiles = <Widget>[];
    if (emp.accountHolderName.isNotEmpty) {
      bankTiles.add(_buildInfoTile('Account Holder Name', emp.accountHolderName, icon: Iconsax.user));
    }
    if (emp.bankName.isNotEmpty) {
      bankTiles.add(_buildInfoTile('Bank Name', emp.bankName, icon: Iconsax.bank));
    }
    if (emp.accountNumber.isNotEmpty) {
      bankTiles.add(_buildInfoTile('Account Number', emp.accountNumber, icon: Iconsax.card_pos));
    }
    if (emp.ifscCode.isNotEmpty) {
      bankTiles.add(_buildInfoTile('IFSC Code', emp.ifscCode, icon: Iconsax.code));
    }
    if (emp.branchName.isNotEmpty) {
      bankTiles.add(_buildInfoTile('Branch Name', emp.branchName, icon: Iconsax.buildings));
    }

    final salaries = emp.summary?.salaries;

    final hasBankDetails = emp.accountHolderName.isNotEmpty ||
        emp.bankName.isNotEmpty ||
        emp.accountNumber.isNotEmpty ||
        emp.ifscCode.isNotEmpty ||
        emp.branchName.isNotEmpty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      physics: const BouncingScrollPhysics(),
      children: [
        if (compTiles.isNotEmpty) ...[
          _buildCardWrapper(
            title: 'Compensation & Goals',
            icon: Iconsax.wallet_money,
            iconColor: const Color(0xFF10B981),
            children: compTiles,
          ),
          const SizedBox(height: 16),
        ],

        _buildCardWrapper(
          title: 'Bank & Payroll Account',
          icon: Iconsax.bank,
          iconColor: AppColors.primaryColor,
          trailing: hasBankDetails
              ? InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    final sb = StringBuffer();
                    if (emp.accountHolderName.isNotEmpty) sb.writeln('Account Holder: ${emp.accountHolderName}');
                    if (emp.bankName.isNotEmpty) sb.writeln('Bank: ${emp.bankName}');
                    if (emp.accountNumber.isNotEmpty) sb.writeln('Account Number: ${emp.accountNumber}');
                    if (emp.ifscCode.isNotEmpty) sb.writeln('IFSC Code: ${emp.ifscCode}');
                    if (emp.branchName.isNotEmpty) sb.writeln('Branch: ${emp.branchName}');
                    Clipboard.setData(ClipboardData(text: sb.toString().trim()));
                    CustomSnackbar.showSuccess('All bank details copied to clipboard!');
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Iconsax.copy, size: 14, color: AppColors.primaryColor),
                        SizedBox(width: 4),
                        AppText(
                          'Copy All',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryColor,
                        ),
                      ],
                    ),
                  ),
                )
              : null,
          children: bankTiles.isNotEmpty
              ? bankTiles
              : [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.slate100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Iconsax.info_circle, size: 18, color: AppColors.textColorHint),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: AppText(
                            'No bank details linked to this employee profile yet.',
                            fontSize: 12,
                            color: AppColors.textColorSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
        ),

        if (salaries != null) ...[
          const SizedBox(height: 16),
          _buildCardWrapper(
            title: 'Salaries Summary',
            icon: Iconsax.receipt_2_1,
            iconColor: const Color(0xFF059669),
            children: [
              _buildInfoTile('Total Salary Records', '${salaries.totalRecords}', icon: Iconsax.document_text),
              _buildInfoTile('Total Net Paid', _formatCurrency(salaries.totalNetPaid), icon: Iconsax.money_tick, isHighlight: true),
            ],
          ),
        ],
      ],
    );
  }

  // ── REUSABLE CARD WRAPPER ──
  Widget _buildCardWrapper({
    required String title,
    required IconData icon,
    required Color iconColor,
    Widget? trailing,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppText(
                  title,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textColorPrimary,
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  // ── REUSABLE INFO TILE ──
  Widget _buildInfoTile(
    String label,
    String value, {
    required IconData icon,
    bool isHighlight = false,
    bool isLast = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.slate50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.slate100),
              ),
              child: Icon(icon, size: 15, color: AppColors.textColorSecondary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    label,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textColorHint,
                  ),
                  const SizedBox(height: 2),
                  AppText(
                    value,
                    fontSize: isHighlight ? 14 : 13,
                    fontWeight: isHighlight ? FontWeight.w800 : FontWeight.w700,
                    color: isHighlight ? AppColors.primaryColor : AppColors.textColorPrimary,
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.arrow_forward_ios_rounded, size: 10, color: AppColors.primaryColor),
              ),
          ],
        ),
      ),
    );
  }

  void _openEmployeePerformance(BuildContext context, EmployeeModel emp) {
    Get.to(() => TeamMemberPerformanceScreen(
      employeeId: emp.id,
      emp: EmployeePerformance(
        id: emp.id,
        name: emp.name,
        designation: emp.designation.isNotEmpty ? emp.designation : 'Executive',
        department: emp.department.isNotEmpty ? emp.department : 'Engineering',
        performanceScore: 0,
        ratingLabel: 'Performance',
        rank: 1,
        imageUrl: emp.profilePic != null && emp.profilePic!.isNotEmpty
            ? emp.profilePic!
            : 'https://i.pravatar.cc/150?u=${emp.name.replaceAll(' ', '')}',
      ),
    ));
  }

  void _openEmployeeAttendance(BuildContext context, EmployeeModel emp) {
    Get.to(() => AttendanceHistoryScreen(
      showBackButton: true,
      employeeName: emp.name,
      employeeId: emp.id,
      employeeCode: emp.employeeId,
      employeeDesignation: emp.designation,
      employeeJoiningDate: emp.joiningDate,
    ));
  }

  // ── CONFIRMATION DELETE DIALOG ──
  void _showDeleteConfirmationDialog(
    BuildContext context,
    EmployeeController controller,
    EmployeeModel emp,
  ) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFFECACA), width: 2),
                ),
                child: const Icon(
                  Iconsax.trash,
                  color: Color(0xFFDC2626),
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              const AppText(
                'Delete Employee?',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textColorPrimary,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(fontSize: 13, color: AppColors.textColorSecondary, height: 1.4),
                  children: [
                    const TextSpan(text: 'Are you sure you want to delete '),
                    TextSpan(
                      text: emp.name.isNotEmpty ? emp.name : 'this employee',
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textColorPrimary),
                    ),
                    if (emp.employeeId.isNotEmpty)
                      TextSpan(
                        text: ' (${emp.employeeId})',
                        style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryColor),
                      ),
                    const TextSpan(text: '? This action cannot be undone.'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        side: const BorderSide(color: AppColors.slate300),
                      ),
                      child: const AppText(
                        'Cancel',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textColorSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Obx(() {
                      final isDeleting = controller.isDeleting.value;
                      return ElevatedButton(
                        onPressed: isDeleting
                            ? null
                            : () async {
                                final success = await controller.deleteEmployee(emp.id);
                                if (success) {
                                  Get.back();
                                  Get.back();
                                } else {
                                  Get.back();
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDC2626),
                          elevation: 0,
                          padding:  EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: isDeleting
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const AppText(
                                'Delete',
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                      );
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  _SliverTabBarDelegate({
    required this.child,
    this.height = 56,
  });

  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: shrinkOffset > 0 ? AppColors.slate200 : Colors.transparent,
            width: 1,
          ),
        ),
        boxShadow: shrinkOffset > 0
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _SliverTabBarDelegate oldDelegate) {
    return oldDelegate.height != height || oldDelegate.child != child;
  }
}
