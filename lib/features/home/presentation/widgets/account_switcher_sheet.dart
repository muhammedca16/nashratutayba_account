import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_colors.dart';
import '../../../../core/helpers/validators.dart';
import '../../../../core/services/saved_accounts_service.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/primary_textfield.dart';
import '../../../authentication/providers/auth_controller.dart';
import '../../../authentication/providers/current_user_provider.dart';

class AccountSwitcherSheet extends ConsumerStatefulWidget {
  const AccountSwitcherSheet({super.key});

  @override
  ConsumerState<AccountSwitcherSheet> createState() =>
      _AccountSwitcherSheetState();
}

class _AccountSwitcherSheetState extends ConsumerState<AccountSwitcherSheet> {
  final _service = SavedAccountsService();
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  List<SavedAccount> _accounts = [];
  bool _loadingAccounts = true;
  bool _showLoginForm = false;
  SavedAccount? _targetSavedAccount;
  bool _isSubmitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loadAccounts() async {
    final list = await _service.getAccounts();
    if (!mounted) return;
    setState(() {
      _accounts = list;
      _loadingAccounts = false;
    });
  }

  void _openLoginForSaved(SavedAccount account) {
    _emailController.text = account.email;
    _passwordController.clear();
    setState(() {
      _targetSavedAccount = account;
      _showLoginForm = true;
      _errorText = null;
    });
  }

  void _openNewAccountLogin() {
    _emailController.clear();
    _passwordController.clear();
    setState(() {
      _targetSavedAccount = null;
      _showLoginForm = true;
      _errorText = null;
    });
  }

  Future<void> _submitSwitch() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    try {
      await ref
          .read(authControllerProvider.notifier)
          .signIn(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = e.toString();
        _isSubmitting = false;
      });
    }
  }

  Future<void> _removeAccount(SavedAccount account) async {
    await _service.removeAccount(account.uid);
    await _loadAccounts();
  }

  @override
  Widget build(BuildContext context) {
    final activeUid = ref.watch(currentUserProvider)?.uid ?? '';

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.82,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    if (_showLoginForm)
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: const Icon(Icons.arrow_back_rounded),
                        onPressed: _isSubmitting
                            ? null
                            : () {
                                setState(() {
                                  _showLoginForm = false;
                                  _errorText = null;
                                });
                              },
                      ),
                    if (_showLoginForm) const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _showLoginForm
                                ? (_targetSavedAccount != null
                                      ? "Switch to ${_targetSavedAccount!.name}"
                                      : "Sign In Another Account")
                                : "Switch Account",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _showLoginForm
                                ? "Enter password to switch immediately"
                                : "Tap an account to switch or add another",
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                if (_showLoginForm)
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        if (_targetSavedAccount == null) ...[
                          PrimaryTextField(
                            controller: _emailController,
                            label: "Email",
                            keyboardType: TextInputType.emailAddress,
                            prefixIcon: Icons.email_outlined,
                            validator: Validators.email,
                          ),
                          const SizedBox(height: 14),
                        ] else ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceMuted,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.email_outlined,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _targetSavedAccount!.email,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        PrimaryTextField(
                          controller: _passwordController,
                          label: "Password",
                          obscureText: true,
                          prefixIcon: Icons.lock_outline,
                          validator: Validators.password,
                        ),
                        if (_errorText != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.dangerLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _errorText!,
                              style: const TextStyle(
                                color: AppColors.danger,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        PrimaryButton(
                          text: _isSubmitting
                              ? "Switching..."
                              : "Switch Account",
                          icon: Icons.swap_horiz_rounded,
                          isLoading: _isSubmitting,
                          onPressed: _isSubmitting ? null : _submitSwitch,
                        ),
                      ],
                    ),
                  )
                else if (_loadingAccounts)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  if (_accounts.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        "No saved accounts yet.",
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _accounts.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final account = _accounts[index];
                        final isActive = account.uid == activeUid;

                        return Material(
                          color: isActive
                              ? AppColors.primaryLight.withValues(alpha: 0.45)
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: isActive
                                ? () => Navigator.pop(context)
                                : () => _openLoginForSaved(account),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isActive
                                      ? AppColors.primary
                                      : AppColors.border,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      gradient: account.logoUrl.isEmpty
                                          ? const LinearGradient(
                                              colors: [
                                                AppColors.primary,
                                                AppColors.accentRed,
                                              ],
                                            )
                                          : null,
                                      color: account.logoUrl.isNotEmpty
                                          ? AppColors.surface
                                          : null,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: account.logoUrl.isNotEmpty
                                        ? Image.network(
                                            account.logoUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                const Icon(
                                                  Icons.account_balance_rounded,
                                                  color: AppColors.primary,
                                                  size: 20,
                                                ),
                                          )
                                        : const Icon(
                                            Icons.account_balance_rounded,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          account.name.isEmpty
                                              ? account.email
                                              : account.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          account.email,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (isActive)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.successLight,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Text(
                                        "Active",
                                        style: TextStyle(
                                          color: AppColors.success,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    )
                                  else
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(
                                            minWidth: 28,
                                            minHeight: 28,
                                          ),
                                          tooltip: "Remove saved account",
                                          icon: const Icon(
                                            Icons.close_rounded,
                                            size: 18,
                                            color: AppColors.textSecondary,
                                          ),
                                          onPressed: () =>
                                              _removeAccount(account),
                                        ),
                                        const Icon(
                                          Icons.chevron_right_rounded,
                                          color: AppColors.primary,
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _openNewAccountLogin,
                          icon: const Icon(Icons.add_rounded, size: 19),
                          label: const Text("Add / Sign In Account"),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        context.push('/signup');
                      },
                      child: const Text("Create New Institution"),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
