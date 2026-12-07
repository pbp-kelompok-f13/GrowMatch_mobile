import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../models/recommendation_models.dart';
import '../widgets/option_card.dart';
import '../widgets/recommendation_eyebrow.dart';

/// Layar edit preferensi (`08 - Edit Preferences`) dalam format form single-page pre-filled.
class RecommendationEditPage extends StatefulWidget {
  const RecommendationEditPage({
    required this.recommendation,
    super.key,
  });

  final RecommendationRequest recommendation;

  @override
  State<RecommendationEditPage> createState() => _RecommendationEditPageState();
}

class _RecommendationEditPageState extends State<RecommendationEditPage> {
  late final TextEditingController _cityController;
  late String _spaceType;
  late String _wateringFrequency;
  late String _experienceLevel;

  String? _cityError;
  String? _submitError;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final rec = widget.recommendation;
    _cityController = TextEditingController(text: rec.displayCity);
    _spaceType = rec.spaceType;
    _wateringFrequency = rec.wateringFrequency;
    _experienceLevel = rec.experienceLevel;
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (_isSaving) return;
    final city = _cityController.text.trim();
    if (city.length < 2) {
      setState(() => _cityError = 'Location must be at least 2 characters.');
      return;
    }

    final token = context.read<AuthState>().token;
    if (token == null) {
      setState(() => _submitError = 'Please log in to update preferences.');
      return;
    }

    setState(() {
      _isSaving = true;
      _cityError = null;
      _submitError = null;
    });

    try {
      final updated = await context.read<ApiClient>().updateRecommendation(
        widget.recommendation.id,
        token: token,
        locationName: city,
        spaceType: _spaceType,
        wateringFrequency: _wateringFrequency,
        experienceLevel: _experienceLevel,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preferences updated.')),
      );
      Navigator.pop<RecommendationRequest>(context, updated);
    } on ApiException catch (e) {
      if (!mounted) return;
      final message = e.readableMessage;
      final isLocationError =
          message.toLowerCase().contains('location') ||
          message.toLowerCase().contains('city');
      setState(() {
        if (isLocationError) {
          _cityError = message;
        } else {
          _submitError = message;
        }
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _submitError = 'Unable to save changes. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GrowMatchColors.paper,
      appBar: AppBar(
        title: const Text(
          'Edit Preferences',
          style: TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: GrowMatchColors.primaryBase,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const RecommendationEyebrow(label: 'Plant Recommendation'),
                  const SizedBox(height: 10),
                  const RecommendationHeadline(
                    prefix: 'Edit your ',
                    accent: 'preferences',
                    fontSize: 36,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Weather data will be refreshed from your updated city.',
                    style: TextStyle(
                      fontFamily: GrowMatchTheme.bodyFont,
                      fontSize: 13,
                      color: GrowMatchColors.primary50,
                    ),
                  ),
                  if (_submitError != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: GrowMatchColors.accent10,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: GrowMatchColors.accent20),
                      ),
                      child: Text(
                        _submitError!,
                        style: const TextStyle(
                          fontFamily: GrowMatchTheme.bodyFont,
                          fontSize: 13,
                          color: GrowMatchColors.accent80,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  _EditStepCard(
                    number: '01',
                    title: 'Your city',
                    child: TextField(
                      controller: _cityController,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) {
                        if (_cityError != null) {
                          setState(() => _cityError = null);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'e.g. Depok',
                        errorText: _cityError,
                        prefixIcon: const Icon(
                          Icons.location_on_outlined,
                          color: GrowMatchColors.primaryBase,
                        ),
                        fillColor: GrowMatchColors.secondary10,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _EditStepCard(
                    number: '02',
                    title: 'Where will your plants live?',
                    child: Row(
                      children: [
                        Expanded(
                          child: RecommendationOptionCard(
                            compact: true,
                            icon: Icons.home_outlined,
                            title: 'Indoor',
                            description: 'Home or office',
                            selected: _spaceType == 'indoor',
                            onTap: () => setState(() => _spaceType = 'indoor'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RecommendationOptionCard(
                            compact: true,
                            icon: Icons.wb_sunny_outlined,
                            title: 'Outdoor',
                            description: 'Balcony or garden',
                            selected: _spaceType == 'outdoor',
                            onTap: () => setState(() => _spaceType = 'outdoor'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _EditStepCard(
                    number: '03',
                    title: 'How often can you water them?',
                    child: Row(
                      children: [
                        Expanded(
                          child: RecommendationOptionCard(
                            compact: true,
                            title: 'Often',
                            description: 'Daily',
                            selected: _wateringFrequency == 'frequent',
                            onTap: () => setState(
                              () => _wateringFrequency = 'frequent',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RecommendationOptionCard(
                            compact: true,
                            title: 'Sometimes',
                            description: '2-3x/wk',
                            selected: _wateringFrequency == 'average',
                            onTap: () => setState(
                              () => _wateringFrequency = 'average',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RecommendationOptionCard(
                            compact: true,
                            title: 'Rarely',
                            description: '≤ 1x/wk',
                            selected: _wateringFrequency == 'minimum',
                            onTap: () => setState(
                              () => _wateringFrequency = 'minimum',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _EditStepCard(
                    number: '04',
                    title: 'Plant care experience',
                    child: Row(
                      children: [
                        Expanded(
                          child: RecommendationOptionCard(
                            compact: true,
                            title: 'Beginner',
                            selected: _experienceLevel == 'beginner',
                            onTap: () => setState(
                              () => _experienceLevel = 'beginner',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RecommendationOptionCard(
                            compact: true,
                            title: 'Intermediate',
                            selected: _experienceLevel == 'intermediate',
                            onTap: () => setState(
                              () => _experienceLevel = 'intermediate',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RecommendationOptionCard(
                            compact: true,
                            title: 'Experienced',
                            selected: _experienceLevel == 'experienced',
                            onTap: () => setState(
                              () => _experienceLevel = 'experienced',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: GrowMatchColors.primary20)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  OutlinedButton(
                    onPressed: _isSaving ? null : () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _isSaving ? null : _saveChanges,
                      style: FilledButton.styleFrom(
                        backgroundColor: GrowMatchColors.accentBase,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Save changes →'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditStepCard extends StatelessWidget {
  const _EditStepCard({
    required this.number,
    required this.title,
    required this.child,
  });

  final String number;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GrowMatchColors.primary20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                number,
                style: const TextStyle(
                  fontFamily: GrowMatchTheme.bodyFont,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: GrowMatchColors.accentBase,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: GrowMatchColors.primaryBase,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
