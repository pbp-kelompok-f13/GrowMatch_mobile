import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../models/garden_models.dart';

/// Layar edit detail tanaman pribadi (`04 - Edit Plant` — Nickname & Notes).
class EditPlantPage extends StatefulWidget {
  const EditPlantPage({required this.gardenPlant, super.key});

  final GardenPlant gardenPlant;

  @override
  State<EditPlantPage> createState() => _EditPlantPageState();
}

class _EditPlantPageState extends State<EditPlantPage> {
  late final TextEditingController _nicknameController;
  late final TextEditingController _notesController;
  late int _wateringIntervalDays;
  late bool _isOutdoor;
  late GardenZone _selectedZone;

  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nicknameController = TextEditingController(
      text: widget.gardenPlant.nickname,
    );
    _notesController = TextEditingController(text: widget.gardenPlant.notes);
    _wateringIntervalDays = widget.gardenPlant.wateringIntervalDays.clamp(1, 30);
    _isOutdoor = widget.gardenPlant.isOutdoor;
    _selectedZone = widget.gardenPlant.zoneEnum;
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (_isSaving) return;
    final token = context.read<AuthState>().token;
    if (token == null) {
      setState(() => _error = 'Please log in to update your plant.');
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final updated = await context.read<ApiClient>().updateGardenPlant(
        widget.gardenPlant.id,
        token: token,
        nickname: _nicknameController.text.trim(),
        notes: _notesController.text.trim(),
        wateringIntervalDays: _wateringIntervalDays,
        isOutdoor: _isOutdoor,
        zone: _selectedZone.value,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Plant details updated.')),
      );
      Navigator.pop<GardenPlant>(context, updated);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.readableMessage);
    } on Exception {
      if (!mounted) return;
      setState(() => _error = 'Unable to save changes. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final plant = widget.gardenPlant;

    return Scaffold(
      backgroundColor: GrowMatchColors.paper,
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Edit Plant',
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
                        'PERSONAL PLANT DETAILS',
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
                  const SizedBox(height: 10),
                  Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        fontFamily: GrowMatchTheme.headingFont,
                        fontSize: 36,
                        height: 1.12,
                        color: GrowMatchColors.primaryBase,
                      ),
                      children: [
                        const TextSpan(text: 'Edit '),
                        TextSpan(
                          text: 'plant',
                          style: TextStyle(
                            fontFamily: GrowMatchTheme.headingFont,
                            fontSize: 36,
                            fontStyle: FontStyle.italic,
                            color: GrowMatchColors.accentBase,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  _PlantPreviewStrip(plant: plant),
                  if (_error != null) ...[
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
                        _error!,
                        style: const TextStyle(
                          fontFamily: GrowMatchTheme.bodyFont,
                          fontSize: 13,
                          color: GrowMatchColors.accent80,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: GrowMatchColors.primary20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Nickname',
                          style: TextStyle(
                            fontFamily: GrowMatchTheme.bodyFont,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: GrowMatchColors.primaryBase,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _nicknameController,
                          maxLength: 100,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            hintText: 'e.g. Terrace Alocasia',
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'A personal nickname for this plant in your garden.',
                          style: TextStyle(
                            fontFamily: GrowMatchTheme.bodyFont,
                            fontSize: 11,
                            color: GrowMatchColors.primary50,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Notes',
                          style: TextStyle(
                            fontFamily: GrowMatchTheme.bodyFont,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: GrowMatchColors.primaryBase,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _notesController,
                          minLines: 3,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            hintText: 'Notes about this plant...',
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Personal care notes for this plant.',
                          style: TextStyle(
                            fontFamily: GrowMatchTheme.bodyFont,
                            fontSize: 11,
                            color: GrowMatchColors.primary50,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Room / Zone',
                          style: TextStyle(
                            fontFamily: GrowMatchTheme.bodyFont,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: GrowMatchColors.primaryBase,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: GardenZone.values.map((zone) {
                            final selected = _selectedZone == zone;
                            return ChoiceChip(
                              label: Text(zone.label),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _selectedZone = zone),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Watering Interval',
                          style: TextStyle(
                            fontFamily: GrowMatchTheme.bodyFont,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: GrowMatchColors.primaryBase,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            IconButton.outlined(
                              onPressed: _wateringIntervalDays > 1
                                  ? () => setState(
                                        () => _wateringIntervalDays--,
                                      )
                                  : null,
                              icon: const Icon(Icons.remove, size: 18),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                _wateringIntervalDays == 1
                                    ? 'Every day'
                                    : 'Every $_wateringIntervalDays days',
                                style: const TextStyle(
                                  fontFamily: GrowMatchTheme.bodyFont,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: GrowMatchColors.primaryBase,
                                ),
                              ),
                            ),
                            IconButton.outlined(
                              onPressed: _wateringIntervalDays < 30
                                  ? () => setState(
                                        () => _wateringIntervalDays++,
                                      )
                                  : null,
                              icon: const Icon(Icons.add, size: 18),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Outdoor plant',
                                    style: TextStyle(
                                      fontFamily: GrowMatchTheme.bodyFont,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: GrowMatchColors.primaryBase,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Automatically delays watering reminders during humid or rainy weather.',
                                    style: TextStyle(
                                      fontFamily: GrowMatchTheme.bodyFont,
                                      fontSize: 11,
                                      color: GrowMatchColors.primary50,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Switch.adaptive(
                              value: _isOutdoor,
                              onChanged: (value) =>
                                  setState(() => _isOutdoor = value),
                            ),
                          ],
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
                          : const Text('Save Changes →'),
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

class _PlantPreviewStrip extends StatelessWidget {
  const _PlantPreviewStrip({required this.plant});

  final GardenPlant plant;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: GrowMatchColors.secondary10,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GrowMatchColors.primary20),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 60,
              height: 60,
              child: plant.imageUrl.isNotEmpty
                  ? Image.network(
                      plant.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const _PreviewPlaceholder(),
                    )
                  : const _PreviewPlaceholder(),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plant.plantName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewPlaceholder extends StatelessWidget {
  const _PreviewPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: GrowMatchColors.secondary20,
      child: const Center(
        child: Icon(
          Icons.local_florist_outlined,
          size: 26,
          color: GrowMatchColors.primary50,
        ),
      ),
    );
  }
}
