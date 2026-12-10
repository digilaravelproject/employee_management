class PermissionConstant {
  // ── Module Slugs (Matches /api/admin/permissions 18 Modules) ──
  static const String moduleRoleIdentityAccess = 'role_identity_access';
  static const String moduleProfileDocuments = 'profile_documents';
  static const String moduleEmployeeManagement = 'employee_management';
  static const String moduleAttendanceRegularization = 'attendance_regularization';
  static const String moduleShiftManagement = 'shift_management';
  static const String moduleLeaveManagement = 'leave_management';
  static const String moduleTasksProjects = 'tasks_projects';
  static const String modulePerformanceTargets = 'performance_targets';
  static const String moduleDepartmentsDesignations = 'departments_designations';
  static const String modulePayrollSalary = 'payroll_salary';
  static const String moduleClientsLeadsCrm = 'clients_leads_crm';
  static const String moduleMeetingsFollowUps = 'meetings_follow_ups';
  static const String moduleAssetsManagement = 'assets_management';
  static const String moduleHolidaysAnnouncements = 'holidays_announcements';
  static const String moduleReportsAnalytics = 'reports_analytics';
  static const String moduleCompanyDocumentsPolicies = 'company_documents_policies';
  static const String moduleCommunicationChat = 'communication_chat';
  static const String moduleRolesPermissionsRbac = 'roles_permissions_rbac';

  // Legacy module slug aliases pointing to consolidated API module
  static const String moduleDocumentsFolders = moduleCompanyDocumentsPolicies;
  static const String moduleCompanyProfilePolicies = moduleCompanyDocumentsPolicies;

  // ── 1. Role Identity & Portal Access ──
  static const String isManager = 'is_manager';
  static const String isHr = 'is_hr';
  static const String isSales = 'is_sales';
  static const String isAdmin = 'is_admin';

  // ── 2. Profile & Documents ──
  static const String viewProfileDetails = 'view_profile_details';
  static const String editProfileInfo = 'edit_profile_info';
  static const String viewDocuments = 'view_documents';
  static const String uploadDocuments = 'upload_documents';

  // ── 3. Employee Management ──
  static const String viewEmployeeDirectory = 'view_employee_directory';
  static const String viewMyTeam = 'view_my_team';
  static const String viewAllEmployees = 'view_all_employees';
  static const String addNewEmployee = 'add_new_employee';
  static const String editEmployeeDetails = 'edit_employee_details';
  static const String deleteEmployee = 'delete_employee';
  static const String viewSalaryStructure = 'view_salary_structure';
  static const String editSalaryStructure = 'edit_salary_structure';

  // ── 4. Attendance & Regularization ──
  static const String checkInCheckOut = 'check_in_check_out';
  static const String viewAttendanceHistory = 'view_attendance_history';
  static const String requestRegularization = 'request_regularization';
  static const String viewTeamAttendance = 'view_team_attendance';
  static const String approveRegularization = 'approve_regularization';
  static const String manageAllAttendance = 'manage_all_attendance';
  static const String exportAttendance = 'export_attendance';
  static const String viewAttendanceScreen = viewAttendanceHistory; // Alias

  // ── 5. Shift Management ──
  static const String viewShifts = 'view_shifts';
  static const String createShift = 'create_shift';
  static const String editShift = 'edit_shift';
  static const String assignShift = 'assign_shift';
  static const String deleteShift = 'delete_shift';

  // ── 6. Leave Management ──
  static const String viewLeaveDashboard = 'view_leave_dashboard';
  static const String applyForLeave = 'apply_for_leave';
  static const String cancelLeave = 'cancel_leave';
  static const String viewLeaveBalance = 'view_leave_balance';
  static const String viewTeamLeaves = 'view_team_leaves';
  static const String viewTeamLeaveCalendar = 'view_team_leave_calendar';
  static const String approveRejectLeave = 'approve_reject_leave';
  static const String allEmployeesRequests = 'all_employees_requests';
  static const String manageLeavePolicy = 'manage_leave_policy';
  static const String viewLeavePolicy = manageLeavePolicy; // Alias

  // ── 7. Tasks & Projects ──
  static const String viewTasks = 'view_tasks';
  static const String createTask = 'create_task';
  static const String editTask = 'edit_task';
  static const String deleteTask = 'delete_task';
  static const String assignTask = 'assign_task';
  static const String dailyTaskUpdate = 'daily_task_update';
  static const String viewProjects = 'view_projects';
  static const String manageProjects = 'manage_projects';
  static const String createProject = manageProjects; // Alias
  static const String editProject = manageProjects;   // Alias
  static const String deleteProject = manageProjects; // Alias

  // ── 8. Performance & Targets ──
  static const String viewMyPerformance = 'view_my_performance';
  static const String viewTeamPerformance = 'view_team_performance';
  static const String manageSalesTargets = 'manage_sales_targets';

  // ── 9. Departments & Designations ──
  static const String viewDepartments = 'view_departments';
  static const String manageDepartments = 'manage_departments';
  static const String addDepartment = manageDepartments;    // Alias
  static const String editDepartment = manageDepartments;   // Alias
  static const String deleteDepartment = manageDepartments; // Alias
  static const String viewDesignations = 'view_designations';
  static const String manageDesignations = 'manage_designations';
  static const String addDesignation = manageDesignations;    // Alias
  static const String editDesignation = manageDesignations;   // Alias
  static const String deleteDesignation = manageDesignations; // Alias

  // ── 10. Payroll & Salary ──
  static const String viewMySalary = 'view_my_salary';
  static const String downloadPayslip = 'download_payslip';
  static const String manageCompanyPayroll = 'manage_company_payroll';
  static const String processMonthlyPayroll = 'process_monthly_payroll';

  // ── 11. Clients & Leads (CRM) ──
  static const String viewLeads = 'view_leads';
  static const String manageLeads = 'manage_leads';
  static const String addLead = manageLeads;  // Alias
  static const String editLead = manageLeads; // Alias
  static const String deleteLead = 'delete_lead';
  static const String assignSalesTeam = 'assign_sales_team';
  static const String updateLeadStatus = 'update_lead_status';
  static const String viewClients = 'view_clients';
  static const String manageClients = 'manage_clients';
  static const String createClient = manageClients; // Alias
  static const String editClient = manageClients;   // Alias
  static const String deleteClient = 'delete_client';

  // ── 12. Meetings & Follow-ups ──
  static const String viewMeetings = 'view_meetings';
  static const String scheduleMeeting = 'schedule_meeting';
  static const String editRescheduleMeeting = 'edit_reschedule_meeting';
  static const String addMeetingNotes = 'add_meeting_notes';

  // ── 13. Assets Management ──
  static const String viewMyAssets = 'view_my_assets';
  static const String viewAssets = 'view_assets';
  static const String manageAssets = 'manage_assets';
  static const String addNewAsset = manageAssets;     // Alias
  static const String editAssetDetails = manageAssets; // Alias
  static const String assignAssetToStaff = 'assign_asset_to_staff';
  static const String acceptAssetReturn = 'accept_asset_return';

  // ── 14. Holidays, Announcements & Engagement ──
  static const String viewHolidays = 'view_holidays';
  static const String manageHolidays = 'manage_holidays';
  static const String viewAnnouncements = 'view_announcements';
  static const String manageAnnouncements = 'manage_announcements';
  static const String manageHrEngagement = 'manage_hr_engagement';

  // ── 15. Reports & Analytics ──
  static const String viewAttendanceReports = 'view_attendance_reports';
  static const String viewLeaveReports = 'view_leave_reports';
  static const String viewPayrollReports = 'view_payroll_reports';
  static const String exportReports = 'export_reports';

  // ── 16. Company Profile, Documents & Policies ──
  static const String viewCompanyProfile = 'view_company_profile';
  static const String editCompanyProfile = 'edit_company_profile';
  static const String browseDocumentFolders = 'browse_document_folders';
  static const String uploadFolderDocuments = 'upload_folder_documents';
  static const String deleteFolderDocuments = 'delete_folder_documents';
  static const String readCompliancePolicies = 'read_compliance_policies';
  static const String manageCompliancePolicies = 'manage_compliance_policies';
  static const String uploadCompliancePolicies = manageCompliancePolicies; // Alias

  // ── 17. Communication (Chat) ──
  static const String accessTeamChat = 'access_team_chat';

  // ── 18. Roles & Permissions (RBAC) ──
  static const String viewRolesList = 'view_roles_list';
  static const String createNewRole = 'create_new_role';
  static const String editRolePermissions = 'edit_role_permissions';
  static const String deleteRole = 'delete_role';
  static const String assignUserRoles = 'assign_user_roles';
}
