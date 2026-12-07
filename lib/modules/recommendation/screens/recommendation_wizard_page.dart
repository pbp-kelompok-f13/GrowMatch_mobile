import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../models/recommendation_models.dart';
import '../widgets/option_card.dart';

/// Wizard 4 langkah (`01/04`–`04/04`) untuk membuat permintaan rekomendasi baru.
class RecommendationWizardPage extends StatefulWidget {
  const RecommendationWizardPage({
    this.onCreated,
    super.key,
  });

  final void Function(RecommendationRequest created)? onCreated;

  @override
  State<RecommendationWizardPage> createState() =>
      _RecommendationWizardPageState();
}

class _RecommendationWizardPageState extends State<RecommendationWizardPage> {
  static const int _totalSteps = 4;

  final TextEditingController _cityController = TextEditingController();
  int _stepIndex = 0;
  String _spaceType = 'indoor';
  String _wateringFrequency = 'average';
  String _experienceLevel = 'beginner';

  String? _cityError;
  String? _submitError;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (_isSubmitting) return;
    if (_stepIndex > 0) {
      setState(() {
        _stepIndex -= 1;
        _submitError = null;
      });
    } else {
      Navigator.pop(context);
    }
  }

  void _handleNext() {
    if (_isSubmitting) return;
    if (_stepIndex == 0) {
      final city = _cityController.text.trim();
      if (city.length < 2) {
        setState(() {
          _cityError = 'Location must be at least 2 characters.';
        });
        return;
      }
      setState(() {
        _cityError = null;
        _stepIndex = 1;
      });
      return;
    }

    if (_stepIndex < _totalSteps - 1) {
      setState(() {
        _stepIndex += 1;
        _submitError = null;
      });
      return;
    }

    _submit();
  }

  Future<void> _submit() async {
    final token = context.read<AuthState>().token;
    if (token == null) {
      setState(() {
        _submitError = 'Please log in to create a recommendation.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    try {
      final created = await context.read<ApiClient>().createRecommendation(
        token: token,
        locationName: _cityController.text.trim(),
        spaceType: _spaceType,
        wateringFrequency: _wateringFrequency,
        experienceLevel: _experienceLevel,
      );
      if (!mounted) return;
      if (widget.onCreated != null) {
        widget.onCreated!(created);
      } else {
        Navigator.pop<RecommendationRequest>(context, created);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      final message = e.readableMessage;
      final isLocationError =
          message.toLowerCase().contains('location') ||
          message.toLowerCase().contains('city');
      setState(() {
        if (isLocationError) {
          _stepIndex = 0;
          _cityError = message;
        } else {
          _submitError = message;
        }
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _submitError = 'Unable to reach the server. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_stepIndex + 1) / _totalSteps;
    final stepLabel = '0${_stepIndex + 1} / 0$_totalSteps';

    return PopScope(
      canPop: _stepIndex == 0 && !_isSubmitting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        backgroundColor: GrowMatchColors.paper,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _handleBack,
            tooltip: 'Back',
          ),
          centerTitle: true,
          title: const Text(
            'Plant Match',
            style: TextStyle(
              fontFamily: GrowMatchTheme.bodyFont,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: GrowMatchColors.primaryBase,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: GrowMatchColors.secondary20,
              valueColor: const AlwaysStoppedAnimation<Color>(
                GrowMatchColors.accentBase,
              ),
            ),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stepLabel,
                      style: const TextStyle(
                        fontFamily: GrowMatchTheme.bodyFont,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: GrowMatchColors.primary50,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildStepContent(),
                    if (_submitError != null) ...[
                      const SizedBox(height: 16),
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
                  ],
                ),
              ),
            ),
            _buildActionBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_stepIndex) {
      case 0:
        return _buildCityStep();
      case 1:
        return _buildSpaceStep();
      case 2:
        return _buildWateringStep();
      case 3:
      default:
        return _buildExperienceStep();
    }
  }

  Widget _buildCityStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'City of residence',
          style: TextStyle(
            fontFamily: GrowMatchTheme.headingFont,
            fontSize: 34,
            height: 1.15,
            color: GrowMatchColors.primaryBase,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _cityController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          onChanged: (_) {
            if (_cityError != null) {
              setState(() => _cityError = null);
            }
          },
          onSubmitted: (_) => _handleNext(),
          decoration: InputDecoration(
            labelText: 'Your city',
            hintText: 'e.g. Depok',
            errorText: _cityError,
            prefixIcon: const Icon(
              Icons.location_on_outlined,
              color: GrowMatchColors.primaryBase,
            ),
            fillColor: GrowMatchColors.secondary10,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'We use this location to retrieve temperature and humidity data from Open-Meteo.',
          style: TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 12,
            height: 1.45,
            color: GrowMatchColors.primary50,
          ),
        ),
      ],
    );
  }

  Widget _buildSpaceStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Where will your plants live?',
          style: TextStyle(
            fontFamily: GrowMatchTheme.headingFont,
            fontSize: 34,
            height: 1.15,
            color: GrowMatchColors.primaryBase,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Pick where your plants will grow.',
          style: TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 14,
            color: GrowMatchColors.primary50,
          ),
        ),
        const SizedBox(height: 20),
        RecommendationOptionCard(
          icon: Icons.home_outlined,
          title: 'Indoor',
          description: 'Inside your home, bedroom, or office',
          selected: _spaceType == 'indoor',
          onTap: () => setState(() => _spaceType = 'indoor'),
        ),
        const SizedBox(height: 12),
        RecommendationOptionCard(
          icon: Icons.wb_sunny_outlined,
          title: 'Outdoor',
          description: 'Porch, balcony, or garden',
          selected: _spaceType == 'outdoor',
          onTap: () => setState(() => _spaceType = 'outdoor'),
        ),
      ],
    );
  }

  Widget _buildWateringStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'How often can you water them?',
          style: TextStyle(
            fontFamily: GrowMatchTheme.headingFont,
            fontSize: 34,
            height: 1.15,
            color: GrowMatchColors.primaryBase,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Be honest, there is no wrong answer.',
          style: TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 14,
            color: GrowMatchColors.primary50,
          ),
        ),
        const SizedBox(height: 20),
        RecommendationOptionCard(
          icon: Icons.water_drop_rounded,
          title: 'Often',
          description: 'Almost every day',
          selected: _wateringFrequency == 'frequent',
          onTap: () => setState(() => _wateringFrequency = 'frequent'),
        ),
        const SizedBox(height: 12),
        RecommendationOptionCard(
          icon: Icons.opacity_rounded,
          title: 'Sometimes',
          description: '2-3 times a week',
          selected: _wateringFrequency == 'average',
          onTap: () => setState(() => _wateringFrequency = 'average'),
        ),
        const SizedBox(height: 12),
        RecommendationOptionCard(
          icon: Icons.water_drop_outlined,
          title: 'Rarely',
          description: 'Once a week or less',
          selected: _wateringFrequency == 'minimum',
          onTap: () => setState(() => _wateringFrequency = 'minimum'),
        ),
      ],
    );
  }

  Widget _buildExperienceStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Plant care experience',
          style: TextStyle(
            fontFamily: GrowMatchTheme.headingFont,
            fontSize: 34,
            height: 1.15,
            color: GrowMatchColors.primaryBase,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'So we only suggest plants you can handle.',
          style: TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 14,
            color: GrowMatchColors.primary50,
          ),
        ),
        const SizedBox(height: 20),
        RecommendationOptionCard(
          icon: Icons.spa_outlined,
          title: 'Beginner',
          description: 'Just starting out or prefer easy-care plants',
          selected: _experienceLevel == 'beginner',
          onTap: () => setState(() => _experienceLevel = 'beginner'),
        ),
        const SizedBox(height: 12),
        RecommendationOptionCard(
          icon: Icons.eco_outlined,
          title: 'Intermediate',
          description: 'Comfortable with regular watering and light care',
          selected: _experienceLevel == 'intermediate',
          onTap: () => setState(() => _experienceLevel = 'intermediate'),
        ),
        const SizedBox(height: 12),
        RecommendationOptionCard(
          icon: Icons.workspace_premium_outlined,
          title: 'Experienced',
          description: 'Ready for fussier or specialty plants',
          selected: _experienceLevel == 'experienced',
          onTap: () => setState(() => _experienceLevel = 'experienced'),
        ),
        const SizedBox(height: 16),
        const Text(
          'You can change these answers anytime.',
          style: TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 12,
            color: GrowMatchColors.primary40,
          ),
        ),
      ],
    );
  }

  Widget _buildActionBar() {
    final isLastStep = _stepIndex == _totalSteps - 1;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: GrowMatchColors.primary20)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (_stepIndex > 0) ...[
              OutlinedButton(
                onPressed: _isSubmitting ? null : _handleBack,
                child: const Text('Back'),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: FilledButton(
                onPressed: _isSubmitting ? null : _handleNext,
                style: FilledButton.styleFrom(
                  backgroundColor: GrowMatchColors.accentBase,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : Text(isLastStep ? 'Get Your Match →' : 'Continue →'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
