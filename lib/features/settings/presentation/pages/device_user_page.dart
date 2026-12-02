import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_colors.dart';
import '../../../../core/services/local_user_service.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/primary_textfield.dart';

class DeviceUserPage extends ConsumerStatefulWidget {
  const DeviceUserPage({super.key});

  @override
  ConsumerState<DeviceUserPage> createState() => _DeviceUserPageState();
}

class _DeviceUserPageState extends ConsumerState<DeviceUserPage> {
  final _controller = TextEditingController();

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    final name = await LocalUserService().getName();
    if (!mounted) return;
    if (name != null && name.isNotEmpty) {
      _controller.text = name;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _controller.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter your name")),
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    await LocalUserService().saveName(name);

    if (!mounted) return;

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Set User Name")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppColors.ledgerGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.badge_outlined, color: Colors.white),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      "Enter your name. This name will appear when you add transactions.",
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  PrimaryTextField(
                    controller: _controller,
                    label: "Your Name",
                    hint: "Enter operator name",
                    prefixIcon: Icons.person_outline,
                  ),
                  const SizedBox(height: 22),
                  PrimaryButton(
                    text: "Continue",
                    icon: Icons.check_circle_outline,
                    isLoading: _saving,
                    onPressed: _saving ? null : _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
