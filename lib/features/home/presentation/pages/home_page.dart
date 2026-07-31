import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:institution_account/features/home/presentation/widgets/app_drawer.dart';
import 'package:institution_account/features/home/presentation/widgets/home_header.dart';
import 'package:institution_account/features/home/presentation/widgets/program_carousel.dart';
import 'package:institution_account/features/home/presentation/widgets/program_search.dart';
import 'package:institution_account/features/home/presentation/widgets/program_sort_button.dart';
import 'package:institution_account/features/home/presentation/widgets/recent_transaction.dart';
import 'package:institution_account/features/programs/providers/sorted_program_provider.dart';

import '../../../../core/services/local_user_service.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _checkedUser = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkDeviceUser();
    });
  }

  Future<void> _checkDeviceUser() async {
    if (_checkedUser) return;

    _checkedUser = true;

    final name = await LocalUserService().getName();

    if (name == null || name.isEmpty) {
      if (!mounted) return;

      context.push('/device-user');
    }
  }

  @override
  Widget build(BuildContext context) {
    final programsAsync = ref.watch(sortedProgramsProvider);

    return Scaffold(
      drawer: const AppDrawer(),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HomeHeader(),

              const SizedBox(height: 12),

              // ===========================
              // PROGRAMS HEADER
              // ===========================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => context.push('/programs'),
                      child: const Text(
                        "Programs",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const Spacer(),

                    const ProgramSortButton(),

                    const SizedBox(width: 8),

                    IconButton(
                      tooltip: "Add Program",
                      onPressed: () {
                        context.push('/add-program');
                      },
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: programsAsync.when(
                  data: (programs) => ProgramSearch(programs: programs),
                  loading: () => const SizedBox(),
                  error: (_, __) => const SizedBox(),
                ),
              ),

              const SizedBox(height: 20),

              programsAsync.when(
                data: (programs) {
                  if (programs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(
                        child: Text(
                          "No programs found",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    );
                  }

                  return ProgramCarousel(programs: programs);
                },
                loading: () => const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(e.toString()),
                ),
              ),

              const SizedBox(height: 30),

              // ===========================
              // RECENT ACTIVITY
              // ===========================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    const Text(
                      "Recent Activity",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Spacer(),

                    TextButton(
                      onPressed: () {
                        context.push('/recent-transactions');
                      },
                      child: const Text("View All"),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: RecentTransactions(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
