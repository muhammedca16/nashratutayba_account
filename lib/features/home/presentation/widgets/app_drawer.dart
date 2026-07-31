import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          children: [
            const DrawerHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.account_balance, size: 50),
                  SizedBox(height: 16),
                  Text(
                    "Institution Account",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            ListTile(
              leading: const Icon(Icons.home),
              title: const Text("Dashboard"),
              onTap: () {
                context.pop();
              },
            ),

            ListTile(
              leading: const Icon(Icons.folder),
              title: const Text("Programs"),
              onTap: () {
                context.pop();
                context.push('/add-programs');
              },
            ),

            ListTile(
              leading: const Icon(Icons.people),
              title: const Text("Users"),
              onTap: () {
                context.pop();
                context.push('/users');
              },
            ),

            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Institution Settings"),
              onTap: () {
                context.pop();
                context.push('/institution-settings');
              },
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout", style: TextStyle(color: Colors.red)),
              onTap: () {
                // We'll implement logout in the next lesson.
              },
            ),
          ],
        ),
      ),
    );
  }
}
