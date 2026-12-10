import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/custom_snackbar.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input_field.dart';
import '../../../../core/services/network/api_client.dart';
import '../../../departments/controllers/departments_controller.dart';
import '../../../departments/repositories/department_repository.dart';
import '../../designation/controllers/designation_controller.dart';
import '../../designation/repositories/designation_repository.dart';
import '../../../shift_management/controllers/shift_controller.dart';
import '../../../role_permissions/controllers/role_permissions_controller.dart';
import '../controllers/employee_controller.dart';
import '../models/create_employee_request_model.dart';
import '../models/employee_model.dart';
import '../models/location_models.dart';
import '../widgets/location_picker_bottom_sheet.dart';

class AddEmployeeScreen extends StatefulWidget {
  final EmployeeModel? employee; // If provided, we are in Edit mode
  const AddEmployeeScreen({super.key, this.employee});

  @override
  State<AddEmployeeScreen> createState() => _AddEmployeeScreenState();
}

class _AddEmployeeScreenState extends State<AddEmployeeScreen> {
  final controller = Get.isRegistered<EmployeeController>()
      ? Get.find<EmployeeController>()
      : Get.put(EmployeeController());

  late final DepartmentsController _departmentsController;
  late final DesignationController _designationController;
  late final ShiftController _shiftController;
  late final RolePermissionsController _rolePermissionsController;

  File? _avatarFile;

  final PageController _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 5;

  // ----------------------------------------------------
  // Step 1: Personal Details & Identity
  // ----------------------------------------------------
  late TextEditingController nameController;
  late TextEditingController empIdController;
  String selectedGender = 'Male';
  DateTime selectedDob = DateTime(1996, 5, 15);
  String selectedMaritalStatus = 'Single';
  String selectedBloodGroup = 'O+';

  // ----------------------------------------------------
  // Step 2: Contact & Full Address
  // ----------------------------------------------------
  late TextEditingController mobileController;
  late TextEditingController altMobileController;
  late TextEditingController emailController;
  late TextEditingController emergencyContactController;
  late TextEditingController addressController;
  late TextEditingController cityController;
  late TextEditingController stateController;
  late TextEditingController pincodeController;
  late TextEditingController countryController;
  int? _selectedCountryId;
  int? _selectedStateId;
  int? _selectedCityId;

  // ----------------------------------------------------
  // Step 3: Employment, Roles & Lifecycle Status
  // ----------------------------------------------------
  String selectedWorkMode = 'Office';
  String selectedEmployeeType = 'Full-time';
  String selectedDepartment = '';
  String selectedDesignation = '';
  String selectedRole = '';
  int selectedRoleId = 0;
  String selectedTeam = '';
  String selectedShift = '';
  String selectedReportingManager = '';
  String selectedReportingManagerId = '';
  DateTime selectedJoiningDate = DateTime.now();
  String selectedEmploymentStatus = 'Active';
  String selectedProbationPeriod = '3 Months';
  String selectedNoticePeriod = '30 Days';
  String selectedLabel = 'Junior';
  late TextEditingController labelController;
  final List<String> _labelOptions = ['Junior', 'Mid-Level', 'Senior', 'Lead', 'Manager', 'Intern'];

  // ----------------------------------------------------
  // Step 4: Compensation & Sales Target
  // ----------------------------------------------------
  String selectedSalaryType = 'Monthly';
  late TextEditingController salaryController;
  bool hasSalesTarget = false;
  String selectedTargetType = 'Revenue';
  late TextEditingController targetAmountController;
  String selectedTargetPeriod = 'Monthly';
  late TextEditingController incentivePercentController;

  // ----------------------------------------------------
  // Step 5: Bank Details & Skills
  // ----------------------------------------------------
  late TextEditingController accountHolderNameController;
  late TextEditingController bankNameController;
  late TextEditingController accountNumberController;
  late TextEditingController ifscCodeController;
  late TextEditingController branchNameController;
  final TextEditingController skillInputController = TextEditingController();
  final List<String> _skillsList = [];

  // Dropdown & Option Masters
  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _maritalStatuses = ['Single', 'Married', 'Divorced', 'Widowed'];
  final List<String> _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  // FocusNodes for automatic navigation & focus on errors
  final FocusNode nameFocusNode = FocusNode();
  final FocusNode empIdFocusNode = FocusNode();
  final FocusNode mobileFocusNode = FocusNode();
  final FocusNode altMobileFocusNode = FocusNode();
  final FocusNode emailFocusNode = FocusNode();
  final FocusNode emergencyContactFocusNode = FocusNode();
  final FocusNode addressFocusNode = FocusNode();
  final FocusNode cityFocusNode = FocusNode();
  final FocusNode pincodeFocusNode = FocusNode();
  final FocusNode stateFocusNode = FocusNode();
  final FocusNode countryFocusNode = FocusNode();
  final FocusNode salaryFocusNode = FocusNode();
  final FocusNode targetAmountFocusNode = FocusNode();
  final FocusNode incentivePercentFocusNode = FocusNode();
  final FocusNode accountHolderNameFocusNode = FocusNode();
  final FocusNode bankNameFocusNode = FocusNode();
  final FocusNode accountNumberFocusNode = FocusNode();
  final FocusNode ifscCodeFocusNode = FocusNode();
  final FocusNode branchNameFocusNode = FocusNode();
  final FocusNode skillInputFocusNode = FocusNode();
  final FocusNode labelFocusNode = FocusNode();

  // Field GlobalKeys for auto-scrolling to exact error field
  final GlobalKey _nameKey = GlobalKey();
  final GlobalKey _empIdKey = GlobalKey();
  final GlobalKey _genderKey = GlobalKey();
  final GlobalKey _maritalStatusKey = GlobalKey();
  final GlobalKey _bloodGroupKey = GlobalKey();

  final GlobalKey _mobileKey = GlobalKey();
  final GlobalKey _altMobileKey = GlobalKey();
  final GlobalKey _emailKey = GlobalKey();
  final GlobalKey _emergencyContactKey = GlobalKey();
  final GlobalKey _addressKey = GlobalKey();
  final GlobalKey _cityKey = GlobalKey();
  final GlobalKey _pincodeKey = GlobalKey();
  final GlobalKey _stateKey = GlobalKey();
  final GlobalKey _countryKey = GlobalKey();

  final GlobalKey _workModeKey = GlobalKey();
  final GlobalKey _employeeTypeKey = GlobalKey();
  final GlobalKey _departmentKey = GlobalKey();
  final GlobalKey _designationKey = GlobalKey();
  final GlobalKey _labelKey = GlobalKey();
  final GlobalKey _roleKey = GlobalKey();
  final GlobalKey _shiftKey = GlobalKey();
  final GlobalKey _employmentStatusKey = GlobalKey();
  final GlobalKey _probationPeriodKey = GlobalKey();
  final GlobalKey _noticePeriodKey = GlobalKey();

  final GlobalKey _salaryTypeKey = GlobalKey();
  final GlobalKey _salaryKey = GlobalKey();
  final GlobalKey _targetAmountKey = GlobalKey();
  final GlobalKey _targetPeriodKey = GlobalKey();
  final GlobalKey _incentivePercentKey = GlobalKey();

  final GlobalKey _accountHolderNameKey = GlobalKey();
  final GlobalKey _bankNameKey = GlobalKey();
  final GlobalKey _accountNumberKey = GlobalKey();
  final GlobalKey _ifscCodeKey = GlobalKey();
  final GlobalKey _branchNameKey = GlobalKey();
  final GlobalKey _skillsKey = GlobalKey();

  DateTime? _parseDate(String? dateStr) {
    if (dateStr == null || dateStr.trim().isEmpty) return null;
    final trimmed = dateStr.trim();
    final iso = DateTime.tryParse(trimmed);
    if (iso != null) return iso;

    final formats = [
      'yyyy-MM-dd',
      'dd-MM-yyyy',
      'dd/MM/yyyy',
      'MM/dd/yyyy',
      'dd MMM yyyy',
      'dd MMMM yyyy',
      'd MMM yyyy',
      'd MMMM yyyy',
    ];
    for (final fmt in formats) {
      try {
        return DateFormat(fmt).parse(trimmed);
      } catch (_) {}
    }
    return null;
  }

  void _populateFromEmployee(EmployeeModel e, {bool overrideNonEmpty = true}) {
    // Step 1: Personal Details
    if (overrideNonEmpty || nameController.text.isEmpty) {
      if (e.name.isNotEmpty) nameController.text = e.name;
    }
    if (overrideNonEmpty || empIdController.text.isEmpty) {
      if (e.employeeId.isNotEmpty) empIdController.text = e.employeeId;
    }
    if (e.gender.isNotEmpty) {
      selectedGender = _genders.firstWhereOrNull(
            (g) => g.toLowerCase() == e.gender.toLowerCase().trim(),
          ) ?? e.gender;
    }
    if (e.dob.isNotEmpty) {
      final parsed = _parseDate(e.dob);
      if (parsed != null) selectedDob = parsed;
    }
    if (e.maritalStatus.isNotEmpty) {
      selectedMaritalStatus = _maritalStatuses.firstWhereOrNull(
            (m) => m.toLowerCase() == e.maritalStatus.toLowerCase().trim(),
          ) ?? e.maritalStatus;
    }
    if (e.bloodGroup.isNotEmpty) {
      selectedBloodGroup = _bloodGroups.firstWhereOrNull(
            (b) => b.toUpperCase() == e.bloodGroup.toUpperCase().trim(),
          ) ?? e.bloodGroup;
    }

    // Step 2: Contact & Address
    if (overrideNonEmpty || mobileController.text.isEmpty) {
      if (e.mobile.isNotEmpty) mobileController.text = e.mobile;
    }
    if (overrideNonEmpty || altMobileController.text.isEmpty) {
      if (e.alternateMobile.isNotEmpty) altMobileController.text = e.alternateMobile;
    }
    if (overrideNonEmpty || emailController.text.isEmpty) {
      if (e.email.isNotEmpty) emailController.text = e.email;
    }
    if (overrideNonEmpty || emergencyContactController.text.isEmpty) {
      if (e.emergencyContact.isNotEmpty) emergencyContactController.text = e.emergencyContact;
    }
    if (overrideNonEmpty || addressController.text.isEmpty) {
      if (e.address.isNotEmpty) addressController.text = e.address;
    }
    if (overrideNonEmpty || cityController.text.isEmpty) {
      if (e.city.isNotEmpty) cityController.text = e.city;
    }
    if (overrideNonEmpty || stateController.text.isEmpty) {
      if (e.state.isNotEmpty) stateController.text = e.state;
    }
    if (overrideNonEmpty || pincodeController.text.isEmpty) {
      if (e.pincode.isNotEmpty) pincodeController.text = e.pincode;
    }
    if (overrideNonEmpty || countryController.text.isEmpty) {
      if (e.country.isNotEmpty) countryController.text = e.country;
    }

    // Step 3: Employment, Roles & Placement
    if (e.workMode.isNotEmpty) {
      selectedWorkMode = ['Office', 'Remote', 'Hybrid'].firstWhereOrNull(
            (w) => w.toLowerCase() == e.workMode.toLowerCase().trim(),
          ) ?? e.workMode;
    }
    if (e.employeeType.isNotEmpty) {
      selectedEmployeeType = controller.employeeTypesList.firstWhereOrNull(
            (t) => t.toLowerCase() == e.employeeType.toLowerCase().trim(),
          ) ?? e.employeeType;
    }
    if (e.department.isNotEmpty) {
      selectedDepartment = e.department;
    }
    if (e.designation.isNotEmpty) {
      selectedDesignation = e.designation;
    }
    if (e.roles.isNotEmpty) {
      selectedRole = e.roles.first.name;
      selectedRoleId = int.tryParse(e.roles.first.id.toString()) ?? 0;
    } else if (e.role.isNotEmpty) {
      selectedRole = e.role;
    }
    if (e.team.isNotEmpty) {
      selectedTeam = e.team;
    }
    if (e.shift.isNotEmpty) {
      selectedShift = e.shift;
    } else if (e.assignedShift != null && e.assignedShift!.name.isNotEmpty) {
      selectedShift = e.assignedShift!.name;
    }
    if (e.reportingManagerId != null && e.reportingManagerId!.isNotEmpty) {
      selectedReportingManagerId = e.reportingManagerId!;
    }
    if (e.reportingManager.isNotEmpty) {
      selectedReportingManager = e.reportingManager;
    }
    if (e.joiningDate.isNotEmpty) {
      final parsed = _parseDate(e.joiningDate);
      if (parsed != null) selectedJoiningDate = parsed;
    }
    if (e.employmentStatus.isNotEmpty) {
      selectedEmploymentStatus = controller.employmentStatusesList.firstWhereOrNull(
            (s) => s.toLowerCase() == e.employmentStatus.toLowerCase().trim(),
          ) ?? e.employmentStatus;
    }
    if (e.probationPeriod.isNotEmpty) {
      selectedProbationPeriod = controller.probationPeriodsList.firstWhereOrNull(
            (p) => p.toLowerCase() == e.probationPeriod.toLowerCase().trim(),
          ) ?? e.probationPeriod;
    }
    if (e.noticePeriod.isNotEmpty) {
      selectedNoticePeriod = controller.noticePeriodsList.firstWhereOrNull(
            (n) => n.toLowerCase() == e.noticePeriod.toLowerCase().trim(),
          ) ?? e.noticePeriod;
    }
    if (e.label.isNotEmpty) {
      selectedLabel = e.label;
      labelController.text = e.label;
    }

    // Step 4: Compensation & Target
    if (e.salaryType.isNotEmpty) {
      selectedSalaryType = controller.salaryTypesList.firstWhereOrNull(
            (s) => s.toLowerCase() == e.salaryType.toLowerCase().trim(),
          ) ?? e.salaryType;
    }
    if (e.salary > 0) {
      salaryController.text = e.salary % 1 == 0 ? e.salary.toInt().toString() : e.salary.toString();
    } else if (overrideNonEmpty && salaryController.text.isEmpty) {
      salaryController.text = '0';
    }
    hasSalesTarget = e.hasSalesTarget ||
        (e.targetAmount.isNotEmpty && e.targetAmount != '0' && e.targetAmount != '0.00') ||
        selectedDepartment.toLowerCase().contains('sales') ||
        selectedRole.toLowerCase().contains('sales') ||
        selectedDesignation.toLowerCase().contains('sales') ||
        e.role.toLowerCase().contains('sales');
    if (e.targetType.isNotEmpty) {
      selectedTargetType = controller.targetTypesList.firstWhereOrNull(
            (t) => t.toLowerCase() == e.targetType.toLowerCase().trim(),
          ) ?? e.targetType;
    }
    if (e.targetAmount.isNotEmpty && e.targetAmount != '0') {
      targetAmountController.text = e.targetAmount.replaceAll('.00', '');
    }
    if (e.targetPeriod.isNotEmpty) {
      selectedTargetPeriod = controller.targetPeriodsList.firstWhereOrNull(
            (p) => p.toLowerCase() == e.targetPeriod.toLowerCase().trim(),
          ) ?? e.targetPeriod;
    }
    if (e.incentivePercent.isNotEmpty && e.incentivePercent != '0') {
      incentivePercentController.text = e.incentivePercent.replaceAll('.00', '');
    }

    // Step 5: Bank Details & Skills
    if (overrideNonEmpty || accountHolderNameController.text.isEmpty) {
      accountHolderNameController.text = e.accountHolderName.isNotEmpty ? e.accountHolderName : e.name;
    }
    if (overrideNonEmpty || bankNameController.text.isEmpty) {
      if (e.bankName.isNotEmpty) bankNameController.text = e.bankName;
    }
    if (overrideNonEmpty || accountNumberController.text.isEmpty) {
      if (e.accountNumber.isNotEmpty) accountNumberController.text = e.accountNumber;
    }
    if (overrideNonEmpty || ifscCodeController.text.isEmpty) {
      if (e.ifscCode.isNotEmpty) ifscCodeController.text = e.ifscCode;
    }
    if (overrideNonEmpty || branchNameController.text.isEmpty) {
      if (e.branchName.isNotEmpty) branchNameController.text = e.branchName;
    }

    if (e.skills.isNotEmpty) {
      _skillsList.clear();
      _skillsList.addAll(e.skills);
    } else if (e.designationDetails != null && e.designationDetails!.skills.isNotEmpty) {
      _skillsList.clear();
      _skillsList.addAll(e.designationDetails!.skills);
    }
  }

  void _syncDropdownSelections() {
    // 1. Match Role
    if (selectedRole.isNotEmpty && _rolePermissionsController.roles.isNotEmpty) {
      final matchedRole = _rolePermissionsController.roles.firstWhereOrNull(
        (r) => r.name.toLowerCase().trim() == selectedRole.toLowerCase().trim() ||
               r.id.toString() == selectedRoleId.toString(),
      );
      if (matchedRole != null) {
        selectedRole = matchedRole.name;
        selectedRoleId = int.tryParse(matchedRole.id) ?? selectedRoleId;
      }
      if (selectedRole.toLowerCase().contains('sales')) {
        hasSalesTarget = true;
      }
    }

    // 2. Match Department
    final allDepts = _departmentsController.apiDepartments.isNotEmpty
        ? _departmentsController.apiDepartments.map((d) => d.name).toList()
        : _departmentsController.departments.map((d) => d.name).toList();
    if (selectedDepartment.isNotEmpty && allDepts.isNotEmpty) {
      final matchedDept = allDepts.firstWhereOrNull(
        (d) => d.toLowerCase().trim() == selectedDepartment.toLowerCase().trim(),
      );
      if (matchedDept != null) {
        selectedDepartment = matchedDept;
      }
    }

    // 3. Match Designation
    if (selectedDesignation.isNotEmpty && _designationController.designations.isNotEmpty) {
      final matchedDesig = _designationController.designations.firstWhereOrNull(
        (d) => d.name.toLowerCase().trim() == selectedDesignation.toLowerCase().trim(),
      );
      if (matchedDesig != null) {
        selectedDesignation = matchedDesig.name;
      }
    }

    // 4. Match Shift
    if (selectedShift.isNotEmpty && _shiftController.shifts.isNotEmpty) {
      final matchedShift = _shiftController.shifts.firstWhereOrNull(
        (s) => s.name.toLowerCase().trim() == selectedShift.toLowerCase().trim(),
      );
      if (matchedShift != null) {
        selectedShift = matchedShift.name;
      }
    }

    // 5. Match Reporting Manager
    if (controller.managers.isNotEmpty &&
        (selectedReportingManagerId.isNotEmpty || selectedReportingManager.isNotEmpty)) {
      final resolved = controller.resolveManagerLabel(
        managerId: selectedReportingManagerId,
        managerName: selectedReportingManager,
      );
      if (resolved != null && resolved.isNotEmpty) {
        selectedReportingManager = resolved;
        final matchedMgr = controller.findManagerByLabel(resolved);
        if (matchedMgr != null) {
          selectedReportingManagerId = matchedMgr.id;
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    final e = widget.employee;

    final apiClient = Get.isRegistered<ApiClient>() ? Get.find<ApiClient>() : ApiClient();

    _departmentsController = Get.isRegistered<DepartmentsController>()
        ? Get.find<DepartmentsController>()
        : Get.put(DepartmentsController(repository: DepartmentRepository(apiClient: apiClient)));

    _designationController = Get.isRegistered<DesignationController>()
        ? Get.find<DesignationController>()
        : Get.put(DesignationController(repository: DesignationRepository(apiClient: apiClient)));

    _shiftController = Get.isRegistered<ShiftController>()
        ? Get.find<ShiftController>()
        : Get.put(ShiftController());

    _rolePermissionsController = Get.isRegistered<RolePermissionsController>()
        ? Get.find<RolePermissionsController>()
        : Get.put(RolePermissionsController());

    // Step 1 Controllers
    nameController = TextEditingController();
    empIdController = TextEditingController(
      text: 'EMP-${DateFormat('yyyy').format(DateTime.now())}-${(controller.employees.length + 1).toString().padLeft(3, '0')}',
    );

    // Step 2 Controllers
    mobileController = TextEditingController();
    altMobileController = TextEditingController();
    emailController = TextEditingController();
    emergencyContactController = TextEditingController();
    addressController = TextEditingController();
    cityController = TextEditingController();
    stateController = TextEditingController();
    pincodeController = TextEditingController();
    countryController = TextEditingController(text: 'India');

    // Step 3 Controllers
    labelController = TextEditingController(text: 'Junior');

    // Step 4 Controllers
    salaryController = TextEditingController(text: '60000');
    targetAmountController = TextEditingController(text: '0');
    incentivePercentController = TextEditingController(text: '0');

    // Step 5 Controllers
    accountHolderNameController = TextEditingController();
    bankNameController = TextEditingController();
    accountNumberController = TextEditingController();
    ifscCodeController = TextEditingController();
    branchNameController = TextEditingController();

    if (e != null) {
      _populateFromEmployee(e);

      // If controller already has detailed model for this employee, populate deeper fields
      if (controller.employeeDetail.value != null &&
          controller.employeeDetail.value!.id == e.id) {
        _populateFromEmployee(controller.employeeDetail.value!, overrideNonEmpty: false);
      }

      // Also fetch fresh employee detail from API in background to ensure all fields are 100% up to date
      if (e.id.isNotEmpty) {
        controller.fetchEmployeeDetail(e.id, showLoader: false).then((_) {
          if (mounted && controller.employeeDetail.value != null) {
            setState(() {
              _populateFromEmployee(controller.employeeDetail.value!, overrideNonEmpty: false);
              _syncDropdownSelections();
            });
          }
        });
      }
    } else {
      _skillsList.addAll(['Flutter', 'Dart', 'Teamwork']);
    }

    if (_departmentsController.departments.isEmpty && _departmentsController.apiDepartments.isEmpty) {
      _departmentsController.fetchDepartments().then((_) {
        if (mounted) setState(() => _syncDropdownSelections());
      });
    }
    if (_designationController.designations.isEmpty) {
      _designationController.fetchDesignations().then((_) {
        if (mounted) setState(() => _syncDropdownSelections());
      });
    }
    if (_shiftController.shifts.isEmpty) {
      _shiftController.fetchShifts().then((_) {
        if (mounted) setState(() => _syncDropdownSelections());
      });
    }
    if (_rolePermissionsController.roles.isEmpty) {
      _rolePermissionsController.fetchRolesFromApi(showLoader: false).then((_) {
        if (mounted) setState(() => _syncDropdownSelections());
      });
    } else {
      _syncDropdownSelections();
    }
    if (controller.managers.isEmpty) {
      controller.fetchManagers().then((_) {
        if (mounted) setState(() => _syncDropdownSelections());
      });
    } else {
      _syncDropdownSelections();
    }
    _initLocationData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    nameController.dispose();
    empIdController.dispose();
    mobileController.dispose();
    altMobileController.dispose();
    emailController.dispose();
    emergencyContactController.dispose();
    addressController.dispose();
    cityController.dispose();
    stateController.dispose();
    pincodeController.dispose();
    countryController.dispose();
    salaryController.dispose();
    targetAmountController.dispose();
    incentivePercentController.dispose();
    accountHolderNameController.dispose();
    bankNameController.dispose();
    accountNumberController.dispose();
    ifscCodeController.dispose();
    branchNameController.dispose();
    skillInputController.dispose();
    labelController.dispose();
    nameFocusNode.dispose();
    empIdFocusNode.dispose();
    mobileFocusNode.dispose();
    altMobileFocusNode.dispose();
    emailFocusNode.dispose();
    emergencyContactFocusNode.dispose();
    addressFocusNode.dispose();
    cityFocusNode.dispose();
    pincodeFocusNode.dispose();
    stateFocusNode.dispose();
    countryFocusNode.dispose();
    salaryFocusNode.dispose();
    targetAmountFocusNode.dispose();
    incentivePercentFocusNode.dispose();
    accountHolderNameFocusNode.dispose();
    bankNameFocusNode.dispose();
    accountNumberFocusNode.dispose();
    ifscCodeFocusNode.dispose();
    branchNameFocusNode.dispose();
    skillInputFocusNode.dispose();
    labelFocusNode.dispose();
    super.dispose();
  }

  Future<void> _initLocationData() async {
    // 1. Fetch countries from API
    await controller.fetchCountries();
    if (!mounted) return;

    // Check if India or selected country exists
    final currentCountryName = countryController.text.trim();
    if (controller.countries.isNotEmpty) {
      CountryModel? matchedCountry;
      if (currentCountryName.isNotEmpty) {
        matchedCountry = controller.countries.firstWhereOrNull(
          (c) => c.name.toLowerCase() == currentCountryName.toLowerCase() ||
                 c.code.toLowerCase() == currentCountryName.toLowerCase(),
        );
      }
      matchedCountry ??= controller.countries.firstWhereOrNull(
        (c) => c.name.toLowerCase() == 'india' || c.code.toLowerCase() == 'in',
      );
      matchedCountry ??= controller.countries.firstOrNull;

      if (matchedCountry != null) {
        _selectedCountryId = matchedCountry.id;
        countryController.text = matchedCountry.name;

        // Fetch states for this country
        await controller.fetchStates(_selectedCountryId!);
        if (!mounted) return;

        // Match state if already has text
        final currentStateName = stateController.text.trim();
        if (currentStateName.isNotEmpty && controller.states.isNotEmpty) {
          final matchedState = controller.states.firstWhereOrNull(
            (s) => s.name.toLowerCase() == currentStateName.toLowerCase() ||
                   (s.localName != null && s.localName!.toLowerCase() == currentStateName.toLowerCase()),
          );
          if (matchedState != null) {
            _selectedStateId = matchedState.id;
            stateController.text = matchedState.name;

            // Fetch cities for this state
            await controller.fetchCities(_selectedStateId!);
            if (!mounted) return;

            final currentCityName = cityController.text.trim();
            if (currentCityName.isNotEmpty && controller.cities.isNotEmpty) {
              final matchedCity = controller.cities.firstWhereOrNull(
                (ci) => ci.name.toLowerCase() == currentCityName.toLowerCase(),
              );
              if (matchedCity != null) {
                _selectedCityId = matchedCity.id;
                cityController.text = matchedCity.name;
              }
            }
          }
        }
      }
    }
    if (mounted) setState(() {});
  }

  void _openCountryPicker() {
    final items = controller.countries
        .map((c) => LocationPickerItem(
              id: c.id,
              name: c.name,
              subtitle: c.code.isNotEmpty ? 'Code: ${c.code}' : null,
            ))
        .toList();

    LocationPickerBottomSheet.show(
      context,
      title: 'Select Country',
      hintText: 'Search Country...',
      headerIcon: Iconsax.global,
      items: items,
      selectedId: _selectedCountryId,
      selectedName: countryController.text,
      isLoading: controller.isLoadingCountries.value,
      onSelect: (item) {
        setState(() {
          _selectedCountryId = item.id;
          countryController.text = item.name;

          // Reset child selections
          _selectedStateId = null;
          stateController.clear();
          _selectedCityId = null;
          cityController.clear();
        });
        controller.fetchStates(item.id);
      },
    );
  }

  void _openStatePicker() {
    if (_selectedCountryId == null && controller.countries.isNotEmpty) {
      CustomSnackbar.showWarning('Please select a country first');
      return;
    }
    final items = controller.states
        .map((s) => LocationPickerItem(
              id: s.id,
              name: s.name,
              subtitle: (s.lgdCode != null && s.lgdCode!.isNotEmpty) ? 'LGD: ${s.lgdCode}' : null,
            ))
        .toList();

    LocationPickerBottomSheet.show(
      context,
      title: 'Select State / Province',
      hintText: 'Search State...',
      headerIcon: Iconsax.map_1,
      items: items,
      selectedId: _selectedStateId,
      selectedName: stateController.text,
      isLoading: controller.isLoadingStates.value,
      onSelect: (item) {
        setState(() {
          _selectedStateId = item.id;
          stateController.text = item.name;

          // Reset child selection
          _selectedCityId = null;
          cityController.clear();
        });
        controller.fetchCities(item.id);
      },
    );
  }

  void _openCityPicker() {
    if (_selectedStateId == null && controller.states.isNotEmpty) {
      CustomSnackbar.showWarning('Please select a state first');
      return;
    }
    final items = controller.cities
        .map((ci) => LocationPickerItem(
              id: ci.id,
              name: ci.name,
              subtitle: (ci.lgdCode != null && ci.lgdCode!.isNotEmpty) ? 'LGD: ${ci.lgdCode}' : null,
            ))
        .toList();

    LocationPickerBottomSheet.show(
      context,
      title: 'Select City',
      hintText: 'Search City...',
      headerIcon: Iconsax.building_4,
      items: items,
      selectedId: _selectedCityId,
      selectedName: cityController.text,
      isLoading: controller.isLoadingCities.value,
      onSelect: (item) {
        setState(() {
          _selectedCityId = item.id;
          cityController.text = item.name;
        });
      },
    );
  }

  Widget _buildLocationSelector({
    required GlobalKey key,
    required String title,
    required String hint,
    required String value,
    required IconData prefixIcon,
    required VoidCallback onTap,
    required bool isLoading,
    bool isRequired = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldTitle(title, isRequired: isRequired),
        const SizedBox(height: 6),
        InkWell(
          key: key,
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderColor, width: 1.2),
            ),
            child: Row(
              children: [
                Icon(prefixIcon, color: AppColors.textColorSecondary, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: AppText(
                    value.isNotEmpty ? value : hint,
                    fontSize: 14,
                    color: value.isNotEmpty
                        ? AppColors.textColorPrimary
                        : AppColors.textColorSecondary.withValues(alpha: 0.6),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isLoading)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  const Icon(Iconsax.arrow_down_1, color: AppColors.textColorSecondary, size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _scrollToAndFocusField({
    required int step,
    GlobalKey? fieldKey,
    FocusNode? focusNode,
    VoidCallback? extraAction,
  }) {
    final bool stepChanged = _currentStep != step;
    if (stepChanged) {
      _goToStep(step, validateBefore: false);
    }
    Future.delayed(Duration(milliseconds: stepChanged ? 350 : 60), () {
      if (!mounted) return;
      if (fieldKey?.currentContext != null) {
        Scrollable.ensureVisible(
          fieldKey!.currentContext!,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
          alignment: 0.15,
        );
      }
      focusNode?.requestFocus();
      extraAction?.call();
    });
  }

  bool _validateStep(int step, {bool autoNavigate = false}) {
    if (step == 0) {
      if (nameController.text.trim().isEmpty) {
        CustomSnackbar.showError('Please enter employee full name');
        _scrollToAndFocusField(step: 0, fieldKey: _nameKey, focusNode: nameFocusNode);
        return false;
      }
      if (empIdController.text.trim().isEmpty) {
        CustomSnackbar.showError('Please enter employee ID');
        _scrollToAndFocusField(step: 0, fieldKey: _empIdKey, focusNode: empIdFocusNode);
        return false;
      }
      if (selectedGender.trim().isEmpty) {
        CustomSnackbar.showError('Please select gender');
        _scrollToAndFocusField(step: 0, fieldKey: _genderKey);
        return false;
      }
      if (selectedMaritalStatus.trim().isEmpty) {
        CustomSnackbar.showError('Please select marital status');
        _scrollToAndFocusField(step: 0, fieldKey: _maritalStatusKey);
        return false;
      }
      if (selectedBloodGroup.trim().isEmpty) {
        CustomSnackbar.showError('Please select blood group');
        _scrollToAndFocusField(step: 0, fieldKey: _bloodGroupKey);
        return false;
      }
      // Auto-fill account holder name with employee name if empty
      if (accountHolderNameController.text.trim().isEmpty) {
        accountHolderNameController.text = nameController.text.trim();
      }
      return true;
    } else if (step == 1) {
      final mobile = mobileController.text.trim();
      if (mobile.isEmpty) {
        CustomSnackbar.showError('Please enter primary mobile number');
        _scrollToAndFocusField(step: 1, fieldKey: _mobileKey, focusNode: mobileFocusNode);
        return false;
      }
      if (!AppValidators.isValidMobile(mobile)) {
        CustomSnackbar.showError('Please enter a valid 10-digit primary mobile number');
        _scrollToAndFocusField(step: 1, fieldKey: _mobileKey, focusNode: mobileFocusNode);
        return false;
      }

      final altMobile = altMobileController.text.trim();
      if (altMobile.isEmpty) {
        CustomSnackbar.showError('Please enter alternate mobile number');
        _scrollToAndFocusField(step: 1, fieldKey: _altMobileKey, focusNode: altMobileFocusNode);
        return false;
      }
      if (!AppValidators.isValidMobile(altMobile)) {
        CustomSnackbar.showError('Please enter a valid 10-digit alternate mobile number');
        _scrollToAndFocusField(step: 1, fieldKey: _altMobileKey, focusNode: altMobileFocusNode);
        return false;
      }

      final email = emailController.text.trim();
      if (email.isEmpty) {
        CustomSnackbar.showError('Please enter email address');
        _scrollToAndFocusField(step: 1, fieldKey: _emailKey, focusNode: emailFocusNode);
        return false;
      }
      if (!AppValidators.isValidEmail(email)) {
        CustomSnackbar.showError('Please enter a valid email address');
        _scrollToAndFocusField(step: 1, fieldKey: _emailKey, focusNode: emailFocusNode);
        return false;
      }

      final emergencyContact = emergencyContactController.text.trim();
      if (emergencyContact.isEmpty) {
        CustomSnackbar.showError('Please enter emergency contact phone number');
        _scrollToAndFocusField(step: 1, fieldKey: _emergencyContactKey, focusNode: emergencyContactFocusNode);
        return false;
      }
      if (!AppValidators.isValidMobile(emergencyContact)) {
        CustomSnackbar.showError('Please enter a valid 10-digit emergency contact phone number');
        _scrollToAndFocusField(step: 1, fieldKey: _emergencyContactKey, focusNode: emergencyContactFocusNode);
        return false;
      }

      if (addressController.text.trim().isEmpty) {
        CustomSnackbar.showError('Please enter street address');
        _scrollToAndFocusField(step: 1, fieldKey: _addressKey, focusNode: addressFocusNode);
        return false;
      }
      if (countryController.text.trim().isEmpty || _selectedCountryId == null) {
        CustomSnackbar.showError('Please select country');
        _scrollToAndFocusField(step: 1, fieldKey: _countryKey);
        return false;
      }
      if (stateController.text.trim().isEmpty || _selectedStateId == null) {
        CustomSnackbar.showError('Please select state / province');
        _scrollToAndFocusField(step: 1, fieldKey: _stateKey);
        return false;
      }
      if (cityController.text.trim().isEmpty || _selectedCityId == null) {
        CustomSnackbar.showError('Please select city');
        _scrollToAndFocusField(step: 1, fieldKey: _cityKey);
        return false;
      }
      final pincode = pincodeController.text.trim();
      if (pincode.isEmpty) {
        CustomSnackbar.showError('Please enter pincode');
        _scrollToAndFocusField(step: 1, fieldKey: _pincodeKey, focusNode: pincodeFocusNode);
        return false;
      }
      if (!AppValidators.isValidPincode(pincode)) {
        CustomSnackbar.showError('Please enter a valid 6-digit pincode');
        _scrollToAndFocusField(step: 1, fieldKey: _pincodeKey, focusNode: pincodeFocusNode);
        return false;
      }
      return true;
    } else if (step == 2) {
      if (selectedWorkMode.trim().isEmpty) {
        CustomSnackbar.showError('Please select work mode');
        _scrollToAndFocusField(step: 2, fieldKey: _workModeKey);
        return false;
      }
      if (selectedEmployeeType.trim().isEmpty) {
        CustomSnackbar.showError('Please select employee type');
        _scrollToAndFocusField(step: 2, fieldKey: _employeeTypeKey);
        return false;
      }
      if (selectedDepartment.trim().isEmpty) {
        CustomSnackbar.showError('Please select department');
        _scrollToAndFocusField(step: 2, fieldKey: _departmentKey);
        return false;
      }
      if (selectedDesignation.trim().isEmpty) {
        CustomSnackbar.showError('Please select designation');
        _scrollToAndFocusField(step: 2, fieldKey: _designationKey);
        return false;
      }
      if (labelController.text.trim().isEmpty && selectedLabel.trim().isEmpty) {
        CustomSnackbar.showError('Please enter or select employee level / label (e.g. Junior, Senior)');
        _scrollToAndFocusField(step: 2, fieldKey: _labelKey, focusNode: labelFocusNode);
        return false;
      }
      if (selectedRole.trim().isEmpty) {
        CustomSnackbar.showError('Please select role');
        _scrollToAndFocusField(step: 2, fieldKey: _roleKey);
        return false;
      }
      if (selectedShift.trim().isEmpty) {
        CustomSnackbar.showError('Please select assigned shift');
        _scrollToAndFocusField(step: 2, fieldKey: _shiftKey);
        return false;
      }
      if (selectedEmploymentStatus.trim().isEmpty) {
        CustomSnackbar.showError('Please select employment status');
        _scrollToAndFocusField(step: 2, fieldKey: _employmentStatusKey);
        return false;
      }
      if (selectedProbationPeriod.trim().isEmpty) {
        CustomSnackbar.showError('Please select probation period');
        _scrollToAndFocusField(step: 2, fieldKey: _probationPeriodKey);
        return false;
      }
      if (selectedNoticePeriod.trim().isEmpty) {
        CustomSnackbar.showError('Please select notice period');
        _scrollToAndFocusField(step: 2, fieldKey: _noticePeriodKey);
        return false;
      }
      return true;
    } else if (step == 3) {
      if (selectedSalaryType.trim().isEmpty) {
        CustomSnackbar.showError('Please select salary type');
        _scrollToAndFocusField(step: 3, fieldKey: _salaryTypeKey);
        return false;
      }
      final salStr = salaryController.text.trim();
      if (salStr.isEmpty) {
        CustomSnackbar.showError('Please enter salary');
        _scrollToAndFocusField(step: 3, fieldKey: _salaryKey, focusNode: salaryFocusNode);
        return false;
      }
      final salVal = double.tryParse(salStr);
      if (salVal == null || salVal <= 0) {
        CustomSnackbar.showError('Please enter a valid base salary amount');
        _scrollToAndFocusField(step: 3, fieldKey: _salaryKey, focusNode: salaryFocusNode);
        return false;
      }
      if (hasSalesTarget) {
        final targetStr = targetAmountController.text.trim();
        if (targetStr.isEmpty) {
          CustomSnackbar.showError('Please enter sales target amount');
          _scrollToAndFocusField(step: 3, fieldKey: _targetAmountKey, focusNode: targetAmountFocusNode);
          return false;
        }
        final targetVal = double.tryParse(targetStr);
        if (targetVal == null || targetVal < 0) {
          CustomSnackbar.showError('Please enter a valid sales target amount');
          _scrollToAndFocusField(step: 3, fieldKey: _targetAmountKey, focusNode: targetAmountFocusNode);
          return false;
        }
        if (selectedTargetPeriod.trim().isEmpty) {
          CustomSnackbar.showError('Please select target period');
          _scrollToAndFocusField(step: 3, fieldKey: _targetPeriodKey);
          return false;
        }
        final incStr = incentivePercentController.text.trim();
        if (incStr.isEmpty) {
          CustomSnackbar.showError('Please enter incentive commission percentage');
          _scrollToAndFocusField(step: 3, fieldKey: _incentivePercentKey, focusNode: incentivePercentFocusNode);
          return false;
        }
        final incVal = double.tryParse(incStr);
        if (incVal == null || incVal < 0) {
          CustomSnackbar.showError('Please enter a valid incentive commission percentage');
          _scrollToAndFocusField(step: 3, fieldKey: _incentivePercentKey, focusNode: incentivePercentFocusNode);
          return false;
        }
      }
      return true;
    } else if (step == 4) {
      if (accountHolderNameController.text.trim().isEmpty) {
        CustomSnackbar.showError('Please enter account holder name');
        _scrollToAndFocusField(step: 4, fieldKey: _accountHolderNameKey, focusNode: accountHolderNameFocusNode);
        return false;
      }
      if (bankNameController.text.trim().isEmpty) {
        CustomSnackbar.showError('Please enter bank name');
        _scrollToAndFocusField(step: 4, fieldKey: _bankNameKey, focusNode: bankNameFocusNode);
        return false;
      }
      final accNum = accountNumberController.text.trim();
      if (accNum.isEmpty) {
        CustomSnackbar.showError('Please enter account number');
        _scrollToAndFocusField(step: 4, fieldKey: _accountNumberKey, focusNode: accountNumberFocusNode);
        return false;
      }
      if (accNum.length < 6 || !RegExp(r'^[0-9]+$').hasMatch(accNum)) {
        CustomSnackbar.showError('Please enter a valid bank account number');
        _scrollToAndFocusField(step: 4, fieldKey: _accountNumberKey, focusNode: accountNumberFocusNode);
        return false;
      }
      final ifsc = ifscCodeController.text.trim().toUpperCase();
      if (ifsc.isEmpty) {
        CustomSnackbar.showError('Please enter IFSC code');
        _scrollToAndFocusField(step: 4, fieldKey: _ifscCodeKey, focusNode: ifscCodeFocusNode);
        return false;
      }
      if (!AppValidators.isValidIfsc(ifsc)) {
        CustomSnackbar.showError('Please enter a valid 11-character IFSC code (e.g. HDFC0001234)');
        _scrollToAndFocusField(step: 4, fieldKey: _ifscCodeKey, focusNode: ifscCodeFocusNode);
        return false;
      }
      if (branchNameController.text.trim().isEmpty) {
        CustomSnackbar.showError('Please enter branch name');
        _scrollToAndFocusField(step: 4, fieldKey: _branchNameKey, focusNode: branchNameFocusNode);
        return false;
      }
      if (_skillsList.isEmpty) {
        CustomSnackbar.showError('Please add at least one professional skill');
        _scrollToAndFocusField(step: 4, fieldKey: _skillsKey, focusNode: skillInputFocusNode);
        return false;
      }
      return true;
    }
    return true;
  }

  void _goToStep(int step, {bool validateBefore = true, FocusNode? focusNodeToRequest, VoidCallback? onStepReached}) {
    if (step < 0 || step >= _totalSteps) return;
    if (validateBefore && step > _currentStep) {
      for (int i = _currentStep; i < step; i++) {
        if (!_validateStep(i)) return;
      }
    }
    setState(() {
      _currentStep = step;
    });
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    if (focusNodeToRequest != null || onStepReached != null) {
      Future.delayed(const Duration(milliseconds: 350), () {
        if (!mounted) return;
        focusNodeToRequest?.requestFocus();
        onStepReached?.call();
      });
    }
  }

  void _handleErrorAndNavigateToField(String errorMessage, Map<String, dynamic>? errors) {
    int targetStep = 0;
    GlobalKey? targetFieldKey;
    FocusNode? targetFocusNode;
    VoidCallback? onStepReached;

    final lowerMsg = errorMessage.toLowerCase();
    final errorKeys = errors != null
        ? errors.keys.map((k) => k.toLowerCase().trim()).toList()
        : <String>[];

    bool matches(List<String> patterns) {
      for (final p in patterns) {
        if (errorKeys.any((k) => k == p || k.contains(p))) return true;
        if (lowerMsg.contains(p)) return true;
      }
      return false;
    }

    if (matches(['employee_id', 'employee id', 'employee-id', 'empid', 'emp_id', 'emp id'])) {
      targetStep = 0;
      targetFieldKey = _empIdKey;
      targetFocusNode = empIdFocusNode;
      onStepReached = () {
        empIdFocusNode.requestFocus();
        if (empIdController.text.isNotEmpty) {
          empIdController.selection = TextSelection(
            baseOffset: 0,
            extentOffset: empIdController.text.length,
          );
        }
      };
    } else if (matches(['name', 'first_name', 'last_name', 'full name'])) {
      targetStep = 0;
      targetFieldKey = _nameKey;
      targetFocusNode = nameFocusNode;
    } else if (matches(['gender'])) {
      targetStep = 0;
      targetFieldKey = _genderKey;
    } else if (matches(['marital'])) {
      targetStep = 0;
      targetFieldKey = _maritalStatusKey;
    } else if (matches(['blood'])) {
      targetStep = 0;
      targetFieldKey = _bloodGroupKey;
    } else if (matches(['alternate_mobile', 'alternate_phone', 'alternate mobile', 'alt_mobile'])) {
      targetStep = 1;
      targetFieldKey = _altMobileKey;
      targetFocusNode = altMobileFocusNode;
    } else if (matches(['mobile', 'phone'])) {
      targetStep = 1;
      targetFieldKey = _mobileKey;
      targetFocusNode = mobileFocusNode;
    } else if (matches(['email'])) {
      targetStep = 1;
      targetFieldKey = _emailKey;
      targetFocusNode = emailFocusNode;
    } else if (matches(['emergency'])) {
      targetStep = 1;
      targetFieldKey = _emergencyContactKey;
      targetFocusNode = emergencyContactFocusNode;
    } else if (matches(['postal', 'pincode', 'zip'])) {
      targetStep = 1;
      targetFieldKey = _pincodeKey;
      targetFocusNode = pincodeFocusNode;
    } else if (matches(['city', 'city_id'])) {
      targetStep = 1;
      targetFieldKey = _cityKey;
      targetFocusNode = null;
    } else if (matches(['state', 'state_id'])) {
      targetStep = 1;
      targetFieldKey = _stateKey;
      targetFocusNode = null;
    } else if (matches(['country', 'country_id'])) {
      targetStep = 1;
      targetFieldKey = _countryKey;
      targetFocusNode = null;
    } else if (matches(['address', 'street'])) {
      targetStep = 1;
      targetFieldKey = _addressKey;
      targetFocusNode = addressFocusNode;
    } else if (matches(['work_mode', 'work mode'])) {
      targetStep = 2;
      targetFieldKey = _workModeKey;
    } else if (matches(['employee_type', 'employee type'])) {
      targetStep = 2;
      targetFieldKey = _employeeTypeKey;
    } else if (matches(['department'])) {
      targetStep = 2;
      targetFieldKey = _departmentKey;
    } else if (matches(['designation', 'designation_id'])) {
      targetStep = 2;
      targetFieldKey = _designationKey;
    } else if (matches(['label', 'level'])) {
      targetStep = 2;
      targetFieldKey = _labelKey;
      targetFocusNode = labelFocusNode;
    } else if (matches(['role'])) {
      targetStep = 2;
      targetFieldKey = _roleKey;
    } else if (matches(['shift'])) {
      targetStep = 2;
      targetFieldKey = _shiftKey;
    } else if (matches(['employment_status', 'status'])) {
      targetStep = 2;
      targetFieldKey = _employmentStatusKey;
    } else if (matches(['probation'])) {
      targetStep = 2;
      targetFieldKey = _probationPeriodKey;
    } else if (matches(['notice'])) {
      targetStep = 2;
      targetFieldKey = _noticePeriodKey;
    } else if (matches(['salary_type', 'salary type'])) {
      targetStep = 3;
      targetFieldKey = _salaryTypeKey;
    } else if (matches(['target', 'sales_target'])) {
      targetStep = 3;
      targetFieldKey = _targetAmountKey;
      targetFocusNode = targetAmountFocusNode;
    } else if (matches(['incentive', 'commission'])) {
      targetStep = 3;
      targetFieldKey = _incentivePercentKey;
      targetFocusNode = incentivePercentFocusNode;
    } else if (matches(['salary', 'base_salary', 'ctc'])) {
      targetStep = 3;
      targetFieldKey = _salaryKey;
      targetFocusNode = salaryFocusNode;
    } else if (matches(['account_holder', 'account holder'])) {
      targetStep = 4;
      targetFieldKey = _accountHolderNameKey;
      targetFocusNode = accountHolderNameFocusNode;
    } else if (matches(['account_number', 'account number', 'account_no'])) {
      targetStep = 4;
      targetFieldKey = _accountNumberKey;
      targetFocusNode = accountNumberFocusNode;
    } else if (matches(['bank', 'bank_name', 'bank name'])) {
      targetStep = 4;
      targetFieldKey = _bankNameKey;
      targetFocusNode = bankNameFocusNode;
    } else if (matches(['ifsc'])) {
      targetStep = 4;
      targetFieldKey = _ifscCodeKey;
      targetFocusNode = ifscCodeFocusNode;
    } else if (matches(['branch'])) {
      targetStep = 4;
      targetFieldKey = _branchNameKey;
      targetFocusNode = branchNameFocusNode;
    } else if (matches(['skill'])) {
      targetStep = 4;
      targetFieldKey = _skillsKey;
      targetFocusNode = skillInputFocusNode;
    }

    _scrollToAndFocusField(
      step: targetStep,
      fieldKey: targetFieldKey,
      focusNode: targetFocusNode,
      extraAction: onStepReached,
    );
  }

  void _handleNext() {
    if (!_validateStep(_currentStep)) {
      return;
    }

    // Move next or Submit
    if (_currentStep < _totalSteps - 1) {
      _goToStep(_currentStep + 1);
    } else {
      _saveEmployee();
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source, imageQuality: 80);
      if (picked != null) {
        setState(() {
          _avatarFile = File(picked.path);
        });
      }
    } catch (e) {
      CustomSnackbar.showError('Could not select image: $e');
    }
  }

  void _showPhotoPicker() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Wrap(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: AppText('Select Profile Photo', fontSize: 16, fontWeight: FontWeight.bold),
            ),
            ListTile(
              leading: const Icon(Iconsax.camera, color: AppColors.primaryColor),
              title: const AppText('Take Photo from Camera', fontSize: 14),
              onTap: () {
                Get.back();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.gallery, color: AppColors.primaryColor),
              title: const AppText('Choose from Gallery', fontSize: 14),
              onTap: () {
                Get.back();
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getSelectedDesignationId() {
    if (Get.isRegistered<DesignationController>()) {
      final desigCtrl = Get.find<DesignationController>();
      final match = desigCtrl.designations.firstWhereOrNull(
        (d) => d.name.toLowerCase().trim() == selectedDesignation.toLowerCase().trim(),
      );
      if (match != null && match.id.isNotEmpty) {
        return match.id;
      }
      if (desigCtrl.designations.isNotEmpty) {
        return desigCtrl.designations.first.id;
      }
    }
    return '2';
  }

  String _getSelectedShiftId() {
    if (Get.isRegistered<ShiftController>()) {
      final shiftCtrl = Get.find<ShiftController>();
      final match = shiftCtrl.shifts.firstWhereOrNull(
        (s) => s.name.toLowerCase().contains(selectedShift.toLowerCase()) ||
               selectedShift.toLowerCase().contains(s.name.toLowerCase()),
      );
      if (match != null && match.id.isNotEmpty) {
        return match.id;
      }
      if (shiftCtrl.shifts.isNotEmpty) {
        return shiftCtrl.shifts.first.id;
      }
    }
    return '2';
  }

  int _getSelectedRoleId() {
    if (_rolePermissionsController.roles.isNotEmpty) {
      final match = _rolePermissionsController.roles.firstWhereOrNull(
        (r) => r.name.toLowerCase().trim() == selectedRole.toLowerCase().trim(),
      );
      if (match != null) {
        return int.tryParse(match.id) ?? selectedRoleId;
      }
      final role9 = _rolePermissionsController.roles.firstWhereOrNull((r) => r.id == '9');
      if (role9 != null) {
        return 9;
      }
      return int.tryParse(_rolePermissionsController.roles.first.id) ?? selectedRoleId;
    }
    return selectedRoleId;
  }

  Future<void> _saveEmployee() async {
    for (int step = 0; step < _totalSteps; step++) {
      if (!_validateStep(step, autoNavigate: true)) {
        return;
      }
    }
    final name = nameController.text.trim();
    final empId = empIdController.text.trim();
    final mobile = mobileController.text.trim();
    final email = emailController.text.trim();
    final address = addressController.text.trim();
    final city = cityController.text.trim();
    final state = stateController.text.trim();
    final pincode = pincodeController.text.trim();
    final country = countryController.text.trim();

    final salaryVal = salaryController.text.trim().isNotEmpty
        ? salaryController.text.trim()
        : '60000';
    final labelVal = labelController.text.trim().isNotEmpty
        ? labelController.text.trim()
        : (selectedLabel.isNotEmpty ? selectedLabel : 'Junior');
    final resolvedReportingManagerId = selectedReportingManagerId.isNotEmpty
        ? selectedReportingManagerId
        : (selectedReportingManager.isNotEmpty
            ? controller.findManagerByLabel(selectedReportingManager)?.id
            : null);

    if (widget.employee == null) {
      final request = CreateEmployeeRequestModel(
        name: name,
        employeeId: empId,
        gender: selectedGender,
        dateOfBirth: DateFormat('yyyy-MM-dd').format(selectedDob),
        maritalStatus: selectedMaritalStatus,
        bloodGroup: selectedBloodGroup,
        mobileNumber: mobile,
        alternateMobileNumber: altMobileController.text.trim(),
        email: email.isNotEmpty ? email : '${empId.toLowerCase()}@company.com',
        emergencyContact: emergencyContactController.text.trim(),
        streetAddress: address,
        city: city,
        postalCode: pincode,
        state: state,
        country: country.isNotEmpty ? country : 'India',
        countryId: _selectedCountryId,
        stateId: _selectedStateId,
        cityId: _selectedCityId,
        label: labelVal,
        workMode: selectedWorkMode,
        employeeType: selectedEmployeeType,
        department: selectedDepartment,
        designationId: _getSelectedDesignationId(),
        assignedShiftId: _getSelectedShiftId(),
        reportingManagerId: resolvedReportingManagerId,
        dateOfJoining: DateFormat('yyyy-MM-dd').format(selectedJoiningDate),
        employmentStatus: selectedEmploymentStatus,
        probationPeriod: selectedProbationPeriod,
        noticePeriod: selectedNoticePeriod,
        salaryType: selectedSalaryType,
        monthlyBaseSalary: salaryVal,
        salesTargetEnabled: hasSalesTarget ? '1' : null,
        salesTargetMetricType: hasSalesTarget ? selectedTargetType : null,
        salesTarget: hasSalesTarget ? targetAmountController.text.trim() : null,
        salesTargetPeriod: hasSalesTarget ? selectedTargetPeriod : null,
        incentiveCommissionPercent: hasSalesTarget ? incentivePercentController.text.trim() : null,
        accountHolderName: accountHolderNameController.text.trim(),
        bankName: bankNameController.text.trim(),
        accountNumber: accountNumberController.text.trim(),
        ifscCode: ifscCodeController.text.trim().toUpperCase(),
        branchName: branchNameController.text.trim(),
        skills: _skillsList.map((s) => s.trim()).where((s) => s.isNotEmpty).toSet().toList(),
        roleIds: [_getSelectedRoleId()],
        avatarPath: _avatarFile?.path,
      );

      final response = await controller.createEmployeeApi(request);
      if (response.status) {
        CustomSnackbar.showSuccess(
          response.message.isNotEmpty
              ? response.message
              : 'Employee $name registered successfully!',
        );
        Get.back(result: true);
      } else {
        final errorMsg = response.message.isNotEmpty
            ? response.message
            : 'Failed to create employee. Please try again.';
        CustomSnackbar.showError(errorMsg);
        _handleErrorAndNavigateToField(errorMsg, response.errors);
      }
    } else {
      final double sal = double.tryParse(salaryVal) ?? 0.0;
      final numericSalary = double.tryParse(salaryVal) ?? (int.tryParse(salaryVal) ?? salaryVal);
      final numericSalesTarget = hasSalesTarget
          ? (double.tryParse(targetAmountController.text.trim()) ??
              int.tryParse(targetAmountController.text.trim()) ??
              targetAmountController.text.trim())
          : null;
      final numericIncentive = hasSalesTarget
          ? (double.tryParse(incentivePercentController.text.trim()) ??
              incentivePercentController.text.trim())
          : null;

      final Map<String, dynamic> patchData = {
        'name': name,
        'employee_id': empId,
        'gender': selectedGender,
        'date_of_birth': DateFormat('yyyy-MM-dd').format(selectedDob),
        'marital_status': selectedMaritalStatus,
        'blood_group': selectedBloodGroup,
        'mobile_number': mobile,
        'alternate_mobile_number': altMobileController.text.trim(),
        'email': email.isNotEmpty ? email : '${empId.toLowerCase()}@company.com',
        'emergency_contact': emergencyContactController.text.trim(),
        'address': address,
        'street_address': address,
        'city': city,
        'postal_code': pincode,
        'state': state,
        'country': country.isNotEmpty ? country : 'India',
        'label': labelVal,
        if (_selectedCountryId != null) 'country_id': _selectedCountryId,
        if (_selectedStateId != null) 'state_id': _selectedStateId,
        if (_selectedCityId != null) 'city_id': _selectedCityId,
        'work_mode': selectedWorkMode,
        'employee_type': selectedEmployeeType,
        'department': selectedDepartment,
        'designation_id': _getSelectedDesignationId(),
        'assigned_shift_id': _getSelectedShiftId(),
        if (resolvedReportingManagerId != null && resolvedReportingManagerId.isNotEmpty)
          'reporting_manager_id': resolvedReportingManagerId,
        'date_of_joining': DateFormat('yyyy-MM-dd').format(selectedJoiningDate),
        'employment_status': selectedEmploymentStatus,
        'probation_period': selectedProbationPeriod,
        'notice_period': selectedNoticePeriod,
        'salary_type': selectedSalaryType,
        'monthly_salary': numericSalary,
        'monthly_base_salary': numericSalary,
        'skills': _skillsList.map((s) => s.trim()).where((s) => s.isNotEmpty).toSet().toList(),
        'role_ids': [_getSelectedRoleId()],
        if (hasSalesTarget) ...{
          'sales_target_enabled': 1,
          'sales_target_metric_type': selectedTargetType,
          'sales_target': numericSalesTarget,
          'sales_target_period': selectedTargetPeriod,
          'incentive_commission_percent': numericIncentive,
        },
        'account_holder_name': accountHolderNameController.text.trim(),
        'bank_name': bankNameController.text.trim(),
        'account_number': accountNumberController.text.trim(),
        'ifsc_code': ifscCodeController.text.trim().toUpperCase(),
        'branch_name': branchNameController.text.trim(),
      };

      final employeeToSave = EmployeeModel(
        id: widget.employee!.id,
        employeeId: empId,
        name: name,
        mobile: mobile,
        alternateMobile: altMobileController.text.trim(),
        email: email.isNotEmpty ? email : '${empId.toLowerCase()}@company.com',
        gender: selectedGender,
        dob: DateFormat('yyyy-MM-dd').format(selectedDob),
        designation: selectedDesignation,
        department: selectedDepartment,
        team: '',
        shift: selectedShift,
        workMode: selectedWorkMode,
        employeeType: selectedEmployeeType,
        reportingManagerId: resolvedReportingManagerId,
        reportingManager: selectedReportingManager,
        employmentStatus: selectedEmploymentStatus,
        probationPeriod: selectedProbationPeriod,
        noticePeriod: selectedNoticePeriod,
        joiningDate: DateFormat('yyyy-MM-dd').format(selectedJoiningDate),
        salaryType: selectedSalaryType,
        salary: sal,
        hasSalesTarget: hasSalesTarget,
        targetType: hasSalesTarget ? selectedTargetType : '',
        targetAmount: hasSalesTarget ? targetAmountController.text.trim() : '0',
        targetPeriod: hasSalesTarget ? selectedTargetPeriod : '',
        incentivePercent: hasSalesTarget ? incentivePercentController.text.trim() : '0',
        address: address,
        city: city,
        state: state,
        pincode: pincode,
        country: country.isNotEmpty ? country : 'India',
        emergencyContact: emergencyContactController.text.trim(),
        accountHolderName: accountHolderNameController.text.trim(),
        bankName: bankNameController.text.trim(),
        accountNumber: accountNumberController.text.trim(),
        ifscCode: ifscCodeController.text.trim().toUpperCase(),
        branchName: branchNameController.text.trim(),
        skills: List.from(_skillsList),
        isActive: selectedEmploymentStatus.toLowerCase() == 'active' || selectedEmploymentStatus.toLowerCase() == 'probation',
      );

      final response = await controller.updateEmployeeApi(
        widget.employee!.id,
        patchData,
        employeeToSave,
      );

      if (response.isSuccess) {
        CustomSnackbar.showSuccess(
          response.message.isNotEmpty
              ? response.message
              : 'Employee ${employeeToSave.name} updated successfully!',
        );
        Get.back(result: true);
      } else {
        final errorMsg = response.message.isNotEmpty
            ? response.message
            : 'Failed to update employee. Please try again.';
        CustomSnackbar.showError(errorMsg);
        Map<String, dynamic>? errMap;
        if (response.errors != null && response.errors!.isNotEmpty) {
          errMap = {};
          for (var e in response.errors!) {
            if (e.code != null) errMap[e.code!] = e.message;
          }
        }
        _handleErrorAndNavigateToField(errorMsg, errMap);
      }
    }
  }

  void _addSkill() {
    final text = skillInputController.text.trim();
    if (text.isNotEmpty) {
      if (!_skillsList.any((s) => s.toLowerCase() == text.toLowerCase())) {
        setState(() {
          _skillsList.add(text);
        });
        if (!controller.availableSkills.contains(text)) {
          controller.availableSkills.add(text);
        }
      }
      skillInputController.clear();
    }
  }

  void _removeSkill(String skill) {
    setState(() {
      _skillsList.remove(skill);
    });
  }

  // ----------------------------------------------------
  // Main Build
  // ----------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textColorPrimary, size: 20),
          onPressed: () {
            if (_currentStep > 0) {
              _goToStep(_currentStep - 1);
            } else {
              Get.back();
            }
          },
        ),
        title: AppText(
          widget.employee == null ? 'Add New Employee' : 'Edit Employee Details',
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
        centerTitle: false,
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const AppText('Cancel', fontSize: 13, color: AppColors.textColorSecondary, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Numbered Stepper Timeline (1 to 5)
          _buildStepperBar(),

          // Step Pages
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildStep1Personal(),
                _buildStep2Address(),
                _buildStep3Employment(),
                _buildStep4SalaryAndTarget(),
                _buildStep5BankAndSkills(),
              ],
            ),
          ),

          // Persistent Bottom Navigation Bar
          _buildBottomBar(),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // Numbered Stepper Timeline (1, 2, 3, 4, 5)
  // ----------------------------------------------------
  Widget _buildStepperBar() {
    final stepTitles = ['Personal', 'Address', 'Work & Status', 'Salary & Target', 'Bank & Skills'];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.slate200.withValues(alpha: 0.8))),
      ),
      child: Column(
        children: [
          Row(
            children: List.generate(_totalSteps * 2 - 1, (index) {
              if (index.isOdd) {
                final stepIndex = index ~/ 2;
                final isPassed = stepIndex < _currentStep;
                return Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 2.5,
                    color: isPassed ? AppColors.primaryColor : AppColors.slate200,
                  ),
                );
              }

              final stepIndex = index ~/ 2;
              final isPassed = stepIndex < _currentStep;
              final isCurrent = stepIndex == _currentStep;

              return GestureDetector(
                onTap: () => _goToStep(stepIndex),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isPassed
                        ? AppColors.primaryColor
                        : isCurrent
                            ? AppColors.primaryColor
                            : Colors.white,
                    border: Border.all(
                      color: (isPassed || isCurrent) ? AppColors.primaryColor : AppColors.slate300,
                      width: isCurrent ? 2 : 1.5,
                    ),
                    boxShadow: isCurrent
                        ? [
                            BoxShadow(
                              color: AppColors.primaryColor.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: isPassed
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : AppText(
                            '${stepIndex + 1}',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isCurrent ? Colors.white : AppColors.textColorHint,
                          ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(_totalSteps, (index) {
              final isCurrent = index == _currentStep;
              final isPassed = index < _currentStep;
              return Expanded(
                child: Text(
                  stepTitles[index],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
                    color: isCurrent
                        ? AppColors.primaryColor
                        : isPassed
                            ? const Color(0xFF334155)
                            : AppColors.textColorHint,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // Step Header Widget (rendered above cards)
  // ----------------------------------------------------
  Widget _buildStepHeader({
    required String title,
    required String subtitle,
    required IconData icon,
    required String stepBadge,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primaryColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: AppText(
                        stepBadge,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AppText(
                        title,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                AppText(
                  subtitle,
                  fontSize: 11,
                  color: AppColors.textColorSecondary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // STEP 1: Personal Details & Identity
  // ----------------------------------------------------
  Widget _buildStep1Personal() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(
            title: 'Personal Information',
            subtitle: 'Profile photo, full name, employee identity & personal info',
            icon: Iconsax.user_tag,
            stepBadge: 'STEP 1 OF 5',
          ),

          // Profile Photo Uploader
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 46,
                        backgroundColor: AppColors.primaryLight,
                        backgroundImage: _avatarFile != null
                            ? FileImage(_avatarFile!)
                            : (widget.employee?.profilePic != null && widget.employee!.profilePic!.isNotEmpty
                                ? NetworkImage(widget.employee!.profilePic!) as ImageProvider
                                : null),
                        child: (_avatarFile == null &&
                                (widget.employee?.profilePic == null || widget.employee!.profilePic!.isEmpty))
                            ? AppText(
                                nameController.text.trim().isNotEmpty ? nameController.text.trim()[0].toUpperCase() : 'EMP',
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryColor,
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _showPhotoPicker,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const AppText('Profile Photo', fontSize: 13, fontWeight: FontWeight.w700),
                  const SizedBox(height: 2),
                  const AppText('Tap camera icon to update picture', fontSize: 11, color: AppColors.textColorSecondary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Basic Identity Card
          _buildCard(
            title: 'Basic Identity',
            icon: Iconsax.personalcard,
            children: [
              _buildFieldTitle('Full Name', isRequired: true),
              const SizedBox(height: 6),
              AppInputField(
                key: _nameKey,
                controller: nameController,
                focusNode: nameFocusNode,
                hint: 'e.g. Rahul Sharma',
                prefixIcon: const Icon(Iconsax.user, color: AppColors.textColorSecondary, size: 18),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),

              _buildFieldTitle('Employee ID', isRequired: true),
              const SizedBox(height: 6),
              AppInputField(
                key: _empIdKey,
                controller: empIdController,
                focusNode: empIdFocusNode,
                hint: 'EMP-2026-001',
                prefixIcon: const Icon(Iconsax.card, color: AppColors.textColorSecondary, size: 18),
              ),
              const SizedBox(height: 16),

              // Gender Selector
              _buildFieldTitle('Gender', isRequired: true),
              const SizedBox(height: 8),
              Row(
                key: _genderKey,
                children: _genders.map((gender) {
                  final isSelected = selectedGender == gender;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => selectedGender = gender),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primaryColor : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? AppColors.primaryColor : const Color(0xFFCBD5E1),
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: AppText(
                            gender,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : const Color(0xFF334155),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Date of Birth
              _buildFieldTitle('Date of Birth', isRequired: true),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDob,
                    firstDate: DateTime(1950),
                    lastDate: DateTime.now().subtract(const Duration(days: 365 * 16)),
                  );
                  if (picked != null) {
                    setState(() => selectedDob = picked);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Iconsax.calendar, color: AppColors.textColorSecondary, size: 18),
                          const SizedBox(width: 10),
                          AppText(
                            DateFormat('dd MMM yyyy').format(selectedDob),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ],
                      ),
                      const Icon(Icons.arrow_drop_down, color: AppColors.textColorSecondary),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Marital Status & Blood Group in 2 Columns
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldTitle('Marital Status'),
                        const SizedBox(height: 6),
                        _buildDropdown(
                          key: _maritalStatusKey,
                          value: selectedMaritalStatus,
                          items: _maritalStatuses,
                          onChanged: (val) {
                            if (val != null) setState(() => selectedMaritalStatus = val);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldTitle('Blood Group'),
                        const SizedBox(height: 6),
                        _buildDropdown(
                          key: _bloodGroupKey,
                          value: selectedBloodGroup,
                          items: _bloodGroups,
                          onChanged: (val) {
                            if (val != null) setState(() => selectedBloodGroup = val);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // STEP 2: Contact & Full Address
  // ----------------------------------------------------
  Widget _buildStep2Address() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(
            title: 'Contact & Detailed Address',
            subtitle: 'Phone numbers, email, complete residential address & emergency contact',
            icon: Iconsax.location,
            stepBadge: 'STEP 2 OF 5',
          ),

          // Contact Information Card
          _buildCard(
            title: 'Contact Information',
            icon: Iconsax.call,
            children: [
              _buildFieldTitle('Primary Mobile Number', isRequired: true),
              const SizedBox(height: 6),
              AppInputField(
                key: _mobileKey,
                controller: mobileController,
                focusNode: mobileFocusNode,
                hint: '10-digit mobile number',
                keyboardType: TextInputType.phone,
                prefixIcon: const Icon(Iconsax.call, color: AppColors.textColorSecondary, size: 18),
                validator: (val) => AppValidators.validateMobile(val, customMessage: 'Enter a valid 10-digit primary mobile number'),
              ),
              const SizedBox(height: 16),

              _buildFieldTitle('Alternate Mobile Number', isRequired: true),
              const SizedBox(height: 6),
              AppInputField(
                key: _altMobileKey,
                controller: altMobileController,
                focusNode: altMobileFocusNode,
                hint: '10-digit secondary contact number',
                keyboardType: TextInputType.phone,
                prefixIcon: const Icon(Iconsax.call_calling, color: AppColors.textColorSecondary, size: 18),
                validator: (val) => AppValidators.validateMobile(val, customMessage: 'Enter a valid 10-digit alternate mobile number'),
              ),
              const SizedBox(height: 16),

              _buildFieldTitle('Email Address', isRequired: true),
              const SizedBox(height: 6),
              AppInputField(
                key: _emailKey,
                controller: emailController,
                focusNode: emailFocusNode,
                hint: 'name@example.com',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: const Icon(Iconsax.sms, color: AppColors.textColorSecondary, size: 18),
                validator: AppValidators.validateEmail,
              ),
              const SizedBox(height: 16),

              _buildFieldTitle('Emergency Contact Phone', isRequired: true),
              const SizedBox(height: 6),
              AppInputField(
                key: _emergencyContactKey,
                controller: emergencyContactController,
                focusNode: emergencyContactFocusNode,
                hint: '10-digit emergency contact number',
                keyboardType: TextInputType.phone,
                prefixIcon: const Icon(Iconsax.security_user, color: AppColors.textColorSecondary, size: 18),
                validator: (val) => AppValidators.validateMobile(val, customMessage: 'Enter a valid 10-digit emergency contact phone number'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Detailed Residential Address Card
          _buildCard(
            title: 'Full Address Details',
            icon: Iconsax.building_3,
            children: [
              _buildFieldTitle('Street Address / Flat / Building', isRequired: true),
              const SizedBox(height: 6),
              AppInputField(
                key: _addressKey,
                controller: addressController,
                focusNode: addressFocusNode,
                hint: 'e.g. Flat 402, Sunshine Heights, MG Road',
                prefixIcon: const Icon(Iconsax.home_2, color: AppColors.textColorSecondary, size: 18),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: Obx(
                      () => _buildLocationSelector(
                        key: _countryKey,
                        title: 'Country',
                        hint: 'Select Country',
                        value: countryController.text,
                        prefixIcon: Iconsax.global,
                        onTap: _openCountryPicker,
                        isLoading: controller.isLoadingCountries.value,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Obx(
                      () => _buildLocationSelector(
                        key: _stateKey,
                        title: 'State / Province',
                        hint: 'Select State',
                        value: stateController.text,
                        prefixIcon: Iconsax.map_1,
                        onTap: _openStatePicker,
                        isLoading: controller.isLoadingStates.value,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: Obx(
                      () => _buildLocationSelector(
                        key: _cityKey,
                        title: 'City',
                        hint: 'Select City',
                        value: cityController.text,
                        prefixIcon: Iconsax.building_4,
                        onTap: _openCityPicker,
                        isLoading: controller.isLoadingCities.value,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldTitle('Pincode / Postal', isRequired: true),
                        const SizedBox(height: 6),
                        AppInputField(
                          key: _pincodeKey,
                          controller: pincodeController,
                          focusNode: pincodeFocusNode,
                          hint: 'e.g. 560038',
                          keyboardType: TextInputType.number,
                          prefixIcon: const Icon(Iconsax.location_tick, color: AppColors.textColorSecondary, size: 18),
                          validator: AppValidators.validatePincode,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // STEP 3: Employment, Roles & Lifecycle Status
  // ----------------------------------------------------
  Widget _buildStep3Employment() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(
            title: 'Employment & Status Lifecycle',
            subtitle: 'Work mode, employee type, roles, reporting manager & status',
            icon: Iconsax.briefcase,
            stepBadge: 'STEP 3 OF 5',
          ),

          // Work Mode & Employee Type Card
          _buildCard(
            title: 'Work Arrangement',
            icon: Iconsax.status_up,
            children: [
              _buildFieldTitle('Work Mode', isRequired: true),
              const SizedBox(height: 8),
              Row(
                key: _workModeKey,
                children: controller.workModesList.map((mode) {
                  final isSelected = selectedWorkMode == mode;
                  IconData modeIcon = Iconsax.building;
                  if (mode == 'Remote') modeIcon = Iconsax.home_wifi;
                  if (mode == 'Hybrid') modeIcon = Iconsax.shuffle;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => selectedWorkMode = mode),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primaryColor.withValues(alpha: 0.08) : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? AppColors.primaryColor : const Color(0xFFE2E8F0),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(modeIcon, color: isSelected ? AppColors.primaryColor : const Color(0xFF64748B), size: 22),
                            const SizedBox(height: 6),
                            AppText(
                              mode,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? AppColors.primaryColor : const Color(0xFF334155),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              _buildFieldTitle('Employee Type', isRequired: true),
              const SizedBox(height: 8),
              Wrap(
                key: _employeeTypeKey,
                spacing: 8,
                runSpacing: 8,
                children: controller.employeeTypesList.map((type) {
                  final isSelected = selectedEmployeeType == type;
                  return ChoiceChip(
                    label: Text(type),
                    selected: isSelected,
                    selectedColor: AppColors.primaryColor,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF334155),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    side: BorderSide(
                      color: isSelected ? AppColors.primaryColor : const Color(0xFFCBD5E1),
                    ),
                    onSelected: (selected) {
                      if (selected) setState(() => selectedEmployeeType = type);
                    },
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Department, Designation, Reporting Manager
          _buildCard(
            title: 'Organization Placement',
            icon: Iconsax.hierarchy_2,
            children: [
              _buildFieldTitle('Department', isRequired: true),
              const SizedBox(height: 6),
              Obx(() {
                final depts = _departmentsController.apiDepartments.isNotEmpty
                    ? _departmentsController.apiDepartments.map((d) => d.name).where((n) => n.isNotEmpty).toList()
                    : _departmentsController.departments.map((d) => d.name).where((n) => n.isNotEmpty).toList();
                return _buildDropdown(
                  key: _departmentKey,
                  value: selectedDepartment,
                  items: depts,
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        selectedDepartment = val;
                        if (selectedDepartment.toLowerCase().contains('sales')) {
                          hasSalesTarget = true;
                        }
                      });
                    }
                  },
                );
              }),
              const SizedBox(height: 16),

              _buildFieldTitle('Designation', isRequired: true),
              const SizedBox(height: 6),
              Obx(() {
                final desigs = _designationController.designations
                    .map((d) => d.name)
                    .where((n) => n.isNotEmpty)
                    .toList();
                return _buildDropdown(
                  key: _designationKey,
                  value: selectedDesignation,
                  items: desigs,
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        selectedDesignation = val;
                        if (val.toLowerCase().contains('sales')) {
                          hasSalesTarget = true;
                        }
                      });
                    }
                  },
                );
              }),
              const SizedBox(height: 16),

              _buildFieldTitle('Employee Level / Label', isRequired: true),
              const SizedBox(height: 6),
              AppInputField(
                key: _labelKey,
                controller: labelController,
                focusNode: labelFocusNode,
                hint: 'e.g. Junior, Mid-Level, Senior, Lead',
                prefixIcon: const Icon(Iconsax.award, color: AppColors.textColorSecondary, size: 18),
                onChanged: (val) {
                  setState(() => selectedLabel = val.trim());
                },
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: _labelOptions.map((opt) {
                    final isSelected = selectedLabel.toLowerCase() == opt.toLowerCase();
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(opt),
                        selected: isSelected,
                        selectedColor: AppColors.primaryColor,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF334155),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        side: BorderSide(
                          color: isSelected ? AppColors.primaryColor : const Color(0xFFCBD5E1),
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              selectedLabel = opt;
                              labelController.text = opt;
                            });
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              _buildFieldTitle('Role', isRequired: true),
              const SizedBox(height: 6),
              Obx(() {
                final rolesList = _rolePermissionsController.roles;
                final roleNames = rolesList.map((r) => r.name).toList();
                _syncDropdownSelections();

                return _buildDropdown(
                  key: _roleKey,
                  value: selectedRole,
                  items: roleNames,
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        selectedRole = val;
                        final matched = rolesList.firstWhereOrNull((r) => r.name == val);
                        if (matched != null) {
                          selectedRoleId = int.tryParse(matched.id) ?? 0;
                        }
                        if (val.toLowerCase().contains('sales')) {
                          hasSalesTarget = true;
                        }
                      });
                    }
                  },
                );
              }),
              const SizedBox(height: 16),

              _buildFieldTitle('Assigned Shift', isRequired: true),
              const SizedBox(height: 6),
              Obx(() {
                final shifts = _shiftController.shifts.map((s) => s.name).where((n) => n.isNotEmpty).toList();
                return _buildDropdown(
                  key: _shiftKey,
                  value: selectedShift,
                  items: shifts,
                  onChanged: (val) {
                    if (val != null) setState(() => selectedShift = val);
                  },
                );
              }),
              const SizedBox(height: 16),

              _buildFieldTitle('Reporting Manager', isRequired: false),
              const SizedBox(height: 6),
              Obx(() {
                final managers = controller.reportingManagersList;
                return _buildDropdown(
                  value: selectedReportingManager,
                  items: managers,
                  hint: controller.isLoadingManagers.value
                      ? 'Loading managers...'
                      : (managers.isEmpty ? 'No managers available' : 'Select Reporting Manager'),
                  onChanged: (val) {
                    if (val != null) {
                      final matchedMgr = controller.findManagerByLabel(val);
                      setState(() {
                        selectedReportingManager = val;
                        selectedReportingManagerId = matchedMgr?.id ?? '';
                      });
                    }
                  },
                );
              }),
              const SizedBox(height: 16),

              // Date of Joining
              _buildFieldTitle('Date of Joining', isRequired: true),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedJoiningDate,
                    firstDate: DateTime(2010),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) {
                    setState(() => selectedJoiningDate = picked);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Iconsax.calendar_1, color: AppColors.textColorSecondary, size: 18),
                          const SizedBox(width: 10),
                          AppText(
                            DateFormat('dd MMMM yyyy').format(selectedJoiningDate),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ],
                      ),
                      const Icon(Icons.arrow_drop_down, color: AppColors.textColorSecondary),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Lifecycle Status (Active, Probation, Notice, Terminate, Inactive)
          _buildCard(
            title: 'Employee Lifecycle Status',
            icon: Iconsax.timer_1,
            children: [
              _buildFieldTitle('Current Employment Status', isRequired: true),
              const SizedBox(height: 8),
              Wrap(
                key: _employmentStatusKey,
                spacing: 8,
                runSpacing: 8,
                children: controller.employmentStatusesList.map((st) {
                  final isSelected = selectedEmploymentStatus == st;
                  Color pillColor = Colors.green;
                  if (st == 'Probation') pillColor = Colors.orange;
                  if (st == 'Notice Period') pillColor = Colors.amber.shade800;
                  if (st == 'Terminated') pillColor = Colors.red;
                  if (st == 'Inactive') pillColor = Colors.grey;

                  return GestureDetector(
                    onTap: () => setState(() => selectedEmploymentStatus = st),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? pillColor : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? pillColor : const Color(0xFFCBD5E1),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected ? Colors.white : pillColor,
                            ),
                          ),
                          const SizedBox(width: 6),
                          AppText(
                            st,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : const Color(0xFF334155),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldTitle('Probation Period'),
                        const SizedBox(height: 6),
                        _buildDropdown(
                          key: _probationPeriodKey,
                          value: selectedProbationPeriod,
                          items: controller.probationPeriodsList,
                          onChanged: (val) {
                            if (val != null) setState(() => selectedProbationPeriod = val);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldTitle('Notice Period'),
                        const SizedBox(height: 6),
                        _buildDropdown(
                          key: _noticePeriodKey,
                          value: selectedNoticePeriod,
                          items: controller.noticePeriodsList,
                          onChanged: (val) {
                            if (val != null) setState(() => selectedNoticePeriod = val);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // STEP 4: Compensation & Sales Target
  // ----------------------------------------------------
  Widget _buildStep4SalaryAndTarget() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(
            title: 'Compensation & Target',
            subtitle: 'Salary type (monthly, hourly, etc.), base salary & sales target',
            icon: Iconsax.money_send,
            stepBadge: 'STEP 4 OF 5',
          ),

          // Salary Configuration Card
          _buildCard(
            title: 'Salary & Compensation Type',
            icon: Iconsax.wallet_money,
            children: [
              _buildFieldTitle('Salary Type', isRequired: true),
              const SizedBox(height: 8),
              Row(
                key: _salaryTypeKey,
                children: controller.salaryTypesList.map((type) {
                  final isSelected = selectedSalaryType == type;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => selectedSalaryType = type),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primaryColor : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? AppColors.primaryColor : const Color(0xFFCBD5E1),
                          ),
                        ),
                        child: Center(
                          child: AppText(
                            type,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : const Color(0xFF334155),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              _buildFieldTitle(
                selectedSalaryType == 'Hourly'
                    ? 'Hourly Rate (₹ / hr)'
                    : selectedSalaryType == 'Weekly'
                        ? 'Weekly Payout (₹)'
                        : selectedSalaryType == 'Annual CTC'
                            ? 'Annual CTC (₹)'
                            : 'Monthly Base Salary (₹)',
                isRequired: true,
              ),
              const SizedBox(height: 6),
              AppInputField(
                key: _salaryKey,
                controller: salaryController,
                focusNode: salaryFocusNode,
                hint: 'e.g. 75000',
                keyboardType: TextInputType.number,
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(left: 14, top: 12),
                  child: AppText('₹', fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Sales Target Section (Optional or mandatory for Sales Dept)
          _buildCard(
            title: 'Sales Target & Performance Goals',
            icon: Iconsax.chart_21,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppText('Set Sales Target & Incentives', fontSize: 13, fontWeight: FontWeight.w800),
                        const SizedBox(height: 2),
                        AppText(
                          selectedDepartment == 'Sales'
                              ? 'Recommended for sales team employees'
                              : 'Enable if this employee has KPI quota',
                          fontSize: 11,
                          color: AppColors.textColorSecondary,
                        ),
                      ],
                    ),
                  ),
                  CupertinoSwitch(
                    value: hasSalesTarget,
                    activeTrackColor: AppColors.primaryColor,
                    onChanged: (val) => setState(() => hasSalesTarget = val),
                  ),
                ],
              ),

              if (hasSalesTarget) ...[
                const SizedBox(height: 16),
                const Divider(color: Color(0xFFF1F5F9)),
                const SizedBox(height: 10),

                // Target Type
                _buildFieldTitle('Target Metric Type', isRequired: true),
                const SizedBox(height: 8),
                Row(
                  children: controller.targetTypesList.map((tType) {
                    final isSelected = selectedTargetType == tType;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => selectedTargetType = tType),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primaryColor : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected ? AppColors.primaryColor : const Color(0xFFCBD5E1),
                            ),
                          ),
                          child: Center(
                            child: AppText(
                              tType,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? Colors.white : const Color(0xFF334155),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Target Amount and Target Period
                Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFieldTitle(
                            selectedTargetType == 'Revenue'
                                ? 'Target Revenue (₹)'
                                : selectedTargetType == 'Deals Closed'
                                    ? 'Deals Target Count'
                                    : 'Units to Sell',
                            isRequired: true,
                          ),
                          const SizedBox(height: 6),
                          AppInputField(
                            key: _targetAmountKey,
                            controller: targetAmountController,
                            focusNode: targetAmountFocusNode,
                            hint: 'e.g. 500000',
                            keyboardType: TextInputType.number,
                            prefixIcon: const Icon(Iconsax.radar, color: AppColors.textColorSecondary, size: 18),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFieldTitle('Target Period'),
                          const SizedBox(height: 6),
                          _buildDropdown(
                            key: _targetPeriodKey,
                            value: selectedTargetPeriod,
                            items: controller.targetPeriodsList,
                            onChanged: (val) {
                              if (val != null) setState(() => selectedTargetPeriod = val);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Incentive %
                _buildFieldTitle('Incentive Commission (%)', isRequired: true),
                const SizedBox(height: 6),
                AppInputField(
                  key: _incentivePercentKey,
                  controller: incentivePercentController,
                  focusNode: incentivePercentFocusNode,
                  hint: 'e.g. 5.0 % on target achievement',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  prefixIcon: const Icon(Iconsax.percentage_circle, color: AppColors.textColorSecondary, size: 18),
                ),
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Iconsax.info_circle, size: 18, color: Color(0xFF16A34A)),
                      SizedBox(width: 10),
                      Expanded(
                        child: AppText(
                          'Incentives and sales commission will be tracked against employee monthly attendance and invoices.',
                          fontSize: 11,
                          color: Color(0xFF15803D),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // STEP 5: Bank Details & Dynamic Skills
  // ----------------------------------------------------
  Widget _buildStep5BankAndSkills() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(
            title: 'Bank Account & Skills',
            subtitle: 'Direct deposit bank details and professional employee skills',
            icon: Iconsax.bank,
            stepBadge: 'STEP 5 OF 5',
          ),

          // Bank Details Card
          _buildCard(
            title: 'Banking Information (for Payroll)',
            icon: Iconsax.card_pos,
            children: [
              _buildFieldTitle('Account Holder Name', isRequired: true),
              const SizedBox(height: 6),
              AppInputField(
                key: _accountHolderNameKey,
                controller: accountHolderNameController,
                focusNode: accountHolderNameFocusNode,
                hint: 'Name as registered with bank',
                prefixIcon: const Icon(Iconsax.user, color: AppColors.textColorSecondary, size: 18),
              ),
              const SizedBox(height: 16),

              _buildFieldTitle('Bank Name', isRequired: true),
              const SizedBox(height: 6),
              AppInputField(
                key: _bankNameKey,
                controller: bankNameController,
                focusNode: bankNameFocusNode,
                hint: 'e.g. HDFC Bank, SBI, ICICI Bank',
                prefixIcon: const Icon(Iconsax.bank, color: AppColors.textColorSecondary, size: 18),
              ),
              const SizedBox(height: 16),

              _buildFieldTitle('Account Number', isRequired: true),
              const SizedBox(height: 6),
              AppInputField(
                key: _accountNumberKey,
                controller: accountNumberController,
                focusNode: accountNumberFocusNode,
                hint: 'e.g. 50100456789123',
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Iconsax.card_edit, color: AppColors.textColorSecondary, size: 18),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldTitle('IFSC Code', isRequired: true),
                        const SizedBox(height: 6),
                        AppInputField(
                          key: _ifscCodeKey,
                          controller: ifscCodeController,
                          focusNode: ifscCodeFocusNode,
                          hint: 'e.g. HDFC0001234',
                          prefixIcon: const Icon(Iconsax.code, color: AppColors.textColorSecondary, size: 18),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldTitle('Branch Name'),
                        const SizedBox(height: 6),
                        AppInputField(
                          key: _branchNameKey,
                          controller: branchNameController,
                          focusNode: branchNameFocusNode,
                          hint: 'e.g. Indiranagar Branch',
                          prefixIcon: const Icon(Iconsax.buildings, color: AppColors.textColorSecondary, size: 18),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Dynamic Skills Adder
          _buildCard(
            title: 'Professional Skills & Tech Stack',
            icon: Iconsax.award,
            children: [
              _buildFieldTitle('Add Skill Tag'),
              const SizedBox(height: 6),
              Row(
                key: _skillsKey,
                children: [
                  Expanded(
                    child: AppInputField(
                      controller: skillInputController,
                      focusNode: skillInputFocusNode,
                      hint: 'e.g. Flutter, Sales, React, Python...',
                      prefixIcon: const Icon(Iconsax.tag, color: AppColors.textColorSecondary, size: 18),
                      onFieldSubmitted: (_) => _addSkill(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _addSkill,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, color: Colors.white, size: 18),
                        SizedBox(width: 4),
                        AppText('Add', color: Colors.white, fontWeight: FontWeight.bold),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Selected skills tags
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const AppText('Added Skills:', fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textColorSecondary),
                  AppText('${_skillsList.length} skills added', fontSize: 11, color: AppColors.primaryColor, fontWeight: FontWeight.w700),
                ],
              ),
              const SizedBox(height: 8),

              if (_skillsList.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Center(
                    child: AppText('No skills added yet. Type above and click "Add"', fontSize: 12, color: AppColors.textColorHint),
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _skillsList.map((skill) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.primaryColor.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppText(skill, fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primaryColor),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => _removeSkill(skill),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                              ),
                              child: const Icon(Icons.close, size: 12, color: AppColors.primaryColor),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),

              const SizedBox(height: 16),
              const Divider(color: Color(0xFFF1F5F9)),
              const SizedBox(height: 8),

              // Dynamic skill suggestions from loaded designations
              Builder(builder: (context) {
                final suggestions = _designationController.designations
                    .map((d) => d.name)
                    .where((d) => d.isNotEmpty && !_skillsList.contains(d))
                    .take(8)
                    .toList();
                if (suggestions.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppText('Suggested Skills:', fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textColorSecondary),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: suggestions.map((suggested) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _skillsList.add(suggested);
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.add, size: 12, color: Color(0xFF64748B)),
                                const SizedBox(width: 4),
                                AppText(suggested, fontSize: 11, color: const Color(0xFF475569), fontWeight: FontWeight.w600),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                );
              }),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // Persistent Bottom Action Bar
  // ----------------------------------------------------
  Widget _buildBottomBar() {
    final isLastStep = _currentStep == _totalSteps - 1;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(0, -4),
            blurRadius: 10,
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (_currentStep > 0) ...[
              Expanded(
                flex: 4,
                child: OutlinedButton(
                  onPressed: () => _goToStep(_currentStep - 1),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.arrow_back_ios_new_rounded, size: 14, color: AppColors.textColorPrimary),
                      SizedBox(width: 6),
                      AppText('Previous', fontSize: 14, fontWeight: FontWeight.w700),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              flex: 6,
              child: Obx(() => AppButton(
                text: isLastStep
                    ? (widget.employee == null ? 'Register Employee' : 'Save Changes')
                    : 'Save & Continue',
                color: AppColors.primaryColor,
                isLoading: controller.isSubmitting.value,
                onPressed: _handleNext,
              )),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // Helper Section Card
  // ----------------------------------------------------
  Widget _buildCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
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
              Icon(icon, color: AppColors.primaryColor, size: 20),
              const SizedBox(width: 10),
              AppText(title, fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFF1E293B)),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildFieldTitle(String title, {bool isRequired = true}) {
    return RichText(
      text: TextSpan(
        text: title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Color(0xFF334155),
        ),
        children: [
          if (isRequired)
            const TextSpan(
              text: ' *',
              style: TextStyle(
                color: AppColors.errorColor,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    Key? key,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    String hint = 'Select',
  }) {
    final effectiveHint = items.isEmpty ? 'No options available' : hint;

    // Deduplicate items to prevent Flutter's DropdownButton duplicate item assertion crash
    final distinctItems = <String>[];
    for (final item in items) {
      final trimmed = item.trim();
      if (trimmed.isNotEmpty && !distinctItems.contains(trimmed)) {
        distinctItems.add(trimmed);
      }
    }
    final trimmedVal = value.trim();
    if (trimmedVal.isNotEmpty && !distinctItems.contains(trimmedVal)) {
      distinctItems.insert(0, trimmedVal);
    }
    final validValue = (trimmedVal.isNotEmpty && distinctItems.contains(trimmedVal))
        ? trimmedVal
        : null;

    return Container(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: validValue,
          isExpanded: true,
          hint: AppText(effectiveHint, fontSize: 13, color: AppColors.textColorSecondary),
          icon: const Icon(Icons.arrow_drop_down, color: AppColors.textColorSecondary),
          items: distinctItems.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: AppText(
                item,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: distinctItems.isEmpty ? null : onChanged,
        ),
      ),
    );
  }
}
