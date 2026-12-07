import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';

/// Eyebrow editorial kecil (garis aksen magenta + label huruf kapital).
class RecommendationEyebrow extends StatelessWidget {
  const RecommendationEyebrow({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22,
          height: 1.8,
          decoration: BoxDecoration(
            color: GrowMatchColors.accentBase,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            color: GrowMatchColors.primary50,
          ),
        ),
      ],
    );
  }
}

/// Judul editorial bergaya serif dengan aksen miring magenta (sesuai web & Figma).
class RecommendationHeadline extends StatelessWidget {
  const RecommendationHeadline({
    required this.prefix,
    required this.accent,
    this.fontSize = 36,
    this.lineBreak = false,
    super.key,
  });

  final String prefix;
  final String accent;
  final double fontSize;
  final bool lineBreak;

  @override
  Widget build(BuildContext context) {
    final baseStyle = TextStyle(
      fontFamily: GrowMatchTheme.headingFont,
      fontSize: fontSize,
      height: 1.12,
      color: GrowMatchColors.primaryBase,
    );

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          TextSpan(text: lineBreak ? '$prefix\n' : prefix),
          TextSpan(
            text: accent,
            style: baseStyle.copyWith(
              fontStyle: FontStyle.italic,
              color: GrowMatchColors.accentBase,
            ),
          ),
        ],
      ),
    );
  }
}
