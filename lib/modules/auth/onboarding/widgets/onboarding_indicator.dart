import 'package:flutter/material.dart';
import '../../../../widgets/responsive/responsive.dart';

class OnboardingIndicator extends StatelessWidget {
  final int currentPage;
  final int totalPages;

  const OnboardingIndicator({
    super.key,
    required this.currentPage,
    required this.totalPages,
  });


  @override
  Widget build(BuildContext context) {

    final r = Responsive(context);

    double progress = (currentPage + 1) / totalPages;

    return SizedBox(
      width: r.wp(10),
      height: r.wp(10),
      child: Stack(
        alignment: Alignment.center,
        children: [

          Container(
            width: r.wp(9),
            height: r.wp(9),
            decoration: const BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
            ),
          ),

          TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: progress),
            duration: const Duration(milliseconds: 400),
            builder: (context, value, _) {
              return CircularProgressIndicator(
                value: value,
                strokeWidth: 2.5,
                color: Colors.white,
                backgroundColor: Colors.transparent,
              );
            },
          ),

          Text(
            "${currentPage + 1}",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: r.sp(14),
            ),
          ),

        ],
      ),
    );
  }
}