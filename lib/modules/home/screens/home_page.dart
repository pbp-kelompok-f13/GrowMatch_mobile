import 'package:material_ui/material_ui.dart';

import '../../../config/theme.dart';

// Tab indexes in AppShell.
const _catalogTab = 1;
const _recommendationTab = 2;

const _wideBreakpoint = 800.0;
const _maxContentWidth = 1200.0;

/// App version of the website's homepage (`templates/index.html`).
/// Stacks everything on phones, and goes side by side on wide screens.
/// All fonts come from the theme's text styles (see `config/theme.dart`).
class HomePage extends StatelessWidget {
  const HomePage({this.onSelectTab, super.key});

  /// Switches the app's bottom tab (e.g. to the catalog).
  final ValueChanged<int>? onSelectTab;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _wideBreakpoint;
        final styles = Theme.of(context).textTheme;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHero(styles, wide),
              _buildDivider(styles, wide),
              _buildSteps(styles, wide),
              _buildExamplePlants(styles, wide),
              _buildServices(styles, wide),
              _buildBottomCta(styles, wide),
            ],
          ),
        );
      },
    );
  }

  // ---------- Sections ----------

  Widget _buildHero(TextTheme styles, bool wide) {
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
        const SizedBox(width: 20),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: "Haven't got experience?\n",
              style: styles.bodyMedium?.copyWith(
                color: GrowMatchColors.primary50,
                height: 1.6,
              ),
              children: [
                TextSpan(
                  text: "Don't worry, you're in the right place!",
                  style: styles.bodyMedium?.copyWith(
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
        _buildEyebrow(styles, 'Urban Farming & Biodiversity'),
        const SizedBox(height: 32),
        _buildHeading(
          styles,
          'Find your ',
          'plant match.',
          fontSize: wide ? 72 : 48,
        ),
        const SizedBox(height: 24),
        Text(
          'Personalized plant recommendations for your space, '
          'lifestyle, and vibe',
          style: styles.bodyLarge?.copyWith(
            color: GrowMatchColors.primary50,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 40),
        _buildButtons(primaryColor: GrowMatchColors.accentBase),
        const SizedBox(height: 48),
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
              const SizedBox(width: 72),
              Expanded(flex: 12, child: thumbnail),
            ],
          )
        : Column(children: [text, const SizedBox(height: 56), thumbnail]);

    return _buildContained(
      Padding(padding: _sectionPadding(wide), child: content),
    );
  }

  Widget _buildDivider(TextTheme styles, bool wide) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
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
          if (wide) _buildDividerText(styles, 'match your environment'),
          _buildDividerText(styles, 'match your habits'),
          _buildDividerText(styles, 'good for the earth'),
        ],
      ),
    );
  }

  Widget _buildSteps(TextTheme styles, bool wide) {
    final steps = [
      _buildStep(
        styles,
        number: '01',
        name: 'Tell us about your space',
        description:
            'Where do you live? Will your plants grow indoors or '
            'outdoors? Help us get to know their future home.',
      ),
      _buildStep(
        styles,
        number: '02',
        name: 'Find your rhythm',
        description:
            'Tell us about your gardening experience and how often '
            'you can make time to water your plants.',
      ),
      _buildStep(
        styles,
        number: '03',
        name: 'Meet your match',
        description:
            'Explore plant recommendations tailored to you and start '
            'your growing journey with confidence.',
      ),
    ];

    return _buildContained(
      Padding(
        padding: _sectionPadding(wide),
        child: Column(
          children: [
            _buildHeading(
              styles,
              'Match with only\n',
              '3 steps',
              fontSize: wide ? 56 : 40,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: wide ? 72 : 48),
            _buildRowOrColumn(wide, steps),
          ],
        ),
      ),
    );
  }

  Widget _buildExamplePlants(TextTheme styles, bool wide) {
    final cardHeight = wide ? 480.0 : 420.0;
    final plants = [
      _buildPlantCard(
        styles,
        'snake-plant.jpg',
        'Snake Plant',
        'Dracaena trifasciata',
        height: cardHeight,
      ),
      _buildPlantCard(
        styles,
        'zz-plant.jpg',
        'ZZ Plant',
        'Zamioculcas zamiifolia',
        height: cardHeight,
      ),
      _buildPlantCard(
        styles,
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
          padding: _sectionPadding(wide),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildEyebrow(styles, 'Know your future roommates'),
              const SizedBox(height: 32),
              _buildHeading(
                styles,
                'Green has many shapes',
                '',
                fontSize: wide ? 56 : 40,
              ),
              const SizedBox(height: 40),
              _buildButtons(primaryColor: GrowMatchColors.primaryBase),
              const SizedBox(height: 56),
              _buildRowOrColumn(wide, plants),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServices(TextTheme styles, bool wide) {
    final heading = _buildHeading(
      styles,
      'Match now, ',
      'Grow',
      after: ' to Life',
      fontSize: wide ? 56 : 40,
    );
    final intro = Text(
      "Discover the features we're preparing to support your "
      'gardening journey.',
      style: styles.bodyLarge?.copyWith(
        color: GrowMatchColors.primary50,
        height: 1.6,
      ),
    );

    final header = wide
        ? Row(
            children: [
              Expanded(flex: 3, child: heading),
              const SizedBox(width: 48),
              Expanded(child: intro),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [heading, const SizedBox(height: 24), intro],
          );

    final services = [
      _buildService(
        styles,
        'A space for your profile',
        'One account to manage your profile and enjoy a more '
            'personalized gardening journey.',
      ),
      _buildService(
        styles,
        'Your garden, your story',
        'Manage your plant collection and record watering, '
            'fertilizing, and pruning in your care log.',
      ),
      _buildService(
        styles,
        'Grow Together',
        'Share ratings and your experiences caring for plants. '
            'Learn from fellow plant lovers.',
      ),
    ];

    return _buildContained(
      Padding(
        padding: _sectionPadding(wide),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildEyebrow(styles, 'Beyond just discovering'),
            const SizedBox(height: 32),
            header,
            SizedBox(height: wide ? 64 : 40),
            _buildRowOrColumn(wide, services),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomCta(TextTheme styles, bool wide) {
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
          styles,
          'One plant to start it all',
          color: const Color(0xFFADC68F),
        ),
        const SizedBox(height: 32),
        _buildHeading(
          styles,
          'Small spaces, Growing Possibilities',
          '',
          fontSize: wide ? 56 : 40,
          color: GrowMatchColors.primary10,
        ),
        const SizedBox(height: 40),
        button,
      ],
    );

    final content = wide
        ? Row(
            children: [
              Expanded(child: text),
              const SizedBox(width: 72),
              Expanded(child: Center(child: image)),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              text,
              const SizedBox(height: 48),
              Center(child: image),
            ],
          );

    return _buildContained(
      Container(
        margin: wide
            ? const EdgeInsets.fromLTRB(64, 64, 64, 120)
            : const EdgeInsets.fromLTRB(16, 32, 16, 64),
        padding: wide ? const EdgeInsets.all(80) : const EdgeInsets.all(32),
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
  Widget _buildDividerText(TextTheme styles, String text) {
    return Flexible(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: styles.bodyMedium?.copyWith(
            color: GrowMatchColors.secondaryBase,
          ),
        ),
      ),
    );
  }

  /// Side padding, like the website's gutter: roomier on wide screens.
  double _side(bool wide) => wide ? 64 : 32;

  /// Padding around each section's content.
  EdgeInsets _sectionPadding(bool wide) =>
      EdgeInsets.symmetric(horizontal: _side(wide), vertical: wide ? 96 : 64);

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
      spacing: 48,
      children: [for (final child in children) Expanded(child: child)],
    );
  }

  // ---------- Small pieces ----------

  /// The small uppercase label with a line in front, e.g. "— URBAN FARMING".
  Widget _buildEyebrow(
    TextTheme styles,
    String text, {
    Color color = GrowMatchColors.secondaryBase,
  }) {
    return Row(
      children: [
        Container(width: 24, height: 1, color: color),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            text.toUpperCase(),
            style: styles.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
              letterSpacing: 3,
            ),
          ),
        ),
      ],
    );
  }

  /// A big heading (theme's display style); [italic] is shown in pink
  /// italics, like the website.
  Widget _buildHeading(
    TextTheme styles,
    String text,
    String italic, {
    String after = '',
    double fontSize = 40,
    Color color = GrowMatchColors.ink,
    TextAlign textAlign = TextAlign.start,
  }) {
    final style = styles.displaySmall?.copyWith(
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
            style: style?.copyWith(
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

  Widget _buildStep(
    TextTheme styles, {
    required String number,
    required String name,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 40),
      padding: const EdgeInsets.only(top: 32),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: GrowMatchColors.secondaryBase)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: styles.displaySmall?.copyWith(
              fontSize: 48,
              color: GrowMatchColors.secondary50,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            name,
            style: styles.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: GrowMatchColors.secondaryBase,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: styles.bodyMedium?.copyWith(
              color: GrowMatchColors.secondary50,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlantCard(
    TextTheme styles,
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
          style: styles.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: GrowMatchColors.primary10,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          scientificName,
          style: styles.bodyLarge?.copyWith(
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
              Positioned(left: 28, right: 28, bottom: 28, child: info),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildService(TextTheme styles, String name, String description) {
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
            style: styles.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: GrowMatchColors.secondaryBase,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: styles.bodyMedium?.copyWith(
              color: GrowMatchColors.secondary50,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
