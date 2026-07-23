import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:institution_account/features/home/presentation/widgets/program_carousel.dart';
import 'package:institution_account/features/home/presentation/widgets/quick_actions.dart';
import 'package:institution_account/features/programs/providers/program_provider.dart';

import '../widgets/home_header.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref)
   {
    final programsAsync = ref.watch(programProvider);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
  children: [
    const HomeHeader(),

    programsAsync.when(
      data: (programs) {
        if (programs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Text("No programs found"),
          );
        }

        return ProgramCarousel(
          programs: programs,
        );
      },

      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: CircularProgressIndicator(),
      ),

      error: (error, stack) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text(error.toString()),
      ),
    ),

    const SizedBox(height: 20),

    QuickActions(
  onProgramsTap: () {
    context.push('/add-program');
  },
),

    const SizedBox(height: 25),
  ],
)
        ),
      ),
    );
  }
}