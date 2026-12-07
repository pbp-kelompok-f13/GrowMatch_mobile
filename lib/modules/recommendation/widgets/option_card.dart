import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';

/// Kartu pilihan radio dengan ikon, judul, deskripsi, dan indikator terpilih.
class RecommendationOptionCard extends StatelessWidget {
  const RecommendationOptionCard({
    required this.title,
    required this.selected,
    required this.onTap,
    this.description,
    this.icon,
    this.compact = false,
    super.key,
  });

  final String title;
  final String? description;
  final IconData? icon;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = selected ? GrowMatchColors.secondary10 : Colors.white;
    final borderColor =
        selected ? GrowMatchColors.primaryBase : GrowMatchColors.primary20;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(compact ? 14 : 18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(compact ? 14 : 18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 18,
            vertical: compact ? 12 : 16,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(compact ? 14 : 18),
            border: Border.all(
              color: borderColor,
              width: selected ? 2 : 1,
            ),
          ),
          child: compact ? _buildCompact() : _buildFull(),
        ),
      ),
    );
  }

  Widget _buildFull() {
    return Row(
      children: [
        if (icon != null) ...[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: selected
                  ? GrowMatchColors.secondary20
                  : GrowMatchColors.paper,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 22,
              color: GrowMatchColors.primaryBase,
            ),
          ),
          const SizedBox(width: 14),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: GrowMatchTheme.bodyFont,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: GrowMatchColors.primaryBase,
                ),
              ),
              if (description != null && description!.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  description!,
                  style: const TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 13,
                    height: 1.35,
                    color: GrowMatchColors.primary50,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        _RadioDot(selected: selected),
      ],
    );
  }

  Widget _buildCompact() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: GrowMatchColors.primaryBase),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: GrowMatchTheme.bodyFont,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: GrowMatchColors.primaryBase,
                ),
              ),
            ),
          ],
        ),
        if (description != null && description!.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            description!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: GrowMatchTheme.bodyFont,
              fontSize: 11,
              color: GrowMatchColors.primary50,
            ),
          ),
        ],
      ],
    );
  }
}

class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? GrowMatchColors.primaryBase : Colors.white,
        border: Border.all(
          color: selected
              ? GrowMatchColors.primaryBase
              : GrowMatchColors.primary30,
          width: selected ? 2 : 1.5,
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
              ),
            )
          : null,
    );
  }
}
