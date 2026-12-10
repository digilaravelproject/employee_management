import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/role_permission_models.dart';
import '../repositories/role_permissions_repository.dart';
import '../../../core/services/network/api_client.dart';
import '../../../core/utils/logger.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/controllers/app_controller.dart';
import '../../../core/services/permission/permission_constant.dart';
import '../../../core/services/permission/permission_service.dart';
import '../../../core/services/storage/shared_prefs.dart';

class RolePermissionsController extends GetxController {
  late final RolePermissionsRepository _repository;

  RolePermissionsController() {
    _repository = RolePermissionsRepository(apiClient: Get.find<ApiClient>());
  }

  // Reactive list of roles
  final RxList<Role> roles = <Role>[].obs;

  // Search state
  final RxString searchQuery = ''.obs;

  // Forms / Creation Observables
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final isActive = true.obs;

  // Department & Designation (Selectable for the Role)
  final RxnString selectedDepartmentName = RxnString();
  final RxnString selectedDesignationName = RxnString();

  // Selected Role for Details
  final Rxn<Role> selectedRole = Rxn<Role>();

  // Temporary list to hold unsaved edits on the Granular Permissions Matrix screen
  final RxList<ModulePermissionGroup> tempPermissionGroups =
      <ModulePermissionGroup>[].obs;

  // Selected quick preset (e.g. 'Manager', 'HR')
  final RxString selectedPreset = ''.obs;

  final isLoadingPermissions = false.obs;

  final isLoadingRoles = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchRolesFromApi();
    fetchPermissionsFromApi();
    
    debounce(searchQuery, (String query) {
      if (query.trim().isEmpty) {
        fetchRolesFromApi(showLoader: false);
      } else {
        searchRolesFromApi(query);
      }
    }, time: const Duration(milliseconds: 500));
  }

  Future<void> searchRolesFromApi(String query) async {
    try {
      final response = await _repository.searchRoles(query);
      if (response.isSuccess && response.json != null && response.json!['status'] == true) {
        final data = response.json!['data'] as List;
        final fetchedRoles = data.map((json) => Role.fromJson(json)).toList();
        roles.assignAll(fetchedRoles);
      } else {
        CustomSnackbar.showError(response.message);
      }
    } catch (e) {
      Logger.e('RolePermissionsController => Failed to search roles: $e');
      CustomSnackbar.showError('An error occurred while searching roles.');
    }
  }

  Future<void> fetchRolesFromApi({bool showLoader = true}) async {
    try {
      if (showLoader) isLoadingRoles.value = true;
      final response = await _repository.getRoles();
      if (response.isSuccess && response.json != null && response.json!['status'] == true) {
        final data = response.json!['data'] as List;
        final fetchedRoles = data.map((json) => Role.fromJson(json)).toList();
        roles.assignAll(fetchedRoles);
      } else {
        CustomSnackbar.showError(response.message);
      }
    } catch (e) {
      Logger.e('RolePermissionsController => Failed to fetch roles: $e');
      CustomSnackbar.showError('An error occurred while fetching roles.');
    } finally {
      if (showLoader) isLoadingRoles.value = false;
    }
  }

  final isLoadingRoleDetails = false.obs;

  Future<void> fetchRoleDetails(String id) async {
    try {
      isLoadingRoleDetails.value = true;
      final response = await _repository.getRoleDetails(id);
      
      if (response.isSuccess && response.json != null && response.json!['status'] == true) {
        final data = response.json!['data'];
        
        // Extract granted permission IDs
        final List<int> grantedIds = [];
        if (data['permission_ids'] != null) {
          grantedIds.addAll(List<int>.from(data['permission_ids']));
        }
        
        // Deep copy tempPermissionGroups to create this role's specific groups
        final List<ModulePermissionGroup> roleGroups = tempPermissionGroups.map((group) {
          final updatedPermissions = group.permissions.map((p) {
            final isGranted = p.id != null && grantedIds.contains(p.id);
            return p.copyWith(isGranted: isGranted);
          }).toList();
          
          return group.copyWith(permissions: updatedPermissions);
        }).toList();

        // Update the basic details but inject the detailed groups
        final detailedRole = Role.fromJson(data).copyWith(
          permissionGroups: roleGroups,
        );
        
        selectedRole.value = detailedRole;
        
        // Optionally update it in the local list so the list view also knows
        final index = roles.indexWhere((r) => r.id == id);
        if (index != -1) {
          roles[index] = detailedRole;
        }
      } else {
        CustomSnackbar.showError(response.message);
      }
    } catch (e) {
      Logger.e('RolePermissionsController => Failed to fetch role details: $e');
      CustomSnackbar.showError('An error occurred while fetching role details.');
    } finally {
      isLoadingRoleDetails.value = false;
    }
  }

  Future<void> fetchPermissionsFromApi({dynamic roleId}) async {
    try {
      isLoadingPermissions.value = true;
      final response = await _repository.getPermissions(roleId: roleId);
      if (response.isSuccess && response.json != null && response.json!['status'] == true) {
        final modulesList = response.json!['modules'] as List;
        final List<ModulePermissionGroup> groups = [];
        
        for (var moduleMap in modulesList) {
          final permissionsList = moduleMap['permissions'] as List;
          final List<GranularPermissionItem> permissions = permissionsList.map((p) {
            final isAssigned = p['is_assigned'] == true ||
                p['is_assigned'] == 1 ||
                p['status']?.toString().toLowerCase() == 'allowed';
            return GranularPermissionItem(
              key: p['slug'] ?? p['id'].toString(),
              id: p['id'] != null ? int.tryParse(p['id'].toString()) : null,
              label: p['name'] ?? '',
              description: p['description'],
              isGranted: isAssigned,
              status: p['status']?.toString(),
            );
          }).toList();

          final moduleSlug = moduleMap['module_slug']?.toString() ?? '';
          groups.add(ModulePermissionGroup(
            moduleId: moduleSlug,
            moduleName: moduleMap['module'] ?? '',
            iconKey: _resolveIconKey(moduleSlug),
            permissions: permissions,
            totalPermissions: moduleMap['total_permissions'] is int
                ? moduleMap['total_permissions']
                : int.tryParse(moduleMap['total_permissions']?.toString() ?? ''),
            assignedCountApi: moduleMap['assigned_permissions_count'] is int
                ? moduleMap['assigned_permissions_count']
                : int.tryParse(
                    moduleMap['assigned_permissions_count']?.toString() ?? ''),
            allAssigned: moduleMap['all_assigned'] == true,
          ));
        }

        if (groups.isNotEmpty) {
          tempPermissionGroups.assignAll(groups);
        }
      } else {
        CustomSnackbar.showError(response.message);
      }
    } catch (e) {
      Logger.e('Error parsing permissions: $e');
      CustomSnackbar.showError('An error occurred while fetching permissions.');
    } finally {
      isLoadingPermissions.value = false;
    }
  }

  // Filtered Roles List
  List<Role> get filteredRoles {
    if (searchQuery.value.trim().isEmpty) {
      return roles;
    }
    return roles.where((r) {
      return r.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          r.description.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          (r.departmentName?.toLowerCase().contains(searchQuery.value.toLowerCase()) ?? false) ||
          (r.designationName?.toLowerCase().contains(searchQuery.value.toLowerCase()) ?? false);
    }).toList();
  }

  // Clear role form values for New Role
  void clearForm() {
    nameController.clear();
    descriptionController.clear();
    isActive.value = true;
    selectedDepartmentName.value = null;
    selectedDesignationName.value = null;
    selectedPreset.value = '';
    if (tempPermissionGroups.isNotEmpty) {
      tempPermissionGroups.assignAll(
        tempPermissionGroups.map((group) {
          return group.copyWith(
            permissions: group.permissions.map((p) => p.copyWith(isGranted: false)).toList(),
          );
        }).toList(),
      );
    } else {
      fetchPermissionsFromApi();
    }
  }

  // Populate form for Editing an existing Role
  void populateForEdit(Role role) {
    selectedRole.value = role;
    nameController.text = role.name;
    descriptionController.text = role.description;
    isActive.value = role.isActive;
    selectedDepartmentName.value = role.departmentName;
    selectedDesignationName.value = role.designationName;
    selectedPreset.value = '';

    // Deep copy permission groups into temp
    tempPermissionGroups.assignAll(
      role.permissionGroups.map((group) => group.copyWith()).toList(),
    );
  }

  // Toggle a single permission switch
  void togglePermission(String moduleId, String permissionKey, bool value) {
    final groupIndex = tempPermissionGroups.indexWhere((g) => g.moduleId == moduleId);
    if (groupIndex != -1) {
      final group = tempPermissionGroups[groupIndex];
      final itemIndex = group.permissions.indexWhere((p) => p.key == permissionKey);
      if (itemIndex != -1) {
        group.permissions[itemIndex].isGranted = value;
        tempPermissionGroups[groupIndex] = group.copyWith(
          permissions: List<GranularPermissionItem>.from(group.permissions),
        );
      }
    }
  }

  // Toggle all permissions inside a module
  void toggleModuleAll(String moduleId, bool value) {
    final groupIndex = tempPermissionGroups.indexWhere((g) => g.moduleId == moduleId);
    if (groupIndex != -1) {
      final group = tempPermissionGroups[groupIndex];
      final updatedPermissions = group.permissions.map((p) {
        return p.copyWith(isGranted: value);
      }).toList();

      tempPermissionGroups[groupIndex] = group.copyWith(
        permissions: updatedPermissions,
      );
    }
  }

  // Toggle all permissions in the whole system (Grant All / Revoke All)
  void toggleAllPermissions(bool value) {
    selectedPreset.value = value ? 'All' : '';
    final updated = tempPermissionGroups.map((group) {
      return group.copyWith(
        permissions: group.permissions.map((p) => p.copyWith(isGranted: value)).toList(),
      );
    }).toList();
    tempPermissionGroups.assignAll(updated);
  }

  String _resolveIconKey(String moduleSlug) {
    switch (moduleSlug.toLowerCase().trim()) {
      case 'role_identity_access':
        return 'shield_security';
      case 'profile_documents':
        return 'user';
      case 'employee_management':
        return 'profile_2user';
      case 'attendance_regularization':
        return 'timer';
      case 'shift_management':
        return 'clock';
      case 'leave_management':
        return 'calendar';
      case 'tasks_projects':
        return 'task';
      case 'performance_targets':
        return 'hierarchy';
      case 'departments_designations':
        return 'buildings';
      case 'payroll_salary':
        return 'card';
      case 'clients_leads_crm':
      case 'meetings_follow_ups':
        return 'people';
      case 'assets_management':
        return 'monitor';
      case 'holidays_announcements':
        return 'calendar';
      case 'reports_analytics':
        return 'hierarchy';
      case 'company_documents_policies':
        return 'folder';
      case 'communication_chat':
        return 'people';
      case 'roles_permissions_rbac':
        return 'shield_security';
      default:
        return 'element';
    }
  }

  // Apply Quick Preset (e.g. 'Manager', 'HR', 'Sales')
  void applyRolePreset(String preset) {
    if (preset.isEmpty || selectedPreset.value == preset) {
      selectedPreset.value = '';
      toggleAllPermissions(false);
      return;
    }

    selectedPreset.value = preset;
    final isManager = preset.toLowerCase() == 'manager';
    final isHr = preset.toLowerCase() == 'hr';
    final isSales = preset.toLowerCase() == 'sales';

    // Exact Manager IDs matching /api/admin/permissions (1..95)
    final managerAllowedIds = <int>{
      1,                                  // is_manager
      5, 6, 7, 8,                         // profile_documents
      9, 10,                              // employee directory & view_my_team
      17, 18, 19, 20, 21, 23,             // attendance & team approvals
      24,                                 // view_shifts
      29, 30, 31, 32, 33, 34, 35,         // leave & team calendar/approvals
      38, 39, 40, 42, 43, 44, 45,         // tasks & projects
      46, 47,                             // my & team performance
      49, 51,                             // view departments & designations
      53, 54,                             // own salary & payslip
      69,                                 // own assets
      74, 76,                             // holidays & announcements view
      79, 80, 82,                         // attendance/leave reports & export
      83, 85, 86, 88,                     // company profile, folders & policies
      90,                                 // team chat
    };

    final managerAllowedSlugs = <String>{
      'is_manager',
      'view_profile_details',
      'edit_profile_info',
      'view_documents',
      'upload_documents',
      'view_employee_directory',
      'view_my_team',
      'check_in_check_out',
      'view_attendance_history',
      'request_regularization',
      'view_team_attendance',
      'approve_regularization',
      'export_attendance',
      'view_shifts',
      'view_leave_dashboard',
      'apply_for_leave',
      'cancel_leave',
      'view_leave_balance',
      'view_team_leaves',
      'view_team_leave_calendar',
      'approve_reject_leave',
      'view_tasks',
      'create_task',
      'edit_task',
      'assign_task',
      'daily_task_update',
      'view_projects',
      'manage_projects',
      'view_my_performance',
      'view_team_performance',
      'view_departments',
      'view_designations',
      'view_my_salary',
      'download_payslip',
      'view_my_assets',
      'view_holidays',
      'view_announcements',
      'view_attendance_reports',
      'view_leave_reports',
      'export_reports',
      'view_company_profile',
      'browse_document_folders',
      'upload_folder_documents',
      'read_compliance_policies',
      'access_team_chat',
    };

    // Exact HR IDs matching /api/admin/permissions (1..95)
    final hrAllowedIds = <int>{
      2,                                  // is_hr
      5, 6, 7, 8,                         // profile_documents
      9, 10, 11, 12, 13, 14, 15, 16,      // full employee management
      17, 18, 19, 20, 21, 22, 23,         // full attendance
      24, 25, 26, 27, 28,                 // full shift management
      29, 30, 31, 32, 33, 34, 35, 36, 37, // full leave management
      38, 39, 40, 42, 43, 44,             // tasks & view projects
      46, 47,                             // my & team performance
      49, 50, 51, 52,                     // full departments & designations
      53, 54, 55, 56,                     // full payroll & salary
      69, 70, 71, 72, 73,                 // full assets
      74, 75, 76, 77, 78,                 // full holidays, announcements & HR engagement
      79, 80, 81, 82,                     // full reports
      83, 84, 85, 86, 87, 88, 89,         // full company profile, docs & policies
      90,                                 // team chat
      91, 95,                             // roles list & assign user roles
    };

    final hrAllowedSlugs = <String>{
      'is_hr',
      'view_profile_details',
      'edit_profile_info',
      'view_documents',
      'upload_documents',
      'view_employee_directory',
      'view_my_team',
      'view_all_employees',
      'add_new_employee',
      'edit_employee_details',
      'delete_employee',
      'view_salary_structure',
      'edit_salary_structure',
      'check_in_check_out',
      'view_attendance_history',
      'request_regularization',
      'view_team_attendance',
      'approve_regularization',
      'manage_all_attendance',
      'export_attendance',
      'view_shifts',
      'create_shift',
      'edit_shift',
      'assign_shift',
      'delete_shift',
      'view_leave_dashboard',
      'apply_for_leave',
      'cancel_leave',
      'view_leave_balance',
      'view_team_leaves',
      'view_team_leave_calendar',
      'approve_reject_leave',
      'all_employees_requests',
      'manage_leave_policy',
      'view_tasks',
      'create_task',
      'edit_task',
      'assign_task',
      'daily_task_update',
      'view_projects',
      'view_my_performance',
      'view_team_performance',
      'view_departments',
      'manage_departments',
      'view_designations',
      'manage_designations',
      'view_my_salary',
      'download_payslip',
      'manage_company_payroll',
      'process_monthly_payroll',
      'view_my_assets',
      'view_assets',
      'manage_assets',
      'assign_asset_to_staff',
      'accept_asset_return',
      'view_holidays',
      'manage_holidays',
      'view_announcements',
      'manage_announcements',
      'manage_hr_engagement',
      'view_attendance_reports',
      'view_leave_reports',
      'view_payroll_reports',
      'export_reports',
      'view_company_profile',
      'edit_company_profile',
      'browse_document_folders',
      'upload_folder_documents',
      'delete_folder_documents',
      'read_compliance_policies',
      'manage_compliance_policies',
      'access_team_chat',
      'view_roles_list',
      'assign_user_roles',
    };

    // Exact Sales IDs matching /api/admin/permissions (1..95)
    final salesAllowedIds = <int>{
      3,                                  // is_sales
      5, 6, 7, 8,                         // profile_documents
      9,                                  // employee directory
      17, 18, 19,                         // own attendance & regularization
      29, 30, 31, 32,                     // own leave
      38, 39, 40, 43, 44,                 // tasks & projects
      46,                                 // own performance
      53, 54,                             // own salary & payslip
      57, 58, 60, 61, 62, 63,             // CRM leads & clients
      65, 66, 67, 68,                     // meetings & follow-ups
      69,                                 // own assets
      74, 76,                             // holidays & announcements
      83, 85, 86, 88,                     // company profile, folders & policies
      90,                                 // team chat
    };

    final salesAllowedSlugs = <String>{
      'is_sales',
      'view_profile_details',
      'edit_profile_info',
      'view_documents',
      'upload_documents',
      'view_employee_directory',
      'check_in_check_out',
      'view_attendance_history',
      'request_regularization',
      'view_leave_dashboard',
      'apply_for_leave',
      'cancel_leave',
      'view_leave_balance',
      'view_tasks',
      'create_task',
      'edit_task',
      'daily_task_update',
      'view_projects',
      'view_my_performance',
      'view_my_salary',
      'download_payslip',
      'view_leads',
      'manage_leads',
      'assign_sales_team',
      'update_lead_status',
      'view_clients',
      'manage_clients',
      'view_meetings',
      'schedule_meeting',
      'edit_reschedule_meeting',
      'add_meeting_notes',
      'view_my_assets',
      'view_holidays',
      'view_announcements',
      'view_company_profile',
      'browse_document_folders',
      'upload_folder_documents',
      'read_compliance_policies',
      'access_team_chat',
    };

    final updated = tempPermissionGroups.map((group) {
      final updatedPerms = group.permissions.map((p) {
        bool shouldGrant = false;
        final pSlug = p.key.toLowerCase().trim();
        final pId = p.id;

        if (isManager) {
          if (managerAllowedSlugs.contains(pSlug) ||
              (pId != null && managerAllowedIds.contains(pId))) {
            shouldGrant = true;
          }
        } else if (isHr) {
          if (hrAllowedSlugs.contains(pSlug) ||
              (pId != null && hrAllowedIds.contains(pId))) {
            shouldGrant = true;
          }
        } else if (isSales) {
          if (salesAllowedSlugs.contains(pSlug) ||
              (pId != null && salesAllowedIds.contains(pId))) {
            shouldGrant = true;
          }
        }

        return p.copyWith(isGranted: shouldGrant);
      }).toList();

      return group.copyWith(permissions: updatedPerms);
    }).toList();

    tempPermissionGroups.assignAll(updated);
  }

  final isSavingRole = false.obs;

  // Save new role via API
  Future<void> saveRole() async {
    if (nameController.text.trim().isEmpty) {
      Get.snackbar(
        'Required Field',
        'Please enter a role name',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isSavingRole.value = true;

      // Extract permission IDs that are granted
      final List<int> permissionIds = [];
      for (final group in tempPermissionGroups) {
        for (final p in group.permissions) {
          if (p.isGranted && p.id != null) {
            permissionIds.add(p.id!);
          }
        }
      }

      final requestData = {
        "name": nameController.text.trim(),
        "description": descriptionController.text.trim().isEmpty
            ? 'No description provided'
            : descriptionController.text.trim(),
        "status": isActive.value,
        "permission_ids": permissionIds
      };

      final response = await _repository.createRole(requestData);

      if (response.isSuccess && response.json != null && response.json!['status'] == true) {
        final data = response.json!['data'];
        
        // Add locally
        final newRole = Role.fromJson(data);
        
        // Ensure local groups match the UI for immediate display if parsing didn't match perfectly
        final finalRole = newRole.copyWith(
          permissionGroups: List<ModulePermissionGroup>.from(tempPermissionGroups),
        );
        
        roles.add(finalRole);
        clearForm();
        Get.back();
        CustomSnackbar.showSuccess(response.json!['message'] ?? 'Role created successfully.');
      } else {
        CustomSnackbar.showError(response.message);
      }
    } catch (e) {
      Logger.e('RolePermissionsController => Failed to save role: $e');
      CustomSnackbar.showError('An error occurred while creating the role');
    } finally {
      isSavingRole.value = false;
    }
  }

  // Update existing role
  Future<void> updateRole(String id) async {
    if (nameController.text.trim().isEmpty) {
      Get.snackbar(
        'Required Field',
        'Role name cannot be empty',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isSavingRole.value = true;

      // Extract permission IDs that are granted
      final List<int> permissionIds = [];
      for (final group in tempPermissionGroups) {
        for (final p in group.permissions) {
          if (p.isGranted && p.id != null) {
            permissionIds.add(p.id!);
          }
        }
      }

      final requestData = {
        "name": nameController.text.trim(),
        "description": descriptionController.text.trim().isEmpty
            ? 'No description provided'
            : descriptionController.text.trim(),
        "status": isActive.value,
        "permission_ids": permissionIds
      };

      final response = await _repository.updateRole(id, requestData);

      if (response.isSuccess && response.json != null && response.json!['status'] == true) {
        final data = response.json!['data'];
        
        // Update locally
        final newRole = Role.fromJson(data);
        
        final finalRole = newRole.copyWith(
          permissionGroups: List<ModulePermissionGroup>.from(tempPermissionGroups),
        );
        
        final index = roles.indexWhere((r) => r.id == id);
        if (index != -1) {
          roles[index] = finalRole;
        }

        if (selectedRole.value?.id == id) {
          selectedRole.value = finalRole;
        }
        roles.refresh();
        
        Get.back();
        CustomSnackbar.showSuccess(response.json!['message'] ?? 'Role updated successfully.');
      } else {
        CustomSnackbar.showError(response.message);
      }
    } catch (e) {
      Logger.e('RolePermissionsController => Failed to update role: $e');
      CustomSnackbar.showError('An error occurred while updating the role');
    } finally {
      isSavingRole.value = false;
    }
  }

  // Delete role
  Future<void> deleteRole(String id) async {
    try {
      Get.back(); // close the dialog immediately

      // Optimistically remove from UI
      final roleIndex = roles.indexWhere((r) => r.id == id);
      Role? removedRole;
      if (roleIndex != -1) {
        removedRole = roles.removeAt(roleIndex);
      }
      
      if (selectedRole.value?.id == id) {
        selectedRole.value = null;
        Get.back(); // close details screen if it's open
      }

      final response = await _repository.deleteRole(id);

      if (response.isSuccess && response.json != null && response.json!['status'] == true) {
        CustomSnackbar.showSuccess(response.json!['message'] ?? 'Role deleted successfully.');
      } else {
        // Rollback on failure
        if (removedRole != null) {
          roles.insert(roleIndex, removedRole);
        }
        CustomSnackbar.showError(response.message);
      }
    } catch (e) {
      Logger.e('RolePermissionsController => Failed to delete role: $e');
      CustomSnackbar.showError('An error occurred while deleting the role');
    }
  }

  /// Checks whether [role] belongs to the currently logged-in user (or admin viewing Admin role).
  /// A user cannot edit their own role or its permissions.
  static bool isOwnRole(Role role) {
    final user = SharedPrefs.getUserData();
    final roleId = SharedPrefs.getRoleId() ?? user?.primaryRoleId;
    final roleIdStr = roleId?.toString().trim();
    final targetRoleIdStr = role.id.trim();

    // 1. Match by stored primary role ID
    if (roleIdStr != null && roleIdStr.isNotEmpty && roleIdStr == targetRoleIdStr) {
      return true;
    }

    // 2. Match by user's assigned roleIds array
    if (user?.roleIds != null && user!.roleIds!.isNotEmpty) {
      final targetIdInt = int.tryParse(targetRoleIdStr);
      if (targetIdInt != null && user.roleIds!.contains(targetIdInt)) {
        return true;
      }
    }

    final targetRoleName = role.name.trim().toLowerCase();
    final userRoleStr = (user?.role ?? '').trim().toLowerCase();

    // 3. Match by direct user role name string
    if (userRoleStr.isNotEmpty && userRoleStr == targetRoleName) {
      return true;
    }

    // 4. Match in user's roles objects array
    if (user?.roles != null && user!.roles!.isNotEmpty) {
      for (final r in user.roles!) {
        if (r.id.toString() == targetRoleIdStr ||
            (r.name != null && r.name!.trim().toLowerCase() == targetRoleName)) {
          return true;
        }
      }
    }

    // 5. Admin role check:
    // If admin is logged in, admin cannot edit any admin role
    final appController = Get.isRegistered<AppController>() ? Get.find<AppController>() : null;
    final isAppAdmin = appController?.userRole.value.toLowerCase() == 'admin';
    final isPermAdmin = Get.isRegistered<PermissionService>() && PermissionService.to.isAdmin.value;
    final isUserAdmin = userRoleStr == 'admin' ||
        userRoleStr == 'superadmin' ||
        userRoleStr == 'super_admin' ||
        userRoleStr == 'administrator';

    final isLoggedInAdmin = isAppAdmin || isPermAdmin || isUserAdmin;

    if (isLoggedInAdmin) {
      if (targetRoleName == 'admin' ||
          targetRoleName == 'superadmin' ||
          targetRoleName == 'super admin' ||
          targetRoleName == 'administrator' ||
          targetRoleName.contains('admin')) {
        return true;
      }
    }

    return false;
  }

  /// Checks whether the logged-in user can edit [role].
  /// Returns false if it's the user's own role (or admin viewing Admin role),
  /// or if the user lacks the permission to edit roles.
  static bool canEditRole(Role role) {
    if (isOwnRole(role)) {
      return false;
    }

    if (Get.isRegistered<PermissionService>() && PermissionService.to.isAdmin.value) {
      return true;
    }

    if (Get.isRegistered<PermissionService>()) {
      return PermissionService.to.isAllowed(
        PermissionConstant.editRolePermissions,
        moduleSlug: PermissionConstant.moduleRolesPermissionsRbac,
      );
    }

    return true;
  }
}
