# E-Learning Social Platform

Monorepo for the Go/Fiber API, Nuxt web app, and Flutter mobile app.

## Requirements

- Go 1.26.2 and Fiber v3.2.0 (`api/go.mod`).
- Node.js and npm; Nuxt `^4.5.0` (`web/package.json`).
- Flutter (version not pinned) with Dart SDK `^3.12.2` (`mobile/pubspec.yaml`).
- PostgreSQL and Redis.

## Getting started

### 1. API

Start PostgreSQL and Redis, then create and initialize the database from the repository root:

```sh
createdb elearning_social_platform
psql -d elearning_social_platform -f api/db/schema.sql
cp api/.env.example api/.env
```

Set `DB_NAME=elearning_social_platform` in `api/.env`. The API currently connects using `DATABASE_URL`, so make sure that URL also names `elearning_social_platform`. Set a private `JWT_SECRET_KEY`, and provide your local Redis connection values. Redis must be reachable when the API starts.

The schema file creates 21 tables and contains no seed data. There is no automatic migration or default-admin creation. Register a user after startup; add content records separately if you want articles, songs, or other content to appear.

Start the API:

```sh
cd api
go mod download
go run .
```

With the example listener settings, the API listens on `127.0.0.1:5000`. The web proxy and mobile client use that address.

#### Environment variables

| Variable | Purpose |
|---|---|
| `DATABASE_URL` | PostgreSQL connection URL; required by the API. |
| `DB_NAME` | Database name for setup reference; the current API does not read this variable. |
| `API_HOST`, `API_PORT` | API bind address and port (`API_PORT` defaults to 8888). |
| `JWT_SECRET_KEY`, `JWT_SECRET` | JWT signing secret and its compatibility fallback. |
| `REDIS_HOST`, `REDIS_PORT`, `REDIS_PASSWORD`, `REDIS_DB`, `REDIS_EXPIRE` | Redis connection and config values. |
| `TIME_ZONE` | Time zone used by user-related code. |
| `NUXT_PUBLIC_API_BASE` | Web API base; defaults to `/backend`, proxied to `http://127.0.0.1:5000`. |
| `JWT_EXPIRE`, `JWT_ACCESS_TOKEN_EXPIRE`, `JWT_REFRESH_TOKEN_EXPIRE`, `REDIS_DB_NUMBER`, `USER_CONTEXT`, `AMQP_URI`, `QUEUE`, `DEFAULT_FORMAT_DATE`, `DEFAULT_FORMAT_DATE_RESPONSE` | Legacy/example variables; no reads were found for these names in current API code. The Redis code reads `REDIS_DB`, not `REDIS_DB_NUMBER`. |

### 2. Web

```sh
cd web
npm ci
npm run dev
```

The Nuxt development server uses `http://localhost:3000`; `/backend` proxies to `http://127.0.0.1:5000`.

### 3. Mobile

```sh
cd mobile
flutter pub get
flutter run
```

The mobile app uses `http://127.0.0.1:5000`. For an Android emulator, forward the host port with `adb reverse tcp:5000 tcp:5000`.

## Features

### Working

- Registration and login with JWT authentication.
- Feed posts with text/media, comments, reactions, follow actions, and sharing.
- Local image/video upload routes.
- Song library, likes, and play history.
- Web articles, quotes, and notifications backed by API routes and PostgreSQL tables.

### Partially implemented

- Profile editing and media support vary between web and mobile.
- Stories and saved posts have different action coverage across clients.
- Search covers users and web hashtags; it is not a universal content search.
- WebSocket route code exists but is not wired into the running API.

### UI prototypes

- Course catalog, My Learning progress, games, group lists, and friend suggestions use local/sample data.
- Trending topics and level/streak cards are display-only sample values.

## Roadmap

- Add automated tests and publish a reproducible local development setup.
- Complete the prototype-backed sections with persisted data and API support.
- Wire and verify real-time updates before advertising them as a feature.
- Add shared localization and content seed tooling if needed.

## Screenshots

Place public-facing screenshots in [`docs/screenshots/`](docs/screenshots/). The directory currently contains a placeholder README.
