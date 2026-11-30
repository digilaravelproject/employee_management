import 'dart:async';
import 'package:dgm360/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/services/network/api_client.dart';
import '../../../core/services/network/network_info.dart';
import '../../../core/services/network/api_checker.dart';
import '../../../core/services/permission/permission_service.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/utils/logger.dart';
import '../../auth/controllers/auth_controller.dart';
import '../models/admin_attendance_model.dart';
import '../repositories/attendance_repository.dart';

class AttendanceController extends GetxController {
  final AttendanceRepository _repository;

  AttendanceController({AttendanceRepository? repository})
      : _repository = repository ??
            AttendanceRepository(
              apiClient: Get.isRegistered<ApiClient>()
                  ? Get.find<ApiClient>()
                  : Get.put(ApiClient()),
            );

  final RxInt selectedTab = 0.obs;
  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final Rxn<AdminAttendanceData> attendanceData = Rxn<AdminAttendanceData>();
  final Rxn<AdminAttendanceSummary> cachedSummary = Rxn<AdminAttendanceSummary>();
  final RxList<AdminAttendanceDateCard> cachedDateCards = <AdminAttendanceDateCard>[].obs;

  // Master list of all employees for the currently selected date
  final RxList<AdminAttendanceEmployeeItem> _allEmployeesMaster = <AdminAttendanceEmployeeItem>[].obs;

  // Reactively filtered employees to display in the UI
  final RxList<AdminAttendanceEmployeeItem> displayedEmployees = <AdminAttendanceEmployeeItem>[].obs;

  Timer? _debounceTimer;

  // Status mapping for tabs: 0: All (null), 1: Present, 2: Absent, 3: On Leave
  final List<String?> tabStatusKeys = [null, 'present', 'absent', 'on_leave'];

  int get allEmployeesCount =>
      attendanceData.value?.summary?.totalEmployees ??
      cachedSummary.value?.totalEmployees ??
      _allEmployeesMaster.length;

  int get presentEmployeesCount {
    final apiPresent = attendanceData.value?.summary?.present ?? cachedSummary.value?.present;
    if (apiPresent != null && apiPresent > 0) return apiPresent;
    return _allEmployeesMaster.where(_isEmployeePresent).length;
  }

  int get absentEmployeesCount {
    final apiAbsent = attendanceData.value?.summary?.absent ?? cachedSummary.value?.absent;
    if (apiAbsent != null && apiAbsent > 0) return apiAbsent;
    return _allEmployeesMaster.where(_isEmployeeAbsent).length;
  }

  int get leaveEmployeesCount {
    final apiLeave = attendanceData.value?.summary?.onLeave ?? cachedSummary.value?.onLeave;
    if (apiLeave != null && apiLeave > 0) return apiLeave;
    return _allEmployeesMaster.where(_isEmployeeOnLeave).length;
  }

  @override
  void onInit() {
    super.onInit();
    fetchAttendance();
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    searchController.dispose();
    super.onClose();
  }

  Future<void> fetchAttendance({bool isSearch = false, bool isTabChange = false}) async {
    if (!isSearch) {
      isLoading.value = true;
      errorMessage.value = '';
    }

    final hasNetwork = await NetworkInfo.checkConnectivity();
    if (!hasNetwork) {
      if (!isSearch) {
        isLoading.value = false;
        errorMessage.value = 'No internet connection. Please turn on Wi-Fi or Mobile Data.';
      }
      CustomSnackbar.showError(
        'Please check your internet connection and turn on Wi-Fi or Mobile Data.',
        title: 'No Internet Connection',
      );
      return;
    }

    final dateStr = DateFormat('yyyy-MM-dd').format(selectedDate.value);
    // Tab 0: all (null), Tab 1: 'present', Tab 2: 'absent', Tab 3: 'on_leave'
    final String? statusStr = selectedTab.value == 0
        ? null
        : tabStatusKeys[selectedTab.value.clamp(0, tabStatusKeys.length - 1)];

    try {
      Logger.d('AttendanceController => Fetching for date: $dateStr, status: $statusStr, search: ${searchQuery.value}');
      final response = await _repository.getAdminAttendance(
        date: dateStr,
        search: searchQuery.value.isNotEmpty ? searchQuery.value : null,
        status: statusStr,
        sort: 'name',
        direction: 'asc',
      );

      if (response.status && response.data != null) {
        final data = response.data!;
        attendanceData.value = data;

        if (data.summary != null) {
          cachedSummary.value = data.summary;
        }
        if (data.dateCards.isNotEmpty) {
          cachedDateCards.assignAll(data.dateCards);
        }

        final newEmployees = data.employees;

        if (statusStr == null || selectedTab.value == 0) {
          // All tab: master list of all employees for the date
          _allEmployeesMaster.assignAll(newEmployees);
          _updateDisplayedEmployees();
        } else {
          // Status tab: display API filtered employees directly
          _applyFilteredEmployees(newEmployees);
          // Also merge into master list so records are cached
          _mergeIntoMaster(newEmployees);
        }
      } else {
        if (!isSearch) {
          final isOffline = !(await NetworkInfo.checkConnectivity());
          if (isOffline) {
            errorMessage.value = 'No internet connection. Please turn on Wi-Fi or Mobile Data.';
            CustomSnackbar.showError(
              'Please check your internet connection and turn on Wi-Fi or Mobile Data.',
              title: 'No Internet Connection',
            );
          } else {
            final msg = response.message.trim();
            final isGenericError = msg.isEmpty || msg.toLowerCase().contains('something went wrong');
            errorMessage.value = isGenericError
                ? 'Unable to retrieve attendance data. Please check your connection and try again.'
                : msg;
          }
        }
      }
    } catch (e) {
      Logger.e('AttendanceController => Error: $e');
      if (!isSearch) {
        final isNet = ApiChecker.isNetworkError(e) || !(await NetworkInfo.checkConnectivity());
        if (isNet) {
          errorMessage.value = 'No internet connection. Please turn on Wi-Fi or Mobile Data.';
          CustomSnackbar.showError(
            'Please check your internet connection and turn on Wi-Fi or Mobile Data.',
            title: 'No Internet Connection',
          );
        } else {
          errorMessage.value = 'Unable to load attendance. Please check your connection and try again.';
        }
      }
    } finally {
      if (!isSearch) {
        isLoading.value = false;
      }
    }
  }

  void _applyFilteredEmployees(List<AdminAttendanceEmployeeItem> employees) {
    List<AdminAttendanceEmployeeItem> list = List.from(employees);

    final q = searchQuery.value.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((emp) {
        final name = (emp.employee?.name ?? '').toLowerCase();
        final empId = (emp.employee?.employeeId ?? '').toLowerCase();
        final designation = (emp.employee?.designation ?? '').toLowerCase();
        final department = (emp.employee?.department ?? '').toLowerCase();
        return name.contains(q) || empId.contains(q) || designation.contains(q) || department.contains(q);
      }).toList();
    }

    displayedEmployees.assignAll(list);
  }

  void _mergeIntoMaster(List<AdminAttendanceEmployeeItem> newEmployees) {
    for (final item in newEmployees) {
      final idx = _allEmployeesMaster.indexWhere((e) =>
          (e.attendanceId != null && item.attendanceId != null && e.attendanceId == item.attendanceId) ||
          (e.employee?.id != null && item.employee?.id != null && e.employee?.id == item.employee?.id) ||
          (e.employee?.employeeId != null &&
              item.employee?.employeeId != null &&
              e.employee!.employeeId!.isNotEmpty &&
              e.employee!.employeeId == item.employee!.employeeId));
      if (idx != -1) {
        _allEmployeesMaster[idx] = item;
      } else {
        _allEmployeesMaster.add(item);
      }
    }
  }

  void _updateDisplayedEmployees() {
    List<AdminAttendanceEmployeeItem> pool = [];
    if (_allEmployeesMaster.isNotEmpty) {
      pool = List.from(_allEmployeesMaster);
    } else if (attendanceData.value?.employees != null && attendanceData.value!.employees.isNotEmpty) {
      pool = List.from(attendanceData.value!.employees);
    }

    List<AdminAttendanceEmployeeItem> tabFiltered = [];
    switch (selectedTab.value) {
      case 1: // Present
        tabFiltered = pool.where((emp) => _isEmployeePresent(emp)).toList();
        break;
      case 2: // Absent
        tabFiltered = pool.where((emp) => _isEmployeeAbsent(emp)).toList();
        break;
      case 3: // On Leave
        tabFiltered = pool.where((emp) => _isEmployeeOnLeave(emp)).toList();
        break;
      case 0: // All
      default:
        tabFiltered = List.from(pool);
        break;
    }

    // Filter by search query
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isNotEmpty) {
      tabFiltered = tabFiltered.where((emp) {
        final name = (emp.employee?.name ?? '').toLowerCase();
        final empId = (emp.employee?.employeeId ?? '').toLowerCase();
        final designation = (emp.employee?.designation ?? '').toLowerCase();
        final department = (emp.employee?.department ?? '').toLowerCase();
        return name.contains(q) || empId.contains(q) || designation.contains(q) || department.contains(q);
      }).toList();
    }

    displayedEmployees.assignAll(tabFiltered);
  }

  bool _isEmployeePresent(AdminAttendanceEmployeeItem emp) {
    if (_isEmployeeOnLeave(emp)) return false;
    final s = emp.status.trim().toLowerCase();
    final cat = (emp.category ?? '').trim().toLowerCase();
    final hasCheckIn = emp.checkIn != null &&
        emp.checkIn!.trim().isNotEmpty &&
        emp.checkIn != '--:-- --' &&
        emp.checkIn != '--';

    if (s == 'present' || s.contains('present')) return true;
    if (s == 'late' || s.contains('late')) return true;
    if (s == 'half day' || s.contains('half')) return true;
    if (cat.contains('present') || cat.contains('late')) return true;
    if (emp.isLate) return true;
    if (hasCheckIn) return true;
    return false;
  }

  bool _isEmployeeAbsent(AdminAttendanceEmployeeItem emp) {
    if (_isEmployeeOnLeave(emp)) return false;
    if (_isEmployeePresent(emp)) return false;
    final s = emp.status.trim().toLowerCase();
    if (s == 'absent' || s.contains('absent')) return true;
    return true;
  }

  bool _isEmployeeOnLeave(AdminAttendanceEmployeeItem emp) {
    final s = emp.status.trim().toLowerCase();
    final cat = (emp.category ?? '').trim().toLowerCase();
    return s == 'leave' ||
        s.contains('leave') ||
        cat.contains('leave') ||
        s == 'on leave' ||
        s.contains('on leave') ||
        s == 'on_leave' ||
        s.contains('on_leave');
  }

  void changeTab(int index) {
    if (selectedTab.value == index) return;
    selectedTab.value = index;

    // 1. Immediately update displayed list locally if master records exist (instant UI feedback)
    if (_allEmployeesMaster.isNotEmpty) {
      _updateDisplayedEmployees();
    } else {
      displayedEmployees.clear();
    }

    // 2. Fetch fresh data from API with the new tab's status
    fetchAttendance(isTabChange: true);
  }

  void changeDate(DateTime date) {
    final now = DateTime.now();
    if (DateTime(date.year, date.month, date.day).isAfter(DateTime(now.year, now.month, now.day))) {
      return;
    }
    selectedDate.value = date;
    _allEmployeesMaster.clear();
    displayedEmployees.clear();
    fetchAttendance();
  }

  DateTime? get loggedInUserJoiningDate {
    if (Get.isRegistered<AuthController>()) {
      final user = Get.find<AuthController>().currentUser.value;
      final raw = user?.dateOfJoining;
      if (raw != null && raw.trim().isNotEmpty) {
        final str = raw.trim();
        final iso = DateTime.tryParse(str);
        if (iso != null) return DateTime(iso.year, iso.month, iso.day);
        final formats = ['yyyy-MM-dd', 'dd-MM-yyyy', 'dd/MM/yyyy', 'MM/dd/yyyy', 'd MMM yyyy', 'dd MMM yyyy'];
        for (final f in formats) {
          try {
            final parsed = DateFormat(f).parse(str);
            return DateTime(parsed.year, parsed.month, parsed.day);
          } catch (_) {}
        }
      }
    }
    return null;
  }

  void previousDay() {
    final prev = selectedDate.value.subtract(const Duration(days: 1));
    final jDate = loggedInUserJoiningDate;
    final isNonAdmin = Get.isRegistered<PermissionService>() && !Get.find<PermissionService>().isAdmin.value;
    if (isNonAdmin && jDate != null) {
      final prevStart = DateTime(prev.year, prev.month, prev.day);
      final joinStart = DateTime(jDate.year, jDate.month, jDate.day);
      if (prevStart.isBefore(joinStart)) {
        return; // Restrict employee from navigating prior to date of joining
      }
    }

    selectedDate.value = prev;
    _allEmployeesMaster.clear();
    displayedEmployees.clear();
    fetchAttendance();
  }

  void nextDay() {
    final now = DateTime.now();
    final next = selectedDate.value.add(const Duration(days: 1));
    if (DateTime(next.year, next.month, next.day).isAfter(DateTime(now.year, now.month, now.day))) {
      return;
    }
    selectedDate.value = next;
    _allEmployeesMaster.clear();
    displayedEmployees.clear();
    fetchAttendance();
  }

  void selectToday() {
    selectedDate.value = DateTime.now();
    _allEmployeesMaster.clear();
    displayedEmployees.clear();
    fetchAttendance();
  }

  Future<void> selectDateFromPicker(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final jDate = loggedInUserJoiningDate;
    final isNonAdmin = Get.isRegistered<PermissionService>() && !Get.find<PermissionService>().isAdmin.value;
    var firstDate = (isNonAdmin && jDate != null) ? DateTime(jDate.year, jDate.month, jDate.day) : DateTime(2020);
    if (firstDate.isAfter(today)) {
      firstDate = today;
    }

    var initial = selectedDate.value.isAfter(today) ? today : selectedDate.value;
    if (initial.isBefore(firstDate)) {
      initial = firstDate;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: today,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.primaryColor,
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      changeDate(picked);
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    _updateDisplayedEmployees();
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      fetchAttendance(isSearch: true);
    });
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    _updateDisplayedEmployees();
    fetchAttendance(isSearch: true);
  }
}
