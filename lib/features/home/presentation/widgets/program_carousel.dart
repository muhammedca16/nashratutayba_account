import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:flutter/material.dart';
import 'package:institution_account/models/program_model.dart';

import 'program_card.dart';

class ProgramCarousel extends StatefulWidget {
  final List<ProgramModel> programs;

  const ProgramCarousel({super.key, required this.programs});

  @override
  State<ProgramCarousel> createState() => _ProgramCarouselState();
}

class _ProgramCarouselState extends State<ProgramCarousel> {
  late final PageController _controller;

  int currentPage = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: .86);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 2. Replaced SizedBox and PageView.builder with ExpandablePageView.builder
        ExpandablePageView.builder(
          controller: _controller,
          padEnds: false,
          itemCount: widget.programs.length,
          onPageChanged: (index) {
            setState(() {
              currentPage = index;
            });
          },
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(left: 20, right: 8),
              child: AnimatedScale(
                duration: const Duration(milliseconds: 250),
                scale: currentPage == index ? 1 : .96,
                child: ProgramCard(program: widget.programs[index]),
              ),
            );
          },
        ),

        const SizedBox(height: 18),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.programs.length, (index) {
            final selected = currentPage == index;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: selected ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(20),
              ),
            );
          }),
        ),
      ],
    );
  }
}