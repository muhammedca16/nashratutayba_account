import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:institution_account/models/program_model.dart';

class ProgramSearch extends StatefulWidget {
  final List<ProgramModel> programs;

  const ProgramSearch({super.key, required this.programs});

  @override
  State<ProgramSearch> createState() => _ProgramSearchState();
}

class _ProgramSearchState extends State<ProgramSearch> {
  final controller = TextEditingController();

  List<ProgramModel> filtered = [];

  @override
  void initState() {
    super.initState();
    filtered = widget.programs;
  }

  void search(String value) {
    setState(() {
      if (value.trim().isEmpty) {
        filtered = widget.programs;
      } else {
        filtered = widget.programs.where((program) {
          return program.name.toLowerCase().contains(value.toLowerCase());
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final showResults = controller.text.trim().isNotEmpty;

    return Column(
      children: [
        TextField(
          controller: controller,
          onChanged: search,
          decoration: InputDecoration(
            hintText: "Search programs...",
            hintStyle: TextStyle(color: Colors.grey.shade500),
            prefixIcon: Icon(Icons.search_rounded, color: Colors.grey.shade600),
            suffixIcon: showResults
                ? IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      controller.clear();

                      setState(() {
                        filtered = widget.programs;
                      });
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.grey.shade100,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ),

        if (showResults) ...[
          const SizedBox(height: 10),

          Container(
            constraints: const BoxConstraints(maxHeight: 260),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .05),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: filtered.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: Colors.grey.shade200),
              itemBuilder: (context, index) {
                final program = filtered[index];

                return ListTile(
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primaryContainer,
                    child: Icon(
                      Icons.folder_outlined,
                      size: 18,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  title: Text(
                    program.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    "Balance ₹${program.balance.toStringAsFixed(0)}",
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                  ),
                  onTap: () {
                    controller.clear();

                    setState(() {
                      filtered = widget.programs;
                    });

                    context.push('/program/${program.id}');
                  },
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
