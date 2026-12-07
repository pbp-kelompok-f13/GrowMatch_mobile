import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';
import '../models/plant.dart';
import 'catalog_style.dart';
import 'catalog_widgets.dart';

/// One plant in the catalog list.
class PlantCard extends StatelessWidget {
  const PlantCard({
    required this.plant,
    required this.index,
    required this.onTap,
    super.key,
  });

  final Plant plant;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: CatalogColors.card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: CatalogColors.divider),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F06351B),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 220,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PlantImage(url: plant.imageUrl),
                  Positioned(top: 14, left: 14, child: IndexBadge(index)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(plant.name, style: CatalogText.display(30)),
                  if (plant.scientificName.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      plant.scientificName,
                      style: CatalogText.display(
                        14,
                        color: CatalogColors.muted,
                        italic: true,
                      ).copyWith(letterSpacing: 0),
                    ),
                  ],
                  if (plant.description.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      plant.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: CatalogText.body(15),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: CatalogColors.divider),
                  if (plant.sunlight.isNotEmpty || plant.watering.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          if (plant.sunlight.isNotEmpty)
                            _Chip(icon: Icons.wb_sunny_outlined, label: plant.sunlight),
                          if (plant.watering.isNotEmpty)
                            _Chip(icon: Icons.water_drop_outlined, label: plant.watering),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: CatalogColors.divider),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: const [
                      Text(
                        'Meet this plant',
                        style: TextStyle(
                          fontFamily: GrowMatchTheme.bodyFont,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: GrowMatchColors.accentBase,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: GrowMatchColors.accentBase,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: CatalogColors.panel,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: GrowMatchColors.primary50),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: CatalogText.body(
                13,
                color: GrowMatchColors.ink,
                weight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
