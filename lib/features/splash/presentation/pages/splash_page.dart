import 'package:flutter/material.dart';
import 'package:institution_account/core/widgets/primary_button.dart';
import 'package:institution_account/core/widgets/primary_textfield.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Widget Test"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            PrimaryTextField(
              controller: emailController,
              label: "Email",
              prefixIcon: Icons.email_outlined,
            ),
            const SizedBox(height: 20),
            PrimaryTextField(
              controller: passwordController,
              label: "Password",
              obscureText: true,
              prefixIcon: Icons.lock_outline,
            ),
            const SizedBox(height: 30),
            PrimaryButton(
              text: "Login",
              icon: Icons.login,
              onPressed: () {
                debugPrint(emailController.text);
                debugPrint(passwordController.text);
              },
            ),
          ],
        ),
      ),
    );
  }
}