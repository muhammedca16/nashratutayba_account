import 'package:flutter/material.dart';
import 'package:institution_account/models/program_model.dart';

import 'program_card.dart';

class ProgramCarousel extends StatefulWidget {
  final List<ProgramModel> programs;

  const ProgramCarousel({
    super.key,
    required this.programs,
  });

  @override
  State<ProgramCarousel> createState() => _ProgramCarouselState();
}

class _ProgramCarouselState extends State<ProgramCarousel> {

  int currentPage = 0;

  @override
  Widget build(BuildContext context) {

    return Column(
      children: [

        SizedBox(
          height: 320,

          child: PageView.builder(

            itemCount: widget.programs.length,

            onPageChanged: (index){

              setState(() {

                currentPage = index;

              });

            },

            itemBuilder: (context,index){

              return ProgramCard(
                program: widget.programs[index],
              );

            },

          ),
        ),

        const SizedBox(height: 10),

        Row(

          mainAxisAlignment: MainAxisAlignment.center,

          children: List.generate(

            widget.programs.length,

            (index){

              return AnimatedContainer(

                duration: const Duration(milliseconds: 250),

                margin: const EdgeInsets.symmetric(horizontal: 4),

                width: currentPage==index ? 24 : 8,

                height: 8,

                decoration: BoxDecoration(

                  color: currentPage==index
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey.shade400,

                  borderRadius: BorderRadius.circular(10),

                ),

              );

            },

          ),

        ),

      ],
    );

  }
}