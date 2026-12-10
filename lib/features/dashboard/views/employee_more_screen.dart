import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_text.dart';
import '../../tasks/views/tasks_list_screen.dart';
import '../../projects/views/employee_assigned_projects_screen.dart';
import '../../projects/views/employee_project_work_tracking_screen.dart';
import '../../chat/views/chat_list_screen.dart';
import '../../company_profile/views/company_profile_view_screen.dart';

// Employee specific screens
import '../../payroll/bindings/salary_history_binding.dart';
import '../../payroll/views/employee_my_salary_screen.dart';
import '../../tasks/views/employee_projects_for_update_screen.dart';
import '../../compliance/views/compliance_dashboard_screen.dart';
import '../../assets/views/employee_my_assets_screen.dart';
import '../../followup/views/followup_dashboard_screen.dart';
import '../../performance/views/performance_dashboard_screen.dart';
import '../../leads/views/bde_leads_target_screen.dart';
import '../../leads/views/sales_admin_crm_dashboard_screen.dart';
import '../../leads/views/sales_executive_tele_crm_screen.dart';
import '../../clients/views/client_list_screen.dart';
import '../../clients/bindings/clients_binding.dart';
import '../../leave_management/views/manager_leave_dashboard.dart';

import '../../../core/services/permission/permission_service.dart';
import '../../../core/services/permission/permission_constant.dart';

class EmployeeMoreScreen extends StatelessWidget {
  const EmployeeMoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const AppText('More', fontSize: 18, fontWeight: FontWeight.w700),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: Obx(() {
        final p = PermissionService.to;
        final isAdmin = p.hasAdminAccess;

        // 1. My Work items
        final workItems = <Widget>[];
        if (isAdmin ||
            p.isAllowed(PermissionConstant.viewTasks,
                moduleSlug: PermissionConstant.moduleTasksProjects)) {
          workItems.add(_MoreMenuItem(
            icon: Iconsax.task_square,
            title: 'My Tasks',
            subtitle: 'View and update your daily tasks',
            iconColor: AppColors.primaryColor,
            onTap: () => Get.to(() => const TasksListScreen()),
          ));
        }
        if (isAdmin ||
            p.isAllowed(PermissionConstant.viewProjects,
                moduleSlug: PermissionConstant.moduleTasksProjects)) {
          workItems.add(_MoreMenuItem(
            icon: Iconsax.briefcase,
            title: 'Project & Task Workspace',
            subtitle: 'Live work timer, modules, handovers & logs',
            iconColor: const Color(0xFF2563EB),
            onTap: () => Get.to(() => const EmployeeProjectWorkTrackingScreen()),
          ));
          workItems.add(_MoreMenuItem(
            icon: Iconsax.folder_open,
            title: 'Projects',
            subtitle: 'View assigned projects',
            iconColor: Colors.purple,
            onTap: () => Get.to(() => const EmployeeAssignedProjectsScreen()),
          ));
        }
        if (isAdmin ||
            p.isAllowed(PermissionConstant.dailyTaskUpdate,
                moduleSlug: PermissionConstant.moduleTasksProjects)) {
          workItems.add(_MoreMenuItem(
            icon: Iconsax.edit_2,
            title: 'Daily Update',
            subtitle: 'Submit your end of day status',
            iconColor: Colors.orange,
            onTap: () => Get.to(() => const EmployeeProjectsForUpdateScreen()),
          ));
        }
        if (isAdmin ||
            p.isAllowed(PermissionConstant.viewMyPerformance,
                moduleSlug: PermissionConstant.modulePerformanceTargets) ||
            p.isAllowed(PermissionConstant.viewTeamPerformance,
                moduleSlug: PermissionConstant.modulePerformanceTargets)) {
          workItems.add(_MoreMenuItem(
            icon: Iconsax.chart,
            title: 'Performance',
            subtitle: 'View your performance metrics',
            iconColor: Colors.deepPurple,
            onTap: () => Get.to(
                () => PerformanceDashboardScreen(
                  isEmployeeOnly: !isAdmin && !p.isAllowed(PermissionConstant.viewTeamPerformance, moduleSlug: PermissionConstant.modulePerformanceTargets),
                )),
          ));
        }
        if (isAdmin ||
            p.isAllowed(PermissionConstant.viewMeetings,
                moduleSlug: PermissionConstant.moduleMeetingsFollowUps)) {
          workItems.add(_MoreMenuItem(
            icon: Iconsax.call,
            title: 'Followups',
            subtitle: 'Check your pending followups',
            iconColor: Colors.deepOrange,
            onTap: () => Get.to(
                () => const FollowupDashboardScreen(isEmployeeOnly: true)),
          ));
        }
        if (isAdmin ||
            p.isAllowed(PermissionConstant.viewLeaveDashboard,
                moduleSlug: PermissionConstant.moduleLeaveManagement) ||
            p.isAllowed(PermissionConstant.viewTeamLeaves,
                moduleSlug: PermissionConstant.moduleLeaveManagement) ||
            p.isAllowed(PermissionConstant.allEmployeesRequests,
                moduleSlug: PermissionConstant.moduleLeaveManagement) ||
            p.isAllowed(PermissionConstant.approveRejectLeave,
                moduleSlug: PermissionConstant.moduleLeaveManagement)) {
          workItems.add(_MoreMenuItem(
            icon: Iconsax.airplane,
            title: 'Leave Management',
            subtitle: 'View, approve or cancel employee leaves',
            iconColor: Colors.purple,
            onTap: () => Get.to(() => const ManagerLeaveDashboard()),
          ));
        }
        if (isAdmin ||
            p.isSales ||
            p.isAllowed(PermissionConstant.viewLeads,
                moduleSlug: PermissionConstant.moduleClientsLeadsCrm)) {
          workItems.add(_MoreMenuItem(
            icon: Iconsax.briefcase,
            title: 'My Leads & Targets',
            subtitle: 'Track monthly sales target, closed deals & leads',
            iconColor: AppColors.primaryColor,
            onTap: () => Get.to(() => const BdeLeadsTargetScreen()),
          ));
          workItems.add(_MoreMenuItem(
            icon: Iconsax.headphone,
            title: 'Sales Tele-CRM (Executive)',
            subtitle: 'Call queue, follow-up timer, discussion notes & deals',
            iconColor: const Color(0xFF10B981),
            onTap: () => Get.to(() => const SalesExecutiveTeleCrmScreen()),
          ));
        }
        if (isAdmin ||
            p.isAllowed(PermissionConstant.assignSalesTeam,
                moduleSlug: PermissionConstant.moduleClientsLeadsCrm)) {
          workItems.add(_MoreMenuItem(
            icon: Iconsax.chart_2,
            title: 'Sales CRM (Admin View)',
            subtitle: 'Multi-source leads, executive revenue & lead allocation',
            iconColor: const Color(0xFF312E81),
            onTap: () => Get.to(() => const SalesAdminDashboardScreen()),
          ));
        }
        if (isAdmin ||
            p.isAllowed(PermissionConstant.viewClients,
                moduleSlug: PermissionConstant.moduleClientsLeadsCrm)) {
          workItems.add(_MoreMenuItem(
            icon: Iconsax.people,
            title: 'Clients',
            subtitle: 'View and manage client accounts',
            iconColor: const Color(0xFF7C3AED),
            onTap: () => Get.to(() => const ClientListScreen(), binding: ClientsBinding()),
          ));
        }

        // 2. Finance & Communication
        final financeItems = <Widget>[];
        if (isAdmin ||
            p.isAllowed(PermissionConstant.viewMySalary,
                moduleSlug: PermissionConstant.modulePayrollSalary) ||
            p.isAllowed(PermissionConstant.downloadPayslip,
                moduleSlug: PermissionConstant.modulePayrollSalary)) {
          financeItems.add(_MoreMenuItem(
            icon: Iconsax.wallet_money,
            title: 'Salary / Payroll',
            subtitle: 'View payslips and salary details',
            iconColor: Colors.green,
            onTap: () => Get.to(() => const EmployeeMySalaryScreen(),
                binding: SalaryHistoryBinding()),
          ));
        }
        if (isAdmin ||
            p.isAllowed(PermissionConstant.accessTeamChat,
                moduleSlug: PermissionConstant.moduleCommunicationChat)) {
          financeItems.add(_MoreMenuItem(
            icon: Iconsax.message,
            title: 'Chat',
            subtitle: 'Communicate with team and HR',
            iconColor: Colors.teal,
            onTap: () => Get.to(() => const ChatListScreen()),
          ));
        }

        // 3. Company & Resources
        final companyItems = <Widget>[];
        if (isAdmin ||
            p.isAllowed(PermissionConstant.readCompliancePolicies,
                moduleSlug: PermissionConstant.moduleCompanyDocumentsPolicies)) {
          companyItems.add(_MoreMenuItem(
            icon: Iconsax.document_text,
            title: 'Policies',
            subtitle: 'View company rules and guidelines',
            iconColor: AppColors.primaryColor,
            onTap: () => Get.to(() => const ComplianceDashboardScreen()),
          ));
        }
        if (isAdmin ||
            p.isAllowed(PermissionConstant.viewMyAssets,
                moduleSlug: PermissionConstant.moduleAssetsManagement) ||
            p.isAllowed(PermissionConstant.viewAssets,
                moduleSlug: PermissionConstant.moduleAssetsManagement)) {
          companyItems.add(_MoreMenuItem(
            icon: Iconsax.monitor,
            title: 'My Assets',
            subtitle: 'Assets assigned to you',
            iconColor: Colors.pink,
            onTap: () => Get.to(() => const EmployeeMyAssetsScreen()),
          ));
        }
        if (isAdmin ||
            p.isAllowed(PermissionConstant.viewCompanyProfile,
                moduleSlug: PermissionConstant.moduleCompanyDocumentsPolicies)) {
          companyItems.add(_MoreMenuItem(
            icon: Iconsax.building,
            title: 'Company Profile',
            subtitle: 'About the organization',
            iconColor: AppColors.slate500,
            onTap: () => Get.to(() => const CompanyProfileViewScreen()),
          ));
        }

        final hasAnyItems = workItems.isNotEmpty ||
            financeItems.isNotEmpty ||
            companyItems.isNotEmpty;

        if (!hasAnyItems) {
          return const Center(
            child: AppText(
              'No additional features permitted for your role.',
              color: AppColors.textColorSecondary,
              fontSize: 14,
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (workItems.isNotEmpty) ...[
                const AppText(
                  'My Work',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: 16),
                ...workItems,
                const SizedBox(height: 24),
              ],
              if (financeItems.isNotEmpty) ...[
                const AppText(
                  'Finance & Communication',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: 16),
                ...financeItems,
                const SizedBox(height: 24),
              ],
              if (companyItems.isNotEmpty) ...[
                const AppText(
                  'Company & Resources',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: 16),
                ...companyItems,
              ],
            ],
          ),
        );
      }),
    );
  }
}

class _MoreMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;
  final VoidCallback onTap;

  const _MoreMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.slate200),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(title, fontSize: 15, fontWeight: FontWeight.w700),
                  const SizedBox(height: 4),
                  AppText(subtitle, fontSize: 12, color: AppColors.textColorSecondary),
                ],
              ),
            ),
            const Icon(Iconsax.arrow_right_3, size: 18, color: AppColors.slate200),
          ],
        ),
      ),
    );
  }
}

