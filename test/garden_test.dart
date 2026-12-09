import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:growmatch_mobile/config/theme.dart';
import 'package:growmatch_mobile/modules/garden/models/garden_care_status.dart';
import 'package:growmatch_mobile/modules/garden/models/garden_models.dart';
import 'package:growmatch_mobile/modules/garden/screens/care_log_form_page.dart';
import 'package:growmatch_mobile/modules/garden/screens/care_log_page.dart';
import 'package:growmatch_mobile/modules/garden/screens/edit_plant_page.dart';
import 'package:growmatch_mobile/modules/garden/screens/garden_plant_detail_page.dart';
import 'package:growmatch_mobile/modules/garden/screens/growth_journal_page.dart';
import 'package:growmatch_mobile/modules/garden/screens/my_garden_page.dart';
import 'package:growmatch_mobile/modules/garden/widgets/add_plant_sheet.dart';
import 'package:growmatch_mobile/modules/garden/widgets/garden_weather_banner.dart';
import 'package:growmatch_mobile/modules/garden/widgets/care_log_filters.dart';
import 'package:growmatch_mobile/services/api_client.dart';
import 'package:growmatch_mobile/services/auth_state.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Map<String, dynamic> _sampleGardenPlantJson({
  int id = 1,
  String nickname = 'Terrace Alocasia',
  String notes = 'Placed near east window.',
}) {
  return {
    'id': id,
    'plant': {
      'id': 'plant-uuid-1',
      'name': "Amazonian elephant's ear",
      'scientific_name': "Alocasia amazonica 'Polly'",
      'image_url': '',
    },
    'nickname': nickname,
    'notes': notes,
    'date_added': '2026-12-04T08:00:00Z',
  };
}

Map<String, dynamic> _sampleCareActivityJson({
  int id = 10,
  int gardenPlantId = 1,
  String activityType = 'fertilizing',
  String notes = 'Added half-strength organic fertilizer.',
}) {
  return {
    'id': id,
    'garden_plant': {
      'id': gardenPlantId,
      'nickname': 'Terrace Alocasia',
      'plant': {'name': "Amazonian elephant's ear"},
    },
    'activity_type': activityType,
    'activity_type_display': 'Pemupukan',
    'activity_date': '2026-12-06T08:15:00Z',
    'notes': notes,
    'created_at': '2026-12-06T08:15:00Z',
  };
}

Widget _wrap({
  required Widget child,
  required ApiClient apiClient,
  String? token = 'garden-token',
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
  group('Garden models', () {
    test('parses nested DRF GardenPlant JSON and nickname helpers', () {
      final plant = GardenPlant.fromJson(_sampleGardenPlantJson());

      expect(plant.id, 1);
      expect(plant.plantId, 'plant-uuid-1');
      expect(plant.plantName, "Amazonian elephant's ear");
      expect(plant.scientificName, "Alocasia amazonica 'Polly'");
      expect(plant.displayName, 'Terrace Alocasia');
      expect(plant.hasNickname, isTrue);

      final withoutNickname = GardenPlant.fromJson(
        _sampleGardenPlantJson(nickname: ''),
      );
      expect(withoutNickname.displayName, "Amazonian elephant's ear");
      expect(withoutNickname.hasNickname, isFalse);
    });

    test('parses CareActivity JSON and maps 6 CareActivityType values', () {
      final activity = CareActivity.fromJson(_sampleCareActivityJson());

      expect(activity.id, 10);
      expect(activity.gardenPlantId, 1);
      expect(activity.gardenPlantName, 'Terrace Alocasia');
      expect(activity.typeEnum, CareActivityType.fertilizing);
      expect(activity.displayType, 'Fertilizing');
      expect(CareActivityType.fromValue('pest_control'), CareActivityType.pestControl);
      expect(CareActivityType.fromValue('unknown'), CareActivityType.other);
    });
  });

  group('ApiClient My Garden & Care Log endpoints', () {
    test('performs CRUD calls with Token header', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.url.path.endsWith('/api/my-garden/')) {
          if (request.method == 'GET') {
            return http.Response(jsonEncode([_sampleGardenPlantJson()]), 200);
          }
          if (request.method == 'POST') {
            return http.Response(jsonEncode(_sampleGardenPlantJson()), 201);
          }
        }
        if (request.url.path.endsWith('/api/my-garden/1/')) {
          if (request.method == 'PATCH') {
            return http.Response(
              jsonEncode(_sampleGardenPlantJson(nickname: 'Balcony Polly')),
              200,
            );
          }
          if (request.method == 'DELETE') {
            return http.Response('', 204);
          }
        }
        if (request.url.path.endsWith('/api/care-logs/')) {
          if (request.method == 'GET') {
            return http.Response(jsonEncode([_sampleCareActivityJson()]), 200);
          }
          if (request.method == 'POST') {
            return http.Response(jsonEncode(_sampleCareActivityJson()), 201);
          }
        }
        if (request.url.path.endsWith('/api/care-logs/10/')) {
          if (request.method == 'PATCH') {
            return http.Response(
              jsonEncode(_sampleCareActivityJson(activityType: 'watering')),
              200,
            );
          }
          if (request.method == 'DELETE') {
            return http.Response('', 204);
          }
        }
        return http.Response('Not found', 404);
      });

      final api = ApiClient(client: mockClient);

      final plants = await api.getGardenPlants(token: 'tok-1');
      expect(plants, hasLength(1));

      final added = await api.addGardenPlant(
        token: 'tok-1',
        plantId: 'plant-uuid-1',
        nickname: 'Terrace Alocasia',
      );
      expect(added.id, 1);

      final edited = await api.updateGardenPlant(
        1,
        token: 'tok-1',
        nickname: 'Balcony Polly',
      );
      expect(edited.displayName, 'Balcony Polly');

      await api.removeGardenPlant(1, token: 'tok-1');

      final logs = await api.getCareLogs(token: 'tok-1', gardenPlantId: 1);
      expect(logs, hasLength(1));

      final createdLog = await api.createCareLog(
        token: 'tok-1',
        gardenPlantId: 1,
        activityType: 'fertilizing',
        activityDate: DateTime.utc(2026, 12, 6, 8, 15),
        notes: 'Organic fertilizer',
      );
      expect(createdLog.id, 10);

      final updatedLog = await api.updateCareLog(
        10,
        token: 'tok-1',
        activityType: 'watering',
      );
      expect(updatedLog.typeEnum, CareActivityType.watering);

      await api.deleteCareLog(10, token: 'tok-1');

      expect(requests.first.headers['Authorization'], 'Token tok-1');
      expect(requests[4].url.queryParameters['garden_plant'], '1');
    });
  });

  group('My Garden & Care Log widget tests', () {
    testWidgets('MyGardenPage shows plants, switches to Care Log, and removes plant', (
      tester,
    ) async {
      var removed = false;
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.method == 'DELETE' &&
              request.url.path.endsWith('/api/my-garden/1/')) {
            removed = true;
            return http.Response('', 204);
          }
          if (request.url.path.endsWith('/api/my-garden/')) {
            return http.Response(jsonEncode([_sampleGardenPlantJson()]), 200);
          }
          if (request.url.path.endsWith('/api/care-logs/')) {
            return http.Response(jsonEncode([_sampleCareActivityJson()]), 200);
          }
          return http.Response('[]', 200);
        }),
      );

      await tester.pumpWidget(
        _wrap(
          apiClient: api,
          child: const Scaffold(body: MyGardenPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Terrace Alocasia'), findsOneWidget);
      expect(find.text('Placed near east window.'), findsOneWidget);

      // Switch to Care Log tab
      await tester.tap(find.text('Care Log'));
      await tester.pumpAndSettle();
      expect(find.text('FERTILIZING'), findsOneWidget);
      expect(
        find.text('Added half-strength organic fertilizer.'),
        findsOneWidget,
      );

      // Switch back to My Plants and remove plant with confirmation dialog
      await tester.tap(find.text('My Plants'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(find.text('Remove from My Garden?'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();

      expect(removed, isTrue);
      expect(find.text('Your garden is still empty'), findsOneWidget);
    });

    testWidgets('EditPlantPage pre-fills nickname/notes and sends PATCH', (
      tester,
    ) async {
      String? patchedNickname;
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.method == 'PATCH') {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            patchedNickname = body['nickname'] as String?;
            return http.Response(
              jsonEncode(
                _sampleGardenPlantJson(nickname: patchedNickname ?? ''),
              ),
              200,
            );
          }
          return http.Response('{}', 200);
        }),
      );

      final plant = GardenPlant.fromJson(_sampleGardenPlantJson());
      await tester.pumpWidget(
        _wrap(
          apiClient: api,
          child: EditPlantPage(gardenPlant: plant),
        ),
      );

      expect(find.text('Terrace Alocasia'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Bedroom Polly');
      await tester.tap(find.text('Save Changes →'));
      await tester.pumpAndSettle();

      expect(patchedNickname, 'Bedroom Polly');
    });

    testWidgets('CareLogFormPage shows empty-garden guard when no plants exist', (
      tester,
    ) async {
      final api = ApiClient(
        client: MockClient((_) async => http.Response('{}', 200)),
      );

      await tester.pumpWidget(
        _wrap(
          apiClient: api,
          child: const CareLogFormPage(gardenPlants: []),
        ),
      );

      expect(find.text('No plants in My Garden yet'), findsOneWidget);
      expect(find.text('Explore Plant Catalog →'), findsOneWidget);
    });

    testWidgets('CareLogFormPage submits new care log when plant exists', (
      tester,
    ) async {
      String? postedType;
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.method == 'POST') {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            postedType = body['activity_type'] as String?;
            return http.Response(
              jsonEncode(
                _sampleCareActivityJson(activityType: postedType ?? 'pruning'),
              ),
              201,
            );
          }
          return http.Response('{}', 200);
        }),
      );

      final plant = GardenPlant.fromJson(_sampleGardenPlantJson());
      await tester.pumpWidget(
        _wrap(
          apiClient: api,
          child: CareLogFormPage(gardenPlants: [plant]),
        ),
      );

      await tester.tap(find.text('Pruning'));
      await tester.pump();
      await tester.tap(find.text('Save Log →'));
      await tester.pumpAndSettle();

      expect(postedType, 'pruning');
    });

    testWidgets('CareLogPage renders standalone drawer Care Log screen', (
      tester,
    ) async {
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/api/my-garden/')) {
            return http.Response(jsonEncode([_sampleGardenPlantJson()]), 200);
          }
          return http.Response(jsonEncode([_sampleCareActivityJson()]), 200);
        }),
      );

      await tester.pumpWidget(
        _wrap(
          apiClient: api,
          child: const CareLogPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('FERTILIZING'), findsOneWidget);
      expect(find.text('Terrace Alocasia'), findsOneWidget);
    });

    test('GardenPlantCareStatus and date grouping compute accurate labels', () {
      final now = DateTime(2026, 12, 8, 12, 0);
      final todayWater = CareActivity.fromJson({
        ..._sampleCareActivityJson(activityType: 'watering'),
        'activity_date': DateTime(2026, 12, 8, 8, 0).toUtc().toIso8601String(),
      });
      final oldWater = CareActivity.fromJson({
        ..._sampleCareActivityJson(id: 11, activityType: 'watering'),
        'activity_date': DateTime(2026, 12, 2, 8, 0).toUtc().toIso8601String(),
      });

      final statusToday = GardenPlantCareStatus.fromActivities(
        gardenPlantId: 1,
        activities: [todayWater],
        now: now,
      );
      expect(statusToday.needsWatering, isFalse);
      expect(statusToday.statusLabel, 'Watered today');

      final statusDue = GardenPlantCareStatus.fromActivities(
        gardenPlantId: 1,
        activities: [oldWater],
        now: now,
      );
      expect(statusDue.needsWatering, isTrue);
      expect(statusDue.statusLabel, 'Needs watering · 6d ago');

      final groups = groupCareActivitiesByDate(
        [todayWater, oldWater],
        now: now,
      );
      expect(groups.map((g) => g.label), ['Today', 'This Week']);
    });

    testWidgets('MyGardenPage quick water logs watering and updates badge', (
      tester,
    ) async {
      var quickWaterPosted = false;
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.method == 'POST' &&
              request.url.path.endsWith('/api/care-logs/')) {
            quickWaterPosted = true;
            return http.Response(
              jsonEncode({
                ..._sampleCareActivityJson(id: 99, activityType: 'watering'),
                'activity_date': DateTime.now().toUtc().toIso8601String(),
              }),
              201,
            );
          }
          if (request.url.path.endsWith('/api/my-garden/')) {
            return http.Response(jsonEncode([_sampleGardenPlantJson()]), 200);
          }
          return http.Response('[]', 200);
        }),
      );

      await tester.pumpWidget(
        _wrap(
          apiClient: api,
          child: const Scaffold(body: MyGardenPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Not watered yet'), findsOneWidget);
      expect(find.text('NEED WATER'), findsOneWidget);

      await tester.tap(find.text('Water'));
      await tester.pumpAndSettle();

      expect(quickWaterPosted, isTrue);
      expect(find.text('Watered today'), findsOneWidget);
    });

    testWidgets('GardenPlantDetailPage shows per-plant care timeline', (
      tester,
    ) async {
      final api = ApiClient(
        client: MockClient((request) async {
          return http.Response(jsonEncode([_sampleCareActivityJson()]), 200);
        }),
      );
      final plant = GardenPlant.fromJson(_sampleGardenPlantJson());

      await tester.pumpWidget(
        _wrap(
          apiClient: api,
          child: GardenPlantDetailPage(gardenPlant: plant),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Care Timeline'), findsOneWidget);
      expect(find.text('Quick Water'), findsOneWidget);
      expect(find.text('FERTILIZING'), findsOneWidget);
    });

    testWidgets('AddPlantSheet searches catalog and adds plant to My Garden', (
      tester,
    ) async {
      String? addedPlantId;
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.method == 'GET' &&
              request.url.path.endsWith('/plants/api/')) {
            return http.Response(
              jsonEncode([
                {
                  'id': 'plant-uuid-1',
                  'name': "Amazonian elephant's ear",
                  'scientific_name': "Alocasia amazonica 'Polly'",
                  'image_url': '',
                },
                {
                  'id': 'plant-uuid-2',
                  'name': 'Monstera',
                  'scientific_name': 'Monstera deliciosa',
                  'image_url': '',
                },
              ]),
              200,
            );
          }
          if (request.method == 'POST' &&
              request.url.path.endsWith('/api/my-garden/')) {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            addedPlantId = body['plant_id'] as String?;
            return http.Response(
              jsonEncode(_sampleGardenPlantJson(id: 2, nickname: '')),
              201,
            );
          }
          return http.Response('[]', 200);
        }),
      );

      await tester.pumpWidget(
        _wrap(
          apiClient: api,
          child: const Scaffold(
            body: AddPlantSheet(existingPlantIds: {'plant-uuid-1'}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('In Garden ✓'), findsOneWidget);
      expect(find.text('Monstera'), findsOneWidget);

      await tester.tap(find.text('+ Add'));
      await tester.pumpAndSettle();

      expect(addedPlantId, 'plant-uuid-2');
    });

    test('weather-aware reminder accelerates in hot weather and delays humid outdoor', () {
      final now = DateTime(2026, 12, 8, 12, 0);
      final wateredTwoDaysAgo = CareActivity.fromJson({
        ..._sampleCareActivityJson(activityType: 'watering'),
        'activity_date': DateTime(2026, 12, 6, 8, 0).toUtc().toIso8601String(),
      });

      final indoorPlant = GardenPlant.fromJson({
        ..._sampleGardenPlantJson(),
        'watering_interval_days': 3,
        'is_outdoor': false,
      });

      final hotWeather = const GardenWeatherInfo(
        city: 'Jakarta',
        temperature: 34.0,
        humidity: 48.0,
      );
      final hotStatus = GardenPlantCareStatus.fromPlantAndActivities(
        plant: indoorPlant,
        activities: [wateredTwoDaysAgo],
        weather: hotWeather,
        now: now,
      );
      expect(hotStatus.needsWatering, isTrue);
      expect(hotStatus.statusLabel, 'Due today · Hot weather');

      final outdoorPlant = GardenPlant.fromJson({
        ..._sampleGardenPlantJson(),
        'watering_interval_days': 2,
        'is_outdoor': true,
      });
      final humidWeather = const GardenWeatherInfo(
        city: 'Bogor',
        temperature: 26.0,
        humidity: 90.0,
      );
      final humidStatus = GardenPlantCareStatus.fromPlantAndActivities(
        plant: outdoorPlant,
        activities: [wateredTwoDaysAgo],
        weather: humidWeather,
        now: now,
      );
      expect(humidStatus.needsWatering, isFalse);
      expect(humidStatus.isWeatherDelayed, isTrue);
      expect(humidStatus.statusLabel, 'Delayed · Humid weather');
    });

    testWidgets('GardenWeatherBanner displays local weather and due count', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: GardenWeatherBanner(
              weather: GardenWeatherInfo(
                city: 'Jakarta',
                temperature: 33.5,
                humidity: 50.0,
              ),
              dueCount: 2,
            ),
          ),
        ),
      );

      expect(find.text('Jakarta · 34°C · 50% RH'), findsOneWidget);
      expect(find.text('2 plants need watering today'), findsOneWidget);
    });

    testWidgets('GrowthJournalPage renders Before vs Latest comparison from photo logs', (
      tester,
    ) async {
      final api = ApiClient(
        client: MockClient((_) async => http.Response('{}', 404)),
      );
      final plant = GardenPlant.fromJson(_sampleGardenPlantJson());
      final earlier = CareActivity.fromJson({
        ..._sampleCareActivityJson(id: 21, activityType: 'watering'),
        'activity_date': DateTime(2026, 11, 10).toUtc().toIso8601String(),
        'photo_url': 'https://example.com/before.jpg',
        'notes': 'First leaf unfurling',
      });
      final latest = CareActivity.fromJson({
        ..._sampleCareActivityJson(id: 22, activityType: 'fertilizing'),
        'activity_date': DateTime(2026, 12, 8).toUtc().toIso8601String(),
        'photo_url': 'https://example.com/latest.jpg',
        'notes': 'Full lush canopy!',
      });

      await tester.pumpWidget(
        _wrap(
          apiClient: api,
          child: GrowthJournalPage(
            gardenPlant: plant,
            initialActivities: [latest, earlier],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('BEFORE VS LATEST'), findsOneWidget);
      expect(find.text('Before'), findsOneWidget);
      expect(find.text('Latest'), findsOneWidget);
      expect(find.text('Timeline (2 photos)'), findsOneWidget);
      expect(find.text('Full lush canopy!'), findsOneWidget);
    });

    testWidgets('MyGardenPage groups by zone and supports bulk Water All in Zone', (
      tester,
    ) async {
      String? bulkWateredZone;
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/api/my-garden/')) {
            return http.Response(
              jsonEncode([
                {
                  ..._sampleGardenPlantJson(id: 1, nickname: 'Balcony Monstera'),
                  'zone': 'balcony',
                  'zone_display': 'Balcony',
                },
                {
                  ..._sampleGardenPlantJson(id: 2, nickname: 'Desk Pothos'),
                  'zone': 'study_desk',
                  'zone_display': 'Study Desk',
                },
              ]),
              200,
            );
          }
          if (request.method == 'POST' &&
              request.url.path.endsWith('/api/my-garden/water-zone/')) {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            bulkWateredZone = body['zone'] as String?;
            return http.Response(
              jsonEncode({
                'zone': bulkWateredZone,
                'watered_count': 1,
                'activities': [
                  _sampleCareActivityJson(
                    id: 55,
                    gardenPlantId: 1,
                    activityType: 'watering',
                  ),
                ],
              }),
              201,
            );
          }
          if (request.url.path.endsWith('/api/care-logs/')) {
            return http.Response('[]', 200);
          }
          return http.Response('{}', 200);
        }),
      );

      await tester.pumpWidget(
        _wrap(
          apiClient: api,
          child: const Scaffold(body: MyGardenPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('All Zones (2)'), findsOneWidget);
      expect(find.text('Balcony (1)'), findsOneWidget);
      expect(find.text('Water All in Balcony'), findsOneWidget);

      await tester.tap(find.text('Water All in Balcony'));
      await tester.pumpAndSettle();

      expect(bulkWateredZone, 'balcony');
      expect(find.text('Watered 1 plant in Balcony!'), findsOneWidget);
    });

    test('GardenRemindersResponse parses nested watering_reminder wrapper from backend', () {
      final response = GardenRemindersResponse.fromJson({
        'weather': {
          'city': 'Jakarta',
          'temperature': 33.2,
          'humidity': 50.0,
        },
        'due_count': 1,
        'reminders': [
          {
            'garden_plant_id': 7,
            'plant_name': 'Monstera',
            'watering_reminder': {
              'status': 'due_today',
              'days_until_due': 0,
              'next_due_date': '2026-12-09T00:00:00Z',
              'reason': 'Hot & dry — water sooner',
            },
          },
          {
            'garden_plant_id': 8,
            'status': 'upcoming',
            'days_until_due': 2,
            'reason': 'Next watering in 2d',
          },
        ],
      });

      expect(response.weather?.city, 'Jakarta');
      expect(response.dueCount, 1);
      expect(response.reminders, hasLength(2));
      expect(response.reminders.first.gardenPlantId, 7);
      expect(response.reminders.first.status, 'due_today');
      expect(response.reminders.first.isDueNow, isTrue);
      expect(response.reminders.first.reason, 'Hot & dry — water sooner');
      expect(response.reminders.last.gardenPlantId, 8);
      expect(response.reminders.last.status, 'upcoming');
      expect(response.reminders.last.daysUntilDue, 2);
    });

    testWidgets('GrowthJournalPage hides Before vs Latest card when only one photo exists', (
      tester,
    ) async {
      final singlePhotoJson = {
        ..._sampleCareActivityJson(id: 31, activityType: 'watering'),
        'activity_date': DateTime(2026, 12, 8).toUtc().toIso8601String(),
        'photo_url': 'https://example.com/only.jpg',
        'notes': 'First photo logged',
      };
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.url.path.contains('/api/care-logs/growth/')) {
            return http.Response(
              jsonEncode({
                'garden_plant_id': 1,
                'plant_name': 'Terrace Alocasia',
                'first_photo': singlePhotoJson,
                'latest_photo': singlePhotoJson,
                'entries': [singlePhotoJson],
              }),
              200,
            );
          }
          return http.Response('{}', 404);
        }),
      );
      final plant = GardenPlant.fromJson(_sampleGardenPlantJson());

      await tester.pumpWidget(
        _wrap(
          apiClient: api,
          child: GrowthJournalPage(gardenPlant: plant),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('BEFORE VS LATEST'), findsNothing);
      expect(find.text('Timeline (1 photo)'), findsOneWidget);
      expect(find.text('First photo logged'), findsOneWidget);
    });

    testWidgets('CareLogFormPage attaches growth photo and sends multipart POST', (
      tester,
    ) async {
      // Valid 1x1 transparent PNG bytes so Image.memory decodes cleanly in widget tests.
      final pngBytes = Uint8List.fromList(const [
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
        0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
        0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
        0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
        0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
        0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
        0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
        0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
        0x42, 0x60, 0x82,
      ]);

      String? sentContentType;
      String? sentBody;
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.method == 'POST' &&
              request.url.path.endsWith('/api/care-logs/')) {
            sentContentType = request.headers['content-type'];
            sentBody = latin1.decode(request.bodyBytes);
            return http.Response(
              jsonEncode({
                ..._sampleCareActivityJson(id: 99, activityType: 'watering'),
                'photo_url': 'https://example.com/media/care_logs/leaf.png',
              }),
              201,
            );
          }
          return http.Response('{}', 200);
        }),
      );
      final plant = GardenPlant.fromJson(_sampleGardenPlantJson());

      await tester.pumpWidget(
        _wrap(
          apiClient: api,
          child: CareLogFormPage(
            gardenPlants: [plant],
            onPickPhoto: () async => (bytes: pngBytes, filename: 'leaf.png'),
          ),
        ),
      );

      final attachButton = find.text('Attach Photo');
      await tester.ensureVisible(attachButton);
      await tester.tap(attachButton);
      await tester.pumpAndSettle();

      expect(find.text('leaf.png'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);

      await tester.tap(find.text('Save Log →'));
      await tester.pumpAndSettle();

      expect(sentContentType, contains('multipart/form-data'));
      expect(sentBody, contains('name="photo"; filename="leaf.png"'));
    });
  });
}
