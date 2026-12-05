import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';

// Tab indexes in AppShell.
const _catalogTab = 1;
const _recommendationTab = 2;

// Same breakpoint as the website's CSS (`@media (max-width: 800px)`).
const _wideBreakpoint = 800.0;
const _maxContentWidth = 1200.0;

/// App version of the website's homepage (`templates/index.html`).
/// Stacks everything on phones, and goes side by side on wide screens.
class HomePage extends StatelessWidget {
  const HomePage({this.onSelectTab, super.key});

  /// Switches the app's bottom tab (e.g. to the catalog).
  final ValueChanged<int>? onSelectTab;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _wideBreakpoint;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHero(wide),
              _buildDivider(wide),
              _buildSteps(wide),
              _buildExamplePlants(wide),
              _buildServices(wide),
              _buildBottomCta(wide),
            ],
          ),
        );
      },
    );
  }

  // ---------- Sections ----------

  Widget _buildHero(bool wide) {
    final additional = Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: GrowMatchColors.secondary30,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.eco_outlined, color: GrowMatchColors.ink),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: "Haven't got experience?\n",
              style: const TextStyle(
                color: GrowMatchColors.primary50,
                height: 1.4,
              ),
              children: [
                TextSpan(
                  text: "Don't worry, you're in the right place!",
                  // GoogleFonts loads the real bold file instead of faking it.
                  style: GoogleFonts.dmSans(
                    color: GrowMatchColors.ink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildEyebrow('Urban Farming & Biodiversity'),
        const SizedBox(height: 24),
        _buildHeading('Find your ', 'plant match.', fontSize: wide ? 72 : 48),
        const SizedBox(height: 16),
        const Text(
          'Personalized plant recommendations for your space, '
          'lifestyle, and vibe',
          style: TextStyle(color: GrowMatchColors.primary50, fontSize: 16),
        ),
        const SizedBox(height: 24),
        _buildButtons(primaryColor: GrowMatchColors.accentBase),
        const SizedBox(height: 32),
        additional,
      ],
    );

    final thumbnail = ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(200),
        bottom: Radius.circular(32),
      ),
      child: Image.asset(
        'assets/images/home/plant-1.jpg',
        width: double.infinity,
        height: wide ? 580 : 440,
        fit: BoxFit.cover,
      ),
    );

    final content = wide
        ? Row(
            children: [
              Expanded(flex: 10, child: text),
              const SizedBox(width: 48),
              Expanded(flex: 12, child: thumbnail),
            ],
          )
        : Column(children: [text, const SizedBox(height: 40), thumbnail]);

    return _buildContained(
      Padding(
        padding: wide
            ? const EdgeInsets.fromLTRB(48, 48, 48, 64)
            : const EdgeInsets.fromLTRB(24, 32, 24, 32),
        child: content,
      ),
    );
  }

  Widget _buildDivider(bool wide) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: const BoxDecoration(
        color: GrowMatchColors.secondary20,
        border: Border.symmetric(
          horizontal: BorderSide(color: GrowMatchColors.secondary40),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // The website hides the first phrase on small screens.
          if (wide) _buildDividerText('match your environment'),
          _buildDividerText('match your habits'),
          _buildDividerText('good for the earth'),
        ],
      ),
    );
  }

  Widget _buildSteps(bool wide) {
    final steps = [
      _buildStep(
        number: '01',
        name: 'Tell us about your space',
        description:
            'Where do you live? Will your plants grow indoors or '
            'outdoors? Help us get to know their future home.',
      ),
      _buildStep(
        number: '02',
        name: 'Find your rhythm',
        description:
            'Tell us about your gardening experience and how often '
            'you can make time to water your plants.',
      ),
      _buildStep(
        number: '03',
        name: 'Meet your match',
        description:
            'Explore plant recommendations tailored to you and start '
            'your growing journey with confidence.',
      ),
    ];

    return _buildContained(
      Padding(
        padding: EdgeInsets.fromLTRB(_side(wide), 56, _side(wide), 32),
        child: Column(
          children: [
            _buildHeading(
              'Match with only\n',
              '3 steps',
              fontSize: wide ? 56 : 40,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: wide ? 48 : 32),
            _buildRowOrColumn(wide, steps),
          ],
        ),
      ),
    );
  }

  Widget _buildExamplePlants(bool wide) {
    final cardHeight = wide ? 480.0 : 420.0;
    final plants = [
      _buildPlantCard(
        'snake-plant.jpg',
        'Snake Plant',
        'Dracaena trifasciata',
        height: cardHeight,
      ),
      _buildPlantCard(
        'zz-plant.jpg',
        'ZZ Plant',
        'Zamioculcas zamiifolia',
        height: cardHeight,
      ),
      _buildPlantCard(
        'pothos.jpg',
        'Pothos',
        'Epipremnum aureum',
        height: cardHeight,
      ),
    ];

    // The green background stays full width; only the content is limited.
    return Container(
      color: GrowMatchColors.secondary20,
      child: _buildContained(
        Padding(
          padding: EdgeInsets.fromLTRB(_side(wide), 48, _side(wide), 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildEyebrow('Know your future roommates'),
              const SizedBox(height: 24),
              _buildHeading(
                'Green has many shapes',
                '',
                fontSize: wide ? 56 : 40,
              ),
              const SizedBox(height: 24),
              _buildButtons(primaryColor: GrowMatchColors.primaryBase),
              const SizedBox(height: 32),
              _buildRowOrColumn(wide, plants),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServices(bool wide) {
    final heading = _buildHeading(
      'Match now, ',
      'Grow',
      after: ' to Life',
      fontSize: wide ? 56 : 40,
    );
    const intro = Text(
      "Discover the features we're preparing to support your "
      'gardening journey.',
      style: TextStyle(color: GrowMatchColors.primary50, fontSize: 16),
    );

    final header = wide
        ? Row(
            children: [
              Expanded(flex: 3, child: heading),
              const SizedBox(width: 32),
              const Expanded(child: intro),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [heading, const SizedBox(height: 16), intro],
          );

    final services = [
      _buildService(
        'A space for your profile',
        'One account to manage your profile and enjoy a more '
            'personalized gardening journey.',
      ),
      _buildService(
        'Your garden, your story',
        'Manage your plant collection and record watering, '
            'fertilizing, and pruning in your care log.',
      ),
      _buildService(
        'Grow Together',
        'Share ratings and your experiences caring for plants. '
            'Learn from fellow plant lovers.',
      ),
    ];

    return _buildContained(
      Padding(
        padding: EdgeInsets.fromLTRB(_side(wide), 56, _side(wide), 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildEyebrow('Beyond just discovering'),
            const SizedBox(height: 24),
            header,
            SizedBox(height: wide ? 40 : 24),
            _buildRowOrColumn(wide, services),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomCta(bool wide) {
    final image = Container(
      constraints: const BoxConstraints(maxWidth: 400),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF87AB91), width: 6),
      ),
      child: ClipOval(
        child: AspectRatio(
          aspectRatio: 1,
          child: Image.asset(
            'assets/images/home/small-plant.jpg',
            fit: BoxFit.cover,
          ),
        ),
      ),
    );

    final button = FilledButton(
      onPressed: () => onSelectTab?.call(_recommendationTab),
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF618C3D),
        foregroundColor: Colors.white,
      ),
      child: const Text('Get Your Match →'),
    );

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildEyebrow(
          'One plant to start it all',
          color: const Color(0xFFADC68F),
        ),
        const SizedBox(height: 24),
        _buildHeading(
          'Small spaces, Growing Possibilities',
          '',
          fontSize: wide ? 56 : 40,
          color: GrowMatchColors.primary10,
        ),
        const SizedBox(height: 24),
        button,
      ],
    );

    final content = wide
        ? Row(
            children: [
              Expanded(child: text),
              const SizedBox(width: 48),
              Expanded(child: Center(child: image)),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              text,
              const SizedBox(height: 32),
              Center(child: image),
            ],
          );

    return _buildContained(
      Container(
        margin: wide
            ? const EdgeInsets.fromLTRB(48, 64, 48, 96)
            : const EdgeInsets.fromLTRB(16, 32, 16, 48),
        padding: wide ? const EdgeInsets.all(64) : const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: GrowMatchColors.primaryBase,
          borderRadius: BorderRadius.circular(32),
        ),
        child: content,
      ),
    );
  }

  // ---------- Layout helpers ----------

  /// One divider phrase; Flexible lets it wrap instead of overflowing.
  Widget _buildDividerText(String text) {
    return Flexible(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: GrowMatchColors.secondaryBase),
        ),
      ),
    );
  }

  /// Side padding: roomier on wide screens.
  double _side(bool wide) => wide ? 48 : 24;

  /// Centers [child] and stops it from getting wider than [_maxContentWidth].
  Widget _buildContained(Widget child) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
        child: child,
      ),
    );
  }

  /// Side by side on wide screens, stacked on phones.
  Widget _buildRowOrColumn(bool wide, List<Widget> children) {
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 32,
      children: [for (final child in children) Expanded(child: child)],
    );
  }

  // ---------- Small pieces ----------

  /// The small uppercase label with a line in front, e.g. "— URBAN FARMING".
  Widget _buildEyebrow(
    String text, {
    Color color = GrowMatchColors.secondaryBase,
  }) {
    return Row(
      children: [
        Container(width: 24, height: 1, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text.toUpperCase(),
            style: GoogleFonts.dmSans(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 3,
            ),
          ),
        ),
      ],
    );
  }

  /// A serif heading; [italic] is shown in pink italics, like the website.
  Widget _buildHeading(
    String text,
    String italic, {
    String after = '',
    double fontSize = 40,
    Color color = GrowMatchColors.ink,
    TextAlign textAlign = TextAlign.start,
  }) {
    final style = GoogleFonts.dmSerifDisplay(
      fontSize: fontSize,
      height: 1.1,
      letterSpacing: -1,
      color: color,
    );

    return Text.rich(
      TextSpan(
        text: text,
        style: style,
        children: [
          TextSpan(
            text: italic,
            style: GoogleFonts.dmSerifDisplay(
              textStyle: style,
              fontStyle: FontStyle.italic,
              color: GrowMatchColors.accentBase,
            ),
          ),
          TextSpan(text: after),
        ],
      ),
      textAlign: textAlign,
    );
  }

  /// "Get Your Match" and "Explore Catalog".
  Widget _buildButtons({required Color primaryColor}) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        FilledButton(
          onPressed: () => onSelectTab?.call(_recommendationTab),
          style: FilledButton.styleFrom(backgroundColor: primaryColor),
          child: const Text('Get Your Match'),
        ),
        OutlinedButton(
          onPressed: () => onSelectTab?.call(_catalogTab),
          child: const Text('Explore Catalog'),
        ),
      ],
    );
  }

  Widget _buildStep({
    required String number,
    required String name,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.only(top: 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: GrowMatchColors.secondaryBase)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: GoogleFonts.dmSerifDisplay(
              fontSize: 48,
              color: GrowMatchColors.secondary50,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: GrowMatchColors.secondaryBase,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(color: GrowMatchColors.secondary50),
          ),
        ],
      ),
    );
  }

  Widget _buildPlantCard(
    String image,
    String name,
    String scientificName, {
    required double height,
  }) {
    // Dark green fade at the bottom so the white text stays readable.
    const fade = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xB306351B), Color(0x00000000)],
        ),
      ),
    );

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: GrowMatchColors.primary10,
          ),
        ),
        Text(
          scientificName,
          style: const TextStyle(
            fontSize: 18,
            fontStyle: FontStyle.italic,
            color: GrowMatchColors.primary10,
          ),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset('assets/images/home/$image', fit: BoxFit.cover),
              fade,
              Positioned(left: 24, bottom: 20, child: info),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildService(String name, String description) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: GrowMatchColors.secondary20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: GrowMatchColors.secondaryBase,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(color: GrowMatchColors.secondary50),
          ),
        ],
      ),
    );
  }
}
