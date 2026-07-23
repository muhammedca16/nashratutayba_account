import 'package:go_router/go_router.dart';
import 'package:institution_account/features/home/presentation/pages/home_page.dart';
import 'package:institution_account/features/programs/presentation/pages/add_program_page.dart';
import 'package:institution_account/features/programs/presentation/program_details_page.dart';
import 'package:institution_account/features/transactions/presentation/pages/transactions_page.dart';
import '../features/authentication/presentation/pages/login_page.dart';
import '../features/authentication/presentation/pages/signup_page.dart';
import '../features/authentication/presentation/pages/forgot_password_page.dart';
import 'package:institution_account/features/authentication/presentation/pages/auth_gate.dart';
import 'package:institution_account/features/transactions/models/transaction_type.dart';
import 'package:institution_account/features/transactions/presentation/pages/add_transaction_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
  path: '/',
  builder: (context, state) => const AuthGate(),
),

    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),

    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupPage(),
    ),

    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(
  path: '/home',
  builder: (context, state) => const HomePage(),
),
GoRoute(
  path: '/add-program',
  builder: (context, state) => const AddProgramPage(),
),
GoRoute(
  path: '/program/:id',
  builder: (context, state) {
    final programId = state.pathParameters['id']!;

    return ProgramDetailsPage(
      programId: programId,
    );
  },
),
GoRoute(
  path: '/add-transaction',
  builder: (context, state) {
    final data = state.extra as Map<String, dynamic>;

    return AddTransactionPage(
      programId: data['programId'] as String,
      type: data['type'] as TransactionType,
    );
  },
),
GoRoute(
  path: '/transactions/:id',
  builder: (context, state) {
    final programId = state.pathParameters['id']!;

    return TransactionsPage(
      programId: programId,
    );
  },
),
  ],
);