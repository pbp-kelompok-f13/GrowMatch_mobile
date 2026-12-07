import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:growmatch_mobile/config/theme.dart';
import 'package:growmatch_mobile/modules/recommendation/models/recommendation_models.dart';
import 'package:growmatch_mobile/modules/recommendation/screens/recommendation_edit_page.dart';
import 'package:growmatch_mobile/modules/recommendation/screens/recommendation_history_page.dart';
import 'package:growmatch_mobile/modules/recommendation/screens/recommendation_page.dart';
import 'package:growmatch_mobile/modules/recommendation/screens/recommendation_result_page.dart';
import 'package:growmatch_mobile/modules/recommendation/screens/recommendation_wizard_page.dart';
import 'package:growmatch_mobile/services/api_client.dart';
import 'package:growmatch_mobile/services/auth_state.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Map<String, dynamic> _sampleRecommendationJson({
  String id = 'rec-1',
  String locationName = 'Depok',
  String city = 'Depok',
  String spaceType = 'indoor',
  String spaceTypeDisplay = 'Indoor',
  String wateringFrequency = 'average',
  String experienceLevel = 'beginner',
  String experienceLevelDisplay = 'Beginner',
  double? temperature = 31.0,
  double? humidity = 78.0,
  bool hasWeather = true,
}) {
  return {
    'id': id,
    'user': 'kevin',
    'location_name': locationName,
    'city': city,
    'latitude': -6.4,
    'longitude': 106.8,
    'space_type': spaceType,
    'space_type_display': spaceTypeDisplay,
    'watering_frequency': wateringFrequency,
    'watering_frequency_display': 'Sometimes (2-3 times a week)',
    'watering_label': 'Sometimes',
    'experience_level': experienceLevel,
    'experience_level_display': experienceLevelDisplay,
    'temperature': temperature,
    'humidity': humidity,
    'has_weather': hasWeather,
    'created_at': '2026-12-07T02:30:00Z',
    'updated_at': '2026-12-07T02:30:00Z',
  };
}

Map<String, dynamic> _samplePlantsResponseJson({
  List<Map<String, dynamic>>? plants,
}) {
  return {
    'recommendation': _sampleRecommendationJson(),
    'plants':
        plants ??
        [
          {
            'id': 'plant-1',
            'detail_url': '/plants/plant-1/',
            'name': 'Pothos',
            'scientific_name': 'Epipremnum aureum',
            'image_url': '',
            'indoor': true,
            'sunlight': 'part shade',
            'watering': 'average',
            'difficulty': 'easy',
            'score': 98.5,
            'match_percent': 100,
            'reasons': [
              'Thrives indoors',
              'Matches your watering rhythm',
              'Beginner-friendly care',
            ],
          },
        ],
    'lookup': {
      'enabled': true,
      'lookups_left': 4,
      'added': 2,
      'message': 'Added 2 extra plants from Perenual',
    },
  };
}

Widget _wrapWithProviders({
  required Widget child,
  required ApiClient apiClient,
  String? token = 'test-token',
}) {
  return MultiProvider(
    providers: [
      Provider<ApiClient>.value(value: apiClient),
      ChangeNotifierProvider<AuthState>(
        create: (_) => AuthState(
          apiClient,
          initialToken: token,
          initialUsername: token == null ? null : 'kevin',
        ),
      ),
    ],
    child: MaterialApp(
      theme: GrowMatchTheme.light,
      home: child,
    ),
  );
}

void main() {
  group('Recommendation models', () {
    test('parses RecommendationRequest and derives display helpers', () {
      final rec = RecommendationRequest.fromJson(_sampleRecommendationJson());

      expect(rec.id, 'rec-1');
      expect(rec.displayCity, 'Depok');
      expect(rec.displaySpace, 'Indoor');
      expect(rec.wateringTitle, 'Sometimes');
      expect(rec.wateringNote, '2-3 times a week');
      expect(rec.displayExperience, 'Beginner');
      expect(rec.hasWeather, isTrue);
      expect(rec.temperature, 31.0);
      expect(rec.humidity, 78.0);
    });

    test('parses RecommendationPlantsResponse with Perenual lookup', () {
      final resp = RecommendationPlantsResponse.fromJson(
        _samplePlantsResponseJson(),
      );

      expect(resp.recommendation.displayCity, 'Depok');
      expect(resp.plants, hasLength(1));
      expect(resp.plants.first.name, 'Pothos');
      expect(resp.plants.first.matchPercent, 100);
      expect(resp.plants.first.quickMetaLabel, 'Part shade · Easy');
      expect(resp.lookup.enabled, isTrue);
      expect(resp.lookup.lookupsLeft, 4);
    });
  });

  group('ApiException & ApiClient recommendation endpoints', () {
    test('extracts nested validation errors cleanly', () {
      const nested = ApiException(
        400,
        '{"status":"error","errors":{"location_name":["Location not found."]}}',
      );
      const flat = ApiException(
        400,
        '{"location_name":["Location must be at least 2 characters."]}',
      );

      expect(nested.readableMessage, 'Location not found.');
      expect(flat.readableMessage, 'Location must be at least 2 characters.');
    });

    test('calls recommendation CRUD and plants endpoints with Token header', () async {
      final recordedRequests = <http.Request>[];
      final mockClient = MockClient((request) async {
        recordedRequests.add(request);
        if (request.url.path.endsWith('/recommendation/api/options/')) {
          return http.Response(
            jsonEncode({
              'space_type': [
                {'value': 'indoor', 'label': 'Indoor'},
              ],
              'watering_frequency': [],
              'experience_level': [],
              'sunlight_filters': [
                {'value': 'low', 'label': 'Low light'},
              ],
              'difficulty_filters': [
                {'value': 'easy', 'label': 'Easy'},
              ],
            }),
            200,
          );
        }
        if (request.method == 'GET' &&
            request.url.path.endsWith('/recommendation/api/')) {
          return http.Response(jsonEncode([_sampleRecommendationJson()]), 200);
        }
        if (request.method == 'POST' &&
            request.url.path.endsWith('/recommendation/api/')) {
          return http.Response(jsonEncode(_sampleRecommendationJson()), 201);
        }
        if (request.method == 'PATCH' &&
            request.url.path.endsWith('/recommendation/api/rec-1/')) {
          return http.Response(
            jsonEncode(_sampleRecommendationJson(city: 'Bandung', locationName: 'Bandung')),
            200,
          );
        }
        if (request.method == 'GET' &&
            request.url.path.endsWith('/recommendation/api/rec-1/plants/')) {
          return http.Response(jsonEncode(_samplePlantsResponseJson()), 200);
        }
        if (request.method == 'DELETE' &&
            request.url.path.endsWith('/recommendation/api/rec-1/')) {
          return http.Response('', 204);
        }
        return http.Response('Not found', 404);
      });

      final api = ApiClient(client: mockClient);

      final opts = await api.getRecommendationOptions();
      expect(opts.sunlightFilters.first.value, 'low');

      final list = await api.getRecommendations(
        token: 'abc123',
        spaceType: 'indoor',
      );
      expect(list, hasLength(1));

      final created = await api.createRecommendation(
        token: 'abc123',
        locationName: 'Depok',
        spaceType: 'indoor',
        wateringFrequency: 'average',
        experienceLevel: 'beginner',
      );
      expect(created.id, 'rec-1');

      final updated = await api.updateRecommendation(
        'rec-1',
        token: 'abc123',
        locationName: 'Bandung',
      );
      expect(updated.displayCity, 'Bandung');

      final plants = await api.getRecommendationPlants(
        'rec-1',
        token: 'abc123',
        sunlight: 'low',
        difficulty: 'easy',
      );
      expect(plants.plants.first.name, 'Pothos');

      await api.deleteRecommendation('rec-1', token: 'abc123');

      final listReq = recordedRequests[1];
      expect(listReq.headers['Authorization'], 'Token abc123');
      expect(listReq.url.queryParameters['space_type'], 'indoor');

      final plantsReq = recordedRequests[4];
      expect(plantsReq.url.queryParameters['sunlight'], 'low');
      expect(plantsReq.url.queryParameters['difficulty'], 'easy');
    });
  });

  group('Recommendation screens widget tests', () {
    testWidgets('RecommendationPage renders landing copy and CTAs', (
      tester,
    ) async {
      final api = ApiClient(
        client: MockClient((_) async => http.Response('{}', 200)),
      );
      var started = false;
      var openedHistory = false;

      await tester.pumpWidget(
        _wrapWithProviders(
          apiClient: api,
          child: Scaffold(
            body: RecommendationPage(
              onStartMatch: () => started = true,
              onOpenHistory: () => openedHistory = true,
            ),
          ),
        ),
      );

      expect(find.text('Get Your Match →'), findsOneWidget);
      expect(find.text('View your recommendation history'), findsOneWidget);
      expect(find.text('Tell us about your space'), findsOneWidget);

      await tester.tap(find.text('Get Your Match →'));
      await tester.pumpAndSettle();
      expect(started, isTrue);

      await tester.tap(find.text('View your recommendation history'));
      await tester.pumpAndSettle();
      expect(openedHistory, isTrue);
    });

    testWidgets('RecommendationWizardPage validates city and submits 4 steps', (
      tester,
    ) async {
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.method == 'POST') {
            return http.Response(jsonEncode(_sampleRecommendationJson()), 201);
          }
          return http.Response('{}', 200);
        }),
      );
      RecommendationRequest? created;

      await tester.pumpWidget(
        _wrapWithProviders(
          apiClient: api,
          child: RecommendationWizardPage(
            onCreated: (rec) => created = rec,
          ),
        ),
      );

      expect(find.text('01 / 04'), findsOneWidget);

      // Submitting empty city triggers validation error.
      await tester.tap(find.text('Continue →'));
      await tester.pump();
      expect(
        find.text('Location must be at least 2 characters.'),
        findsOneWidget,
      );

      // Enter valid city and step through 01 -> 02 -> 03 -> 04.
      await tester.enterText(find.byType(TextField), 'Depok');
      await tester.tap(find.text('Continue →'));
      await tester.pumpAndSettle();
      expect(find.text('02 / 04'), findsOneWidget);

      await tester.tap(find.text('Outdoor'));
      await tester.tap(find.text('Continue →'));
      await tester.pumpAndSettle();
      expect(find.text('03 / 04'), findsOneWidget);

      await tester.tap(find.text('Often'));
      await tester.tap(find.text('Continue →'));
      await tester.pumpAndSettle();
      expect(find.text('04 / 04'), findsOneWidget);

      await tester.tap(find.text('Get Your Match →'));
      await tester.pumpAndSettle();

      expect(created, isNotNull);
      expect(created!.displayCity, 'Depok');
    });

    testWidgets('RecommendationResultPage renders stats, Perenual banner, and plants', (
      tester,
    ) async {
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/options/')) {
            return http.Response(
              jsonEncode({
                'space_type': [],
                'watering_frequency': [],
                'experience_level': [],
                'sunlight_filters': [
                  {'value': 'low', 'label': 'Low light'},
                ],
                'difficulty_filters': [
                  {'value': 'easy', 'label': 'Easy'},
                ],
              }),
              200,
            );
          }
          return http.Response(jsonEncode(_samplePlantsResponseJson()), 200);
        }),
      );

      await tester.pumpWidget(
        _wrapWithProviders(
          apiClient: api,
          child: const RecommendationResultPage(recommendationId: 'rec-1'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('31°C'), findsOneWidget);
      expect(find.text('78%'), findsOneWidget);
      expect(find.text('Pothos'), findsOneWidget);
      expect(find.text('100% match'), findsOneWidget);
      expect(
        find.textContaining('Added 2 extra plants from Perenual'),
        findsOneWidget,
      );
      expect(find.text('Sunlight: All'), findsOneWidget);
      expect(find.text('Care level: All'), findsOneWidget);
    });

    testWidgets('RecommendationHistoryPage renders cards and handles delete', (
      tester,
    ) async {
      var deleted = false;
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.method == 'DELETE') {
            deleted = true;
            return http.Response('', 204);
          }
          return http.Response(
            jsonEncode([
              _sampleRecommendationJson(id: 'rec-1', city: 'Depok'),
              _sampleRecommendationJson(
                id: 'rec-2',
                city: 'Bogor',
                locationName: 'Bogor',
                temperature: null,
                humidity: null,
                hasWeather: false,
              ),
            ]),
            200,
          );
        }),
      );

      await tester.pumpWidget(
        _wrapWithProviders(
          apiClient: api,
          child: const RecommendationHistoryPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Depok'), findsOneWidget);
      expect(find.text('Bogor'), findsOneWidget);
      expect(
        find.textContaining("Weather data isn't available yet"),
        findsOneWidget,
      );

      await tester.tap(find.text('Delete').first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(deleted, isTrue);
      expect(find.text('Depok'), findsNothing);
      expect(find.text('Bogor'), findsOneWidget);
    });

    testWidgets('RecommendationEditPage pre-fills values and saves PATCH', (
      tester,
    ) async {
      String? patchedCity;
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.method == 'PATCH') {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            patchedCity = body['location_name'] as String?;
            return http.Response(
              jsonEncode(
                _sampleRecommendationJson(
                  city: patchedCity ?? 'Bandung',
                  locationName: patchedCity ?? 'Bandung',
                ),
              ),
              200,
            );
          }
          return http.Response('{}', 200);
        }),
      );

      final initial = RecommendationRequest.fromJson(
        _sampleRecommendationJson(),
      );

      await tester.pumpWidget(
        _wrapWithProviders(
          apiClient: api,
          child: RecommendationEditPage(recommendation: initial),
        ),
      );

      expect(find.text('Depok'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Bandung');
      await tester.tap(find.text('Save changes →'));
      await tester.pumpAndSettle();

      expect(patchedCity, 'Bandung');
    });
  });
}
