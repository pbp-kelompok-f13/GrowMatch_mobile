import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';

/// Header editorial My Garden + tab tersegmentasi (`My Plants` | `Care Log`).
class GardenHeroHeader extends StatelessWidget {
  const GardenHeroHeader({
    required this.activeTabIndex,
    required this.onSelectTab,
    this.onAddPlant,
    super.key,
  });

  /// `0` = My Plants, `1` = Care Log.
  final int activeTabIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback? onAddPlant;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 20, 16, 20),
          decoration: BoxDecoration(
            color: GrowMatchColors.secondary10,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: GrowMatchColors.primary20),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 20,
                          height: 1.8,
                          decoration: BoxDecoration(
                            color: GrowMatchColors.accentBase,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'MY GARDEN',
                          style: TextStyle(
                            fontFamily: GrowMatchTheme.bodyFont,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                            color: GrowMatchColors.primary50,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'My Garden',
                      style: TextStyle(
                        fontFamily: GrowMatchTheme.headingFont,
                        fontSize: 34,
                        height: 1.1,
                        color: GrowMatchColors.primaryBase,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Manage your plants and track their care needs.',
                      style: TextStyle(
                        fontFamily: GrowMatchTheme.bodyFont,
                        fontSize: 13,
                        height: 1.4,
                        color: GrowMatchColors.primary50,
                      ),
                    ),
                    if (activeTabIndex == 0 && onAddPlant != null) ...[
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: onAddPlant,
                        style: FilledButton.styleFrom(
                          backgroundColor: GrowMatchColors.accentBase,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          textStyle: const TextStyle(
                            fontFamily: GrowMatchTheme.bodyFont,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add Plant'),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(60),
                  bottom: Radius.circular(18),
                ),
                child: SizedBox(
                  width: 102,
                  height: 132,
                  child: Image.asset(
                    'assets/images/home/small-plant.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: GrowMatchColors.secondary20,
                      child: const Icon(
                        Icons.yard_outlined,
                        size: 40,
                        color: GrowMatchColors.primaryBase,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: GrowMatchColors.primary20),
          ),
          child: Row(
            children: [
              Expanded(
                child: _SegmentButton(
                  label: 'My Plants',
                  selected: activeTabIndex == 0,
                  onTap: () => onSelectTab(0),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _SegmentButton(
                  label: 'Care Log',
                  selected: activeTabIndex == 1,
                  onTap: () => onSelectTab(1),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? GrowMatchColors.primaryBase : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: GrowMatchTheme.bodyFont,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : GrowMatchColors.primary50,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
