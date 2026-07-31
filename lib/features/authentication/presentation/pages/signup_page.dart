import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:institution_account/core/helpers/validators.dart';

import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/primary_textfield.dart';
import '../widgets/auth_footer.dart';
import '../widgets/auth_header.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_controller.dart';

class SignupPage extends ConsumerStatefulWidget {
  const SignupPage({super.key});

  @override
  ConsumerState<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends ConsumerState<SignupPage> {
  final institutionController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    institutionController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authControllerProvider);
    return Scaffold(
      appBar: AppBar(),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 20),

                const AuthHeader(
                  title: "Create Institution",
                  subtitle:
                      "Register your institution to manage programs and accounts.",
                ),

                const SizedBox(height: 40),

                PrimaryTextField(
                  controller: institutionController,
                  label: "Institution Name",
                  prefixIcon: Icons.account_balance,
                  validator: (value) =>
                      Validators.requiredField(value, "Institution Name"),
                ),

                const SizedBox(height: 20),

                PrimaryTextField(
                  controller: phoneController,
                  label: "Phone Number",
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone,
                  validator: Validators.phone,
                ),

                const SizedBox(height: 20),

                PrimaryTextField(
                  controller: emailController,
                  label: "Email",
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  validator: Validators.email,
                ),

                const SizedBox(height: 20),

                PrimaryTextField(
                  controller: passwordController,
                  label: "Password",
                  obscureText: true,
                  prefixIcon: Icons.lock_outline,
                  validator: Validators.password,
                ),

                const SizedBox(height: 20),

                PrimaryTextField(
                  controller: confirmPasswordController,
                  label: "Confirm Password",
                  obscureText: true,
                  prefixIcon: Icons.lock_outline,
                  validator: (value) => Validators.confirmPassword(
                    value,
                    passwordController.text,
                  ),
                ),

                const SizedBox(height: 30),

                PrimaryButton(
                  text: loading ? "Creating..." : "Create Institution",
                  icon: Icons.business,
                  onPressed: loading
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;

                          try {
                            await ref
                                .read(authControllerProvider.notifier)
                                .signUp(
                                  institutionName: institutionController.text
                                      .trim(),
                                  phone: phoneController.text.trim(),
                                  email: emailController.text.trim(),
                                  password: passwordController.text.trim(),
                                );

                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Account created successfully!"),
                              ),
                            );

                            context.pop(); // Go back to Login
                          } catch (e) {
                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          }
                        },
                ),

                const SizedBox(height: 20),

                AuthFooter(
                  text: "Already have an account? ",
                  buttonText: "Login",
                  onPressed: () {
                    context.pop();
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
