import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';

/// A row of 5 stars showing [rating], with half stars (e.g. 3.5).
class StarRating extends StatelessWidget {
  const StarRating({required this.rating, this.size = 18, super.key});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star
                : rating >= i - 0.5
                ? Icons.star_half
                : Icons.star_border,
            size: size,
            color: GrowMatchColors.accentBase,
          ),
      ],
    );
  }
}
