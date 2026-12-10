import '../models/language_model.dart';
import 'app_text_constants.dart';

class AppConstants {
  static String appName = "Office Management";
  //static String baseUrl = "https://yellowgreen-stork-427223.hostingersite.com";
  static String baseUrl = "https://attendance.digiemperor.com";
  static String imageBaseUrl = "https://beige-stingray-620454.hostingersite.com/storage";
  static String apiToken = "13|DjgMQyQlZyUELVdhjCWuNvZxZHJhD8twF0ovZxDJ877bcfb4"; // Temporarily set for debugging
  static const String googleMapsKey = 'AIzaSyAH2m4kQwGljzCxdDdy7JrnKTDKCgFZU_A';
  static const String fontFamily = 'Poppins';
  static const String defaultTag = 'PCB_APP'; // default tag for log checking

  static const bool isHandleInternetScreen = true;
  static const bool isHandleErrorScreen = false;
  static const bool handleError = true; // manages logic-level error flow.
  static const bool showToaster = false; // manages UI-level notifications.
  
  static List<Language> languages = [
    Language(code: 'en_US', name: AppTextConstants.english, nativeName: 'English', symbol: 'en', flag: '🇺🇸'),
    Language(code: 'hi_IN', name: AppTextConstants.hindi, nativeName: 'हिंदी', symbol: 'hi', flag: '🇮🇳'),
    Language(code: 'mr_IN', name: AppTextConstants.marathi, nativeName: 'मराठी', symbol: 'mr', flag: '🇮🇳'),
    Language(code: 'gu_IN', name: AppTextConstants.gujarati, nativeName: 'ગુજરાતી', symbol: 'gu', flag: '🇮🇳'),
  ];

  // API base URLs
  static  String imageUrl = baseUrl;

  // API endpoints
  static const String sendOtpUrl = '/api/auth/send-otp';
  static const String resendOtpUrl = '/api/auth/resend-login-otp';
  static const String verifyLoginOtpUrl = '/api/auth/verify-login-otp';
  static const String registerSendOtpUrl = '/api/auth/register/send-otp';
  static const String plansListUrl = '/api/plans/list';
  static const String createSubscriptionUrl = '/api/v1/subscriptions';
  static const String verifyPaymentUrl = '/api/v1/subscriptions/verify-payment';
  static const String currentSubscriptionUrl = '/api/v1/subscriptions/current';
  static const String subscriptionsHistoryUrl = '/api/v1/subscriptions';
  static const String logoutUrl = '/api/v1/auth/logout';
  static const String adminLogoutUrl = '/api/admin/logout';
  static const String profileUrl = '/api/v1/auth/me';
  static const String updateProfileUrl = '/api/v1/auth/profile/update';
  static const String userSignupUrl = '/api/user_signup';
  static const String adminSignupUrl = '/api/admin/signup';
  static const String adminLoginUrl = '/api/admin/login';
  static const String adminForgotPasswordUrl = '/api/admin/forgot-password';
  static const String adminResetPasswordUrl = '/api/admin/reset-password';
  static const String adminUpdatePasswordUrl = '/api/admin/update-password';
  static const String adminProfileUrl = '/api/admin/profile';
  static const String adminUpdateProfileUrl = '/api/admin/update-profile';
  static const String adminDocumentsUrl = '/api/admin/documents';
  static String adminDeleteDocumentUrl(dynamic id) => '$adminDocumentsUrl/$id';
  static const String adminClientsUrl = '/api/admin/clients';
  static const String adminClientsSearchUrl = '/api/admin/clients/search';
  static String adminClientDetailUrl(dynamic id) => '$adminClientsUrl/$id';
  static String adminClientProjectsUrl(dynamic id) => '$adminClientsUrl/$id/projects';
  static String adminClientCommunicationsUrl(dynamic id) => '$adminClientsUrl/$id/communications';
  static String adminClientCommunicationDetailUrl(dynamic clientId, dynamic communicationId) =>
      '$adminClientsUrl/$clientId/communications/$communicationId';
  static const String adminLeadsUrl = '/api/admin/leads';
  static const String adminLeadsSearchUrl = '/api/admin/leads/search';
  static const String employeeLeadsUrl = '/api/employee/leads';
  static const String employeeLeadsSearchUrl = '/api/employee/leads/search';
  static String employeeLeadDetailUrl(dynamic id) => '$employeeLeadsUrl/$id';
  static const String employeeSalesEmployeesUrl = '$employeeLeadsUrl/sales-employees';
  static String employeeAssignLeadUrl(dynamic id) => '$employeeLeadsUrl/$id/assign';
  static String employeeLeadStatusUrl(dynamic id) => '$employeeLeadsUrl/$id/status';
  static String employeeLeadReminderUrl(dynamic id) => '$employeeLeadsUrl/$id/reminder';
  static String adminLeadDetailUrl(dynamic id) => '$adminLeadsUrl/$id';
  static String adminLeadProjectsUrl(dynamic id) => '$adminLeadsUrl/$id/projects';
  static String adminAssignLeadUrl(dynamic id) => '$adminLeadsUrl/$id/assign';
  static const String adminSalesEmployeesUrl = '$adminLeadsUrl/sales-employees';
  static String adminSalesEmployeeLeadDetailsUrl(dynamic id) => '$adminSalesEmployeesUrl/$id';
  static const String facebookAuthorizationUrl = '/api/facebook/authorization-url';
  static const String leadIntegrationsStatusUrl = '/api/admin/lead-integrations/status';
  static const String adminLeadStatusesUrl = '/api/admin/lead-statuses';
  static String adminLeadStatusDetailUrl(dynamic id) => '$adminLeadStatusesUrl/$id';
  static const String adminLeadSourcesUrl = '/api/admin/lead-sources';
  static String adminLeadSourceDetailUrl(dynamic id) => '$adminLeadSourcesUrl/$id';
  static const String adminDashboardUrl = '/api/admin/dashboard';
  static const String adminUpcomingBirthdaysUrl = '/api/admin/birthdays/upcoming';
  static const String adminEmployeesUrl = '/api/admin/employees';
  static const String adminCountriesUrl = '/api/admin/countries';
  static String adminStatesUrl(dynamic countryId) => '/api/admin/states?country_id=$countryId&per_page=100';
  static String adminCitiesUrl(dynamic stateId) => '/api/admin/cities?state_id=$stateId&per_page=500';
  static const String adminEmployeeSearchUrl = '/api/admin/employees/search';
  static const String adminAllUsersUrl = '/api/admin/employees/all-users';
  static const String adminManagersUrl = '/api/admin/managers';
  static String adminEmployeeUrl(dynamic id) => '$adminEmployeesUrl/$id';
  static const String adminLeaveRequestsUrl = '/api/admin/leave-requests';
  static const String adminEmployeeLeavesUrl = '/api/admin/employees/leaves';
  static const String adminLeaveReportsUrl = '/api/admin/employees/leave-reports';
  static const String adminLeaveTypesUrl = '/api/admin/leave-types';
  static String adminLeaveRequestDetailsUrl(dynamic id) => '$adminLeaveRequestsUrl/$id';
  static String adminLeaveRequestApproveUrl(dynamic id) => '$adminLeaveRequestsUrl/$id/approve';
  static String adminLeaveRequestRejectUrl(dynamic id) => '$adminLeaveRequestsUrl/$id/reject';
  static const String adminHolidaysUrl = '/api/admin/holidays';
  static const String adminSalariesUrl = '/api/admin/salaries';
  static String adminSalaryEmployeeDetailsUrl(String employeeId) => '$adminSalariesUrl/employee/$employeeId';
  static const String adminSalaryHistoryUrl = '/api/admin/salary-history';
  static const String adminAttendanceUrl = '/api/admin/attendance';
  static const String adminAttendanceCheckInUrl = '/api/admin/attendance/check-in';
  static const String adminAttendanceCheckOutUrl = '/api/admin/attendance/check-out';
  static const String adminAttendanceHistoryUrl = '/api/admin/attendance/history';
  static const String adminPerformanceEmployeesUrl = '/api/admin/performance/employees';
  static String adminEmployeePerformanceDetailUrl(dynamic id) => '$adminPerformanceEmployeesUrl/$id';
  static String adminEmployeePerformanceLeaveUrl(dynamic id) => '$adminPerformanceEmployeesUrl/$id/leave';
  static String adminEmployeePerformanceAttendanceUrl(dynamic id) => '$adminPerformanceEmployeesUrl/$id/attendance';
  static String adminEmployeePerformanceTaskCompletionUrl(dynamic id) => '$adminPerformanceEmployeesUrl/$id/task-completion';
  static String adminEmployeePerformanceTimelySubmissionsUrl(dynamic id) => '$adminPerformanceEmployeesUrl/$id/timely-submissions';
  static String adminEmployeePerformanceQualityUrl(dynamic id) => '$adminPerformanceEmployeesUrl/$id/quality';
  static String adminEmployeePerformanceMessagesUrl(dynamic id) => '$adminPerformanceEmployeesUrl/$id/messages';
  static const String adminNotificationsUrl = '/api/admin/notifications';
  static const String adminNotificationMarkAllReadUrl = '/api/admin/notifications/read-all';
  static String adminNotificationDetailUrl(dynamic id) => '$adminNotificationsUrl/$id';
  static String adminNotificationMarkReadUrl(dynamic id) => '$adminNotificationsUrl/$id/read';
  static const String adminDepartmentsUrl = '/api/admin/departments';
  static String adminDepartmentUrl(dynamic id) => '/api/admin/departments/$id';
  static String adminSearchDepartmentsUrl(String query) => '/api/admin/departments/search?query=$query';
  static String adminDepartmentEmployeesUrl(dynamic departmentId) => '/api/admin/departments/$departmentId/employees';
  static String adminDepartmentEmployeeUrl(dynamic departmentId, dynamic employeeId) => '/api/admin/departments/$departmentId/employees/$employeeId';
  static const String adminDesignationsUrl = '/api/admin/designations';
  static String adminDesignationUrl(dynamic id) => '/api/admin/designations/$id';
  static String adminDesignationEmployeeUrl(dynamic designationId, dynamic employeeId) => '/api/admin/designations/$designationId/employees/$employeeId';
  static const String adminShiftsUrl = '/api/admin/shifts';
  static String adminShiftUrl(dynamic id) => '/api/admin/shifts/$id';
  static const String adminPermissionsUrl = '/api/admin/permissions';
  static const String adminRolesUrl = '/api/admin/roles';
  static String adminRoleUrl(dynamic id) => '/api/admin/roles/$id';
  static String adminSearchRolesUrl(String query) => '/api/admin/roles/search?query=$query';
  static const String adminProjectsUrl = '/api/admin/projects';
  static const String adminSearchProjectsUrl = '/api/admin/projects/search';
  static String adminProjectDetailsUrl(dynamic id) => '$adminProjectsUrl/$id';
  static const String adminWorkingDaysUrl = '/api/admin/working-days';
  static String adminProjectEmployeeUrl(dynamic projectId, dynamic employeeId) =>
      '$adminProjectsUrl/$projectId/employees/$employeeId';
  static const String assignedProjectsUrl = '/api/admin/projects/assigned';
  static String assignedProjectDetailsUrl(dynamic id) => '$assignedProjectsUrl/$id';
  static const String adminTasksUrl = '/api/admin/tasks';
  static String adminTaskDetailUrl(dynamic id) => '$adminTasksUrl/$id';
  static String adminTaskSubtasksUrl(dynamic id) => '$adminTasksUrl/$id/subtasks';
  static String adminTaskStartUrl(dynamic id) => '$adminTasksUrl/$id/start';
  static String adminTaskPauseUrl(dynamic id) => '$adminTasksUrl/$id/pause';
  static String adminTaskStopUrl(dynamic id) => '$adminTasksUrl/$id/stop';
  static String adminTaskCommentsUrl(dynamic id) => '$adminTasksUrl/$id/comments';
  static String adminTaskSubmitForTestingUrl(dynamic id) => '$adminTasksUrl/$id/submit-for-testing';
  static String adminTaskHandoverUrl(dynamic id) => '$adminTasksUrl/$id/handover';
  static const String userLoginUrl = '/api/user_login';
  static const String otpVerifyUrl = '/api/otp_verify';
  static const String documentTemplatesEndpoint = '/api/v1/document-templates/';

  // Shared Preferences keys
  static const String theme = 'theme';
  static const String language = 'language';
  static const String token = 'token';
  static const String userData = 'user_data';
  static const String profileData = 'profile_data';
  static const String isLoggedIn = 'is_logged_in';
  static const String roleId = 'role_id';
  static const String permissionsCache = 'permissions_cache';
  static const String leadsUrl = '/api/v1/leads';
  static String convertLeadToTripUrl(dynamic id) => '/api/v1/leads/$id/convert-to-trip';
  static String getLeadBillUrl(dynamic id) => '/api/v1/leads/$id/bill';
  static const String tripsUrl = '/api/v1/trips';
  static String getTripDetailsUrl(dynamic id) => '/api/v1/trips/$id';
  static const String availableVehiclesUrl = '/api/v1/trips/vehicles/list';
  static const String availableDriversUrl = '/api/v1/trips/drivers/list';
  static String assignVehiclesUrl(dynamic id) => '/api/v1/trips/$id/assign-vehicles';
  static String assignDriversUrl(dynamic id) => '/api/v1/trips/$id/assign-drivers';
  static String updateTripUrl(dynamic id) => '/api/v1/trips/$id';
  static String deleteTripUrl(dynamic id) => '/api/v1/trips/$id';
  static String getTripInvoiceUrl(dynamic id) => '/api/v1/trips/$id/invoice';
  static String removeTripVehicles(dynamic id) => '/api/v1/trips/$id/remove-vehicles';
  static String removeTripDrivers(dynamic id) => '/api/v1/trips/$id/remove-drivers';
  static String updateTripStatusUrl(dynamic id) => '/api/v1/trips/$id/status';
  static String tripPaymentUrl(dynamic id) => '/api/v1/trips/$id/payment';


  static const String createShift = '/api/v1/shifts';
  static const String getShift = '/api/v1/shifts';
  static  String getShiftById(int id) => '/api/v1/shifts/$id';

  // Role Endpoints
  static const String rolesUrl = '/api/v1/roles';
  static const String getRolesUrl = '/api/v1/roles';
  static const String createRoleUrl = '/api/v1/roles';
  static String updateRoleUrl(dynamic id) => '/api/v1/roles/$id';
  static String getRoleByIdUrl(dynamic id) => '/api/v1/roles/$id';

  // Route Endpoints
  static const String routesUrl = '/api/v1/routes';
  static const String createVendorUrl = '/api/v1/vendors';
  static const String getRoutesUrl = '/api/v1/routes';
  static const String createRouteUrl = '/api/v1/routes';
  static String searchRoutesUrl(String query) => '/api/v1/routes/search?query=$query';
  static String updateRouteUrl(dynamic id) => '/api/v1/routes/$id';
  static String getRouteByIdUrl(dynamic id) => '/api/v1/routes/$id';

  // Inventory Endpoints
  static const String inventoryListUrl = '/api/v1/inventories';
  static String inventoryDetailsUrl(int id) => '/api/v1/inventories/$id';
  static String inventoryDeleteUrl(int id) => '/api/v1/inventories/$id?force=1';
  static String inventoryStocksUrl(int id) => '/api/v1/inventories/$id/stocks';
  static String stockInUrl(int id) => '/api/v1/inventories/$id/stock-in';
  static String stockOutUrl(int id) => '/api/v1/inventories/$id/stock-out';




  static const String staffUrl = '/api/v1/staff';
  static const String getStaffUrl = '/api/v1/staff';
  static const String createStaffUrl = '/api/v1/staff';
  static String updateStaffUrl(dynamic id) => '/api/v1/staff/$id';
  static String getStaffDetailsUrl(dynamic id) => '/api/v1/staff/$id';
  static String getStaffDocumentsUrl(dynamic id) => '/api/v1/staff/$id/documents';
  static String uploadStaffDocumentUrl(dynamic id) => '/api/v1/staff/$id/document';
  static String deleteStaffUrl(dynamic id) => '/api/v1/staff/$id';
  static String getStaffPerformanceUrl(dynamic id) => '/api/v1/staff/$id/performance-report';
  static String getStaffAdvancesUrl(dynamic id) => '/api/v1/staff/$id/advances';
  static String recordStaffAdvanceUrl(dynamic id) => '/api/v1/staff/$id/advance';
  static String getStaffSalaryHistoryUrl(dynamic id) => '/api/v1/staff/$id/salary';
  static String paySalaryUrl(dynamic id) => '/api/v1/staff/$id/pay-salary';
  static String getStaffDutyHoursUrl(dynamic id) => '/api/v1/staff/$id/duty-hours';
  static const String attendanceUrl = '/api/v1/attendance';

  // Vehicle Endpoints
  static const String vehiclesUrl = '/api/v1/vehicles';
  static const String getVehiclesUrl = '/api/v1/vehicles';
  static const String getVehicleStatsUrl = '/api/v1/vehicles/stats';
  static String updateVehicleUrl(dynamic id) => '/api/v1/vehicles/$id';
  static String deleteVehicleUrl(dynamic id) => '/api/v1/vehicles/$id';

  // Vehicle Activity Endpoints (Fuel, Service, Repair)
  static String vehicleFuelUrl(dynamic vehicleId) => '/api/v1/vehicles/$vehicleId/activity/fuel';
  static String vehicleServiceUrl(dynamic vehicleId) => '/api/v1/vehicles/$vehicleId/activity/service';
  static String vehicleRepairUrl(dynamic vehicleId) => '/api/v1/vehicles/$vehicleId/activity/repair';
  static String vehicleDocumentsUrl(dynamic vehicleId) => '/api/v1/vehicles/$vehicleId/documents';
  static String vehicleTimelineUrl(dynamic vehicleId) => '/api/v1/vehicles/$vehicleId/timeline';
  static String vehicleServiceDetailsUrl(dynamic vehicleId, dynamic serviceId) => '/api/v1/vehicles/$vehicleId/activity/service/$serviceId';
  static String vehicleRepairDetailsUrl(dynamic vehicleId, dynamic repairId) => '/api/v1/vehicles/$vehicleId/activity/repair/$repairId';
  static String vehicleServicePaymentUrl(dynamic vehicleId, dynamic serviceId) => '/api/v1/vehicles/$vehicleId/activity/service/$serviceId/payment';
  static String vehicleRepairPaymentUrl(dynamic vehicleId, dynamic repairId) => '/api/v1/vehicles/$vehicleId/activity/repair/$repairId/payment';

  static String getFileUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    return '$baseUrl/storage/$path';
  }





  // Vehicle Type Endpoints
  static const String vehicleTypesUrl = '/api/v1/vehicle-types';
  static const String getVehicleTypesUrl = '/api/v1/vehicle-types';
  static String getVehicleTypesPagedUrl(int page) => '/api/v1/vehicle-types?page=$page&per_page=10';
  static String searchVehicleTypesUrl(String query, int page) => '/api/v1/vehicle-types/search?q=$query&page=$page&per_page=10';
  static String updateVehicleTypeUrl(dynamic id) => '/api/v1/vehicle-types/$id';
  static String deleteVehicleTypeUrl(dynamic id) => '/api/v1/vehicle-types/$id';


}
