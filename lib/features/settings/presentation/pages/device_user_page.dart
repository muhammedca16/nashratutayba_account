import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/local_user_service.dart';

class DeviceUserPage extends ConsumerStatefulWidget {
  const DeviceUserPage({super.key});

  @override
  ConsumerState<DeviceUserPage> createState() => _DeviceUserPageState();
}

class _DeviceUserPageState extends ConsumerState<DeviceUserPage> {
  final _controller = TextEditingController();

  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _controller.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Enter your name")));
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

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            const Text(
              "Enter your name. This name will appear when you add transactions.",
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 30),

            TextField(
              controller: _controller,

              decoration: const InputDecoration(
                labelText: "Your Name",

                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: _saving ? null : _save,

                child: _saving
                    ? const CircularProgressIndicator()
                    : const Text("Continue"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
