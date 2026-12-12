# 247SureBets

A Flutter app for match tips and insights from 247SureBets. It includes a
launch splash screen, Home/Today/Account navigation, featured league summaries,
match predictions, refreshable feed states, and free/VIP/admin account access.

## Home feed API

The app requests:

```text
GET https://247surebets.com/api/v1/home-feed?date=today
Accept: application/json
```

The response follows the website's nested home-feed shape:

```json
{
  "data": {
    "stats": {
      "totalPredictionsToday": 1,
      "winRate7d": 25,
      "settled7d": 4,
      "activeLeagues": 10,
      "countriesTracked": 7
    },
    "countries": [
      {
        "id": 2,
        "name": "England",
        "flag_url": null,
        "leagues": [
          {
            "id": 4,
            "name": "Premier League",
            "logo_url": "https://example.com/league.png",
            "is_pinned": true,
            "predictions": 28,
            "winRate": 68,
            "form": ["W", "L", "W", "L", "W"]
          }
        ]
      }
    ],
    "predictions": [
      {
        "id": 78,
        "match": "Preston vs Middlesbrough",
        "leagueId": 2,
        "pick": "GG",
        "market": "BTTS",
        "odds": null,
        "confidence": 70,
        "status": "pending",
        "kickoff": "2026-12-12T15:00:00+03:00",
        "home_flag": null,
        "away_flag": null
      }
    ]
  }
}
```

League names are resolved from `countries[].leagues[]` using each prediction's
`leagueId`. Match times are displayed in the device's local timezone. HTTP and
payload errors appear in the app with a retry option; sample data is not used
as a fallback.

Override the API host or route at build time if needed:

```sh
flutter run \
  --dart-define=BETPRO_API_BASE_URL=https://247surebets.com \
  --dart-define=BETPRO_HOME_FEED_PATH=/api/v1/home-feed \
  --dart-define=BETPRO_REGISTER_PATH=/register \
  --dart-define=BETPRO_API_LOGIN_PATH=/login \
  --dart-define=BETPRO_API_LOGOUT_PATH=/logout \
  --dart-define=BETPRO_VIP_BETSLIPS_PATH=/api/v1/vip/betslips
```

Pull down on a match feed to refresh. Tips are informational only; betting
involves risk, so never stake more than you can afford to lose.

## Accounts and access

- Registration posts `name`, `email`, `password`, and `password_confirmation`
  to `/register`; after a successful registration the app signs in.
- The default `/register`, `/login`, and `/logout` web routes use Laravel's
  `/sanctum/csrf-cookie` handshake. The app carries the session/XSRF cookies,
  sends `X-XSRF-TOKEN`, and follows same-origin Inertia redirects. If using the
  JSON API login route instead, set `BETPRO_API_LOGIN_PATH` to its path (for
  example `/api/v1/login`); API routes do not need the web CSRF handshake.
- Login posts `email` and `password`. The API token and cached user access
  fields are stored using platform secure storage.
- The login response should contain a `token` and `user` object with `roles`,
  `permissions`, `plan`, and `subscription_status`. Admin is identified by the
  `admin` role or `access admin panel` permission; VIP by the `vip` role,
  `access vip tips` permission, or an active VIP plan. A login response without
  these fields is shown as “Access not provided”; the app does not guess roles.
- VIP users and admins can load `/api/v1/vip/betslips` using the bearer token.
  The backend remains responsible for authorization; hiding client controls is
  not a substitute for the API's permission checks.
- Sign-out clears the local secure session and attempts to revoke the token at
  `/api/v1/logout` using the bearer token. Configure
  `BETPRO_API_LOGOUT_PATH` if your API route differs; failed server revocation
  is reported while still clearing this device's session.

For the JSON API login controller, read `$validated['email']` (not
`$validated['email  ']`) and include the user with its roles, permissions,
plan, and subscription status in the JSON response. The web Inertia response
can also provide `props.auth.user` and `props.flash.api_token`. Without user
access fields in either response, token login can succeed but the app
intentionally cannot identify VIP/admin access.

## Run and test

```sh
flutter pub get
flutter run
flutter test
```
