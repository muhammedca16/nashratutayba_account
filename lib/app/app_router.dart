import 'package:go_router/go_router.dart';
import 'package:institution_account/features/home/presentation/pages/home_page.dart';
import 'package:institution_account/features/home/presentation/pages/recent_transactions_page.dart';
import 'package:institution_account/features/institution/presentation/pages/institution_settings_page.dart';
import 'package:institution_account/features/programs/presentation/pages/add_program_page.dart';
import 'package:institution_account/features/programs/presentation/pages/programs_page.dart';
import 'package:institution_account/features/programs/presentation/program_details_page.dart';
import 'package:institution_account/features/report/presentation/page/add_report.dart';
import 'package:institution_account/features/report/presentation/page/report_page.dart';
import 'package:institution_account/features/settings/presentation/pages/device_user_page.dart';
import 'package:institution_account/features/transactions/presentation/pages/transactions_page.dart';
import 'package:institution_account/features/users/presentation/pages/add_edit_user_page.dart';
import 'package:institution_account/features/users/presentation/pages/users_page.dart';
import 'package:institution_account/models/report_model.dart';
import 'package:institution_account/models/user_model.dart';
import '../features/authentication/presentation/pages/login_page.dart';
import '../features/authentication/presentation/pages/signup_page.dart';
import '../features/authentication/presentation/pages/forgot_password_page.dart';
import 'package:institution_account/features/authentication/presentation/pages/auth_gate.dart';
import 'package:institution_account/features/transactions/models/transaction_type.dart';
import 'package:institution_account/features/transactions/presentation/pages/add_transaction_page.dart';
import 'package:institution_account/models/transaction_model.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const AuthGate()),
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/signup', builder: (context, state) => const SignupPage()),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(path: '/home', builder: (context, state) => const HomePage()),
    GoRoute(
      path: '/device-user',
      builder: (context, state) => const DeviceUserPage(),
    ),
    GoRoute(
      path: '/add-program',
      builder: (context, state) => const AddProgramPage(),
    ),
    GoRoute(
      path: '/programs',
      builder: (context, state) => const ProgramsPage(),
    ),
    GoRoute(
      path: '/program/:id',
      builder: (context, state) {
        final programId = state.pathParameters['id']!;

        return ProgramDetailsPage(programId: programId);
      },
    ),
    GoRoute(
      path: '/add-transaction',
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>;

        return AddTransactionPage(
          programId: data['programId'] as String,
          programName: data['programName'] as String,
          type: data['type'] as TransactionType,
          transaction: data['transaction'] as TransactionModel?,
        );
      },
    ),
    GoRoute(
      path: '/transactions/:id',
      builder: (context, state) {
        final programId = state.pathParameters['id']!;

        return TransactionsPage(programId: programId);
      },
    ),
    GoRoute(
      path: '/recent-transactions',
      builder: (context, state) => const RecentTransactionsPage(),
    ),
    GoRoute(path: '/users', builder: (context, state) => const UsersPage()),
    GoRoute(
      path: '/add-user',
      builder: (context, state) {
        final user = state.extra as UserModel?;
        return AddEditUserPage(user: user);
      },
    ),
    GoRoute(
      path: '/institution-settings',
      builder: (context, state) => const InstitutionSettingsPage(),
    ),
    GoRoute(
      path: '/upsert-report',
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>;
        final programId = data['programId'] as String;
        final programName = data['programName'] as String;
        final report =
            data['report'] as ReportModel?; // Optional: null if adding

        return UpsertReportScreen(
          programId: programId,
          programName: programName,
          report: report,
        );
      },
    ),

    // REPORTS LIST ROUTE
    GoRoute(
      path: '/report',
      builder: (context, state) {
        // Safely extract the extra map passed from DashboardActionCard
        final extra = (state.extra as Map<String, dynamic>?) ?? {};

        return ReportScreen(
          programId: extra['programId']?.toString() ?? '',
          programName: extra['programName']?.toString() ?? 'Report',
        );
      },
    ),
  ],
);
