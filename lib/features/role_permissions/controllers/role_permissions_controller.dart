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

          groups.add(ModulePermissionGroup(
            moduleId: moduleMap['module_slug'] ?? '',
            moduleName: moduleMap['module'] ?? '',
            iconKey: 'element', // Default icon, adjust if mapping exists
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

  // Apply Quick Preset (e.g. 'Manager', 'HR')
  void applyRolePreset(String preset) {
    if (preset.isEmpty || selectedPreset.value == preset) {
      selectedPreset.value = '';
      toggleAllPermissions(false);
      return;
    }

    selectedPreset.value = preset;
    final isManager = preset.toLowerCase() == 'manager';
    final isHr = preset.toLowerCase() == 'hr';

    // Manager IDs (matches backend IDs 33-115)
    final managerAllowedIds = <int>{
      33, 34, 35, 36, 37, 39, 40, 41, // profile
      43, 44, 45, 46, 47, 48, 49,     // attendance & approvals
      50, 51, 52, 53, 54, 56,         // leave & approvals
      57,                             // employee directory
      64, 65, 66, 68, 69, 70,         // tasks & delegation
      74, 78,                         // view depts & desig
      82, 85,                         // own salary
      86,                             // view assets
      91, 92, 93, 95, 96, 97, 98, 99, // leads & clients
      100, 101, 102, 103,             // meetings
      104, 105,                       // documents
      108, 110,                       // policies
    };

    final managerAllowedSlugs = <String>{
      'view_profile_details', 'edit_profile_info', 'change_avatar', 'view_address', 'view_bank_details', 'view_documents', 'upload_documents', 'zoom_preview_document',
      'view_attendance_screen', 'check_in_check_out', 'view_attendance_history', 'request_regularization', 'approve_regularization', 'view_team_attendance', 'export_attendance',
      'view_leave_dashboard', 'apply_for_leave', 'cancel_leave', 'view_leave_balance', 'approve_reject_leave', 'view_team_leaves', 'view_leave_policy',
      'view_employee_directory', 'view_my_team',
      'view_tasks', 'create_task', 'edit_task', 'assign_task', 'daily_task_update', 'view_projects',
      'view_departments', 'view_designations',
      'view_my_salary', 'download_payslip',
      'view_assets', 'view_my_assets',
      'view_leads', 'add_lead', 'edit_lead', 'assign_sales_team', 'update_lead_status', 'view_clients', 'create_client', 'edit_client',
      'view_meetings', 'schedule_meeting', 'edit_reschedule_meeting', 'add_meeting_notes',
      'browse_document_folders', 'read_compliance_policies',
      'view_holidays', 'view_announcements',
      'view_attendance_reports', 'view_leave_reports', 'export_reports',
      'view_shifts'
    };

    // HR Manager IDs (Full staff, leave, attendance, shift, payroll, and asset admin)
    final hrAllowedIds = <int>{
      33, 34, 35, 36, 37, 38, 39, 40, 41, 42, // full profile
      43, 44, 45, 46, 47, 48, 49,             // full attendance
      50, 51, 52, 53, 54, 55, 56,             // full leave
      57, 58, 59, 60, 61, 62, 63,             // full employee management
      64, 65, 66, 68, 69, 70,                 // tasks
      74, 75, 76, 77, 78, 79, 80, 81,         // full departments & design
      82, 83, 84, 85,                         // full payroll
      86, 87, 88, 89, 90,                     // full assets
      97, 98,                                 // clients view
      100, 101, 102, 103,                     // meetings
      104, 105, 106, 107,                     // full documents
      108, 109, 110, 111,                     // full policies
      112, 113, 114,                          // roles list & edit
    };

    final hrDisallowedSlugs = <String>{
      'delete_role', // reserve delete role for Super Admin
    };

    final updated = tempPermissionGroups.map((group) {
      final updatedPerms = group.permissions.map((p) {
        bool shouldGrant = false;
        final pSlug = p.key.toLowerCase().trim();
        final pId = p.id;

        if (isManager) {
          if (pId != null && managerAllowedIds.contains(pId)) {
            shouldGrant = true;
          } else if (managerAllowedSlugs.contains(pSlug)) {
            shouldGrant = true;
          }
        } else if (isHr) {
          if (pId != null && hrAllowedIds.contains(pId)) {
            shouldGrant = true;
          } else if (!hrDisallowedSlugs.contains(pSlug)) {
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
