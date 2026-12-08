import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:growmatch_mobile/modules/catalog/models/plant.dart';
import 'package:growmatch_mobile/modules/catalog/models/plant_choices.dart';
import 'package:growmatch_mobile/modules/catalog/models/plant_draft.dart';
import 'package:growmatch_mobile/modules/catalog/screens/catalog_page.dart';
import 'package:growmatch_mobile/services/api_client.dart';
import 'package:growmatch_mobile/services/auth_state.dart';

import 'support/fake_api_client.dart';

const _plants = [
  Plant(
    id: '1',
    name: 'Monstera',
    scientificName: 'Monstera deliciosa',
    sunlight: 'Bright, indirect',
    watering: 'Moderate',
  ),
  Plant(id: '2', name: 'Rubber plant', scientificName: 'Ficus elastica'),
];

Widget _catalogApp(FakeApiClient api, {bool staff = false}) {
  return MultiProvider(
    key: UniqueKey(), // fresh providers on every pumpWidget
    providers: [
      Provider<ApiClient>.value(value: api),
      ChangeNotifierProvider<AuthState>(
        create: (_) => AuthState(
          api,
          initialToken: staff ? 'token' : null,
          initialUsername: staff ? 'boss' : null,
          initialIsStaff: staff,
        ),
      ),
    ],
    child: const MaterialApp(home: Scaffold(body: CatalogPage())),
  );
}

void main() {
  group('Plant model', () {
    test('Plant.fromJson membaca semua field dari API', () {
      final plant = Plant.fromJson({
        'id': 'b1f3c3a0-0000-4000-8000-000000000001',
        'perenual_id': 12,
        'name': 'Monstera',
        'scientific_name': 'Monstera deliciosa',
        'description': 'Tanaman hias',
        'image_url': 'https://example.com/m.jpg',
        'image_attribution': '',
        'indoor': true,
        'sunlight': 'Part shade',
        'watering': 'Average',
        'watering_interval': '7 days',
        'difficulty': 'Easy',
        'soil': ['loam'],
        'propagation': ['stem cutting'],
        'pruning_month': ['March'],
        'growth_rate': 'High',
        'maintenance': 'Low',
        'average_rating': 4,
      });

      expect(plant.name, 'Monstera');
      expect(plant.perenualId, 12);
      expect(plant.indoor, isTrue);
      expect(plant.soil, ['loam']);
      expect(plant.averageRating, 4.0);
    });

    test('Plant.fromJson menangani nilai null dan kosong', () {
      final plant = Plant.fromJson({
        'id': 'x',
        'name': 'Fern',
        'indoor': null,
        'perenual_id': null,
        'soil': null,
        'average_rating': 0,
      });

      expect(plant.indoor, isNull);
      expect(plant.perenualId, isNull);
      expect(plant.soil, isEmpty);
      expect(plant.sunlight, '');
      expect(plant.averageRating, 0.0);
    });

    test('PlantFilterOptions.fromJson membaca daftar pilihan', () {
      final options = PlantFilterOptions.fromJson({
        'sunlight': ['Full sun'],
        'watering': ['Average', 'Minimum'],
        'difficulty': [],
      });

      expect(options.sunlight, ['Full sun']);
      expect(options.watering.length, 2);
      expect(options.difficulty, isEmpty);
    });
  });

  group('PlantDraft', () {
    test('splitList trims and drops empty items', () {
      expect(PlantDraft.splitList(' a, b ,, c '), ['a', 'b', 'c']);
      expect(PlantDraft.splitList('   '), isEmpty);
    });

    test('toJson sends care lists as real lists', () {
      final json = const PlantDraft(
        name: '  Monstera ',
        soil: 'Well-draining, peat-based potting mix',
        pruningMonth: '',
      ).toJson();

      expect(json['name'], 'Monstera');
      expect(json['soil'], ['Well-draining', 'peat-based potting mix']);
      expect(json['pruning_month'], isEmpty);
      expect(json['propagation'], isEmpty);
    });

    test('toJson never sends image_url (images are not editable yet)', () {
      expect(
        const PlantDraft(name: 'Fern').toJson().containsKey('image_url'),
        isFalse,
      );
    });

    test('fromPlant round-trips through the form text', () {
      const plant = Plant(
        id: '1',
        name: 'Monstera',
        soil: ['loam', 'perlite'],
        pruningMonth: ['March'],
        sunlight: 'Bright, indirect',
      );
      final draft = PlantDraft.fromPlant(plant);

      expect(draft.soil, 'loam, perlite');
      expect(PlantDraft.splitList(draft.soil), plant.soil);
      expect(draft.sunlight, 'Bright, indirect');
    });
  });

  group('PlantChoices.merge', () {
    test('keeps defaults first and lists each value once, ignoring case', () {
      final merged = PlantChoices.merge(
        ['Easy', 'Hard'],
        ['easy', 'Medium', ''],
        current: 'Medium ',
      );
      expect(merged, ['Easy', 'Hard', 'Medium']);
    });

    test('includes the current value even if it is not a known choice', () {
      expect(
        PlantChoices.merge(['Easy'], const [], current: 'Very hard'),
        ['Easy', 'Very hard'],
      );
    });
  });

  group('ApiException.fieldErrors', () {
    test('maps each field to its first message', () {
      const error = ApiException(
        400,
        '{"image": ["Upload a JPG or PNG image."], "name": ["Required."]}',
      );
      expect(error.fieldErrors, {
        'image': 'Upload a JPG or PNG image.',
        'name': 'Required.',
      });
    });

    test('is empty for non-JSON bodies', () {
      expect(const ApiException(500, '<html>').fieldErrors, isEmpty);
    });
  });

  group('CatalogPage', () {
    void useTallScreen(WidgetTester tester) {
      // Tall enough that every card is built (ListView builds lazily).
      tester.view.physicalSize = const Size(800, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('lists the plants from the API', (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(_catalogApp(FakeApiClient(plants: _plants)));
      await tester.pumpAndSettle();

      expect(find.text('Monstera'), findsOneWidget);
      expect(find.text('Rubber plant'), findsOneWidget);
      expect(find.text('Meet this plant'), findsNWidgets(2));
    });

    testWidgets('only staff see the Add plant button', (tester) async {
      useTallScreen(tester);

      await tester.pumpWidget(_catalogApp(FakeApiClient(plants: _plants)));
      await tester.pumpAndSettle();
      expect(find.text('Add plant'), findsNothing);

      await tester.pumpWidget(
        _catalogApp(FakeApiClient(plants: _plants), staff: true),
      );
      await tester.pumpAndSettle();
      expect(find.text('Add plant'), findsOneWidget);
    });

    testWidgets('searching asks the API again with the typed text', (
      tester,
    ) async {
      useTallScreen(tester);
      final api = FakeApiClient(plants: _plants);
      await tester.pumpWidget(_catalogApp(api));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'rubber');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(api.plantQueries.last['search'], 'rubber');
      expect(find.text('Monstera'), findsNothing);
      expect(find.text('Rubber plant'), findsOneWidget);
    });

    testWidgets('the filter button opens the filter panel', (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(_catalogApp(FakeApiClient(plants: _plants)));
      await tester.pumpAndSettle();
      expect(find.text('Filters'), findsNothing);

      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Filters'), findsOneWidget);
      expect(find.text('All light levels'), findsOneWidget);
    });

    testWidgets('shows an empty state when nothing matches', (tester) async {
      useTallScreen(tester);
      await tester.pumpWidget(_catalogApp(FakeApiClient()));
      await tester.pumpAndSettle();

      expect(find.text('No plants found.'), findsOneWidget);
    });
  });
}
