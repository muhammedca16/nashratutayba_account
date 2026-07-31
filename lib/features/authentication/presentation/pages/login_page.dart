import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:institution_account/core/helpers/validators.dart';

import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/primary_textfield.dart';
import '../widgets/auth_footer.dart';
import '../widgets/auth_header.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_controller.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();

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
                const SizedBox(height: 50),

                const AuthHeader(
                  title: "Institution Account",
                  subtitle: "Manage Institution Programs & Accounts",
                ),

                const SizedBox(height: 40),

                PrimaryTextField(
                  controller: _email,
                  label: "Email",
                  prefixIcon: Icons.email_outlined,
                  validator: Validators.email,
                ),

                const SizedBox(height: 20),

                PrimaryTextField(
                  controller: _password,
                  label: "Password",
                  obscureText: true,
                  prefixIcon: Icons.lock_outline,
                  validator: Validators.password,
                ),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      context.push('/forgot-password');
                    },
                    child: const Text("Forgot Password?"),
                  ),
                ),

                const SizedBox(height: 20),

                PrimaryButton(
                  text: loading ? "Logging in..." : "Login",
                  icon: Icons.login,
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

                            if (!mounted) return;

                            context.go('/home');
                          } catch (e) {
                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          }
                        },
                ),

                const SizedBox(height: 30),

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
