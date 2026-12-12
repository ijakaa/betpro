import 'dart:convert';

import 'package:betpro/app.dart';
import 'package:betpro/models/auth_session.dart';
import 'package:betpro/models/auth_user.dart';
import 'package:betpro/providers/matches_provider.dart';
import 'package:betpro/providers/auth_provider.dart';
import 'package:betpro/screens/account_screen.dart';
import 'package:betpro/screens/home_screen.dart';
import 'package:betpro/services/auth_service.dart';
import 'package:betpro/services/auth_session_store.dart';
import 'package:betpro/services/match_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

void main() {
  test('free, VIP, and admin access comes from backend user fields', () {
    final free = AuthUser.fromJson({
      'plan': 'free',
      'subscription_status': 'inactive',
      'roles': ['user'],
      'permissions': [],
    });
    final admin = AuthUser.fromJson({
      'roles': ['admin'],
      'permissions': ['manage users', 'access admin panel'],
    });
    final unknown = AuthUser.fromJson({'email': 'member@example.com'});

    expect(free.accessLevel, 'Free');
    expect(admin.accessLevel, 'Admin');
    expect(unknown.accessLevel, 'Access not provided');
  });

  test('logout revokes the token through the API route', () async {
    final client = _QueueClient([http.Response('', 204)]);
    final service = AuthService(
      client: client,
      baseUrl: 'https://247surebets.com',
    );

    await service.logout('test-token');

    expect(client.requests.single.url.path, '/api/v1/logout');
    expect(
      client.requests.single.headers['authorization'],
      'Bearer test-token',
    );
    expect(client.requests.single.headers.containsKey('x-xsrf-token'), isFalse);
  });

  test('registration signs in and stores returned VIP access', () async {
    final client = _QueueClient([
      http.Response(
        '',
        204,
        headers: {
          'set-cookie':
              'XSRF-TOKEN=csrf%2Fvalue; Path=/; SameSite=Lax, laravel_session=session1; Path=/; HttpOnly; SameSite=Lax',
        },
      ),
      http.Response('', 204),
      http.Response(
        jsonEncode({
          'success': true,
          'token': 'test-token',
          'user': {
            'id': 42,
            'name': 'Test Member',
            'email': 'vip@example.com',
            'plan': 'vip',
            'subscription_status': 'active',
            'roles': ['user'],
            'permissions': ['access vip tips'],
          },
        }),
        200,
      ),
    ]);
    final store = _MemorySessionStore();
    final auth = AuthProvider(
      service: AuthService(
        client: client,
        baseUrl: 'https://247surebets.com',
        loginPath: '/api/v1/login',
      ),
      sessionStore: store,
    );

    await auth.register(
      name: 'Test Member',
      email: 'VIP@example.com',
      password: 'Password123!',
      passwordConfirmation: 'Password123!',
    );

    expect(auth.error, isNull);
    expect(auth.signedIn, isTrue);
    expect(auth.user?.isVip, isTrue);
    expect(auth.user?.accessLevel, 'VIP');
    expect(store.session?.token, 'test-token');
    expect(client.requests[0].url.path, '/sanctum/csrf-cookie');
    expect(client.requests[1].url.path, '/register');
    expect(client.requests.last.url.path, '/api/v1/login');
    expect(client.requests[1].headers['x-xsrf-token'], 'csrf/value');
    expect(
      client.requests[1].headers['cookie'],
      contains('laravel_session=session1'),
    );
    final registrationBody =
        jsonDecode((client.requests[1] as http.Request).body)
            as Map<String, dynamic>;
    expect(registrationBody['password_confirmation'], 'Password123!');
  });

  test('web login sends CSRF cookies through the Inertia redirect', () async {
    final client = _QueueClient([
      http.Response(
        '',
        204,
        headers: {
          'set-cookie':
              'XSRF-TOKEN=csrf-token; Path=/; SameSite=Lax, laravel_session=before; Path=/; HttpOnly',
        },
      ),
      http.Response(
        '',
        302,
        headers: {
          'location': '/dashboard',
          'set-cookie': 'laravel_session=after; Path=/; HttpOnly',
        },
      ),
      http.Response(
        jsonEncode({
          'component': 'Dashboard',
          'props': {
            'auth': {
              'user': {
                'id': 12,
                'name': 'VIP User',
                'email': 'vip@example.com',
                'plan': 'vip',
                'subscription_status': 'active',
                'roles': ['vip'],
                'permissions': ['access vip tips'],
              },
            },
            'flash': {'api_token': 'inertia-token'},
          },
        }),
        200,
      ),
    ]);
    final service = AuthService(
      client: client,
      baseUrl: 'https://247surebets.com',
      loginPath: '/login',
    );

    final session = await service.login(
      email: 'vip@example.com',
      password: 'Password123!',
    );

    expect(client.requests[1].url.path, '/login');
    expect(client.requests[1].headers['x-xsrf-token'], 'csrf-token');
    expect(client.requests[2].url.path, '/dashboard');
    expect(
      client.requests[2].headers['cookie'],
      contains('laravel_session=after'),
    );
    expect(client.requests[2].headers['x-inertia'], 'true');
    expect(session.token, 'inertia-token');
    expect(session.user.accessLevel, 'VIP');
  });

  test(
    'home-feed response maps stats, league names, and predictions',
    () async {
      final client = _FakeClient(http.Response(jsonEncode(_homeFeedJson), 200));
      final service = MatchService(
        client: client,
        baseUrl: 'https://247surebets.com',
        homeFeedPath: '/api/v1/home-feed',
      );

      final feed = await service.fetchHomeFeed();

      expect(client.request?.url.path, '/api/v1/home-feed');
      expect(client.request?.url.queryParameters['date'], 'today');
      expect(feed.stats.winRate7d, 25);
      expect(feed.stats.countriesTracked, 7);
      expect(feed.countries.single.leagues.single.name, 'Championship');
      expect(feed.predictions, hasLength(1));
      expect(feed.predictions.single.homeTeam, 'Preston');
      expect(feed.predictions.single.awayTeam, 'Middlesbrough');
      expect(feed.predictions.single.league, 'Championship');
      expect(feed.predictions.single.pick, 'GG');
      expect(feed.predictions.single.market, 'BTTS');
      expect(feed.predictions.single.homeFlagUrl, isNull);
    },
  );

  testWidgets('splash leads to Home, Today, and Account tabs', (tester) async {
    final provider = MatchesProvider(
      service: MatchService(
        client: _FakeClient(http.Response(jsonEncode(_homeFeedJson), 200)),
      ),
    );
    final authProvider = AuthProvider(
      service: AuthService(client: _FakeClient(http.Response('', 401))),
      sessionStore: _MemorySessionStore(),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: provider),
          ChangeNotifierProvider.value(value: authProvider),
        ],
        child: const BetproApp(),
      ),
    );

    expect(find.text('247SUREBETS'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    expect(provider.error, isNull, reason: provider.error);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Today’s predictions'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    expect(find.text('Preston'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.today_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Today’s tips'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(AccountScreen), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.tap(find.text('New to 247SureBets? Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Confirm password'), findsOneWidget);
  });
}

final _homeFeedJson = {
  'data': {
    'stats': {
      'totalPredictionsToday': 1,
      'winRate7d': 25,
      'settled7d': 4,
      'activeLeagues': 10,
      'countriesTracked': 7,
    },
    'countries': [
      {
        'id': 2,
        'name': 'England',
        'flag_url': null,
        'leagues': [
          {
            'id': 2,
            'name': 'Championship',
            'logo_url': null,
            'is_pinned': true,
            'predictions': 2,
            'winRate': 0,
            'form': [],
          },
        ],
      },
    ],
    'predictions': [
      {
        'id': 78,
        'match': 'Preston vs Middlesbrough',
        'pick': 'GG',
        'market': 'BTTS',
        'odds': null,
        'confidence': 70,
        'status': 'pending',
        'kickoff': DateTime.now().toIso8601String(),
        'home_flag': null,
        'away_flag': null,
        'leagueId': 2,
      },
    ],
  },
};

class _FakeClient extends http.BaseClient {
  _FakeClient(this.response);

  final http.Response response;
  http.BaseRequest? request;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    this.request = request;
    return http.StreamedResponse(
      Stream.value(utf8.encode(response.body)),
      response.statusCode,
      headers: response.headers,
      request: request,
    );
  }
}

class _QueueClient extends http.BaseClient {
  _QueueClient(this.responses);

  final List<http.Response> responses;
  final List<http.BaseRequest> requests = [];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    final response = responses.removeAt(0);
    return http.StreamedResponse(
      Stream.value(utf8.encode(response.body)),
      response.statusCode,
      headers: response.headers,
      request: request,
    );
  }
}

class _MemorySessionStore implements AuthSessionStore {
  AuthSession? session;

  @override
  Future<void> clear() async {
    session = null;
  }

  @override
  Future<AuthSession?> read() async => session;

  @override
  Future<void> write(AuthSession session) async {
    this.session = session;
  }
}
