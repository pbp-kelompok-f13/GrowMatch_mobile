import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';
import '../../../widgets/auth_guard.dart';
import '../models/recommendation_models.dart';
import '../widgets/recommendation_eyebrow.dart';
import 'recommendation_history_page.dart';
import 'recommendation_result_page.dart';
import 'recommendation_wizard_page.dart';

/// Halaman utama tab Match (`01 - Match Landing`).
class RecommendationPage extends StatelessWidget {
  const RecommendationPage({
    this.onStartMatch,
    this.onOpenHistory,
    super.key,
  });

  final VoidCallback? onStartMatch;
  final VoidCallback? onOpenHistory;

  Future<void> _handleStartMatch(BuildContext context) async {
    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !context.mounted) return;
    if (onStartMatch != null) {
      onStartMatch!();
      return;
    }
    final created = await Navigator.push<RecommendationRequest>(
      context,
      MaterialPageRoute(builder: (_) => const RecommendationWizardPage()),
    );
    if (created != null && context.mounted) {
      await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (resultContext) => RecommendationResultPage(
            recommendationId: created.id,
            initialRecommendation: created,
            onOpenHistory: () {
              Navigator.push(
                resultContext,
                MaterialPageRoute<void>(
                  builder: (_) => const RecommendationHistoryPage(),
                ),
              );
            },
          ),
        ),
      );
    }
  }

  Future<void> _handleOpenHistory(BuildContext context) async {
    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !context.mounted) return;
    if (onOpenHistory != null) {
      onOpenHistory!();
      return;
    }
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const RecommendationHistoryPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const RecommendationEyebrow(label: 'Plant Recommendation'),
          const SizedBox(height: 12),
          const RecommendationHeadline(
            prefix: 'Find your',
            accent: 'plant match',
            fontSize: 40,
            lineBreak: true,
          ),
          const SizedBox(height: 14),
          const Text(
            "Tell us a little about your space and habits, and we'll match you with the plants that fit best.",
            style: TextStyle(
              fontFamily: GrowMatchTheme.bodyFont,
              fontSize: 14,
              height: 1.5,
              color: GrowMatchColors.primary50,
            ),
          ),
          const SizedBox(height: 28),
          const Center(child: _BotanicalCenterpiece()),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => _handleStartMatch(context),
              style: FilledButton.styleFrom(
                backgroundColor: GrowMatchColors.accentBase,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Get Your Match →'),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: TextButton.icon(
              onPressed: () => _handleOpenHistory(context),
              icon: const Icon(
                Icons.history_rounded,
                size: 18,
                color: GrowMatchColors.primaryBase,
              ),
              label: const Text(
                'View your recommendation history',
                style: TextStyle(
                  fontFamily: GrowMatchTheme.bodyFont,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: GrowMatchColors.primaryBase,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: GrowMatchColors.primary20),
            ),
            child: const Column(
              children: [
                _LandingStepRow(
                  number: '01',
                  icon: Icons.home_outlined,
                  title: 'Tell us about your space',
                  description:
                      'Where do you live? Will your plants grow indoors or outdoors?',
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(height: 1),
                ),
                _LandingStepRow(
                  number: '02',
                  icon: Icons.water_drop_outlined,
                  title: 'Find your rhythm',
                  description:
                      'Tell us about your gardening experience and how often you can water your plants.',
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(height: 1),
                ),
                _LandingStepRow(
                  number: '03',
                  icon: Icons.local_florist_outlined,
                  title: 'Meet your match',
                  description:
                      'Explore plant recommendations tailored to your local weather and lifestyle.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BotanicalCenterpiece extends StatelessWidget {
  const _BotanicalCenterpiece();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 224,
      height: 224,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 224,
            height: 224,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: GrowMatchColors.primary20),
            ),
          ),
          Container(
            width: 196,
            height: 196,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: GrowMatchColors.secondary30),
            ),
          ),
          ClipOval(
            child: SizedBox(
              width: 168,
              height: 168,
              child: Image.asset(
                'assets/images/home/plant-1.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: GrowMatchColors.secondary20,
                  child: const Icon(
                    Icons.eco_outlined,
                    size: 56,
                    color: GrowMatchColors.primaryBase,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 24,
            right: 18,
            child: Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: GrowMatchColors.accentBase,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LandingStepRow extends StatelessWidget {
  const _LandingStepRow({
    required this.number,
    required this.icon,
    required this.title,
    required this.description,
  });

  final String number;
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 24,
          child: Text(
            number,
            style: const TextStyle(
              fontFamily: GrowMatchTheme.headingFont,
              fontSize: 16,
              color: GrowMatchColors.primary40,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: GrowMatchColors.secondary10,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 18,
            color: GrowMatchColors.primaryBase,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: GrowMatchTheme.bodyFont,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: GrowMatchColors.primaryBase,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                description,
                style: const TextStyle(
                  fontFamily: GrowMatchTheme.bodyFont,
                  fontSize: 12,
                  height: 1.4,
                  color: GrowMatchColors.primary50,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
