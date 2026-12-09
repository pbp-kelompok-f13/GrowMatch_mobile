import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../models/garden_models.dart';
import '../widgets/care_activity_card.dart';
import '../widgets/garden_empty_state.dart';

typedef PickCarePhotoCallback =
    Future<({Uint8List bytes, String filename})?> Function();

/// Layar tambah & edit catatan perawatan (`03 - Log Plant Care` & `05 - Edit Care Log`).
class CareLogFormPage extends StatefulWidget {
  const CareLogFormPage({
    required this.gardenPlants,
    this.existingActivity,
    this.initialGardenPlantId,
    this.onExploreCatalog,
    this.onPickPhoto,
    super.key,
  });

  final List<GardenPlant> gardenPlants;
  final CareActivity? existingActivity;
  final int? initialGardenPlantId;
  final VoidCallback? onExploreCatalog;
  final PickCarePhotoCallback? onPickPhoto;

  bool get isEditing => existingActivity != null;

  @override
  State<CareLogFormPage> createState() => _CareLogFormPageState();
}

class _CareLogFormPageState extends State<CareLogFormPage> {
  int? _selectedPlantId;
  CareActivityType _selectedType = CareActivityType.watering;
  late DateTime _selectedDateTime;
  late final TextEditingController _notesController;

  bool _isSaving = false;
  bool _isPickingPhoto = false;
  Uint8List? _photoBytes;
  String? _photoFilename;
  String? _error;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingActivity;
    final availableIds = widget.gardenPlants.map((p) => p.id).toSet();

    if (existing != null) {
      _selectedPlantId = availableIds.contains(existing.gardenPlantId)
          ? existing.gardenPlantId
          : (widget.gardenPlants.isNotEmpty
                ? widget.gardenPlants.first.id
                : null);
      _selectedType = existing.typeEnum;
      _selectedDateTime = existing.activityDate.toLocal();
      _notesController = TextEditingController(text: existing.notes);
    } else {
      if (widget.initialGardenPlantId != null &&
          availableIds.contains(widget.initialGardenPlantId)) {
        _selectedPlantId = widget.initialGardenPlantId;
      } else if (widget.gardenPlants.length == 1) {
        _selectedPlantId = widget.gardenPlants.first.id;
      }
      _selectedDateTime = DateTime.now();
      _notesController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (!mounted) return;

    setState(() {
      _selectedDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime?.hour ?? _selectedDateTime.hour,
        pickedTime?.minute ?? _selectedDateTime.minute,
      );
    });
  }

  Future<void> _pickPhoto() async {
    if (_isPickingPhoto || _isSaving) return;
    setState(() {
      _isPickingPhoto = true;
      _error = null;
    });
    try {
      if (widget.onPickPhoto != null) {
        final result = await widget.onPickPhoto!();
        if (!mounted || result == null) return;
        setState(() {
          _photoBytes = result.bytes;
          _photoFilename = result.filename;
        });
        return;
      }

      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photoBytes = bytes;
        _photoFilename = picked.name.isNotEmpty ? picked.name : 'growth_photo.jpg';
      });
    } on Exception {
      if (!mounted) return;
      setState(() => _error = 'Unable to pick photo. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isPickingPhoto = false);
      }
    }
  }

  void _clearPhoto() {
    setState(() {
      _photoBytes = null;
      _photoFilename = null;
    });
  }

  Future<void> _saveLog() async {
    if (_isSaving) return;
    if (_selectedPlantId == null) {
      setState(() => _error = 'Please select a plant first.');
      return;
    }

    final token = context.read<AuthState>().token;
    if (token == null) {
      setState(() => _error = 'Please log in to save a care log.');
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final api = context.read<ApiClient>();
      final CareActivity saved;
      if (widget.isEditing) {
        saved = await api.updateCareLog(
          widget.existingActivity!.id,
          token: token,
          gardenPlantId: _selectedPlantId,
          activityType: _selectedType.value,
          activityDate: _selectedDateTime,
          notes: _notesController.text.trim(),
        );
      } else {
        saved = await api.createCareLog(
          token: token,
          gardenPlantId: _selectedPlantId!,
          activityType: _selectedType.value,
          activityDate: _selectedDateTime,
          notes: _notesController.text.trim(),
          photoBytes: _photoBytes,
          photoFilename: _photoFilename,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing ? 'Care log updated.' : 'Care log saved.',
          ),
        ),
      );
      Navigator.pop<CareActivity>(context, saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.readableMessage);
    } on Exception {
      if (!mounted) return;
      setState(() => _error = 'Unable to save care log. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPlants = widget.gardenPlants.isNotEmpty;

    return Scaffold(
      backgroundColor: GrowMatchColors.paper,
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          widget.isEditing ? 'Edit Care Log' : 'Log Care',
          style: const TextStyle(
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
                        'PLANT CARE JOURNAL',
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
                        fontSize: 34,
                        height: 1.12,
                        color: GrowMatchColors.primaryBase,
                      ),
                      children: widget.isEditing
                          ? const [
                              TextSpan(text: 'Edit '),
                              TextSpan(
                                text: 'care log',
                                style: TextStyle(
                                  fontStyle: FontStyle.italic,
                                  color: GrowMatchColors.accentBase,
                                ),
                              ),
                            ]
                          : const [TextSpan(text: 'Log Plant Care')],
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (!hasPlants)
                    GardenEmptyState(
                      icon: Icons.yard_outlined,
                      title: 'No plants in My Garden yet',
                      description:
                          'Add at least one plant from the Plant Catalog before logging care activities.',
                      ctaLabel: 'Explore Plant Catalog →',
                      onCtaPressed: () {
                        Navigator.pop(context);
                        widget.onExploreCatalog?.call();
                      },
                    )
                  else
                    _buildFormCard(),
                ],
              ),
            ),
          ),
          if (hasPlants) _buildActionBar(),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GrowMatchColors.primary20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_error != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 14),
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
          const Text(
            'Garden plant',
            style: TextStyle(
              fontFamily: GrowMatchTheme.bodyFont,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: GrowMatchColors.primaryBase,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(GrowMatchTheme.inputRadius),
              border: Border.all(color: GrowMatchColors.primary20),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _selectedPlantId,
                isExpanded: true,
                hint: const Text(
                  'Select a plant',
                  style: TextStyle(
                    fontFamily: GrowMatchTheme.bodyFont,
                    fontSize: 14,
                    color: GrowMatchColors.primary40,
                  ),
                ),
                items: widget.gardenPlants
                    .map(
                      (p) => DropdownMenuItem<int>(
                        value: p.id,
                        child: Text(
                          p.displayName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: GrowMatchTheme.bodyFont,
                            fontSize: 14,
                            color: GrowMatchColors.primaryBase,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPlantId = value;
                    if (_error != null) _error = null;
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Activity type',
            style: TextStyle(
              fontFamily: GrowMatchTheme.bodyFont,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: GrowMatchColors.primaryBase,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: CareActivityType.values.map((type) {
              final selected = _selectedType == type;
              return ChoiceChip(
                avatar: Icon(
                  careActivityIcon(type),
                  size: 16,
                  color: selected ? Colors.white : GrowMatchColors.primaryBase,
                ),
                label: Text(type.label),
                selected: selected,
                showCheckmark: false,
                selectedColor: GrowMatchColors.primaryBase,
                backgroundColor: GrowMatchColors.paper,
                labelStyle: TextStyle(
                  fontFamily: GrowMatchTheme.bodyFont,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : GrowMatchColors.primaryBase,
                ),
                onSelected: (_) => setState(() => _selectedType = type),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          const Text(
            'Activity date & time',
            style: TextStyle(
              fontFamily: GrowMatchTheme.bodyFont,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: GrowMatchColors.primaryBase,
            ),
          ),
          const SizedBox(height: 8),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(GrowMatchTheme.inputRadius),
            child: InkWell(
              onTap: _pickDateTime,
              borderRadius: BorderRadius.circular(GrowMatchTheme.inputRadius),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    GrowMatchTheme.inputRadius,
                  ),
                  border: Border.all(color: GrowMatchColors.primary20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDateTime(_selectedDateTime),
                      style: const TextStyle(
                        fontFamily: GrowMatchTheme.bodyFont,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: GrowMatchColors.primaryBase,
                      ),
                    ),
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: GrowMatchColors.primary50,
                    ),
                  ],
                ),
              ),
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
              hintText: 'What did you do for this plant?',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Care activity details.',
            style: TextStyle(
              fontFamily: GrowMatchTheme.bodyFont,
              fontSize: 11,
              color: GrowMatchColors.primary50,
            ),
          ),
          if (!widget.isEditing) ...[
            const SizedBox(height: 18),
            const Text(
              'Growth Photo (Optional)',
              style: TextStyle(
                fontFamily: GrowMatchTheme.bodyFont,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: GrowMatchColors.primaryBase,
              ),
            ),
            const SizedBox(height: 8),
            if (_photoBytes == null)
              OutlinedButton.icon(
                onPressed: (_isPickingPhoto || _isSaving) ? null : _pickPhoto,
                icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                label: Text(_isPickingPhoto ? 'Opening gallery...' : 'Attach Photo'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: GrowMatchColors.primaryBase,
                  side: const BorderSide(color: GrowMatchColors.primary30),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              )
            else
              Container(
                decoration: BoxDecoration(
                  color: GrowMatchColors.primary10,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: GrowMatchColors.primary20),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.memory(
                      _photoBytes!,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.photo_outlined,
                            size: 16,
                            color: GrowMatchColors.primary50,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _photoFilename ?? 'growth_photo.jpg',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: GrowMatchTheme.bodyFont,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: GrowMatchColors.primaryBase,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _isSaving ? null : _clearPhoto,
                            icon: const Icon(Icons.close_rounded, size: 16),
                            label: const Text('Remove'),
                            style: TextButton.styleFrom(
                              foregroundColor: GrowMatchColors.accent80,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              minimumSize: const Size(0, 32),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            const Text(
              'Attach a photo to track plant progress in your Growth Journal.',
              style: TextStyle(
                fontFamily: GrowMatchTheme.bodyFont,
                fontSize: 11,
                color: GrowMatchColors.primary50,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionBar() {
    return Container(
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
                onPressed: _isSaving ? null : _saveLog,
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
                    : const Text('Save Log →'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDateTime(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$d ${months[dt.month - 1]} ${dt.year}, $hh:$mm';
  }
}
