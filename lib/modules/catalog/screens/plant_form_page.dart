import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../models/plant.dart';
import '../models/plant_choices.dart';
import '../models/plant_draft.dart';
import '../widgets/catalog_style.dart';
import '../widgets/catalog_widgets.dart';

/// Add a plant (no [plant]) or edit one. Staff only; the server enforces it too.
/// Pops the saved [Plant], or null if the user backed out.
class PlantFormPage extends StatefulWidget {
  const PlantFormPage({this.plant, super.key});

  final Plant? plant;

  @override
  State<PlantFormPage> createState() => _PlantFormPageState();
}

class _PlantFormPageState extends State<PlantFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final PlantDraft _initial = widget.plant == null
      ? const PlantDraft(name: '')
      : PlantDraft.fromPlant(widget.plant!);

  late final _name = TextEditingController(text: _initial.name);
  late final _scientific = TextEditingController(text: _initial.scientificName);
  late final _description = TextEditingController(text: _initial.description);
  late final _soil = TextEditingController(text: _initial.soil);
  late final _interval = TextEditingController(text: _initial.wateringInterval);
  late final _propagation = TextEditingController(text: _initial.propagation);
  late final _pruning = TextEditingController(text: _initial.pruningMonth);
  late final _growth = TextEditingController(text: _initial.growthRate);
  late final _maintenance = TextEditingController(text: _initial.maintenance);

  late String _sunlight = _initial.sunlight;
  late String _watering = _initial.watering;
  late String _difficulty = _initial.difficulty;

  String? _nameError;
  bool _saving = false;
  XFile? _selectedImage;
  final ImagePicker _imagePicker = ImagePicker();

  PlantFilterOptions _catalogOptions = const PlantFilterOptions();

  bool get _isEdit => widget.plant != null;

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  @override
  void dispose() {
    for (final controller in [
      _name, _scientific, _description, _soil, _interval,
      _propagation, _pruning, _growth, _maintenance,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadOptions() async {
    try {
      final options = await context.read<ApiClient>().getPlantOptions();
      if (mounted) setState(() => _catalogOptions = options);
    } on Object {
      // The built-in choices are enough.
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickImage() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        final filename = image.name.toLowerCase();
        if (!filename.endsWith('.jpg') &&
            !filename.endsWith('.jpeg') &&
            !filename.endsWith('.png')) {
          _toast('Please choose a JPG or PNG photo.');
          return;
        }
        final bytes = await image.readAsBytes();
        if (bytes.length > 5 * 1024 * 1024) {
          _toast('Photo must be 5 MB or smaller.');
          return;
        }
        setState(() => _selectedImage = image);
      }
    } on Exception {
      if (mounted) _toast('Could not open the photo gallery.');
    }
  }

  Future<void> _save() async {
    setState(() => _nameError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthState>();
    final token = auth.token;
    if (token == null) {
      _toast('Please log in again.');
      return;
    }

    final draft = PlantDraft(
      name: _name.text,
      scientificName: _scientific.text,
      description: _description.text,
      sunlight: _sunlight,
      watering: _watering,
      difficulty: _difficulty,
      soil: _soil.text,
      wateringInterval: _interval.text,
      propagation: _propagation.text,
      pruningMonth: _pruning.text,
      growthRate: _growth.text,
      maintenance: _maintenance.text,
    );

    setState(() => _saving = true);
    final api = context.read<ApiClient>();
    try {
      final saved = _isEdit
          ? await api.updatePlant(widget.plant!.id, draft, token: token, image: _selectedImage)
          : await api.createPlant(draft, token: token, image: _selectedImage);
      if (!mounted) return;
      _toast(
        _isEdit
            ? '${saved.name} was updated successfully.'
            : '${saved.name} was added to the catalog.',
      );
      Navigator.pop(context, saved);
    } on ApiException catch (e) {
      if (e.statusCode == 401) await auth.logout();
      if (!mounted) return;
      final fields = e.fieldErrors;
      setState(() {
        _saving = false;
        _nameError = fields['name'];
      });
      if (e.statusCode == 401) {
        _toast('Please log in again.');
      } else if (e.statusCode == 403) {
        _toast('Only admins can change the catalog.');
      } else if (fields.isEmpty) {
        _toast(e.readableMessage);
      } else {
        _toast('Please check the highlighted fields.');
      }
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      _toast('Could not reach the server. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _isEdit ? 'Edit plant' : 'Add a new plant';

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit plant' : 'Add plant'),
        centerTitle: true,
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _buildHeader(title),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
              decoration: BoxDecoration(
                color: CatalogColors.card,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: CatalogColors.divider),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionTitle(number: '01', title: 'Plant profile'),
                    _label('Plant photo'),
                    _buildImagePicker(),
                    _label('Common name *'),
                    TextFormField(
                      controller: _name,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        hintText: 'e.g. Monstera',
                        errorText: _nameError,
                      ),
                      validator: (value) =>
                          (value ?? '').trim().isEmpty ? 'Enter the common name.' : null,
                    ),
                    _label('Scientific name'),
                    TextFormField(
                      controller: _scientific,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(hintText: 'e.g. Monstera deliciosa'),
                    ),
                    _label('Short description'),
                    TextFormField(
                      controller: _description,
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        hintText: 'A short, natural introduction...',
                      ),
                    ),
                    const _Rule(),
                    _SectionTitle(number: '02', title: 'Care essentials'),
                    _label('Light'),
                    SelectField(
                      value: _sunlight,
                      hint: 'Choose light',
                      options: PlantChoices.merge(
                        PlantChoices.light,
                        _catalogOptions.sunlight,
                        current: _sunlight,
                      ),
                      onChanged: (value) => setState(() => _sunlight = value),
                    ),
                    _label('Watering'),
                    SelectField(
                      value: _watering,
                      hint: 'Choose watering',
                      options: PlantChoices.merge(
                        PlantChoices.watering,
                        _catalogOptions.watering,
                        current: _watering,
                      ),
                      onChanged: (value) => setState(() => _watering = value),
                    ),
                    _label('Difficulty'),
                    SelectField(
                      value: _difficulty,
                      hint: 'Choose level',
                      options: PlantChoices.merge(
                        PlantChoices.difficulty,
                        _catalogOptions.difficulty,
                        current: _difficulty,
                      ),
                      onChanged: (value) => setState(() => _difficulty = value),
                    ),
                    const _Rule(),
                    _SectionTitle(number: '03', title: 'Care details', optional: true),
                    Text(
                      'Leave unknown details empty. They won’t appear on the plant page.',
                      style: CatalogText.body(13),
                    ),
                    _label('Soil'),
                    _textField(_soil, 'e.g. Well-draining, peat-based potting mix'),
                    _label('Watering interval'),
                    _textField(_interval, 'e.g. When topsoil feels dry'),
                    _label('Propagation'),
                    _textField(_propagation, 'e.g. Stem cuttings with a node'),
                    _label('Pruning months'),
                    _textField(_pruning, 'e.g. March, April, May'),
                    _label('Growth rate'),
                    _textField(_growth, 'e.g. Moderate to fast'),
                    _label('Maintenance'),
                    _textField(_maintenance, 'e.g. Wipe leaves; provide support', last: true),
                    const _Rule(),
                    PinkButton(
                      label: _isEdit ? 'Save changes' : 'Add plant',
                      trailingIcon: Icons.arrow_forward_rounded,
                      busy: _saving,
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    final existingUrl = widget.plant?.imageUrl ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            width: double.infinity,
            height: 190,
            child: _selectedImage != null
                ? FutureBuilder<Uint8List>(
                    future: _selectedImage!.readAsBytes(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Image.memory(
                          snapshot.data!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        );
                      }
                      return const ColoredBox(
                        color: CatalogColors.panel,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    },
                  )
                : existingUrl.isNotEmpty
                    ? PlantImage(url: existingUrl)
                    : const ColoredBox(
                        color: CatalogColors.panel,
                        child: Center(
                          child: Icon(Icons.add_photo_alternate_outlined, size: 42),
                        ),
                      ),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _saving ? null : _pickImage,
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(_selectedImage != null || existingUrl.isNotEmpty
              ? 'Change photo'
              : 'Choose photo'),
        ),
        const SizedBox(height: 4),
        Text(
          'JPG or PNG · Maximum 5 MB',
          style: CatalogText.body(12, color: GrowMatchColors.ink),
        ),
      ],
    );
  }

  Widget _buildHeader(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 52),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3EEDC), Color(0xFFE6EBD6)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow('Plant library'),
          const SizedBox(height: 16),
          Text(title, style: CatalogText.display(46)),
          const SizedBox(height: 10),
          Text(
            _isEdit
                ? 'Keep this profile accurate, useful, and easy to care from.'
                : 'Create a clear profile that helps people understand how this plant grows.',
            style: CatalogText.body(15),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(
        text,
        style: CatalogText.body(14, color: GrowMatchColors.ink, weight: FontWeight.w700),
      ),
    );
  }

  Widget _textField(TextEditingController controller, String hint, {bool last = false}) {
    return TextFormField(
      controller: controller,
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      decoration: InputDecoration(hintText: hint),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.number, required this.title, this.optional = false});

  final String number;
  final String title;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          number,
          style: CatalogText.body(12, color: GrowMatchColors.accentBase, weight: FontWeight.w700),
        ),
        const SizedBox(width: 10),
        Text(title, style: CatalogText.display(27)),
        if (optional) ...[
          const SizedBox(width: 8),
          Text(
            'OPTIONAL',
            style: CatalogText.body(10, weight: FontWeight.w600).copyWith(letterSpacing: 1),
          ),
        ],
      ],
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 26),
      child: Divider(height: 1, color: CatalogColors.divider),
    );
  }
}
