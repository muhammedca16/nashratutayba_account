import 'package:flutter/material.dart';

class RecentTransactionSummaryCard extends StatelessWidget {
  const RecentTransactionSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const Text("Transactions", style: TextStyle(color: Colors.grey)),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const [
                Column(
                  children: [
                    Text("Income", style: TextStyle(color: Colors.green)),
                    SizedBox(height: 6),
                    Text("₹0"),
                  ],
                ),
                Column(
                  children: [
                    Text("Expense", style: TextStyle(color: Colors.red)),
                    SizedBox(height: 6),
                    Text("₹0"),
                  ],
                ),
                Column(
                  children: [Text("Balance"), SizedBox(height: 6), Text("₹0")],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
