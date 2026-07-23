import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:institution_account/models/program_model.dart';

class ProgramCard extends StatelessWidget {
  final ProgramModel program;

  const ProgramCard({
    super.key,
    required this.program,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
  context.push('/program/${program.id}');
},
      child: Card(
        elevation: 3,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                program.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
      
              const SizedBox(height: 12),
      
              Text(
                program.description,
                style: const TextStyle(
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}