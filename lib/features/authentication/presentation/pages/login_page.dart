import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:institution_account/app/app_colors.dart';
import 'package:institution_account/core/helpers/validators.dart';

import '../../../../core/services/saved_accounts_service.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/primary_textfield.dart';
import '../../providers/auth_controller.dart';
import '../widgets/auth_footer.dart';
import '../widgets/auth_header.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  List<SavedAccount> _savedAccounts = [];

  @override
  void initState() {
    super.initState();
    _loadSavedAccounts();
  }

  Future<void> _loadSavedAccounts() async {
    final accounts = await SavedAccountsService().getAccounts();
    if (!mounted) return;
    setState(() {
      _savedAccounts = accounts;
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 36),
                const AuthHeader(
                  title: "Institution Account",
                  subtitle: "Manage Institution Programs & Accounts",
                ),
                const SizedBox(height: 28),
                if (_savedAccounts.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Saved Accounts",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 50,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _savedAccounts.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final account = _savedAccounts[index];
                        final selected = _email.text.trim() == account.email;

                        return ActionChip(
                          avatar: const Icon(
                            Icons.account_balance_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          backgroundColor: selected
                              ? AppColors.primaryLight
                              : AppColors.surface,
                          side: BorderSide(
                            color: selected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                          label: Text(
                            account.name.isNotEmpty
                                ? account.name
                                : account.email,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            ),
                          ),
                          onPressed: () {
                            setState(() {
                              _email.text = account.email;
                            });
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      PrimaryTextField(
                        controller: _email,
                        label: "Email",
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: Icons.email_outlined,
                        validator: Validators.email,
                      ),
                      const SizedBox(height: 16),
                      PrimaryTextField(
                        controller: _password,
                        label: "Password",
                        obscureText: true,
                        prefixIcon: Icons.lock_outline,
                        validator: Validators.password,
                      ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            context.push('/forgot-password');
                          },
                          child: const Text("Forgot Password?"),
                        ),
                      ),
                      const SizedBox(height: 10),
                      PrimaryButton(
                        text: loading ? "Logging in..." : "Login",
                        icon: Icons.login,
                        isLoading: loading,
                        onPressed: loading
                            ? null
                            : () async {
                                if (!_formKey.currentState!.validate()) {
                                  return;
                                }

                                try {
                                  await ref
                                      .read(authControllerProvider.notifier)
                                      .signIn(
                                        email: _email.text.trim(),
                                        password: _password.text.trim(),
                                      );

                                  if (!context.mounted) return;

                                  context.go('/home');
                                } catch (e) {
                                  if (!context.mounted) return;

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(e.toString())),
                                  );
                                }
                              },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AuthFooter(
                  text: "New Institution? ",
                  buttonText: "Create Account",
                  onPressed: () {
                    context.push('/signup');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
