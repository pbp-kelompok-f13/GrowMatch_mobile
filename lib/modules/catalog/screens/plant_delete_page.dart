import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_state.dart';
import '../models/plant.dart';
import '../widgets/catalog_style.dart';
import '../widgets/catalog_widgets.dart';

/// Confirmation screen for removing a plant. Pops `true` once it is deleted.
class PlantDeletePage extends StatefulWidget {
  const PlantDeletePage({required this.plant, super.key});

  final Plant plant;

  @override
  State<PlantDeletePage> createState() => _PlantDeletePageState();
}

class _PlantDeletePageState extends State<PlantDeletePage> {
  bool _deleting = false;

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _delete() async {
    final auth = context.read<AuthState>();
    final token = auth.token;
    if (token == null) {
      _toast('Please log in again.');
      return;
    }

    setState(() => _deleting = true);
    try {
      await context.read<ApiClient>().deletePlant(widget.plant.id, token: token);
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (e.statusCode == 401) await auth.logout();
      if (!mounted) return;
      setState(() => _deleting = false);
      _toast(
        e.statusCode == 401
            ? 'Please log in again.'
            : e.statusCode == 403
            ? 'Only admins can delete plants.'
            : e.readableMessage,
      );
    } on Exception {
      if (!mounted) return;
      setState(() => _deleting = false);
      _toast('Could not reach the server. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final plant = widget.plant;

    return Scaffold(
      appBar: AppBar(title: const Text('Delete plant'), centerTitle: true),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF1F0DF), Color(0xFFF4EDDB)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHero(plant),
                const SizedBox(height: 22),
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: GrowMatchColors.accent10,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.eco_outlined, color: GrowMatchColors.accentBase),
                ),
                const SizedBox(height: 18),
                Text(
                  'PERMANENT ACTION',
                  style: TextStyle(
                    fontFamily: GrowMatchTheme.subheadingFont,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                    color: GrowMatchColors.accentBase,
                  ),
                ),
                const SizedBox(height: 10),
                Text('Remove this plant?', style: CatalogText.display(42)),
                const SizedBox(height: 12),
                Text(
                  '${plant.name} and all of its care details will be removed from the catalog. This can’t be undone.',
                  style: CatalogText.body(16, height: 1.55),
                ),
                const SizedBox(height: 20),
                _buildWhatWillBeDeleted(),
                const SizedBox(height: 24),
                PinkButton(
                  label: 'Yes, delete plant',
                  busy: _deleting,
                  onPressed: _delete,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _deleting ? null : () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: CatalogColors.card,
                      minimumSize: const Size(0, 54),
                      side: const BorderSide(color: CatalogColors.inputBorder),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      'Keep plant',
                      style: CatalogText.body(17, color: GrowMatchColors.ink, weight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHero(Plant plant) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        height: 300,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PlantImage(url: plant.imageUrl),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.45, 1],
                  colors: [Color(0x00073F29), Color(0xFF14503A)],
                ),
              ),
            ),
            Positioned(
              left: 22,
              right: 22,
              bottom: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'SELECTED PLANT',
                    style: TextStyle(
                      fontFamily: GrowMatchTheme.subheadingFont,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.6,
                      color: CatalogColors.lime,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(plant.name, style: CatalogText.display(36, color: Colors.white)),
                  if (plant.scientificName.isNotEmpty)
                    Text(
                      plant.scientificName,
                      style: CatalogText.body(14, color: const Color(0xCCFFFFFF)).copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWhatWillBeDeleted() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: const BoxDecoration(
        color: Color(0xFFFFF5FA),
        // No borderRadius here: Flutter rejects one on a non-uniform border.
        border: Border(left: BorderSide(color: GrowMatchColors.accentBase, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What will be deleted',
            style: CatalogText.body(16, color: GrowMatchColors.ink, weight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text('Plant profile · Image · Care details', style: CatalogText.body(13)),
        ],
      ),
    );
  }
}
