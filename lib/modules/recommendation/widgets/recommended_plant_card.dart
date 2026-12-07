import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';
import '../models/recommendation_models.dart';

/// Kartu tanaman hasil rekomendasi dengan badge `% match` kontras tinggi.
class RecommendedPlantCard extends StatelessWidget {
  const RecommendedPlantCard({
    required this.plant,
    this.onTap,
    super.key,
  });

  final RecommendedPlant plant;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: GrowMatchColors.primary20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PlantImageHeader(
                imageUrl: plant.imageUrl,
                matchPercent: plant.matchPercent,
              ),
              const SizedBox(height: 10),
              Text(
                plant.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: GrowMatchTheme.bodyFont,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                  color: GrowMatchColors.primaryBase,
                ),
              ),
              if (plant.scientificName.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  plant.scientificName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: GrowMatchTheme.headingFont,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: GrowMatchColors.primary50,
                  ),
                ),
              ],
              if (plant.quickMetaLabel.isNotEmpty) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: GrowMatchColors.secondary10,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    plant.quickMetaLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: GrowMatchTheme.bodyFont,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: GrowMatchColors.primary50,
                    ),
                  ),
                ),
              ],
              if (plant.reasons.isNotEmpty) ...[
                const SizedBox(height: 8),
                ...plant.reasons.take(3).map(
                  (reason) => Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '✓ ',
                          style: TextStyle(
                            fontFamily: GrowMatchTheme.bodyFont,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: GrowMatchColors.secondaryBase,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            reason,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: GrowMatchTheme.bodyFont,
                              fontSize: 11,
                              height: 1.35,
                              color: GrowMatchColors.primary50,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PlantImageHeader extends StatelessWidget {
  const _PlantImageHeader({
    required this.imageUrl,
    required this.matchPercent,
  });

  final String imageUrl;
  final int matchPercent;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imageUrl.isNotEmpty)
              Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const _ImageFallback(),
              )
            else
              const _ImageFallback(),
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: GrowMatchColors.primaryBase,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$matchPercent% match',
                  style: const TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: GrowMatchColors.secondary10,
      child: const Center(
        child: Icon(
          Icons.local_florist_outlined,
          size: 36,
          color: GrowMatchColors.primary40,
        ),
      ),
    );
  }
}
